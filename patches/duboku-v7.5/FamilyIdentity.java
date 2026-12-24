package com.supertws.dubokutv;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Base64;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** App-private stable identity and peer roster for LAN and cloud sync. */
public final class FamilyIdentity {
    private static final String PREFS = "r2_sync_identity";
    private static final String DEVICE = "deviceId";
    private static final String FAMILY = "familyId";
    private static final String SECRET = "familySecret";
    private static final String PEERS = "peers";
    private static final int MAX_PEERS = 64;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Object LOCK = new Object();
    private static Context cachedContext;
    private static FamilyIdentity cachedInstance;
    private final SharedPreferences prefs;

    private FamilyIdentity(Context context) {
        prefs = context.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    public static FamilyIdentity get(Context context) {
        Context app = context.getApplicationContext();
        synchronized (LOCK) {
            if (cachedInstance == null || cachedContext != app) {
                cachedContext = app;
                cachedInstance = new FamilyIdentity(context);
            }
            return cachedInstance;
        }
    }

    public void ensure() {
        synchronized (LOCK) {
            if (!prefs.contains(DEVICE)) prefs.edit().putString(DEVICE, UUID.randomUUID().toString()).apply();
            if (!prefs.contains(FAMILY) || !prefs.contains(SECRET)) {
                byte[] bytes = new byte[32]; RANDOM.nextBytes(bytes);
                prefs.edit().putString(FAMILY, UUID.randomUUID().toString())
                        .putString(SECRET, Base64.encodeToString(bytes, Base64.URL_SAFE | Base64.NO_WRAP | Base64.NO_PADDING))
                        .putLong("familyCreatedAt", System.currentTimeMillis()).apply();
            }
        }
    }

    public String deviceId() { synchronized (LOCK) { ensure(); return prefs.getString(DEVICE, ""); } }
    public String familyId() { synchronized (LOCK) { ensure(); return prefs.getString(FAMILY, ""); } }
    public String familySecret() { synchronized (LOCK) { ensure(); return prefs.getString(SECRET, ""); } }

    public Set<String> peers() {
        synchronized (LOCK) {
            TreeSet<String> peers = new TreeSet<>();
            try {
                JSONArray a = new JSONArray(prefs.getString(PEERS, "[]"));
                for (int i = 0; i < a.length() && peers.size() < MAX_PEERS; i++) {
                    String id = a.optString(i, "");
                    if (validId(id) && !id.equals(deviceId())) peers.add(id);
                }
            } catch (Exception ignored) { }
            return peers;
        }
    }

    public boolean adopt(JSONObject offer) {
        boolean identityChanged;
        boolean rosterChanged;
        synchronized (LOCK) {
            String family = offer.optString("familyId", "");
            String secret = offer.optString("familySecret", "");
            String proof = offer.optString("proof", "");
            String nonce = offer.optString("nonce", "");
            String from = offer.optString("from", "");
            if (!validId(family) || !validId(from)) {
                Log.w("R2Sync", "Family offer rejected: invalid fields");
                return false;
            }
            String current = familyId();
            String currentSecret = familySecret();
            boolean linked = prefs.getBoolean("familyLinked", false);
            if (linked) {
                if (!family.equals(current)) {
                    Log.w("R2Sync", "Family offer rejected: already linked");
                    return false;
                }
                if (!verifyDiscoveryProof(currentSecret, "OFFER", family, from, nonce, proof)) {
                    Log.w("R2Sync", "Family offer rejected: invalid proof");
                    return false;
                }
                identityChanged = false;
                secret = currentSecret;
            } else if (family.equals(current)) {
                boolean proofOk = !proof.isEmpty() && verifyDiscoveryProof(currentSecret, "OFFER", family, from, nonce, proof);
                boolean secretOk = proof.isEmpty() && validSecret(secret) && secret.equals(currentSecret);
                if (!proofOk && !secretOk) {
                    Log.w("R2Sync", "Family offer rejected: secret mismatch");
                    return false;
                }
                identityChanged = false;
                secret = currentSecret;
            } else {
                if (!validSecret(secret)) {
                    Log.w("R2Sync", "Family offer rejected: invalid fields");
                    return false;
                }
                if (family.compareTo(current) > 0) {
                    Log.i("R2Sync", "Family offer ignored: higher familyId");
                    return false;
                }
                identityChanged = true;
            }
            TreeSet<String> oldRoster = new TreeSet<>(peers());
            TreeSet<String> roster = new TreeSet<>(oldRoster);
            if (!from.equals(deviceId()) && roster.size() < MAX_PEERS) roster.add(from);
            JSONArray peerList = offer.optJSONArray("peers");
            if (peerList != null) for (int i = 0; i < peerList.length() && roster.size() < MAX_PEERS; i++) {
                String id = peerList.optString(i, ""); if (validId(id) && !id.equals(deviceId())) roster.add(id);
            }
            JSONArray devices = offer.optJSONArray("devices");
            if (devices != null) for (int i = 0; i < devices.length() && roster.size() < MAX_PEERS; i++) {
                String id = devices.optString(i, ""); if (validId(id) && !id.equals(deviceId())) roster.add(id);
            }
            rosterChanged = !roster.equals(oldRoster);
            JSONArray saved = new JSONArray(); for (String id : roster) saved.put(id);
            SharedPreferences.Editor edit = prefs.edit().putString(PEERS, saved.toString());
            if (identityChanged) {
                edit.remove("cloudAuthRejected").putLong("familyCreatedAt", System.currentTimeMillis());
            }
            edit.putString(FAMILY, family).putString(SECRET, secret);
            edit.apply();
            Log.i("R2Sync", "Family offer accepted: identityChanged=" + identityChanged + " rosterChanged=" + rosterChanged);
        }
        if (identityChanged) CloudSyncClient.cancelPendingCloudSync();
        return identityChanged || rosterChanged;
    }

    public void addPeer(String id) {
        synchronized (LOCK) {
            if (!validId(id) || id.equals(deviceId())) return;
            TreeSet<String> roster = new TreeSet<>(peers());
            if (roster.size() >= MAX_PEERS && !roster.contains(id)) return;
            roster.add(id);
            JSONArray saved = new JSONArray(); for (String peer : roster) saved.put(peer);
            prefs.edit().putString(PEERS, saved.toString()).apply();
        }
    }

    public void join(String family, String secret, JSONArray devices) {
        if (!validId(family) || !validSecret(secret)) throw new IllegalArgumentException("Invalid family credentials");
        boolean identityChanged;
        synchronized (LOCK) {
            String currentFamily = prefs.getString(FAMILY, "");
            String currentSecret = prefs.getString(SECRET, "");
            identityChanged = !family.equals(currentFamily) || !secret.equals(currentSecret);
            TreeSet<String> roster = family.equals(prefs.getString(FAMILY, "")) ? new TreeSet<>(peers()) : new TreeSet<>();
            if (devices != null) for (int i = 0; i < devices.length() && roster.size() < MAX_PEERS; i++) {
                String id = devices.optString(i, "");
                if (validId(id) && !id.equals(deviceId())) roster.add(id);
            }
            JSONArray saved = new JSONArray(); for (String id : roster) saved.put(id);
            prefs.edit().putString(FAMILY, family).putString(SECRET, secret).putString(PEERS, saved.toString())
                    .putBoolean("familyLinked", true)
                    .putLong("familyCreatedAt", System.currentTimeMillis()).remove("cloudAuthRejected").apply();
        }
        if (identityChanged) CloudSyncClient.cancelPendingCloudSync();
    }

    public void adoptSignedInFamily(String family, String secret) {
        join(family, secret, new JSONArray());
    }

    public boolean isFamilyLinked() {
        synchronized (LOCK) {
            return prefs.getBoolean("familyLinked", false);
        }
    }

    public static String discoveryProof(String secret, String tag, String familyId, String from, String nonce) {
        if (!validSecret(secret) || !validId(familyId) || !validId(from) || !validId(nonce) || tag == null || tag.isEmpty()) {
            return null;
        }
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] digest = mac.doFinal((tag + ":" + familyId + ":" + from + ":" + nonce).getBytes(StandardCharsets.UTF_8));
            return Base64.encodeToString(digest, Base64.URL_SAFE | Base64.NO_WRAP | Base64.NO_PADDING);
        } catch (Exception ignored) {
            return null;
        }
    }

    public static boolean verifyDiscoveryProof(String secret, String tag, String familyId, String from, String nonce, String proof) {
        if (proof == null || proof.isEmpty()) return false;
        String expected = discoveryProof(secret, tag, familyId, from, nonce);
        if (expected == null) return false;
        return MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.UTF_8),
                proof.getBytes(StandardCharsets.UTF_8));
    }

    public JSONObject discover(String nonce) throws Exception {
        return discover(nonce, false);
    }

    public JSONObject discover(String nonce, boolean includeProof) throws Exception {
        synchronized (LOCK) {
            ensure();
            String dev = deviceId();
            JSONObject msg = new JSONObject().put("action", "FAMILY_DISCOVER")
                    .put("from", dev).put("nonce", nonce);
            if (includeProof || isFamilyLinked()) {
                String fam = familyId();
                String proof = discoveryProof(familySecret(), "DISCOVER", fam, dev, nonce);
                msg.put("familyId", fam).put("proof", proof);
            }
            return msg;
        }
    }

    public JSONObject authenticatedOffer(String nonce) throws Exception {
        synchronized (LOCK) {
            ensure();
            String dev = deviceId();
            String fam = familyId();
            String proof = discoveryProof(familySecret(), "OFFER", fam, dev, nonce);
            JSONArray peerList = new JSONArray();
            peerList.put(dev); for (String peer : peers()) peerList.put(peer);
            return new JSONObject().put("action", "FAMILY_OFFER").put("from", dev)
                    .put("nonce", nonce).put("familyId", fam).put("peers", peerList).put("proof", proof);
        }
    }

    public JSONObject offer(String nonce) throws Exception {
        synchronized (LOCK) {
            if (isFamilyLinked()) return authenticatedOffer(nonce);
            JSONArray devices = new JSONArray();
            devices.put(deviceId()); for (String peer : peers()) devices.put(peer);
            return new JSONObject().put("action", "FAMILY_OFFER").put("from", deviceId())
                    .put("nonce", nonce).put("familyId", familyId()).put("familySecret", familySecret()).put("devices", devices);
        }
    }

    public static boolean validId(String value) {
        try { return value != null && UUID.fromString(value).toString().equals(value); }
        catch (Exception ignored) { return false; }
    }

    public static boolean validSecret(String value) {
        try { return value != null && Base64.decode(value, Base64.URL_SAFE | Base64.NO_WRAP).length == 32; }
        catch (Exception ignored) { return false; }
    }

    public boolean isCloudSyncEnabled() {
        return prefs.getBoolean("cloudSyncEnabled", false);
    }

    public boolean isLanSyncEnabled() { return prefs.getBoolean("lanSyncEnabled", false); }

    public void enableSyncDefaultsIfUnset(Context context) {
        boolean cloud;
        boolean lan;
        synchronized (LOCK) {
            cloud = !prefs.contains("cloudSyncEnabled");
            lan = !prefs.contains("lanSyncEnabled");
            if (cloud) prefs.edit().putBoolean("cloudSyncEnabled", true).apply();
            if (lan) prefs.edit().putBoolean("lanSyncEnabled", true).apply();
            if (!prefs.getBoolean("familyLinked", false)) prefs.edit().putBoolean("familyLinked", true).apply();
        }
        if (cloud) CloudSyncClient.fetchOnHistory(context);
        if (lan) LanSyncManager.onLanSyncSettingChanged(true);
    }

    public void setCloudSyncEnabled(boolean enabled) {
        synchronized (LOCK) {
            prefs.edit().putBoolean("cloudSyncEnabled", enabled).apply();
        }
        if (!enabled) CloudSyncClient.cancelPendingCloudSync();
    }

    public void setLanSyncEnabled(boolean enabled) {
        synchronized (LOCK) {
            prefs.edit().putBoolean("lanSyncEnabled", enabled).apply();
        }
        LanSyncManager.onLanSyncSettingChanged(enabled);
    }
}
