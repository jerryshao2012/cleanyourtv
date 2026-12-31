package com.supertws.dubokutv;

import android.app.Activity;
import android.content.ContentValues;
import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkRequest;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;
import org.json.JSONObject;

import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;
import java.net.NetworkInterface;
import java.nio.charset.StandardCharsets;
import java.util.Enumeration;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.RejectedExecutionHandler;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

public class LanSyncManager {
    private static final String TAG = "LanSyncManager";
    private static final int PORT = 9876;
    private static volatile LanSyncManager sInstance;
    final Context mContext;
    volatile boolean mReceiverRunning = false;
    volatile DatagramSocket mReceiverSocket;
    int mReceiverRetryCount = 0;
    ScheduledFuture<?> mReceiverRestart;
    long mReceiverGeneration = 0L;
    private static final int MAX_RECEIVER_RETRIES = 6;
    private static final long RECEIVER_RETRY_BASE_MS = 1_000L;
    private static final long RECEIVER_RETRY_MAX_MS = 30_000L;
    private static final long RECEIVER_RETRY_STEADY_MS = 60_000L;
    private static final int MAX_INCOMING_QUEUE = 64;
    static volatile String sCurrentDeviceId = Build.MODEL + "_" + (Build.SERIAL != null ? Build.SERIAL : "tv");
    private static final Pattern EP_PATTERN = Pattern.compile("(\\d+)");
    
    static final HandoffProgress sHandoff = new HandoffProgress();
    private static HandoffProgress.Record sPendingHandoff;
    private static String sPendingHandoffName;
    static final Object sSendDedupeLock = new Object();
    static volatile String sLastSentName = null;
    static volatile String sLastSentEpisode = null;
    static volatile long sLastSentProgressMs = -1;
    private static volatile long sLastRequestSyncTime = 0;
    private static volatile long sLastIncomingSyncResponseAt;
    private static volatile String sLastResumeKey = null;
    private static volatile String sResumeSyncHoldKey = null;
    private static volatile long sPendingResumeOffset = 0L;
    private static volatile long sResumeStartedAtMs = 0L;
    private static volatile long sResumeSyncHoldUntilMs = 0L;
    private static final long RESUME_SYNC_HOLD_MS = 4_000L;
    private static final long RESUME_AUTO_NEXT_THRESHOLD_MS = 100_000L;
    private static final long SYNC_RESPONSE_DEBOUNCE_MS = 2000L;
    private static final long ACK_TIMEOUT_MS = 3000L;
    private static final long CLOCK_PROBE_INTERVAL_MS = 1_800_000L;
    private static final long DISCOVERY_NONCE_TTL_MS = 15_000L;
    private static final int MAX_DISCOVERY_NONCES = 32;
    private static final long INCOMING_DEDUPE_TTL_MS = 300_000L;
    private static final int MAX_INCOMING_DEDUPE = 256;
    static final ScheduledExecutorService sSyncQueue = Executors.newSingleThreadScheduledExecutor();
    static final ConcurrentHashMap<String, String> sIncomingProgress = new ConcurrentHashMap<>();
    static final ConcurrentHashMap<String, Long> sIncomingProgressAt = new ConcurrentHashMap<>();
    static final ConcurrentHashMap<String, Long> sDiscoveryNonces = new ConcurrentHashMap<>();

    static abstract class IncomingTask implements Runnable {
        final String claimKey;
        IncomingTask(String claimKey) { this.claimKey = claimKey; }
    }

    static final class IncomingRejectedHandler implements RejectedExecutionHandler {
        @Override public void rejectedExecution(Runnable r, ThreadPoolExecutor e) {
            if (!e.isShutdown()) {
                Runnable dropped = e.getQueue().poll();
                if (dropped instanceof IncomingTask) {
                    String droppedKey = ((IncomingTask) dropped).claimKey;
                    if (sIncomingProgress.remove(droppedKey, "pending")) sIncomingProgressAt.remove(droppedKey);
                }
                if (dropped != null) {
                    e.execute(r);
                    return;
                }
            }
            if (r instanceof IncomingTask) {
                String rejectedKey = ((IncomingTask) r).claimKey;
                if (sIncomingProgress.remove(rejectedKey, "pending")) sIncomingProgressAt.remove(rejectedKey);
            }
        }
    }

    static final ThreadPoolExecutor sIncomingExecutor = new ThreadPoolExecutor(
            1, 1, 0L, TimeUnit.MILLISECONDS,
            new LinkedBlockingQueue<Runnable>(MAX_INCOMING_QUEUE),
            new IncomingRejectedHandler());
    static final ConcurrentHashMap<String, ScheduledFuture<?>> sPendingProgress = new ConcurrentHashMap<>();
    static final ConcurrentHashMap<String, long[]> sPendingProgressRevision = new ConcurrentHashMap<>();
    private static volatile long sLatestAckedDirtyRevision = -1L;
    private static final ConcurrentHashMap<String, Long> sClockProbes = new ConcurrentHashMap<>();
    private static volatile long sLastClockProbeAt;
    private static volatile ScheduledFuture<?> sClockRefresh;
    private static ConnectivityManager.NetworkCallback sNetworkCallback;

    // Active player context tracking
    public static volatile Object sActiveExoPlayer = null;
    public static volatile Activity sActiveActivity = null;
    public static volatile Object sActiveVideoAddress = null;
    public static volatile Object sActiveRefreshCallback = null;
    private static String sLastFinalFlushName;
    private static String sLastFinalFlushEpisode;
    private static long sLastFinalFlushPosition = -1L;
    private static long sLastFinalFlushAt;

    private LanSyncManager(Context context) {
        mContext = context;
    }

    public static LanSyncManager getInstance(Context context) {
        if (sInstance == null) {
            synchronized (LanSyncManager.class) {
                if (sInstance == null && context != null) {
                    sInstance = new LanSyncManager(context.getApplicationContext());
                    FamilyIdentity identity = FamilyIdentity.get(sInstance.mContext);
                    identity.ensure();
                    sCurrentDeviceId = identity.deviceId();
                    if (identity.isLanSyncEnabled()) sInstance.startReceiver();
                }
            }
        }
        return sInstance;
    }

    public static Context getAppContext() {
        return sInstance != null ? sInstance.mContext : null;
    }

    public static int parseEpisodeNum(String ep) {
        if (ep == null) return 0;
        Matcher m = EP_PATTERN.matcher(ep);
        if (m.find()) {
            try {
                return Integer.parseInt(m.group(1));
            } catch (Exception ignored) {}
        }
        return 0;
    }

    private static final class ReceiverRestartRunnable implements Runnable {
        private final LanSyncManager manager;
        private final long expectedGeneration;

        ReceiverRestartRunnable(LanSyncManager manager, long expectedGeneration) {
            this.manager = manager;
            this.expectedGeneration = expectedGeneration;
        }

        @Override public void run() {
            synchronized (manager) {
                if (manager.mReceiverGeneration != expectedGeneration || manager.mReceiverRunning) return;
                manager.mReceiverRestart = null;
                if (!isLanSyncEnabled()) return;
                manager.startReceiver();
            }
        }
    }

    static long receiverRetryDelayMs(int attempt) {
        if (attempt < 0) return RECEIVER_RETRY_BASE_MS;
        if (attempt >= MAX_RECEIVER_RETRIES) return RECEIVER_RETRY_STEADY_MS;
        long delay = RECEIVER_RETRY_BASE_MS << Math.min(attempt, 10);
        return Math.min(delay, RECEIVER_RETRY_MAX_MS);
    }

    void scheduleReceiverRestartLocked() {
        long delayMs = receiverRetryDelayMs(mReceiverRetryCount);
        if (mReceiverRetryCount < Integer.MAX_VALUE) mReceiverRetryCount++;
        final long expectedGen = mReceiverGeneration;
        if (mReceiverRestart != null) mReceiverRestart.cancel(false);
        Log.w(TAG, "Scheduling LAN receiver restart in " + delayMs + "ms (attempt " + mReceiverRetryCount + ")");
        mReceiverRestart = sSyncQueue.schedule(new ReceiverRestartRunnable(this, expectedGen), delayMs, TimeUnit.MILLISECONDS);
    }

    public synchronized void startReceiver() {
        FamilyIdentity identity = FamilyIdentity.get(mContext);
        if (mReceiverRunning || !identity.isLanSyncEnabled()) return;
        if (mReceiverRestart != null) {
            mReceiverRestart.cancel(false);
            mReceiverRestart = null;
        }
        identity.ensure();
        sCurrentDeviceId = identity.deviceId();
        mReceiverRunning = true;
        final long generation = ++mReceiverGeneration;
        Thread t = new Thread(new Runnable() {
            @Override
            public void run() {
                DatagramSocket socket = null;
                boolean abnormalExit = false;
                try {
                    socket = new DatagramSocket(PORT);
                    synchronized (LanSyncManager.this) {
                        if (!mReceiverRunning || mReceiverGeneration != generation) {
                            return;
                        }
                        mReceiverSocket = socket;
                        mReceiverRetryCount = 0;
                    }
                    socket.setBroadcast(true);
                    byte[] buf = new byte[8192];
                    Log.i(TAG, "LanSync UDP Receiver running on port " + PORT + " [Device=" + sCurrentDeviceId + "]");
                    while (mReceiverRunning && mReceiverGeneration == generation) {
                        DatagramPacket packet = new DatagramPacket(buf, buf.length);
                        socket.receive(packet);
                        String jsonStr = new String(packet.getData(), 0, packet.getLength(), StandardCharsets.UTF_8);
                        handleIncomingJson(jsonStr, packet.getAddress() != null ? packet.getAddress().getHostAddress() : null);
                    }
                } catch (Exception e) {
                    if (mReceiverRunning && mReceiverGeneration == generation) {
                        abnormalExit = true;
                    }
                    Log.w(TAG, "Receiver stopped: " + e.getMessage());
                } finally {
                    if (socket != null && !socket.isClosed()) {
                        socket.close();
                    }
                    synchronized (LanSyncManager.this) {
                        if (mReceiverSocket == socket) {
                            mReceiverSocket = null;
                        }
                        if (mReceiverGeneration == generation) {
                            mReceiverRunning = false;
                            if (abnormalExit && isLanSyncEnabled()) {
                                scheduleReceiverRestartLocked();
                            }
                        }
                    }
                }
            }
        });
        t.setDaemon(true);
        t.setName("LanSync-Receiver");
        t.start();
    }

    public synchronized void stopReceiver() {
        mReceiverRunning = false;
        mReceiverGeneration++;
        mReceiverRetryCount = 0;
        if (mReceiverRestart != null) {
            mReceiverRestart.cancel(false);
            mReceiverRestart = null;
        }
        DatagramSocket socket = mReceiverSocket;
        mReceiverSocket = null;
        if (socket != null) socket.close();
    }

    static boolean isLanSyncEnabled() {
        Context context = getAppContext();
        return context != null && FamilyIdentity.get(context).isLanSyncEnabled();
    }


    static void sendProgressAck(String targetDevice, String messageId, String targetIp, String status) {
        Context context = getAppContext();
        if (context == null || !FamilyIdentity.validId(targetDevice) || !FamilyIdentity.validId(messageId)
                || !FamilyIdentity.get(context).peers().contains(targetDevice)) return;
        try {
            JSONObject ack = new JSONObject().put("action", "PROGRESS_ACK").put("from", sCurrentDeviceId)
                    .put("to", targetDevice).put("messageId", messageId).put("status", status);
            sendUdpPacket(ack.toString(), targetIp);
            Log.i(TAG, "Progress ACK sent");
        } catch (Exception e) { Log.w(TAG, "Progress ACK deferred: " + e.getClass().getSimpleName()); }
    }

    private static String incomingProgressKey(String fromDevice, String messageId) {
        return fromDevice + ":" + messageId;
    }

    static String registerDiscoveryNonce() {
        long now = android.os.SystemClock.elapsedRealtime();
        if (sDiscoveryNonces.size() >= MAX_DISCOVERY_NONCES) {
            for (java.util.Map.Entry<String, Long> entry : sDiscoveryNonces.entrySet()) {
                Long sentAt = entry.getValue();
                if (sentAt == null || now - sentAt.longValue() > DISCOVERY_NONCE_TTL_MS || now < sentAt.longValue()) {
                    sDiscoveryNonces.remove(entry.getKey(), sentAt);
                }
            }
            while (sDiscoveryNonces.size() >= MAX_DISCOVERY_NONCES) {
                String oldestKey = null;
                Long oldestVal = null;
                for (java.util.Map.Entry<String, Long> entry : sDiscoveryNonces.entrySet()) {
                    Long sentAt = entry.getValue();
                    if (oldestKey == null || (sentAt != null && (oldestVal == null || sentAt.longValue() < oldestVal.longValue()))) {
                        oldestKey = entry.getKey();
                        oldestVal = sentAt;
                    }
                }
                if (oldestKey == null || !sDiscoveryNonces.remove(oldestKey, oldestVal)) break;
            }
        }
        String nonce = UUID.randomUUID().toString();
        sDiscoveryNonces.put(nonce, now);
        return nonce;
    }

    private static boolean claimIncomingProgress(String fromDevice, String dedupeKey, String wireMessageId, String senderIp) {
        if (dedupeKey == null || dedupeKey.isEmpty()) return true;
        String key = incomingProgressKey(fromDevice, dedupeKey);
        long now = android.os.SystemClock.elapsedRealtime();
        if (sIncomingProgress.size() >= MAX_INCOMING_DEDUPE) {
            for (java.util.Map.Entry<String, String> entry : sIncomingProgress.entrySet()) {
                if ("pending".equals(entry.getValue())) continue;
                String k = entry.getKey();
                Long ts = sIncomingProgressAt.get(k);
                if (ts == null || now - ts.longValue() >= INCOMING_DEDUPE_TTL_MS || now < ts.longValue()) {
                    if (sIncomingProgress.remove(k, entry.getValue())) sIncomingProgressAt.remove(k);
                }
            }
            while (sIncomingProgress.size() >= MAX_INCOMING_DEDUPE) {
                String oldestKey = null;
                String oldestVal = null;
                long oldestTs = Long.MAX_VALUE;
                for (java.util.Map.Entry<String, String> entry : sIncomingProgress.entrySet()) {
                    if ("pending".equals(entry.getValue())) continue;
                    Long ts = sIncomingProgressAt.get(entry.getKey());
                    long t = ts != null ? ts.longValue() : 0L;
                    if (oldestKey == null || t < oldestTs) {
                        oldestKey = entry.getKey();
                        oldestVal = entry.getValue();
                        oldestTs = t;
                    }
                }
                if (oldestKey == null) break;
                if (sIncomingProgress.remove(oldestKey, oldestVal)) sIncomingProgressAt.remove(oldestKey);
                else break;
            }
        }
        String previous = sIncomingProgress.putIfAbsent(key, "pending");
        if (previous == null) {
            sIncomingProgressAt.put(key, now);
            return true;
        }
        sIncomingProgressAt.put(key, now);
        if (!"pending".equals(previous) && wireMessageId != null) {
            sendProgressAck(fromDevice, wireMessageId, senderIp, previous);
        }
        return false;
    }

    static void completeIncomingProgress(String fromDevice, String dedupeKey, String status) {
        if (dedupeKey != null && !dedupeKey.isEmpty()) {
            String key = incomingProgressKey(fromDevice, dedupeKey);
            if (sIncomingProgress.replace(key, "pending", status)) {
                sIncomingProgressAt.put(key, android.os.SystemClock.elapsedRealtime());
            }
        }
    }

    private static final class AnnounceRunnable implements Runnable {
        private final Context context;

        AnnounceRunnable(Context context) {
            this.context = context;
        }

        @Override public void run() {
            announceFamilyAndSyncNow(context);
        }
    }

    static void announceFamilyAndSyncNow(Context context) {
        if (context == null || !isLanSyncEnabled()) return;
        try {
            FamilyIdentity identity = FamilyIdentity.get(context);
            identity.ensure();
            sCurrentDeviceId = identity.deviceId();
            sendUdpPacket(identity.discover(registerDiscoveryNonce()).toString(), null);
        } catch (Exception e) {
            Log.w(TAG, "Family announce deferred: " + e.getClass().getSimpleName());
        }
        try { Thread.sleep(500L); } catch (InterruptedException ignored) { Thread.currentThread().interrupt(); }
        requestSyncFromLan();
    }

    public static void onLanSyncSettingChanged(boolean enabled) {
        LanSyncManager manager = sInstance;
        if (manager == null) return;
        if (enabled) {
            manager.startReceiver();
            new Thread(new AnnounceRunnable(manager.mContext), "LanSync-Announce").start();
            syncLanClock();
        } else {
            manager.stopReceiver();
            ScheduledFuture<?> refresh = sClockRefresh;
            if (refresh != null) refresh.cancel(false);
            sClockRefresh = null;
        }
    }

    private void handleIncomingJson(String jsonStr, String senderIp) {
        if (!isLanSyncEnabled()) return;
        try {
            JSONObject json = new JSONObject(jsonStr);
            String fromDevice = json.optString("from", "");
            if (sCurrentDeviceId.equals(fromDevice)) {
                return; // Ignore own broadcast
            }

            String action = json.optString("action", "");
            FamilyIdentity identity = FamilyIdentity.get(mContext);
            if ("FAMILY_DISCOVER".equals(action)) {
                String nonce = json.optString("nonce", "");
                if (!FamilyIdentity.validId(fromDevice) || !FamilyIdentity.validId(nonce)) {
                    Log.w(TAG, "Rejected invalid FAMILY_DISCOVER");
                    return;
                }
                String reqFamily = json.optString("familyId", "");
                String reqProof = json.optString("proof", "");
                boolean authenticated = identity.familyId().equals(reqFamily)
                        && FamilyIdentity.verifyDiscoveryProof(identity.familySecret(), "DISCOVER", reqFamily, fromDevice, nonce, reqProof);
                if (identity.isFamilyLinked()) {
                    if (!authenticated) {
                        Log.w(TAG, "Rejected unauthenticated FAMILY_DISCOVER for linked family");
                        return;
                    }
                    boolean added = !identity.peers().contains(fromDevice);
                    identity.addPeer(fromDevice);
                    if (added) CloudSyncClient.fetchKnownPeers(mContext);
                    try { sendUdpPacket(identity.authenticatedOffer(nonce).toString(), senderIp); }
                    catch (Exception e) { Log.w(TAG, "Could not send authenticated family offer"); }
                    return;
                }
                if (authenticated) {
                    boolean added = !identity.peers().contains(fromDevice);
                    identity.addPeer(fromDevice);
                    if (added) CloudSyncClient.fetchKnownPeers(mContext);
                    try { sendUdpPacket(identity.authenticatedOffer(nonce).toString(), senderIp); }
                    catch (Exception e) { Log.w(TAG, "Could not send authenticated family offer"); }
                    return;
                }
                try { sendUdpPacket(identity.offer(nonce).toString(), senderIp); }
                catch (Exception e) { Log.w(TAG, "Could not send family offer"); }
                return;
            }
            if ("FAMILY_OFFER".equals(action)) {
                String offerNonce = json.optString("nonce", "");
                Long sentAt = FamilyIdentity.validId(offerNonce) ? sDiscoveryNonces.get(offerNonce) : null;
                long nowMs = android.os.SystemClock.elapsedRealtime();
                if (sentAt == null || nowMs - sentAt.longValue() > DISCOVERY_NONCE_TTL_MS || nowMs < sentAt.longValue()) {
                    if (sentAt != null) sDiscoveryNonces.remove(offerNonce, sentAt);
                    Log.w(TAG, "Rejected unsolicited or expired FAMILY_OFFER");
                    return;
                }
                String beforeFamily = identity.familyId();
                if (identity.adopt(json)) {
                    if (!beforeFamily.equals(identity.familyId())) {
                        try { sendUdpPacket(identity.discover(registerDiscoveryNonce(), true).toString(), senderIp); }
                        catch (Exception e) { Log.w(TAG, "Could not confirm adopted family"); }
                    }
                    CloudSyncClient.fetchKnownPeers(mContext);
                    requestSyncFromLan();
                }
                syncLanClock();
                return;
            }
            if ("TIME_PROBE".equals(action)) {
                String nonce = json.optString("nonce", "");
                String target = json.optString("to", "");
                long t1 = json.optLong("t1", -1L);
                if (!FamilyIdentity.validId(fromDevice) || !identity.peers().contains(fromDevice)
                        || !FamilyIdentity.validId(nonce) || !("*".equals(target) || sCurrentDeviceId.equals(target)) || t1 < 0) return;
                new Thread(() -> {
                    try {
                        Thread.sleep(Math.abs(sCurrentDeviceId.hashCode() % 180));
                        long t2 = FamilyClock.now(mContext), t3 = FamilyClock.now(mContext);
                        JSONObject reply = new JSONObject().put("action", "TIME_REPLY").put("from", sCurrentDeviceId)
                                .put("to", fromDevice).put("nonce", nonce).put("t1", t1).put("t2", t2).put("t3", t3)
                                .put("uncertaintyMs", FamilyClock.uncertainty(mContext)).put("trusted", FamilyClock.isTrusted(mContext));
                        sendUdpPacket(reply.toString(), senderIp);
                    } catch (Exception e) { Log.w(TAG, "LAN clock reply deferred: " + e.getClass().getSimpleName()); }
                }, "LanSync-TimeReply").start();
                return;
            }
            if ("TIME_REPLY".equals(action)) {
                String target = json.optString("to", ""), nonce = json.optString("nonce", "");
                Long t1 = sClockProbes.get(nonce);
                if (!FamilyIdentity.validId(fromDevice) || !identity.peers().contains(fromDevice)
                        || !sCurrentDeviceId.equals(target) || !FamilyIdentity.validId(nonce) || t1 == null
                        || t1.longValue() != json.optLong("t1", -2L)) return;
                long t2 = json.optLong("t2", -1L), t3 = json.optLong("t3", -1L);
                long t4 = System.currentTimeMillis();
                long offsetMs = SyncClockMath.offsetMillis(t1, t2, t3, t4);
                long rttMs = SyncClockMath.roundTripMillis(t1, t2, t3, t4);
                FamilyClock.observeLanTime(mContext, fromDevice, t1, t2, t3, t4,
                        json.optLong("uncertaintyMs", 86_400_000L), json.optBoolean("trusted", false));
                Log.i(TAG, "LAN clock reply from " + fromDevice + " sampleOffsetMs=" + offsetMs
                        + " rttMs=" + rttMs + " familyUncertaintyMs=" + FamilyClock.uncertainty(mContext));
                return;
            }
            if ("PROGRESS_ACK".equals(action)) {
                String messageId = json.optString("messageId", "");
                String status = json.optString("status", "");
                if (FamilyIdentity.validId(fromDevice) && identity.peers().contains(fromDevice)
                        && sCurrentDeviceId.equals(json.optString("to", ""))
                        && FamilyIdentity.validId(messageId)
                        && ("applied".equals(status) || "already_current".equals(status))) {
                    ScheduledFuture<?> timeout = sPendingProgress.remove(messageId);
                    if (timeout != null) {
                        timeout.cancel(false);
                        Log.i(TAG, "Progress ACK received");
                        long[] revision = sPendingProgressRevision.remove(messageId);
                        if (revision != null) {
                            if (revision[0] > sLatestAckedDirtyRevision) sLatestAckedDirtyRevision = revision[0];
                            if (sPendingProgress.isEmpty()) {
                                long acknowledgedRevision = sLatestAckedDirtyRevision;
                                sLatestAckedDirtyRevision = -1L;
                                CloudSyncClient.acknowledgeDirtyRevision(mContext, acknowledgedRevision);
                            }
                        }
                    }
                }
                return;
            }
            if (!FamilyIdentity.validId(fromDevice) || !identity.peers().contains(fromDevice)) {
                Log.w(TAG, "Rejected LAN sync packet from unknown device");
                return;
            }
            if ("REQUEST_SYNC".equals(action)) {
                long now = android.os.SystemClock.elapsedRealtime();
                if (sLastIncomingSyncResponseAt != 0 && now - sLastIncomingSyncResponseAt < SYNC_RESPONSE_DEBOUNCE_MS) {
                    Log.d(TAG, "Skipped duplicate REQUEST_SYNC response");
                    return;
                }
                sLastIncomingSyncResponseAt = now;
                Log.i(TAG, "Received REQUEST_SYNC from " + fromDevice + " (" + senderIp + "), responding with all local records...");
                respondAllRecords(senderIp);
                return;
            }

            final String name = json.optString("name", "");
            if (name.isEmpty()) return;

            final String id = json.optString("id");
            final String episode = json.optString("episode");
            final long progressInMillis = json.optLong("progressInMillis", -1L);
            final long durationInMillis = json.optLong("durationInMillis", -1L);
            final long remoteModifiedAt = json.optLong("modifiedAt", -1L);
            final String packetId = json.optString("messageId", "");
            final String wireMessageId = FamilyIdentity.validId(packetId) ? packetId : null;
            final String dedupeKey = wireMessageId != null ? wireMessageId
                    : "snapshot:" + id + ":" + episode + ":" + progressInMillis;
            final JSONObject versionJson = json.optJSONObject("clockVersion");
            final String videoPageUrl = json.optString("videoPageUrl");
            final String detailPageUrl = json.optString("detailPageUrl");
            final String posterUrl = json.optString("posterUrl");

            if (!CloudSnapshotMerger.isValidProgressFields(name, progressInMillis, durationInMillis,
                    remoteModifiedAt, detailPageUrl, videoPageUrl)) {
                Log.w(TAG, "Rejected invalid LAN sync packet for: " + name);
                return;
            }
            final String queryDetailUrl = CloudSnapshotMerger.isHttpUrl(detailPageUrl) ? detailPageUrl.trim() : "";

            if (!claimIncomingProgress(fromDevice, dedupeKey, wireMessageId, senderIp)) return;

            final String claimKey = incomingProgressKey(fromDevice, dedupeKey);
            sIncomingExecutor.execute(new IncomingTask(claimKey) {
                @Override
                public void run() {
                    String ackStatus = null;
                    long effectiveModifiedAt = 0L;
                    String finalVideo = "";
                    String finalDetail = "";
                    SyncVersion committedRemoteVersion = null;
                    String localDeviceId = null;
                    boolean shouldBumpUi = false;
                    try {
                        SyncVersionSqlStore.migrateLegacy(mContext);
                        PlaybackSaveGuard.INSTANCE.initialize(mContext);
                        synchronized (LanSyncManager.class) {
                            if (!isLanSyncEnabled()) return;
                            SQLiteDatabase db = null;
                            try {
                                db = mContext.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
                                if (db == null) return;
                                db.beginTransaction();
                                try {

                                    Cursor c = db.rawQuery("SELECT id, episode, progressInMillis, modifiedAt, durationInMillis, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR (detailPageUrl != '' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1",
                                            new String[]{name, queryDetailUrl});
                                    String existingId = null;
                                    String existingEp = null;
                                    long existingProg = 0;
                                    long existingModAt = 0;
                                    long existingDur = 0;
                                    String existingVideo = null;
                                    String existingDetail = null;
                                    String existingPoster = null;
                                    if (c != null) {
                                        try {
                                            if (c.moveToFirst()) {
                                                existingId = c.getString(0);
                                                existingEp = c.getString(1);
                                                existingProg = c.getLong(2);
                                                existingModAt = c.getLong(3);
                                                existingDur = c.getLong(4);
                                                existingVideo = c.getString(5);
                                                existingDetail = c.getString(6);
                                                existingPoster = c.getString(7);
                                            }
                                        } finally {
                                            c.close();
                                        }
                                    }

                                    SyncVersion remoteVersion = SyncVersionStore.fromJson(versionJson);
                                    if (remoteVersion == null) remoteVersion = new SyncVersion(Math.max(0L, remoteModifiedAt), 0L, fromDevice);
                                    localDeviceId = identity.deviceId();
                                    SyncVersion localVersion = SyncVersionSqlStore.get(db, name,
                                            existingDetail == null || existingDetail.isEmpty() ? queryDetailUrl : existingDetail,
                                            existingModAt, localDeviceId);

                                    boolean accept = false;
                                    if (existingId == null) {
                                        accept = true;
                                    } else {
                                        int versionOrder = SyncVersion.compare(remoteVersion.utcMillis, remoteVersion.logicalCounter,
                                                remoteVersion.deviceId, localVersion.utcMillis, localVersion.logicalCounter,
                                                localVersion.deviceId);
                                        if (versionOrder > 0) accept = true;
                                    }

                                    if (!accept) {
                                        ackStatus = "already_current";
                                        Log.d(TAG, "Ignored progress for: " + name + " (remote: " + episode + " @" + (progressInMillis/1000) + "s [mod=" + remoteModifiedAt + "], local: " + existingEp + " @" + (existingProg/1000) + "s [mod=" + existingModAt + "])");
                                    } else {
                                        // Preserve valid local URLs if incoming remote values are empty or invalid
                                        String finalPoster = CloudSnapshotMerger.resolveHttpUrl(posterUrl, existingPoster);
                                        finalDetail = CloudSnapshotMerger.resolveHttpUrl(detailPageUrl, existingDetail);
                                        finalVideo = CloudSnapshotMerger.resolveHttpUrl(videoPageUrl, existingVideo);

                                        String remoteId = id != null ? id.trim() : "";
                                        if (remoteId.length() > 512) remoteId = "";
                                        for (int ci = 0; ci < remoteId.length(); ci++) {
                                            char ch = remoteId.charAt(ci);
                                            if (ch < 32 || ch == 127) { remoteId = ""; break; }
                                        }
                                        boolean deleteSameShowDup = false;
                                        if (!remoteId.isEmpty() && !remoteId.equals(existingId)) {
                                            Cursor clash = db.rawQuery("SELECT name FROM records WHERE id = ? LIMIT 1", new String[]{remoteId});
                                            if (clash != null) {
                                                try {
                                                    if (clash.moveToFirst()) {
                                                        if (!name.equals(clash.getString(0))) remoteId = "";
                                                        else if (existingId != null) deleteSameShowDup = true;
                                                    }
                                                } finally {
                                                    clash.close();
                                                }
                                            }
                                        }
                                        String finalId = !remoteId.isEmpty() ? remoteId
                                                : (existingId != null && !existingId.isEmpty() ? existingId : name);
                                        if (existingId == null && finalId.equals(name)) {
                                            Cursor nameClash = db.rawQuery("SELECT name FROM records WHERE id = ? LIMIT 1", new String[]{finalId});
                                            if (nameClash != null) {
                                                try {
                                                    if (nameClash.moveToFirst() && !name.equals(nameClash.getString(0))) {
                                                        finalId = name + ":" + UUID.randomUUID().toString();
                                                    }
                                                } finally {
                                                    nameClash.close();
                                                }
                                            }
                                        }

                                        ContentValues cv = new ContentValues();
                                        cv.put("id", finalId);
                                        cv.put("name", name);
                                        cv.put("episode", episode);
                                        cv.put("progressInMillis", progressInMillis);
                                        cv.put("durationInMillis", durationInMillis > 0 ? durationInMillis : existingDur);
                                        cv.put("createdAt", System.currentTimeMillis());
                                        long storedModifiedAt = Math.max(remoteModifiedAt, remoteVersion.utcMillis);
                                        effectiveModifiedAt = storedModifiedAt > 0 ? storedModifiedAt : FamilyClock.now(mContext);
                                        cv.put("modifiedAt", effectiveModifiedAt);
                                        cv.put("videoPageUrl", finalVideo);
                                        cv.put("detailPageUrl", finalDetail);
                                        cv.put("posterUrl", finalPoster);
                                        if (!isLanSyncEnabled()) return;
                                        if (deleteSameShowDup) {
                                            db.execSQL("DELETE FROM records WHERE id = ? AND name = ?", new Object[]{finalId, name});
                                        }
                                        int updated = existingId == null ? 0 : db.updateWithOnConflict(
                                                "records", cv, "id = ?", new String[]{existingId}, SQLiteDatabase.CONFLICT_ABORT);
                                        if (updated == 0 && db.insertWithOnConflict("records", null, cv, SQLiteDatabase.CONFLICT_ABORT) < 0) {
                                            throw new IllegalStateException("Record write failed");
                                        }
                                        SyncVersionSqlStore.rememberRemote(db, name, finalDetail, remoteVersion, effectiveModifiedAt);
                                        ackStatus = "applied";
                                        committedRemoteVersion = remoteVersion;

                                        // Throttle UI recomposition: if same episode, only bump UI if integer percentage changed
                                        shouldBumpUi = true;
                                        if (existingId != null && episode != null && episode.equals(existingEp)) {
                                            long effDur = durationInMillis > 0 ? durationInMillis : existingDur;
                                            if (effDur > 0) {
                                                int oldPct = (int) (existingProg * 100 / effDur);
                                                int newPct = (int) (progressInMillis * 100 / effDur);
                                                if (oldPct == newPct) {
                                                    shouldBumpUi = false;
                                                }
                                            }
                                        }
                                    }
                                    db.setTransactionSuccessful();
                                } finally {
                                    db.endTransaction();
                                }
                                if ("applied".equals(ackStatus)) {
                                    acceptRemote(name, episode, progressInMillis, finalVideo, effectiveModifiedAt, committedRemoteVersion);
                                    // Release SQLite before notifying Room and playback observers.
                                    db.close();
                                    db = null;
                                }
                            } finally {
                                if (db != null) {
                                    try { db.close(); } catch (Exception ignored) {}
                                }
                            }
                        }

                        if ("already_current".equals(ackStatus)) {
                            completeIncomingProgress(fromDevice, dedupeKey, "already_current");
                            if (wireMessageId != null) sendProgressAck(fromDevice, wireMessageId, senderIp, "already_current");
                        } else if ("applied".equals(ackStatus)) {
                            onRemoteProgress(name, committedRemoteVersion);
                            SyncVersionStore.rememberRemote(mContext, name, finalDetail, committedRemoteVersion, localDeviceId);
                            completeIncomingProgress(fromDevice, dedupeKey, "applied");
                            if (wireMessageId != null) sendProgressAck(fromDevice, wireMessageId, senderIp, "applied");
                            if (shouldBumpUi) {
                                bumpSyncVersion();
                            }

                            Log.i(TAG, "Synced newer remote progress for: " + name + " " + episode + " @" + (progressInMillis/1000) + "s from " + fromDevice + " (bumpUi=" + shouldBumpUi + ")");
                        }
                    } catch (Exception e) {
                        Log.w(TAG, "Error writing sync record: " + e.getMessage());
                    } finally {
                        if (claimKey != null && sIncomingProgress.remove(claimKey, "pending")) {
                            sIncomingProgressAt.remove(claimKey);
                        }
                    }
                }
            });
        } catch (Exception e) {
            Log.w(TAG, "Failed to parse incoming UDP json: " + e.getMessage());
        }
    }

    private void respondAllRecords(final String targetIp) {
        if (!isLanSyncEnabled()) return;
        new Thread(new Runnable() {
            @Override
            public void run() {
                SQLiteDatabase db = null;
                Cursor c = null;
                try {
                    if (!isLanSyncEnabled()) return;
                    db = mContext.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
                    if (db == null) return;
                    SyncVersionSqlStore.migrateLegacy(mContext);
                    c = db.rawQuery("SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl, utcMillis, logicalCounter, deviceId FROM records LEFT JOIN cloud_sync_versions ON rowName=name AND rowDetail=detailPageUrl AND recordModifiedAt=modifiedAt ORDER BY modifiedAt DESC LIMIT 20", null);
                    if (c != null) {
                        while (c.moveToNext()) {
                            if (!isLanSyncEnabled()) break;
                            JSONObject json = new JSONObject();
                            json.put("from", sCurrentDeviceId);
                            json.put("id", c.getString(0));
                            json.put("name", c.getString(1));
                            json.put("episode", c.getString(2));
                            json.put("progressInMillis", c.getLong(3));
                            json.put("durationInMillis", c.getLong(4));
                            json.put("createdAt", c.getLong(5));
                            json.put("modifiedAt", c.getLong(6));
                            json.put("clockVersion", SyncVersionStore.toJson(c.getString(12) == null
                                    ? new SyncVersion(c.getLong(6), 0, sCurrentDeviceId)
                                    : new SyncVersion(c.getLong(10), c.getLong(11), c.getString(12))));
                            json.put("videoPageUrl", c.getString(7));
                            json.put("detailPageUrl", c.getString(8));
                            json.put("posterUrl", c.getString(9));

                            sendUdpPacket(json.toString(), targetIp);
                            Thread.sleep(30);
                        }
                    }
                } catch (Exception e) {
                    Log.w(TAG, "Error in respondAllRecords: " + e.getMessage());
                } finally {
                    if (c != null) {
                        try { c.close(); } catch (Exception ignored) {}
                    }
                    if (db != null) {
                        try { db.close(); } catch (Exception ignored) {}
                    }
                }
            }
        }).start();
    }

    public static void requestSyncFromLan() {
        if (!isLanSyncEnabled()) return;
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    if (!isLanSyncEnabled()) return;
                    JSONObject json = new JSONObject();
                    json.put("from", sCurrentDeviceId);
                    json.put("action", "REQUEST_SYNC");
                    sendUdpPacket(json.toString(), null);
                    Log.i(TAG, "Sent REQUEST_SYNC broadcast to LAN");
                } catch (Exception e) {
                    Log.w(TAG, "Error sending REQUEST_SYNC: " + e.getMessage());
                }
            }
        }).start();
    }

    public static void requestSyncDebounced() {
        long now = System.currentTimeMillis();
        if (now - sLastRequestSyncTime < 3000) {
            return; // Debounce within 3 seconds
        }
        sLastRequestSyncTime = now;
        requestSyncFromLan();
    }

    public static synchronized void syncLanClock() {
        if (!isLanSyncEnabled()) return;
        long now = android.os.SystemClock.elapsedRealtime();
        long sinceLastProbe = now - sLastClockProbeAt;
        long nextDelay = sinceLastProbe < 30_000L ? 30_000L - sinceLastProbe : CLOCK_PROBE_INTERVAL_MS;
        ScheduledFuture<?> refresh = sClockRefresh;
        if (refresh != null) refresh.cancel(false);
        sClockRefresh = sSyncQueue.schedule(LanSyncManager::syncLanClock, nextDelay, TimeUnit.MILLISECONDS);
        if (sinceLastProbe < 30_000L) return;
        sLastClockProbeAt = now;
        new Thread(() -> {
            String nonce = UUID.randomUUID().toString();
            long t1 = System.currentTimeMillis();
            sClockProbes.put(nonce, t1);
            sSyncQueue.schedule(() -> sClockProbes.remove(nonce), 5000L, TimeUnit.MILLISECONDS);
            try {
                JSONObject probe = new JSONObject().put("action", "TIME_PROBE").put("from", sCurrentDeviceId)
                        .put("to", "*").put("nonce", nonce).put("t1", t1);
                sendUdpPacket(probe.toString(), null);
            } catch (Exception e) { sClockProbes.remove(nonce); Log.w(TAG, "LAN clock probe deferred: " + e.getClass().getSimpleName()); }
        }, "LanSync-TimeProbe").start();
    }

    private static void sendUdpPacket(String jsonStr, String directIp) {
        sendUdpPacketResult(jsonStr, directIp);
    }

    private static boolean sendUdpPacketResult(String jsonStr, String directIp) {
        if (!isLanSyncEnabled()) return false;
        DatagramSocket socket = null;
        boolean sent = false;
        try {
            byte[] data = jsonStr.getBytes(StandardCharsets.UTF_8);
            socket = new DatagramSocket();
            socket.setBroadcast(true);

            if (directIp != null && !directIp.isEmpty()) {
                InetAddress addr = InetAddress.getByName(directIp);
                for (int port : new int[]{9876, 9877}) {
                    try {
                        socket.send(new DatagramPacket(data, data.length, addr, port));
                        sent = true;
                    } catch (Exception e) {
                        Log.w(TAG, "sendUdpPacket unicast error: " + e.getMessage());
                    }
                }
            } else {
                // Global broadcast (isolated so failure still falls back to per-interface broadcasts)
                try {
                    InetAddress globalBrd = InetAddress.getByName("255.255.255.255");
                    for (int port : new int[]{9876, 9877}) {
                        try {
                            socket.send(new DatagramPacket(data, data.length, globalBrd, port));
                            sent = true;
                        } catch (Exception e) {
                            Log.w(TAG, "sendUdpPacket global broadcast error: " + e.getMessage());
                        }
                    }
                } catch (Exception e) {
                    Log.w(TAG, "sendUdpPacket global address error: " + e.getMessage());
                }

                // Interface-specific broadcast addresses
                try {
                    Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
                    while (interfaces != null && interfaces.hasMoreElements()) {
                        try {
                            NetworkInterface iface = interfaces.nextElement();
                            if (iface.isLoopback() || !iface.isUp()) continue;
                            for (java.net.InterfaceAddress addr : iface.getInterfaceAddresses()) {
                                InetAddress broadcast = addr.getBroadcast();
                                if (broadcast != null) {
                                    for (int port : new int[]{9876, 9877}) {
                                        try {
                                            socket.send(new DatagramPacket(data, data.length, broadcast, port));
                                            sent = true;
                                        } catch (Exception ignored) {}
                                    }
                                }
                            }
                        } catch (Throwable ignored) {}
                    }
                } catch (Throwable ignored) {}
            }
        } catch (Exception e) {
            Log.w(TAG, "sendUdpPacket error: " + e.getMessage());
        } finally {
            if (socket != null && !socket.isClosed()) {
                socket.close();
            }
        }
        return sent;
    }

    public static void broadcastProgress(final Object recordObj) {
        publishPlaybackProgress(recordObj, false, null);
    }

    private static void publishPlaybackProgress(final Object recordObj, final boolean critical,
                                                final SyncVersion committedVersion) {
        if (recordObj == null) return;
        Context context = getAppContext();
        final long dirtyRevision = CloudSyncClient.markCloudDirtyRevision(context);
        if (!isLanSyncEnabled()) {
            if (!critical && SyncDecision.requiresCloudUpload(false, false, false)) CloudSyncClient.onCommittedSave(false);
            return;
        }
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    if (!isLanSyncEnabled()) { if (!critical) CloudSyncClient.onCommittedSave(false); return; }
                    pa.c rec = (pa.c) recordObj;
                    String dramaName = rec.b;
                    String episodeName = rec.c;
                    long progressMs = rec.d;
                    String messageId = UUID.randomUUID().toString();

                    synchronized (sSendDedupeLock) {
                        if (committedVersion != null && !sHandoff.owns(rec.b, committedVersion)) return;
                        // Only filter if BOTH episode AND progress within 2 seconds are identical
                        if (!critical && dramaName != null && dramaName.equals(sLastSentName)
                                && episodeName != null && episodeName.equals(sLastSentEpisode)
                                && Math.abs(progressMs - sLastSentProgressMs) < 2000) {
                            CloudSyncClient.onCommittedSave(false);
                            return; // video is paused at same position, avoid spamming LAN
                        }

                        JSONObject json = new JSONObject();
                        json.put("from", sCurrentDeviceId);
                        json.put("id", rec.a);
                        json.put("name", rec.b);
                        json.put("episode", rec.c);
                        json.put("progressInMillis", rec.d);
                        json.put("durationInMillis", rec.e);
                        json.put("modifiedAt", rec.g);
                        SyncVersion version = committedVersion == null
                                ? owner(rec)
                                : committedVersion;
                        if (version == null) return;
                        json.put("clockVersion", SyncVersionStore.toJson(version));
                        json.put("messageId", messageId);
                        json.put("videoPageUrl", rec.h);
                        json.put("detailPageUrl", rec.i);
                        json.put("posterUrl", rec.j);

                        ScheduledFuture<?> timeout = null;
                        if (!critical) {
                            timeout = sSyncQueue.schedule(new Runnable() {
                                @Override public void run() {
                                    if (sPendingProgress.remove(messageId) != null) {
                                        sPendingProgressRevision.remove(messageId);
                                        CloudSyncClient.onCommittedSave(false);
                                    }
                                }
                            }, ACK_TIMEOUT_MS, TimeUnit.MILLISECONDS);
                            sPendingProgress.put(messageId, timeout);
                            sPendingProgressRevision.put(messageId, new long[] { dirtyRevision });
                            sSyncQueue.schedule(() -> { if (sPendingProgress.containsKey(messageId)) sendUdpPacket(json.toString(), null); }, 250L, TimeUnit.MILLISECONDS);
                            sSyncQueue.schedule(() -> { if (sPendingProgress.containsKey(messageId)) sendUdpPacket(json.toString(), null); }, 500L, TimeUnit.MILLISECONDS);
                        }
                        if (!sendUdpPacketResult(json.toString(), null)) {
                            ScheduledFuture<?> pending = sPendingProgress.remove(messageId);
                            sPendingProgressRevision.remove(messageId);
                            if (pending != null) pending.cancel(false);
                            if (!critical) CloudSyncClient.onCommittedSave(false);
                            return;
                        }
                        sLastSentName = dramaName;
                        sLastSentEpisode = episodeName;
                        sLastSentProgressMs = progressMs;
                    }
                    Log.i(TAG, "Broadcasted progress update: " + dramaName + " " + episodeName + " @" + (progressMs/1000) + "s");
                } catch (Exception e) {
                    Log.w(TAG, "Failed to broadcast progress: " + e.getMessage());
                    if (!critical) CloudSyncClient.onCommittedSave(false);
                }
            }
        }).start();
    }

    public static void registerActivePlayer(Object exoPlayer, Activity activity, Object videoAddress, Object refreshCallback) {
        if (exoPlayer != null) sActiveExoPlayer = exoPlayer;
        if (activity != null) sActiveActivity = activity;
        if (videoAddress != null) sActiveVideoAddress = videoAddress;
        if (refreshCallback != null) sActiveRefreshCallback = refreshCallback;
        try {
            if (videoAddress != null) {
                qa.f0 va = (qa.f0) videoAddress;
                Log.i(TAG, "registerActivePlayer: drama=" + va.b + ", ep=" + va.c + ", callback=" + (sActiveRefreshCallback != null));
            }
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in registerActivePlayer", t);
        }
    }

    public static void unregisterActivePlayer(Object player) {
        if (player == null || player == sActiveExoPlayer) {
            sActiveExoPlayer = null;
            sActiveVideoAddress = null;
            sActiveRefreshCallback = null;
            sLastResumeKey = null;
            sPendingResumeOffset = 0L;
            sResumeStartedAtMs = 0L;
            sResumeSyncHoldKey = null;
            sResumeSyncHoldUntilMs = 0L;
        }
    }

    public static void registerActiveVideo(Object videoAddress, Object refreshCallback) {
        if (videoAddress != null) sActiveVideoAddress = videoAddress;
        if (refreshCallback != null) sActiveRefreshCallback = refreshCallback;
        try {
            if (videoAddress != null) {
                qa.f0 va = (qa.f0) videoAddress;
                if (sResumeSyncHoldKey != null && !isResumeHoldMatch(sResumeSyncHoldKey, va.b, va.c)) {
                    sResumeSyncHoldKey = null;
                    sResumeSyncHoldUntilMs = 0L;
                }
                Log.i(TAG, "registerActiveVideo: drama=" + va.b + ", ep=" + va.c + ", callback=" + (sActiveRefreshCallback != null));
            }
        } catch (Throwable ignored) {}
    }

    static String resumeHoldKey(String name, String episode) {
        if (name == null || name.isEmpty()) return null;
        return name + "\0" + (episode != null ? episode : "");
    }

    static boolean isResumeHoldMatch(String holdKey, String name, String episode) {
        if (holdKey == null || holdKey.isEmpty()) return false;
        String candidate = resumeHoldKey(name, episode);
        return candidate != null && holdKey.equals(candidate);
    }

    private static String currentResumeHoldKey() {
        String key = sLastResumeKey;
        if (key != null && !key.isEmpty()) return key;
        HandoffProgress.Record pending = sPendingHandoff;
        String pendingName = sPendingHandoffName;
        if (pending != null && pendingName != null && !pendingName.isEmpty() && sHandoff.isCurrent(pendingName, pending)) {
            return resumeHoldKey(pendingName, pending.episode);
        }
        Object addr = sActiveVideoAddress;
        if (addr != null) {
            try {
                qa.f0 va = (qa.f0) addr;
                return resumeHoldKey(va.b, va.c);
            } catch (Throwable ignored) {}
        }
        return null;
    }

    public static void recordResumeStartOffset(Object videoAddress, long startOffset) {
        try {
            if (videoAddress == null) return;
            qa.f0 va = (qa.f0) videoAddress;
            String key = (va.b != null ? va.b : "") + "\0" + (va.c != null ? va.c : "");
            if (key.equals(sLastResumeKey)) return;
            sLastResumeKey = key;
            sResumeStartedAtMs = android.os.SystemClock.elapsedRealtime();
            long resolved = startOffset > 0L ? startOffset : querySavedProgress(va.b, va.c);
            sPendingResumeOffset = resolved > 0L ? resolved : 0L;
            Log.i(TAG, "recordResumeStartOffset: " + va.b + " " + va.c + " offset=" + (sPendingResumeOffset / 1000) + "s");
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in recordResumeStartOffset", t);
        }
    }

    private static long querySavedProgress(String dramaName, String episode) {
        if (dramaName == null || dramaName.isEmpty()) return 0L;
        SQLiteDatabase db = null;
        Cursor c = null;
        try {
            Context ctx = getAppContext();
            if (ctx == null) return 0L;
            db = ctx.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
            if (db == null) return 0L;
            c = db.rawQuery("SELECT progressInMillis FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1",
                    new String[]{dramaName, episode != null ? episode : ""});
            if (c != null && c.moveToFirst()) return c.getLong(0);
        } catch (Throwable ignored) {
        } finally {
            if (c != null) try { c.close(); } catch (Throwable ignored) {}
            if (db != null) try { db.close(); } catch (Throwable ignored) {}
        }
        return 0L;
    }

    private static long querySavedDuration(String dramaName, String episode) {
        if (dramaName == null || dramaName.isEmpty()) return 0L;
        SQLiteDatabase db = null;
        Cursor c = null;
        try {
            Context ctx = getAppContext();
            if (ctx == null) return 0L;
            db = ctx.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
            if (db == null) return 0L;
            c = db.rawQuery("SELECT durationInMillis FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1",
                    new String[]{dramaName, episode != null ? episode : ""});
            if (c != null && c.moveToFirst()) return c.getLong(0);
        } catch (Throwable ignored) {
        } finally {
            if (c != null) try { c.close(); } catch (Throwable ignored) {}
            if (db != null) try { db.close(); } catch (Throwable ignored) {}
        }
        return 0L;
    }

    static boolean shouldAutoNextOnResume(long startOffset, long durationMs, boolean autoNextMode, String nextUrl) {
        if (!autoNextMode || startOffset <= 0L || durationMs <= 0L) return false;
        if (nextUrl == null || nextUrl.isEmpty()) return false;
        return durationMs - startOffset <= RESUME_AUTO_NEXT_THRESHOLD_MS
                || startOffset * 100L >= durationMs * 99L;
    }

    public static boolean maybeAutoNextOnResume(Object playerObj, Object videoAddress, Object playModeObj, Object refreshCallback) {
        try {
            long offset = sPendingResumeOffset;
            if (offset <= 0L) return false;
            if (playerObj == null || videoAddress == null) return false;
            qa.f0 va = (qa.f0) videoAddress;
            androidx.media3.exoplayer.h0 exo = (androidx.media3.exoplayer.h0) playerObj;
            long duration = exo.R();
            if (duration <= 0L) duration = querySavedDuration(va.b, va.c);
            if (duration <= 0L) return false;
            sPendingResumeOffset = 0L;
            boolean autoNext = playModeObj instanceof Enum && "AutoNext".equals(((Enum<?>) playModeObj).name());
            Log.i(TAG, "maybeAutoNextOnResume: " + va.b + " " + va.c + " (" + (offset / 1000) + "s/" + (duration / 1000) + "s, autoNext=" + autoNext + ", hasNext=" + (va.k != null && !va.k.isEmpty()) + ")");
            if (refreshCallback != null && shouldAutoNextOnResume(offset, duration, autoNext, va.k)) {
                Log.i(TAG, "Auto-next on resume: " + va.b + " " + va.c + " -> next=" + va.k);
                showToast("\u81ea\u52a8\u64ad\u653e\u4e0b\u4e00\u96c6");
                ((rb.k) refreshCallback).invoke(va.k);
                return true;
            }
            boolean nearEnd = duration - offset <= RESUME_AUTO_NEXT_THRESHOLD_MS
                    || offset * 100L >= duration * 99L;
            long tailFloor = Math.max(0L, duration - 15_000L);
            int state = exo.T();
            if (nearEnd && offset > tailFloor) {
                ((androidx.compose.foundation.layout.s0) exo).s(5, tailFloor);
                Log.i(TAG, "Near-end resume rewind: " + va.b + " " + va.c + " @" + (tailFloor / 1000) + "s");
                return state == 4;
            }
            if (offset > 0L && exo.M() + 3_000L < offset) {
                ((androidx.compose.foundation.layout.s0) exo).s(5, offset);
                Log.i(TAG, "Seek on resume fallback: " + va.b + " " + va.c + " @" + (offset / 1000) + "s");
                return state == 4;
            }
            return false;
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in maybeAutoNextOnResume", t);
            else Log.w(TAG, "maybeAutoNextOnResume error: " + t.getMessage());
            return false;
        }
    }

    public static void applyLiveHandoffIfActive() {
        try {
            if (sActiveExoPlayer == null || sActiveVideoAddress == null) return;
            new Handler(Looper.getMainLooper()).post(LanSyncManager::applyLiveHandoffOnMain);
        } catch (Throwable ignored) {}
    }

    static void applyLiveHandoffOnMain() {
        try {
            Object playerObj = sActiveExoPlayer;
            Object addrObj = sActiveVideoAddress;
            if (playerObj == null || addrObj == null) return;
            qa.f0 va = (qa.f0) addrObj;
            androidx.media3.exoplayer.h0 player = (androidx.media3.exoplayer.h0) playerObj;
            HandoffProgress.Record remote = sHandoff.select(va.b, va.c, player.M());
            if (remote == null) return;
            if (remote.episode.equals(va.c) && sActiveRefreshCallback != null) {
                long dur = player.R();
                if (dur <= 0L) dur = querySavedDuration(va.b, va.c);
                if (shouldAutoNextOnResume(remote.position, dur, true, va.k)) {
                    Log.i(TAG, "Auto-next on live handoff: " + va.b + " " + va.c + " -> next=" + va.k);
                    if (!sHandoff.claim(va.b, remote, false)) return;
                    ((rb.k) sActiveRefreshCallback).invoke(va.k);
                    sHandoff.applied(va.b, remote);
                    return;
                }
            }
            applyHandoff(playerObj, false);
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in applyLiveHandoffOnMain", t);
            else Log.w(TAG, "applyLiveHandoffOnMain error: " + t.getMessage());
        }
    }

    public static boolean checkSyncOnPlay(Object playerObj) {
        return applyHandoff(playerObj, true);
    }

    private static boolean applyHandoff(Object playerObj, boolean userPlay) {
        try {
            if (playerObj == null || sActiveVideoAddress == null) return false;
            qa.f0 current = (qa.f0) sActiveVideoAddress;
            PlaybackSaveGuard.INSTANCE.initialize(getAppContext());
            if (userPlay) PlaybackSaveGuard.INSTANCE.onUserPlay(current.b);
            androidx.media3.exoplayer.h0 player = (androidx.media3.exoplayer.h0) playerObj;
            HandoffProgress.Record remote = sHandoff.select(current.b, current.c, player.M());
            if (remote == null) return false;
            if (remote.episode.equals(current.c)) {
                if (!sHandoff.claim(current.b, remote, false)) return false;
                ((androidx.compose.foundation.layout.s0) player).s(5, remote.position);
                sHandoff.applied(current.b, remote);
                showToast("已同步到 " + (remote.position / 1000) + "秒");
                return false;
            }
            String episodeId = null;
            List episodes = current.n;
            if (episodes != null) {
                for (Object item : episodes) {
                    qa.s ep = (qa.s) item;
                    if (remote.episode.equals(ep.b)) { episodeId = ep.a; break; }
                }
            }
            if (sActiveRefreshCallback == null || episodeId == null || episodeId.isEmpty()) return false;
            if (!sHandoff.claim(current.b, remote, true)) return false;
            sPendingHandoff = remote;
            sPendingHandoffName = current.b;
            try {
                ((rb.k) sActiveRefreshCallback).invoke(episodeId);
            } catch (Throwable t) {
                sPendingHandoff = null;
                sPendingHandoffName = null;
                throw t;
            }
            return true;
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in checkSyncOnPlay", t);
            else Log.w(TAG, "checkSyncOnPlay error: " + t.getMessage(), t);
            return false;
        }
    }

    public static void applyPendingHandoff(Object playerObj) {
        try {
            HandoffProgress.Record pending = sPendingHandoff;
            if (pending == null || sActiveVideoAddress == null) return;
            qa.f0 current = (qa.f0) sActiveVideoAddress;
            if (!pending.episode.equals(current.c) || !sPendingHandoffName.equals(current.b)) return;
            if (!sHandoff.claimPending(current.b, pending)) {
                sPendingHandoff = null;
                sPendingHandoffName = null;
                return;
            }
            ((androidx.compose.foundation.layout.s0) playerObj).s(5, pending.position);
            sHandoff.applied(current.b, pending);
            sPendingResumeOffset = pending.position;
            sPendingHandoff = null;
            sPendingHandoffName = null;
            showToast("已同步到 " + pending.episode + " " + (pending.position / 1000) + "秒");
        } catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in applyPendingHandoff", t);
            else Log.w(TAG, "applyPendingHandoff error: " + t.getMessage(), t);
        }
    }

    public static pa.c resolveLatestRecord(Object recordObj, Object movieDetailsObj) {
        pa.c currentRecord = (pa.c) recordObj;
        try {
            Context ctx = getAppContext();
            if (ctx == null) return currentRecord;

            String dramaName = null;
            String detailPageUrl = null;

            if (movieDetailsObj != null) {
                try {
                    qa.p md = (qa.p) movieDetailsObj;
                    dramaName = md.f;
                    detailPageUrl = md.b;
                } catch (Throwable ignored) {}
            }
            if (currentRecord != null) {
                if (dramaName == null || dramaName.isEmpty()) dramaName = currentRecord.b;
                if (detailPageUrl == null || detailPageUrl.isEmpty()) detailPageUrl = currentRecord.i;
            }

            if ((dramaName == null || dramaName.isEmpty()) && (detailPageUrl == null || detailPageUrl.isEmpty())) {
                return currentRecord;
            }

            SQLiteDatabase db = null;
            Cursor c = null;
            try {
                db = ctx.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
                if (db == null) return currentRecord;

                if (dramaName != null && !dramaName.isEmpty() && detailPageUrl != null && !detailPageUrl.isEmpty()) {
                    c = db.rawQuery("SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR detailPageUrl = ? ORDER BY modifiedAt DESC LIMIT 1",
                            new String[]{dramaName, detailPageUrl});
                } else if (dramaName != null && !dramaName.isEmpty()) {
                    c = db.rawQuery("SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? ORDER BY modifiedAt DESC LIMIT 1",
                            new String[]{dramaName});
                } else {
                    c = db.rawQuery("SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE detailPageUrl = ? ORDER BY modifiedAt DESC LIMIT 1",
                            new String[]{detailPageUrl});
                }

                if (c != null && c.moveToFirst()) {
                    String id = c.getString(0);
                    String name = c.getString(1);
                    String episode = c.getString(2);
                    long progress = c.getLong(3);
                    long duration = c.getLong(4);
                    long created = c.getLong(5);
                    long modified = c.getLong(6);
                    String videoUrl = c.getString(7);
                    String detailUrl = c.getString(8);
                    String posterUrl = c.getString(9);

                    Log.i(TAG, "resolveLatestRecord for " + name + ": resolved episode=" + episode + ", progress=" + (progress/1000) + "s");
                    return new pa.c(
                        id != null ? id : "",
                        name != null ? name : "",
                        episode != null ? episode : "",
                        progress,
                        duration,
                        created,
                        modified,
                        videoUrl != null ? videoUrl : "",
                        detailUrl != null ? detailUrl : "",
                        posterUrl != null ? posterUrl : ""
                    );
                }
            } finally {
                if (c != null) try { c.close(); } catch (Throwable ignored) {}
                if (db != null) try { db.close(); } catch (Throwable ignored) {}
            }
        } catch (Throwable t) {
            Log.w(TAG, "resolveLatestRecord error: " + t.getMessage());
        }
        return currentRecord;
    }

    private static void showToast(final String msg) {
        try {
            if (sActiveActivity != null || getAppContext() != null) {
                new Handler(Looper.getMainLooper()).post(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            Context ctx = sActiveActivity != null ? sActiveActivity : getAppContext();
                            if (ctx != null) Toast.makeText(ctx, msg, Toast.LENGTH_SHORT).show();
                        } catch (Throwable ignored) {}
                    }
                });
            }
        } catch (Throwable ignored) {}
    }

    public static void onAppCreate(Context context) {
        LanSyncManager manager = getInstance(context);
        FamilyIdentity identity = FamilyIdentity.get(manager.mContext);
        identity.ensure();
        sCurrentDeviceId = identity.deviceId();
        CloudSyncClient.initialize(manager.mContext);
        registerCloudRecovery(manager.mContext);
        CloudSyncClient.fetchOnStartup(manager.mContext);
        syncLanClock();
        new Thread(new Runnable() {
            @Override public void run() {
                if (currentLanEnabled(manager.mContext)) try {
                    sendUdpPacket(FamilyIdentity.get(manager.mContext).discover(registerDiscoveryNonce()).toString(), null);
                } catch (Exception e) { Log.w(TAG, "Family discovery deferred: " + e.getClass().getSimpleName()); }
                try { Thread.sleep(2000L); } catch (InterruptedException ignored) { Thread.currentThread().interrupt(); }
                FamilyIdentity current = FamilyIdentity.get(manager.mContext);
                CloudSyncClient.registerFamily(current.familyId(), current.familySecret());
                if (current.isLanSyncEnabled()) {
                    try { sendUdpPacket(current.discover(registerDiscoveryNonce()).toString(), null); }
                    catch (Exception ignored) { }
                }
            }
        }, "LanSync-Family").start();
        requestSyncFromLan();
    }

    static boolean currentLanEnabled(Context context) {
        return FamilyIdentity.get(context).isLanSyncEnabled();
    }

    private static synchronized void registerCloudRecovery(final Context context) {
        if (sNetworkCallback != null || Build.VERSION.SDK_INT < 21) return;
        ConnectivityManager connectivity = (ConnectivityManager) context.getSystemService(Context.CONNECTIVITY_SERVICE);
        if (connectivity == null) return;
        sNetworkCallback = new ConnectivityManager.NetworkCallback() {
            @Override public void onAvailable(Network network) {
                CloudSyncClient.onNetworkAvailable(context);
                syncLanClock();
            }
        };
        try {
            connectivity.registerNetworkCallback(new NetworkRequest.Builder().addCapability(12).build(), sNetworkCallback);
        } catch (RuntimeException e) {
            sNetworkCallback = null;
            Log.w(TAG, "Cloud recovery monitor unavailable: " + e.getClass().getSimpleName());
        }
    }

    public static void onActivityResume(Activity activity) {
        sActiveActivity = activity;
        if (sActiveExoPlayer != null) {
            String holdKey = currentResumeHoldKey();
            sResumeSyncHoldKey = holdKey;
            sResumeSyncHoldUntilMs = holdKey != null
                    ? android.os.SystemClock.elapsedRealtime() + RESUME_SYNC_HOLD_MS
                    : 0L;
        }
        requestSyncDebounced();
        syncLanClock();
        CloudSyncClient.fetchOnResume(activity.getApplicationContext());
    }

    public static void onActivityPause(Activity activity) {
        sLastResumeKey = null;
        sResumeStartedAtMs = 0L;
        sResumeSyncHoldKey = null;
        sResumeSyncHoldUntilMs = 0L;
        CloudSyncClient.markPauseUrgent();
        if (!flushActivePlayback()) CloudSyncClient.onActivityPause();
    }

    private static synchronized boolean flushActivePlayback() {
        Object player = sActiveExoPlayer;
        Object address = sActiveVideoAddress;
        Context context = getAppContext();
        if (player == null || address == null || context == null) return false;
        SQLiteDatabase db = null;
        Cursor cursor = null;
        try {
            qa.f0 current = (qa.f0) address;
            androidx.media3.exoplayer.h0 exoPlayer = (androidx.media3.exoplayer.h0) player;
            int playerState = exoPlayer.T();
            if (!PlaybackEvent.canFlushFinalPosition(playerState)) {
                Log.w(TAG, "Final playback flush skipped: player state=" + playerState);
                return false;
            }
            long position = PlaybackEvent.finalPosition(exoPlayer.M(), Long.MAX_VALUE);
            // Compare repeated player samples before clamping to the stored duration.
            long sampledPosition = position;
            if (position < 0 || current.b == null || current.c == null) return false;
            long now = android.os.SystemClock.elapsedRealtime();
            if (PlaybackEvent.isDuplicateFinalFlush(sLastFinalFlushName, sLastFinalFlushEpisode,
                    sLastFinalFlushPosition, sLastFinalFlushAt, current.b, current.c, position, now)) {
                Log.i(TAG, "Skipped duplicate final playback flush");
                return true;
            }
            PlaybackSaveGuard guard = PlaybackSaveGuard.INSTANCE;
            guard.initialize(context);
            if (guard.blocksFlush(current.b)) return false;
            pa.c record;
            SyncVersion version;
            String device = FamilyIdentity.get(context).deviceId();
            synchronized (LanSyncManager.class) {
                db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
                cursor = db.rawQuery("SELECT id,name,episode,progressInMillis,durationInMillis,createdAt,modifiedAt,videoPageUrl,detailPageUrl,posterUrl FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1",
                        new String[]{current.b, current.c});
                if (!cursor.moveToFirst()) return false;
                String id = cursor.getString(0), name = cursor.getString(1), episode = cursor.getString(2);
                long duration = cursor.getLong(4), created = cursor.getLong(5), oldModified = cursor.getLong(6);
                String video = cursor.getString(7), detail = cursor.getString(8), poster = cursor.getString(9);
                cursor.close(); cursor = null;
                if (duration <= 0 || oldModified == Long.MAX_VALUE) return false;
                position = PlaybackEvent.finalPosition(position, duration);
                long modified = allocateRevision(Math.max(FamilyClock.now(context), oldModified + 1L));
                ContentValues values = new ContentValues();
                values.put("progressInMillis", position); values.put("modifiedAt", modified);
                db.beginTransaction();
                try {
                    if (guard.blocksFlush(name)) return false;
                    if (db.update("records", values, "id = ? AND name = ? AND episode = ? AND modifiedAt = ?",
                            new String[]{id, name, episode, Long.toString(oldModified)}) != 1) return false;
                    SyncVersion old = SyncVersionSqlStore.get(db, name, detail, oldModified, device);
                    version = SyncVersion.next(modified, old.utcMillis, old.logicalCounter, modified, 0, device);
                    SyncVersionSqlStore.rememberRemote(db, name, detail, version, modified);
                    db.setTransactionSuccessful();
                } finally { db.endTransaction(); }
                record = new pa.c(id, name, episode, position, duration, created, modified, video, detail, poster);
            }
            if (db != null) { db.close(); db = null; }
            if (!guard.committedIfCurrent(record.b, record.c, record.d, record.g)) return false;
            if (!sHandoff.advance(record.b, version)) return false;
            bumpSyncVersion();
            publishPlaybackProgress(record, true, version);
            CloudSyncClient.onCommittedSave(true);
            sLastFinalFlushName = record.b;
            sLastFinalFlushEpisode = record.c;
            sLastFinalFlushPosition = sampledPosition;
            sLastFinalFlushAt = android.os.SystemClock.elapsedRealtime();
            Log.i(TAG, "Flushed final playback position before pause");
            return true;
        } catch (Throwable e) {
            if (e instanceof LinkageError) Log.e(TAG, "LinkageError in flushActivePlayback", e);
            else Log.w(TAG, "Final playback flush deferred: " + e.getClass().getSimpleName());
            return false;
        } finally {
            if (cursor != null) cursor.close();
            if (db != null) db.close();
        }
    }

    public static void onHistoryOpened() {
        requestSyncDebounced();
        Context context = getAppContext();
        if (context != null) CloudSyncClient.fetchOnHistory(context);
    }

    public static boolean skipUnchangedPlaybackSave(Object record) {
        pa.c rec = (pa.c) record;
        if (android.os.SystemClock.elapsedRealtime() < sResumeSyncHoldUntilMs) {
            if (isResumeHoldMatch(sResumeSyncHoldKey, rec.b, rec.c)) return true;
            sResumeSyncHoldKey = null;
            sResumeSyncHoldUntilMs = 0L;
        }
        if (rec.d < 15_000L && sResumeStartedAtMs > 0L
                && isResumeHoldMatch(sLastResumeKey, rec.b, rec.c)) {
            long sinceResume = android.os.SystemClock.elapsedRealtime() - sResumeStartedAtMs;
            if (sinceResume >= 0L && sinceResume < 10_000L) {
                long savedProg = querySavedProgress(rec.b, rec.c);
                long effDur = rec.e > 0L ? rec.e : querySavedDuration(rec.b, rec.c);
                if (effDur > 0L && savedProg > rec.d
                        && (effDur - savedProg <= RESUME_AUTO_NEXT_THRESHOLD_MS || savedProg * 100L >= effDur * 99L)) {
                    Log.w(TAG, "Skipped early <15s overwrite of near-end record: " + rec.b + " " + rec.c
                            + " (rec=" + (rec.d / 1000) + "s, saved=" + (savedProg / 1000) + "s/" + (effDur / 1000) + "s)");
                    return true;
                }
            }
        }
        PlaybackSaveGuard.INSTANCE.initialize(getAppContext());
        boolean playing = false;
        try { playing = sActiveExoPlayer != null && ((androidx.compose.foundation.layout.s0) sActiveExoPlayer).m(); }
        catch (Throwable t) {
            if (t instanceof LinkageError) Log.e(TAG, "LinkageError in skipUnchangedPlaybackSave", t);
        }
        if (PlaybackSaveGuard.INSTANCE.shouldSkip(rec.b, rec.c, rec.d, playing)) return true;
        ensureClockTable();
        return false;
    }

    private static boolean clockReady;
    private static synchronized void ensureClockTable() {
        if (!clockReady && getAppContext() != null) {
            SyncVersionSqlStore.migrateLegacy(getAppContext());
            clockReady = true;
        }
    }

    private static long lastRevision;
    private static synchronized long allocateRevision(long wall) {
        return lastRevision = Math.max(wall, lastRevision + 1);
    }

    public static synchronized long nextPlaybackRevision() {
        // Share the merge monitor: stamp samples before enqueueing, never restamp
        // an old queued write at execution time. A global floor also covers a new episode.
        Context context = getAppContext();
        SQLiteDatabase db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
        try {
            Cursor cursor = db.rawQuery("SELECT MAX(modifiedAt) FROM records", null);
            try {
                if (cursor.moveToFirst()) lastRevision = Math.max(lastRevision, cursor.getLong(0));
            } finally { cursor.close(); }
        } finally { db.close(); }
        return allocateRevision(FamilyClock.now(context));
    }

    static void prepareRemote(Context context) {
        PlaybackSaveGuard.INSTANCE.initialize(context);
    }

    // Called only after successful endTransaction, before releasing the merge monitor.
    static void acceptRemote(String name, String episode, long position, String url, long modified, SyncVersion version) {
        if (!sHandoff.offer(name, episode, position, url, modified, version)) return;
        lastRevision = Math.max(lastRevision, modified);
        Object active = sActiveVideoAddress;
        if (active instanceof qa.f0 && name.equals(((qa.f0) active).b))
            PlaybackSaveGuard.INSTANCE.block(name, modified);
    }

    static void onRemoteProgress(String name, SyncVersion version) {
        if (!sHandoff.owns(name, version)) return;
        // Persist the current state only. A play or a later merge may have intervened.
        PlaybackSaveGuard.INSTANCE.persistBlock();
        applyLiveHandoffIfActive();
    }

    private static final java.util.Map<pa.c, SyncVersion> writes =
            java.util.Collections.synchronizedMap(new java.util.WeakHashMap<pa.c, SyncVersion>());

    static void rememberWrite(pa.c row, SyncVersion version) {
        writes.put(row, version);
    }

    private static SyncVersion owner(pa.c row) {
        SQLiteDatabase db = getAppContext().openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
        try {
            Cursor c = db.rawQuery("SELECT utcMillis,logicalCounter,deviceId FROM records JOIN cloud_sync_versions ON rowName=name AND rowDetail=detailPageUrl AND recordModifiedAt=modifiedAt WHERE id=? AND name=? AND episode=? AND modifiedAt=? AND progressInMillis=? AND detailPageUrl=?",
                    new String[]{row.a, row.b, row.c, Long.toString(row.g), Long.toString(row.d), row.i});
            try {
                return c.moveToFirst() ? new SyncVersion(c.getLong(0), c.getLong(1), c.getString(2)) : null;
            } finally { c.close(); }
        } finally { db.close(); }
    }

    public static void onPlaybackSaveCommitted(Object record) {
        pa.c rec = (pa.c) record;
        SyncVersion version = writes.remove(rec);
        if (version == null) return;
        boolean critical;
        synchronized (LanSyncManager.class) {
            SyncVersion current = owner(rec);
            if (current == null || SyncVersion.compare(current.utcMillis, current.logicalCounter, current.deviceId,
                    version.utcMillis, version.logicalCounter, version.deviceId) != 0) return;
            if (!sHandoff.advance(rec.b, version)) return;
            critical = PlaybackSaveGuard.INSTANCE.isNewPlaybackEvent(rec.b, rec.c)
                    || PlaybackEvent.nearEnd(rec.d, rec.e);
            if (!PlaybackSaveGuard.INSTANCE.committedIfCurrent(rec.b, rec.c, rec.d, rec.g)) return;
        }
        publishPlaybackProgress(record, critical, version);
        if (critical) CloudSyncClient.onCommittedSave(true);
    }

    /** Merges one validated peer snapshot in place; stale rows never trigger any delete. */
    public static boolean mergeCloudSnapshot(JSONObject snapshot, String peerId) {
        return CloudSnapshotMerger.merge(snapshot);
    }

    /** Called only after the Room save coroutine has completed successfully. */
    public static void onRecordSaved() {
        CloudSyncClient.onCommittedSave();
    }

    public static String formatButtonText(Object recordObj, Object movieDetailsObj, String fallbackText) {
        try {
            pa.c record = resolveLatestRecord(recordObj, movieDetailsObj);
            if (record != null && record.c != null && !record.c.isEmpty()) {
                int percent = 0;
                if (record.e > 0) {
                    percent = (int) Math.round((record.d * 100.0) / record.e);
                }
                String ep = record.c;
                if (!ep.contains("第") && !ep.contains("集")) {
                    ep = "第" + ep + "集";
                }
                return "继续播放 " + ep + " " + percent + "%";
            }
        } catch (Throwable ignored) {}
        return fallbackText;
    }


    public static final kotlinx.coroutines.flow.r2 sSyncVersionFlow = kotlinx.coroutines.flow.j.b(0);

    public static Object sRoomDb = null;

    public static void bumpSyncVersion() {
        if (sRoomDb != null) {
            try {
                // 1. Invoke ((androidx.room.x) sRoomDb).g().b()
                java.lang.reflect.Method gMethod = sRoomDb.getClass().getMethod("g");
                Object tracker = gMethod.invoke(sRoomDb);
                if (tracker != null) {
                    java.lang.reflect.Method bMethod = tracker.getClass().getMethod("b");
                    bMethod.invoke(tracker);
                    Log.i(TAG, "Triggered Room invalidationTracker.refreshVersionsSync()");

                    // 2. Force Room ObservedTableVersions (androidx.room.p) to increment tableId 0 ("records").
                    // Writes via external SQLiteDatabase connections do NOT fire Room's connection-scoped TEMP triggers.
                    try {
                        java.lang.reflect.Field bField = tracker.getClass().getDeclaredField("b");
                        bField.setAccessible(true);
                        Object j0Tracker = bField.get(tracker);
                        if (j0Tracker != null) {
                            java.lang.reflect.Field iField = j0Tracker.getClass().getDeclaredField("i");
                            iField.setAccessible(true);
                            Object observedVersions = iField.get(j0Tracker);
                            if (observedVersions != null) {
                                java.lang.reflect.Method bVersionsMethod = observedVersions.getClass().getMethod("b", java.util.Set.class);
                                bVersionsMethod.invoke(observedVersions, java.util.Collections.singleton(Integer.valueOf(0)));
                                Log.i(TAG, "Triggered ObservedTableVersions.b for table 0 (records)");
                            }
                        }
                    } catch (Throwable t2) {
                        Log.w(TAG, "Failed to update ObservedTableVersions: " + t2.getMessage());
                    }
                }
            } catch (Throwable t) {
                Log.w(TAG, "Failed to refresh Room tracker: " + t.getMessage());
            }
        }
        if (sSyncVersionFlow != null) {
            try {
                int next = ((Integer) sSyncVersionFlow.getValue()) + 1;
                sSyncVersionFlow.j(next);
                Log.i(TAG, "bumpSyncVersion to " + next);
            } catch (Throwable t) {
                if (t instanceof LinkageError) Log.e(TAG, "LinkageError in bumpSyncVersion", t);
            }
        }
    }

}
