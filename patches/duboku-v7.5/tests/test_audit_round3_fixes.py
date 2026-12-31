from pathlib import Path
import unittest

from test_audit_fixes import JSON_STUBS, compile_and_run_jvm

PATCH = Path(__file__).resolve().parents[1]


def _json_stubs_with_get():
    stubs = dict(JSON_STUBS)
    stubs["org/json/JSONObject.java"] = stubs["org/json/JSONObject.java"].replace(
        "public String optString(String k, String d)",
        "public boolean has(String k) { return map.containsKey(k); }\n"
        "public String getString(String k) throws JSONException { Object v = map.get(k); if (v == null) throw new JSONException(\"missing \" + k); return String.valueOf(v); }\n"
        "public String optString(String k, String d)",
    )
    return stubs


def _lan_stubs(extra_stubs):
    stubs = _json_stubs_with_get()
    stubs.update({
        "android/app/Activity.java": "package android.app; public class Activity extends android.content.Context { public void runOnUiThread(Runnable r) { r.run(); } }",
        "android/content/ContentValues.java": """
            package android.content;
            import java.util.*;
            public class ContentValues {
                public final Map<String, Object> vals = new HashMap<>();
                public void put(String k, String v) { vals.put(k, v); }
                public void put(String k, Long v) { vals.put(k, v); }
                public void put(String k, Integer v) { vals.put(k, v); }
            }
        """,
        "android/content/SharedPreferences.java": """
            package android.content;
            import java.util.*;
            public class SharedPreferences {
                public final Map<String, Object> data = new HashMap<>();
                public synchronized boolean contains(String k) { return data.containsKey(k); }
                public synchronized String getString(String k, String d) { Object v = data.get(k); return v instanceof String ? (String) v : d; }
                public synchronized boolean getBoolean(String k, boolean d) { Object v = data.get(k); return v instanceof Boolean ? (Boolean) v : d; }
                public synchronized long getLong(String k, long d) { Object v = data.get(k); return v instanceof Long ? (Long) v : d; }
                public Editor edit() { return new Editor(this); }
                public static class Editor {
                    private final SharedPreferences sp;
                    private final Map<String, Object> updates = new LinkedHashMap<>();
                    private final Set<String> removals = new LinkedHashSet<>();
                    Editor(SharedPreferences sp) { this.sp = sp; }
                    public Editor putString(String k, String v) { removals.remove(k); updates.put(k, v); return this; }
                    public Editor putBoolean(String k, boolean v) { removals.remove(k); updates.put(k, v); return this; }
                    public Editor putLong(String k, long v) { removals.remove(k); updates.put(k, v); return this; }
                    public Editor remove(String k) { updates.remove(k); removals.add(k); return this; }
                    public void apply() { synchronized (sp) { for (String k : removals) sp.data.remove(k); sp.data.putAll(updates); } }
                }
            }
        """,
        "android/database/Cursor.java": "package android.database; public interface Cursor { boolean moveToFirst(); boolean moveToNext(); String getString(int i); long getLong(int i); void close(); }",
        "android/database/sqlite/SQLiteDatabase.java": """
            package android.database.sqlite;
            import android.content.ContentValues;
            import android.database.Cursor;
            import java.util.*;
            public class SQLiteDatabase {
                public static final int CONFLICT_ABORT = 2;
                public static final class Row {
                    public String id, name, episode, video = "", detail = "", poster = "";
                    public long progress, duration, created, modified;
                }
                public final Map<String, Row> rowsById = new LinkedHashMap<>();
                public volatile int writeCount = 0;
                public void beginTransaction() {}
                public void setTransactionSuccessful() {}
                public void endTransaction() {}
                public void close() {}
                public void execSQL(String sql, Object[] args) {}
                public Cursor rawQuery(String sql, String[] args) {
                    List<Row> matches = new ArrayList<>();
                    if (sql.contains("WHERE name = ? OR (detailPageUrl")) {
                        String n = args[0], d = args[1];
                        for (Row r : rowsById.values()) {
                            if (n.equals(r.name) || (!d.isEmpty() && d.equals(r.detail))) matches.add(r);
                        }
                    } else if (sql.contains("WHERE id = ?")) {
                        Row r = rowsById.get(args[0]);
                        if (r != null) matches.add(r);
                    } else if (sql.contains("ORDER BY modifiedAt DESC LIMIT 20")) {
                        matches.addAll(rowsById.values());
                    }
                    final List<Row> list = matches;
                    final boolean singleId = sql.contains("SELECT name FROM records WHERE id = ?");
                    final boolean respondAll = sql.contains("SELECT id, name, episode");
                    return new Cursor() {
                        int idx = -1;
                        @Override public boolean moveToFirst() { idx = 0; return !list.isEmpty(); }
                        @Override public boolean moveToNext() { idx++; return idx < list.size(); }
                        @Override public String getString(int i) {
                            Row r = list.get(idx);
                            if (singleId) return r.name;
                            if (respondAll) {
                                switch (i) { case 0: return r.id; case 1: return r.name; case 2: return r.episode; case 7: return r.video; case 8: return r.detail; case 9: return r.poster; default: return ""; }
                            }
                            switch (i) { case 0: return r.id; case 1: return r.episode; case 5: return r.video; case 6: return r.detail; case 7: return r.poster; default: return ""; }
                        }
                        @Override public long getLong(int i) {
                            Row r = list.get(idx);
                            if (respondAll) {
                                switch (i) { case 3: return r.progress; case 4: return r.duration; case 5: return r.created; case 6: return r.modified; default: return 0L; }
                            }
                            switch (i) { case 2: return r.progress; case 3: return r.modified; case 4: return r.duration; default: return 0L; }
                        }
                        @Override public void close() {}
                    };
                }
                private Row fromCv(ContentValues cv) {
                    Row r = new Row();
                    r.id = (String) cv.vals.get("id");
                    r.name = (String) cv.vals.get("name");
                    r.episode = (String) cv.vals.get("episode");
                    r.progress = cv.vals.get("progressInMillis") != null ? ((Number) cv.vals.get("progressInMillis")).longValue() : 0L;
                    r.duration = cv.vals.get("durationInMillis") != null ? ((Number) cv.vals.get("durationInMillis")).longValue() : 0L;
                    r.created = cv.vals.get("createdAt") != null ? ((Number) cv.vals.get("createdAt")).longValue() : 0L;
                    r.modified = cv.vals.get("modifiedAt") != null ? ((Number) cv.vals.get("modifiedAt")).longValue() : 0L;
                    r.video = (String) cv.vals.getOrDefault("videoPageUrl", "");
                    r.detail = (String) cv.vals.getOrDefault("detailPageUrl", "");
                    r.poster = (String) cv.vals.getOrDefault("posterUrl", "");
                    return r;
                }
                public int updateWithOnConflict(String table, ContentValues cv, String where, String[] args, int algo) {
                    Row existing = rowsById.get(args[0]);
                    if (existing == null) return 0;
                    Row next = fromCv(cv);
                    rowsById.remove(args[0]);
                    rowsById.put(next.id, next);
                    writeCount++;
                    return 1;
                }
                public long insertWithOnConflict(String table, String nul, ContentValues cv, int algo) {
                    Row next = fromCv(cv);
                    rowsById.put(next.id, next);
                    writeCount++;
                    return 1L;
                }
                public int update(String table, ContentValues cv, String where, String[] args) { return 0; }
            }
        """,
        "android/content/Context.java": """
            package android.content;
            import android.database.sqlite.SQLiteDatabase;
            public class Context {
                public static final int MODE_PRIVATE = 0;
                public static final String CONNECTIVITY_SERVICE = "connectivity";
                public final SharedPreferences prefs = new SharedPreferences();
                public final SQLiteDatabase db = new SQLiteDatabase();
                public Context getApplicationContext() { return this; }
                public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
                public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return db; }
                public Object getSystemService(String n) { return null; }
            }
        """,
        "android/net/Network.java": "package android.net; public class Network {}",
        "android/net/NetworkRequest.java": "package android.net; public class NetworkRequest { public static class Builder { public Builder addCapability(int c) { return this; } public NetworkRequest build() { return new NetworkRequest(); } } }",
        "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public static class NetworkCallback { public void onAvailable(Network n) {} } public void registerNetworkCallback(NetworkRequest r, NetworkCallback c) {} }",
        "android/os/Build.java": "package android.os; public class Build { public static final String MODEL = \"TestTV\"; public static final String SERIAL = \"S1\"; public static class VERSION { public static final int SDK_INT = 30; } }",
        "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
        "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean post(Runnable r) { r.run(); return true; } }",
        "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 100_000L; public static long elapsedRealtime() { return now; } }",
        "android/util/Log.java": "package android.util; public class Log { public static int i(String t, String m){return 0;} public static int d(String t, String m){return 0;} public static int w(String t, String m){return 0;} public static int w(String t, String m, Throwable e){return 0;} public static int e(String t, String m){return 0;} public static int e(String t, String m, Throwable e){return 0;} }",
        "android/widget/Toast.java": "package android.widget; import android.content.Context; public class Toast { public static final int LENGTH_SHORT=0; public static Toast makeText(Context c, String m, int d){return new Toast();} public void show(){} }",
        "pa/c.java": "package pa; public class c { public String a,b,c,h,i,j; public long d,e,f,g; public c(String a,String b,String c,long d,long e,long f,long g,String h,String i,String j){this.a=a;this.b=b;this.c=c;this.d=d;this.e=e;this.f=f;this.g=g;this.h=h;this.i=i;this.j=j;} }",
        "qa/f0.java": "package qa; import java.util.List; public class f0 { public String b,c,k; public List n; }",
        "qa/p.java": "package qa; public class p { public String a,b,f; }",
        "qa/s.java": "package qa; public class s { public String a,b; }",
        "rb/k.java": "package rb; public interface k { Object invoke(Object o); }",
        "androidx/compose/foundation/layout/s0.java": "package androidx.compose.foundation.layout; public abstract class s0 { public void s(int a, long b) {} public boolean m() { return false; } }",
        "androidx/media3/exoplayer/h0.java": "package androidx.media3.exoplayer; public class h0 extends androidx.compose.foundation.layout.s0 { public long M() { return 0L; } public long R() { return 0L; } public int T() { return 0; } }",
        "kotlinx/coroutines/flow/r2.java": "package kotlinx.coroutines.flow; public class r2 { private Object val; public r2() {} public r2(Object v) { this.val = v; } public Object getValue() { return val; } public void j(Object v) { this.val = v; } }",
        "kotlinx/coroutines/flow/j.java": "package kotlinx.coroutines.flow; public final class j { public static r2 b(Object v) { return new r2(v); } }",
        "com/supertws/dubokutv/CloudSyncClient.java": """
            package com.supertws.dubokutv;
            import android.content.Context;
            public final class CloudSyncClient {
                public static void initialize(Context c) {}
                public static void cancelPendingCloudSync() {}
                public static void fetchKnownPeers(Context c) {}
                public static void fetchOnStartup(Context c) {}
                public static void fetchOnResume(Context c) {}
                public static void fetchOnHistory(Context c) {}
                public static void registerFamily(String f, String s) {}
                public static void onNetworkAvailable(Context c) {}
                public static void markPauseUrgent() {}
                public static void onActivityPause() {}
                public static void markCloudDirty(Context c) {} public static long markCloudDirtyRevision(Context c) { return 1L; } public static void acknowledgeDirtyRevision(Context c, long r) {}
                public static void onCommittedSave() {}
                public static void onCommittedSave(boolean u) {}
            }
        """,
        "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { public static void schedule(Context c) {} }",
        "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 1000L; } public static long uncertainty(Context c) { return 10L; } public static boolean isTrusted(Context c) { return true; } public static void observeLanTime(Context c, String p, long t1, long t2, long t3, long t4, long u, boolean tr) {} }",
        "com/supertws/dubokutv/SyncClockMath.java": "package com.supertws.dubokutv; public final class SyncClockMath { public static long offsetMillis(long t1,long t2,long t3,long t4){return 0;} public static long roundTripMillis(long t1,long t2,long t3,long t4){return 0;} }",
        "com/supertws/dubokutv/CloudSnapshotMerger.java": "package com.supertws.dubokutv; import org.json.JSONObject; public final class CloudSnapshotMerger { public static boolean merge(JSONObject s){return false;} public static boolean isValidProgressFields(String n,long p,long d,long m,String du,String vu){return n!=null&&!n.isEmpty()&&p>=0&&m>=0;} public static boolean isHttpUrl(String u){return u!=null&&(u.startsWith(\"http://\")||u.startsWith(\"https://\"));} public static String resolveHttpUrl(String r,String l){return isHttpUrl(r)?r:(isHttpUrl(l)?l:\"\");} }",
        "com/supertws/dubokutv/PlaybackSaveGuard.java": "package com.supertws.dubokutv; import android.content.Context; public final class PlaybackSaveGuard { public static final PlaybackSaveGuard INSTANCE = new PlaybackSaveGuard(); public void initialize(Context c){} public void onUserPlay(String n){} public void block(String n,long m){remoteUpdated(n,m);} public void persistBlock(){} public void remoteUpdated(String n,long m){} public void committed(String n,String e,long p){} public boolean shouldSkip(String n,String e,long p,boolean pl){return false;} public boolean isNewPlaybackEvent(String n,String e){return false;} public boolean blocksFlush(String n) { return false; } public boolean committedIfCurrent(String n,String e,long p,long m){return true;} }",
        "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static SyncVersion fromJson(JSONObject j){return null;} public static JSONObject toJson(SyncVersion v){return new JSONObject();} public static SyncVersion get(Context c,String n,String d,long m,String dev){return new SyncVersion(m,0L,dev);} public static void rememberRemote(Context c,String n,String d,SyncVersion v,String dev){} public static SyncVersion localCommit(Context c,String n,String d,long m,String dev){return new SyncVersion(m,0L,dev);} }",
        "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c){} public static SyncVersion get(SQLiteDatabase d,String n,String u,long m,String dev){return new SyncVersion(m,0L,dev);} public static void rememberRemote(SQLiteDatabase d,String n,String u,SyncVersion v,long m){} }",
    })
    stubs.update(extra_stubs)
    return stubs


class AuditRound3FixesTest(unittest.TestCase):
    def test_defect1_and_defect2_linked_hmac_discovery_and_symmetric_unlinked_adoption_in_jvm(self):
        stubs = _lan_stubs({
            "com/supertws/dubokutv/DiscoveryRound3Harness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import org.json.*;
                import java.io.IOException;
                import java.lang.reflect.*;
                import java.net.*;
                import java.nio.charset.StandardCharsets;
                import java.util.*;

                public final class DiscoveryRound3Harness {
                    static final List<String> sentPayloads = Collections.synchronizedList(new ArrayList<>());
                    static final List<String> sentTargets = Collections.synchronizedList(new ArrayList<>());

                    static void resetSingleton(Context ctx) throws Exception {
                        boolean wasEnabled = ctx.prefs.getBoolean("lanSyncEnabled", false);
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        Field f = LanSyncManager.class.getDeclaredField("sInstance");
                        f.setAccessible(true);
                        f.set(null, null);
                        Field idInst = FamilyIdentity.class.getDeclaredField("cachedInstance");
                        idInst.setAccessible(true);
                        idInst.set(null, null);
                        Field idCtx = FamilyIdentity.class.getDeclaredField("cachedContext");
                        idCtx.setAccessible(true);
                        idCtx.set(null, null);
                        LanSyncManager.sDiscoveryNonces.clear();
                        LanSyncManager.getInstance(ctx);
                        if (wasEnabled) ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                    }

                    static JSONObject findSent(String action) throws Exception {
                        List<String> copy;
                        synchronized (sentPayloads) { copy = new ArrayList<>(sentPayloads); }
                        for (String raw : copy) {
                            JSONObject o = new JSONObject(raw);
                            if (action.equals(o.optString("action", ""))) return o;
                        }
                        return null;
                    }

                    public static void main(String[] args) throws Exception {
                        DatagramSocket.setDatagramSocketImplFactory(() -> new DatagramSocketImpl() {
                            @Override protected void create() {}
                            @Override protected void bind(int lport, InetAddress laddr) {}
                            @Override protected void send(DatagramPacket p) throws IOException {
                                if (p.getPort() == 9876) {
                                    sentPayloads.add(new String(p.getData(), p.getOffset(), p.getLength(), StandardCharsets.UTF_8));
                                    sentTargets.add(p.getAddress().getHostAddress());
                                }
                            }
                            @Override protected int peek(InetAddress i) { return 0; }
                            @Override protected int peekData(DatagramPacket p) { return 0; }
                            @Override protected void receive(DatagramPacket p) throws IOException { throw new SocketException("mock receive disabled"); }
                            @Override @SuppressWarnings("deprecation") protected void setTTL(byte ttl) {}
                            @Override @SuppressWarnings("deprecation") protected byte getTTL() { return 0; }
                            @Override protected void setTimeToLive(int ttl) {}
                            @Override protected int getTimeToLive() { return 0; }
                            @Override protected void join(InetAddress i) {}
                            @Override protected void leave(InetAddress i) {}
                            @Override protected void joinGroup(SocketAddress m, NetworkInterface n) {}
                            @Override protected void leaveGroup(SocketAddress m, NetworkInterface n) {}
                            @Override protected void close() {}
                            @Override public void setOption(int optID, Object value) {}
                            @Override public Object getOption(int optID) { return null; }
                        });

                        Method handle = LanSyncManager.class.getDeclaredMethod("handleIncomingJson", String.class, String.class);
                        handle.setAccessible(true);

                        String famA = "00000000-0000-0000-0000-000000000001";
                        String famB = "ffffffff-ffff-ffff-ffff-ffffffffffff";
                        byte[] sbA = new byte[32]; Arrays.fill(sbA, (byte) 5);
                        byte[] sbB = new byte[32]; Arrays.fill(sbB, (byte) 9);
                        String secA = android.util.Base64.encodeToString(sbA, android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);
                        String secB = android.util.Base64.encodeToString(sbB, android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);
                        String devA = "11111111-1111-1111-1111-111111111111";
                        String devB = "22222222-2222-2222-2222-222222222222";
                        String devC = "33333333-3333-3333-3333-333333333333";
                        String rogue = "99999999-9999-9999-9999-999999999999";

                        // === PART 1: Linked device NEVER discloses familySecret on FAMILY_DISCOVER and authenticates via HMAC ===
                        Context ctxA = new Context();
                        ctxA.prefs.edit().putString("deviceId", devA).putBoolean("lanSyncEnabled", false).apply();
                        FamilyIdentity idA = FamilyIdentity.get(ctxA);
                        idA.adoptSignedInFamily(famA, secA);
                        idA.addPeer(devC);
                        resetSingleton(ctxA);
                        ctxA.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        LanSyncManager mgrA = LanSyncManager.getInstance(ctxA);

                        // 1a. Linked identity.offer() must NEVER contain familySecret
                        JSONObject linkedOfferDirect = idA.offer("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa");
                        if (linkedOfferDirect.has("familySecret") || linkedOfferDirect.toString().contains(secA)) {
                            throw new AssertionError("Linked identity.offer() leaked familySecret: " + linkedOfferDirect);
                        }

                        // 1b. Invalid / unauthenticated / forged FAMILY_DISCOVER rejected with ZERO UDP replies
                        sentPayloads.clear();
                        handle.invoke(mgrA, new JSONObject().put("action", "FAMILY_DISCOVER").put("from", "bad-id").put("nonce", "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa").toString(), "10.0.0.2");
                        handle.invoke(mgrA, new JSONObject().put("action", "FAMILY_DISCOVER").put("from", rogue).put("nonce", "bad-nonce").toString(), "10.0.0.2");
                        handle.invoke(mgrA, new JSONObject().put("action", "FAMILY_DISCOVER").put("from", rogue).put("nonce", "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa").toString(), "10.0.0.2");
                        handle.invoke(mgrA, new JSONObject().put("action", "FAMILY_DISCOVER").put("from", rogue).put("nonce", "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")
                                .put("familyId", famA).put("proof", "forged-proof").toString(), "10.0.0.2");
                        if (!sentPayloads.isEmpty()) {
                            throw new AssertionError("Linked responder replied to unauthenticated/invalid FAMILY_DISCOVER: " + sentPayloads);
                        }
                        if (idA.peers().contains(rogue)) {
                            throw new AssertionError("Rogue device added to linked roster!");
                        }

                        // 1c. Valid HMAC FAMILY_DISCOVER from linked peer B -> A adds B & replies with secret-less HMAC offer
                        Context ctxB = new Context();
                        ctxB.prefs.edit().putString("deviceId", devB).putBoolean("lanSyncEnabled", false).apply();
                        FamilyIdentity.get(ctxB).adoptSignedInFamily(famA, secA);
                        String nonceB = "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb";
                        JSONObject discoverFromB = FamilyIdentity.get(ctxB).discover(nonceB);
                        if (discoverFromB.toString().contains(secA)) {
                            throw new AssertionError("FAMILY_DISCOVER leaked familySecret: " + discoverFromB);
                        }
                        if (!famA.equals(discoverFromB.optString("familyId")) || discoverFromB.optString("proof").isEmpty()) {
                            throw new AssertionError("Linked FAMILY_DISCOVER missing familyId or HMAC proof: " + discoverFromB);
                        }

                        // Switch active singleton back to A and handle B's discover
                        resetSingleton(ctxA);
                        ctxA.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        mgrA = LanSyncManager.getInstance(ctxA);
                        sentPayloads.clear();
                        handle.invoke(mgrA, discoverFromB.toString(), "10.0.0.20");
                        if (!FamilyIdentity.get(ctxA).peers().contains(devB)) {
                            throw new AssertionError("Linked responder A did not register authenticated peer B!");
                        }
                        JSONObject replyToB = findSent("FAMILY_OFFER");
                        if (replyToB == null) throw new AssertionError("Expected authenticated FAMILY_OFFER reply");
                        if (replyToB.has("familySecret") || replyToB.toString().contains(secA)) {
                            throw new AssertionError("Authenticated FAMILY_OFFER leaked familySecret: " + replyToB);
                        }
                        if (!nonceB.equals(replyToB.optString("nonce")) || replyToB.optString("proof").isEmpty()) {
                            throw new AssertionError("Authenticated FAMILY_OFFER missing nonce/proof: " + replyToB);
                        }

                        // 1d. Linked B verifies pending nonce + HMAC proof and registers A and C without raw secret
                        resetSingleton(ctxB);
                        ctxB.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        LanSyncManager mgrB = LanSyncManager.getInstance(ctxB);
                        LanSyncManager.sDiscoveryNonces.put(nonceB, android.os.SystemClock.elapsedRealtime());
                        // Forged proof rejected even with valid pending nonce
                        JSONObject forgedReply = new JSONObject(replyToB.toString()).put("proof", "wrong-proof");
                        handle.invoke(mgrB, forgedReply.toString(), "10.0.0.10");
                        if (FamilyIdentity.get(ctxB).peers().contains(devA)) {
                            throw new AssertionError("Linked B accepted forged FAMILY_OFFER proof!");
                        }
                        // Authentic reply succeeds and registers A and C
                        handle.invoke(mgrB, replyToB.toString(), "10.0.0.10");
                        Set<String> peersB = FamilyIdentity.get(ctxB).peers();
                        if (!peersB.contains(devA) || !peersB.contains(devC)) {
                            throw new AssertionError("Linked B did not register responder A and peer C: " + peersB);
                        }

                        // === PART 2: Defect 2 — No dead proactive offers + symmetric unlinked zero-config adoption ===
                        Context ctxLow = new Context();
                        ctxLow.prefs.edit().putString("deviceId", devA).putString("familyId", famA).putString("familySecret", secA)
                                .putBoolean("lanSyncEnabled", false).apply();
                        Context ctxHigh = new Context();
                        ctxHigh.prefs.edit().putString("deviceId", devB).putString("familyId", famB).putString("familySecret", secB)
                                .putBoolean("lanSyncEnabled", false).apply();

                        // 2a. announceFamilyAndSyncNow sends FAMILY_DISCOVER (registered nonce), NEVER proactive FAMILY_OFFER
                        resetSingleton(ctxHigh);
                        ctxHigh.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        sentPayloads.clear();
                        LanSyncManager.announceFamilyAndSyncNow(ctxHigh);
                        if (findSent("FAMILY_OFFER") != null) {
                            throw new AssertionError("announceFamilyAndSyncNow still sent dead proactive FAMILY_OFFER: " + sentPayloads);
                        }
                        JSONObject highDiscover = findSent("FAMILY_DISCOVER");
                        if (highDiscover == null) throw new AssertionError("Expected FAMILY_DISCOVER from announceFamilyAndSyncNow");
                        String highNonce = highDiscover.getString("nonce");
                        if (!LanSyncManager.sDiscoveryNonces.containsKey(highNonce)) {
                            throw new AssertionError("announceFamilyAndSyncNow did not register discovery nonce!");
                        }

                        // 2b. Unlinked low-familyId device A replies with legacy FAMILY_OFFER (does NOT add unauthenticated B yet)
                        resetSingleton(ctxLow);
                        ctxLow.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        LanSyncManager mgrLow = LanSyncManager.getInstance(ctxLow);
                        sentPayloads.clear();
                        handle.invoke(mgrLow, highDiscover.toString(), "10.0.0.22");
                        JSONObject legacyOffer = findSent("FAMILY_OFFER");
                        if (legacyOffer == null || !secA.equals(legacyOffer.optString("familySecret"))) {
                            throw new AssertionError("Expected legacy unlinked FAMILY_OFFER from low-familyId device");
                        }
                        if (FamilyIdentity.get(ctxLow).peers().contains(devB)) {
                            throw new AssertionError("Unlinked responder added unauthenticated discoverer before adoption!");
                        }

                        // 2c. Higher-familyId device B adopts A's offer AND immediately sends HMAC-authenticated FAMILY_DISCOVER back to senderIp
                        resetSingleton(ctxHigh);
                        ctxHigh.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        LanSyncManager mgrHigh = LanSyncManager.getInstance(ctxHigh);
                        LanSyncManager.sDiscoveryNonces.put(highNonce, android.os.SystemClock.elapsedRealtime());
                        sentPayloads.clear();
                        sentTargets.clear();
                        handle.invoke(mgrHigh, legacyOffer.toString(), "10.0.0.11");
                        if (!famA.equals(FamilyIdentity.get(ctxHigh).familyId()) || !secA.equals(FamilyIdentity.get(ctxHigh).familySecret())) {
                            throw new AssertionError("Higher-familyId device did not adopt lower familyId");
                        }
                        JSONObject confirmDiscover = findSent("FAMILY_DISCOVER");
                        if (confirmDiscover == null) {
                            throw new AssertionError("Adopter did not immediately send symmetric HMAC FAMILY_DISCOVER confirmation!");
                        }
                        if (confirmDiscover.toString().contains(secA)) {
                            throw new AssertionError("Symmetric confirmation packet leaked raw familySecret!");
                        }
                        if (!famA.equals(confirmDiscover.optString("familyId")) || confirmDiscover.optString("proof").isEmpty()) {
                            throw new AssertionError("Symmetric confirmation missing familyId/HMAC proof: " + confirmDiscover);
                        }
                        if (!sentTargets.contains("10.0.0.11")) {
                            throw new AssertionError("Symmetric confirmation was not unicast to senderIp 10.0.0.11: " + sentTargets);
                        }

                        // 2d. Low-familyId device A receives the HMAC confirmation -> IMMEDIATELY adds B to peer roster & accepts REQUEST_SYNC
                        resetSingleton(ctxLow);
                        ctxLow.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        mgrLow = LanSyncManager.getInstance(ctxLow);
                        sentPayloads.clear();
                        handle.invoke(mgrLow, confirmDiscover.toString(), "10.0.0.22");
                        if (!FamilyIdentity.get(ctxLow).peers().contains(devB)) {
                            throw new AssertionError("Low-familyId device did not symmetrically register adopter B!");
                        }
                        JSONObject ackOffer = findSent("FAMILY_OFFER");
                        if (ackOffer == null || ackOffer.has("familySecret")) {
                            throw new AssertionError("Expected secret-less authenticated FAMILY_OFFER reply to symmetric confirmation: " + ackOffer);
                        }
                        // Low-familyId device A now accepts REQUEST_SYNC from B immediately
                        android.database.sqlite.SQLiteDatabase.Row localRow = new android.database.sqlite.SQLiteDatabase.Row();
                        localRow.id = "ep-low-1"; localRow.name = "LowShow"; localRow.episode = "第3集";
                        localRow.progress = 12345L; localRow.duration = 60000L; localRow.modified = 500L;
                        ctxLow.db.rowsById.put(localRow.id, localRow);
                        sentPayloads.clear();
                        handle.invoke(mgrLow, new JSONObject().put("action", "REQUEST_SYNC").put("from", devB).toString(), "10.0.0.22");
                        long syncDeadline = System.currentTimeMillis() + 3000L;
                        boolean gotLowShow = false;
                        while (System.currentTimeMillis() < syncDeadline) {
                            List<String> snap;
                            synchronized (sentPayloads) { snap = new ArrayList<>(sentPayloads); }
                            for (String raw : snap) {
                                if (raw.contains("LowShow")) { gotLowShow = true; break; }
                            }
                            if (gotLowShow) break;
                            Thread.sleep(20L);
                        }
                        if (!gotLowShow) {
                            throw new AssertionError("Low-familyId device did not respond to adopter B's REQUEST_SYNC!");
                        }

                        System.exit(0);
                    }
                }
            """,
        })
        compile_and_run_jvm(
            self,
            ["FamilyIdentity.java", "LanSyncManager.java", "HandoffProgress.java", "PlaybackEvent.java", "SyncDecision.java", "SyncVersion.java"],
            stubs,
            "com.supertws.dubokutv.DiscoveryRound3Harness",
        )

    def test_defect3_fallback_dedupe_key_never_sends_ack_while_uuid_wire_message_id_does_in_jvm(self):
        stubs = _lan_stubs({
            "com/supertws/dubokutv/AckSeparationHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import org.json.JSONObject;
                import java.io.IOException;
                import java.lang.reflect.*;
                import java.net.*;
                import java.nio.charset.StandardCharsets;
                import java.util.*;

                public final class AckSeparationHarness {
                    static final List<String> sentAcks = Collections.synchronizedList(new ArrayList<>());

                    static void waitUntil(java.util.function.BooleanSupplier cond, String desc) throws Exception {
                        long deadline = System.currentTimeMillis() + 3000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.getAsBoolean()) return;
                            Thread.sleep(20L);
                        }
                        throw new AssertionError("Timed out waiting for: " + desc);
                    }

                    public static void main(String[] args) throws Exception {
                        DatagramSocket.setDatagramSocketImplFactory(() -> new DatagramSocketImpl() {
                            @Override protected void create() {}
                            @Override protected void bind(int lport, InetAddress laddr) {}
                            @Override protected void send(DatagramPacket p) throws IOException {
                                if (p.getPort() == 9876) {
                                    String payload = new String(p.getData(), p.getOffset(), p.getLength(), StandardCharsets.UTF_8);
                                    if (payload.contains("PROGRESS_ACK")) sentAcks.add(payload);
                                }
                            }
                            @Override protected int peek(InetAddress i) { return 0; }
                            @Override protected int peekData(DatagramPacket p) { return 0; }
                            @Override protected void receive(DatagramPacket p) throws IOException { throw new SocketException("mock receive disabled"); }
                            @Override @SuppressWarnings("deprecation") protected void setTTL(byte ttl) {}
                            @Override @SuppressWarnings("deprecation") protected byte getTTL() { return 0; }
                            @Override protected void setTimeToLive(int ttl) {}
                            @Override protected int getTimeToLive() { return 0; }
                            @Override protected void join(InetAddress i) {}
                            @Override protected void leave(InetAddress i) {}
                            @Override protected void joinGroup(SocketAddress m, NetworkInterface n) {}
                            @Override protected void leaveGroup(SocketAddress m, NetworkInterface n) {}
                            @Override protected void close() {}
                            @Override public void setOption(int optID, Object value) {}
                            @Override public Object getOption(int optID) { return null; }
                        });

                        Context ctx = new Context();
                        String peer = "00000000-0000-0000-0000-0000000000aa";
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        LanSyncManager mgr = LanSyncManager.getInstance(ctx);
                        FamilyIdentity.get(ctx).addPeer(peer);
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();

                        Method handle = LanSyncManager.class.getDeclaredMethod("handleIncomingJson", String.class, String.class);
                        handle.setAccessible(true);

                        // 1. Historical snapshot WITHOUT wire messageId -> writes once, deduplicates repeat, NEVER sends PROGRESS_ACK
                        JSONObject snapshotPkt = new JSONObject()
                                .put("from", peer).put("id", "ep-1").put("name", "SnapShow").put("episode", "第1集")
                                .put("progressInMillis", 5000L).put("durationInMillis", 20000L).put("modifiedAt", 100L)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "");
                        handle.invoke(mgr, snapshotPkt.toString(), "10.0.0.5");
                        waitUntil(() -> ctx.db.writeCount == 1, "first snapshot DB write");
                        String snapDedupeKey = peer + ":snapshot:ep-1:第1集:5000";
                        waitUntil(() -> "applied".equals(LanSyncManager.sIncomingProgress.get(snapDedupeKey)), "snapshot marked applied");
                        // Duplicate snapshot arrives -> deduplicated (no second DB write) and still ZERO ACKs
                        handle.invoke(mgr, snapshotPkt.toString(), "10.0.0.5");
                        Thread.sleep(100L);
                        if (ctx.db.writeCount != 1) throw new AssertionError("Duplicate snapshot caused extra DB write: " + ctx.db.writeCount);
                        if (!sentAcks.isEmpty()) throw new AssertionError("Snapshot without UUID messageId sent unexpected PROGRESS_ACK: " + sentAcks);

                        // 2. Progress packet WITH valid UUID wire messageId -> writes once, sends ACK, duplicate replays ACK without second write
                        String uuidMsg = "00000000-0000-0000-0000-000000000555";
                        JSONObject livePkt = new JSONObject()
                                .put("from", peer).put("messageId", uuidMsg)
                                .put("id", "ep-2").put("name", "LiveShow").put("episode", "第2集")
                                .put("progressInMillis", 9000L).put("durationInMillis", 20000L).put("modifiedAt", 200L)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "");
                        handle.invoke(mgr, livePkt.toString(), "10.0.0.5");
                        waitUntil(() -> ctx.db.writeCount == 2 && sentAcks.size() == 1, "live packet DB write and first ACK");
                        handle.invoke(mgr, livePkt.toString(), "10.0.0.5");
                        waitUntil(() -> sentAcks.size() == 2, "duplicate live packet ACK replay");
                        if (ctx.db.writeCount != 2) throw new AssertionError("Duplicate live packet caused extra DB write: " + ctx.db.writeCount);
                        if (!sentAcks.get(0).contains(uuidMsg) || !sentAcks.get(1).contains(uuidMsg)) {
                            throw new AssertionError("ACKs missing wire messageId: " + sentAcks);
                        }

                        System.exit(0);
                    }
                }
            """,
        })
        compile_and_run_jvm(
            self,
            ["FamilyIdentity.java", "LanSyncManager.java", "HandoffProgress.java", "PlaybackEvent.java", "SyncDecision.java", "SyncVersion.java"],
            stubs,
            "com.supertws.dubokutv.AckSeparationHarness",
        )

    def test_optional1_and_3_panel_remember_provider_reset_and_user_code_display_and_auth_device_name_in_jvm(self):
        stubs = _json_stubs_with_get()
        stubs.update({
            "android/os/Build.java": "package android.os; public final class Build { public static String MODEL = \"BRAVIA 4K\\nUR3\"; }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean postDelayed(Runnable r, long d) { return true; } public void removeCallbacksAndMessages(Object t) {} }",
            "android/content/res/ColorStateList.java": "package android.content.res; public class ColorStateList {}",
            "android/content/res/Resources.java": "package android.content.res; public class Resources { public int getIdentifier(String n, String t, String p) { return 1; } public ColorStateList getColorStateList(int i) { return new ColorStateList(); } }",
            "android/content/Context.java": "package android.content; import android.content.res.Resources; public class Context { public Context getApplicationContext() { return this; } public Resources getResources() { return new Resources(); } public String getPackageName() { return \"com.supertws.dubokutv\"; } }",
            "android/content/ContextWrapper.java": "package android.content; public class ContextWrapper extends Context { public Context getBaseContext() { return this; } }",
            "android/app/Activity.java": "package android.app; import android.content.Context; public class Activity extends Context { public void runOnUiThread(Runnable r) { r.run(); } }",
            "android/graphics/Color.java": "package android.graphics; public class Color { public static final int TRANSPARENT = 0, WHITE = -1, BLACK = -16777216; }",
            "android/graphics/Rect.java": "package android.graphics; public class Rect {}",
            "android/graphics/Typeface.java": "package android.graphics; public class Typeface { public static final Typeface DEFAULT = new Typeface(); public static final int BOLD = 1; }",
            "android/text/TextUtils.java": "package android.text; public class TextUtils { public enum TruncateAt { END } }",
            "android/view/Gravity.java": "package android.view; public class Gravity { public static final int CENTER_VERTICAL = 16; }",
            "android/view/KeyEvent.java": "package android.view; public class KeyEvent { public static final int ACTION_DOWN = 0, KEYCODE_BACK = 4; public int getAction() { return 0; } public int getKeyCode() { return 0; } }",
            "android/view/View.java": """
                package android.view;
                import android.content.Context;
                import android.graphics.Rect;
                public class View {
                    public interface OnClickListener { void onClick(View v); }
                    public interface OnFocusChangeListener { void onFocusChange(View v, boolean f); }
                    public View(Context c) {}
                    public void setFocusable(boolean f) {}
                    public void setFocusableInTouchMode(boolean f) {}
                    public void setClickable(boolean f) {}
                    public void setEnabled(boolean e) {}
                    public void setBackgroundColor(int c) {}
                    public void setBackgroundResource(int r) {}
                    public void setPadding(int l, int t, int r, int b) {}
                    public void setMinimumHeight(int h) {}
                    public void setOnClickListener(OnClickListener l) {}
                    public void setOnFocusChangeListener(OnFocusChangeListener l) {}
                    public void scrollTo(int x, int y) {}
                    public boolean requestFocus() { return true; }
                    public boolean requestFocus(int d, Rect r) { return true; }
                    public boolean dispatchKeyEvent(KeyEvent e) { return false; }
                    protected void onAttachedToWindow() {}
                    protected void onDetachedFromWindow() {}
                }
            """,
            "android/view/ViewGroup.java": """
                package android.view;
                import android.content.Context;
                import android.graphics.Rect;
                public class ViewGroup extends View {
                    public static final int FOCUS_AFTER_DESCENDANTS = 2;
                    public static class LayoutParams {
                        public static final int MATCH_PARENT=-1, WRAP_CONTENT=-2;
                        public int bottomMargin;
                        public LayoutParams(int w, int h) {}
                    }
                    public ViewGroup(Context c) { super(c); }
                    public void setDescendantFocusability(int f) {}
                    public void addView(View v) {}
                    public void addView(View v, LayoutParams lp) {}
                    public void removeAllViews() {}
                    protected boolean onRequestFocusInDescendants(int d, Rect r) { return false; }
                }
            """,
            "android/widget/LinearLayout.java": "package android.widget; import android.content.Context; import android.view.ViewGroup; public class LinearLayout extends ViewGroup { public static final int HORIZONTAL=0, VERTICAL=1; public static class LayoutParams extends ViewGroup.LayoutParams { public LayoutParams(int w, int h) { super(w,h); } public LayoutParams(int w, int h, float wt) { super(w,h); } } public LinearLayout(Context c) { super(c); } public void setOrientation(int o) {} public void setGravity(int g) {} }",
            "android/widget/ScrollView.java": "package android.widget; import android.content.Context; import android.view.ViewGroup; public class ScrollView extends ViewGroup { public ScrollView(Context c) { super(c); } public void setFillViewport(boolean f) {} }",
            "android/widget/TextView.java": "package android.widget; import android.content.Context; import android.content.res.ColorStateList; import android.graphics.Typeface; import android.text.TextUtils; import android.view.View; public class TextView extends View { public String lastText = \"\"; public TextView(Context c) { super(c); } public void setText(CharSequence s) { lastText = s == null ? \"\" : s.toString(); } public void setTextColor(int c) {} public void setTextColor(ColorStateList c) {} public void setTextSize(float s) {} public void setTypeface(Typeface t, int style) {} public void setSingleLine(boolean b) {} public void setEllipsize(TextUtils.TruncateAt w) {} }",
            "android/widget/Button.java": "package android.widget; import android.content.Context; public class Button extends TextView { public Button(Context c) { super(c); } }",
            "android/webkit/WebSettings.java": "package android.webkit; public class WebSettings { public void setJavaScriptEnabled(boolean b){} public void setDomStorageEnabled(boolean b){} public void setAllowFileAccess(boolean b){} public void setSupportZoom(boolean b){} }",
            "android/webkit/WebView.java": "package android.webkit; import android.content.Context; import android.view.View; public class WebView extends View { public WebView(Context c){super(c);} public WebSettings getSettings(){return new WebSettings();} public void loadDataWithBaseURL(String b,String d,String m,String e,String h){} public void destroy(){} }",
            "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; import java.net.HttpURLConnection; public final class CloudSyncClient { public static final String BASE_URL = \"https://worker.invalid\"; public static void initialize(Context c) {} public static void cancelPendingCloudSync() {} public static void fetchOnHistory(Context c) {} public static void configureTls(HttpURLConnection c) {} public static void registerFamilyForAuth(String f, String s) {} }",
            "com/supertws/dubokutv/FamilyIdentity.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                public final class FamilyIdentity {
                    public static final FamilyIdentity INST = new FamilyIdentity();
                    public String currentFamily = "00000000-0000-0000-0000-000000000001";
                    public String currentSecret = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
                    public static FamilyIdentity get(Context c) { return INST; }
                    public String familyId() { return currentFamily; }
                    public String familySecret() { return currentSecret; }
                    public boolean isCloudSyncEnabled() { return true; }
                    public boolean isLanSyncEnabled() { return true; }
                    public void setCloudSyncEnabled(boolean e) {}
                    public void setLanSyncEnabled(boolean e) {}
                    public void enableSyncDefaultsIfUnset(Context c) {}
                    public void adoptSignedInFamily(String f, String s) { currentFamily = f; currentSecret = s; }
                }
            """,
            "com/supertws/dubokutv/PanelAndAuthRound3Harness.java": """
                package com.supertws.dubokutv;
                import android.app.Activity;
                import android.widget.TextView;
                import java.io.*;
                import java.lang.reflect.*;
                import java.net.*;
                import java.nio.charset.StandardCharsets;
                import java.util.*;

                public final class PanelAndAuthRound3Harness {
                    static final List<String> requestedUrls = Collections.synchronizedList(new ArrayList<>());

                    static final class FakeConn extends HttpURLConnection {
                        private final String urlStr;
                        FakeConn(URL u) { super(u); this.urlStr = u.toString(); }
                        @Override public void disconnect() {}
                        @Override public boolean usingProxy() { return false; }
                        @Override public void connect() {}
                        @Override public OutputStream getOutputStream() { return new ByteArrayOutputStream(); }
                        @Override public int getResponseCode() { return 200; }
                        @Override public String getContentType() {
                            return urlStr.endsWith(".svg") ? "image/svg+xml; charset=utf-8" : "application/json; charset=utf-8";
                        }
                        @Override public InputStream getInputStream() {
                            if (urlStr.endsWith(".svg")) {
                                return new ByteArrayInputStream("<svg></svg>".getBytes(StandardCharsets.UTF_8));
                            }
                            if (urlStr.contains("/v1/family-auth/sessions?")) {
                                return new ByteArrayInputStream("{\\"sessionId\\":\\"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\\",\\"pollSecret\\":\\"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB\\",\\"userCode\\":\\"K7M-9P2\\",\\"deviceName\\":\\"BRAVIA 4K UR3\\"}".getBytes(StandardCharsets.UTF_8));
                            }
                            return new ByteArrayInputStream("{\\"status\\":\\"pending\\",\\"accounts\\":[]}".getBytes(StandardCharsets.UTF_8));
                        }
                        @Override public InputStream getErrorStream() { return null; }
                    }

                    public static void main(String[] args) throws Exception {
                        URL.setURLStreamHandlerFactory(p -> "https".equals(p) ? new URLStreamHandler() {
                            @Override protected URLConnection openConnection(URL u) {
                                requestedUrls.add(u.toString());
                                return new FakeConn(u);
                            }
                        } : null);

                        // 1. FamilyAuthClient.create() encodes sanitized Build.MODEL as deviceName query param
                        requestedUrls.clear();
                        FamilyAuthClient.create("00000000-0000-0000-0000-000000000001", "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA");
                        if (requestedUrls.isEmpty() || !requestedUrls.get(0).contains("deviceName=BRAVIA+4KUR3")) {
                            throw new AssertionError("Expected sanitized deviceName in create URL, got: " + requestedUrls);
                        }

                        // 2. FamilySyncPanel.rememberLinkedProvider() resets old family provider & displayName on familyId switch
                        Activity host = new Activity();
                        FamilySyncPanel panel = new FamilySyncPanel(host);
                        Method remember = FamilySyncPanel.class.getDeclaredMethod("rememberLinkedProvider", String.class);
                        remember.setAccessible(true);
                        Field lpField = FamilySyncPanel.class.getDeclaredField("linkedProviders");
                        Field ldField = FamilySyncPanel.class.getDeclaredField("linkedDisplayName");
                        Field lfField = FamilySyncPanel.class.getDeclaredField("linkedProvidersFamilyId");
                        lpField.setAccessible(true);
                        ldField.setAccessible(true);
                        lfField.setAccessible(true);

                        FamilyIdentity.INST.currentFamily = "00000000-0000-0000-0000-000000000001";
                        remember.invoke(panel, "google");
                        ldField.set(panel, "OldFamilyAlice");
                        if (!"Google".equals(lpField.get(panel))) throw new AssertionError("Expected Google, got " + lpField.get(panel));

                        // Switch to a different familyId and remember github -> MUST NOT union Google + GitHub!
                        FamilyIdentity.INST.currentFamily = "00000000-0000-0000-0000-000000000002";
                        remember.invoke(panel, "github");
                        if (!"GitHub".equals(lpField.get(panel))) {
                            throw new AssertionError("Stale provider leaked across family switch: " + lpField.get(panel));
                        }
                        if (!"".equals(ldField.get(panel))) {
                            throw new AssertionError("Stale displayName leaked across family switch: " + ldField.get(panel));
                        }
                        if (!"00000000-0000-0000-0000-000000000002".equals(lfField.get(panel))) {
                            throw new AssertionError("linkedProvidersFamilyId not updated");
                        }

                        // Same family adding second provider still unions cleanly
                        remember.invoke(panel, "google");
                        if (!"Google 和 GitHub".equals(lpField.get(panel))) {
                            throw new AssertionError("Same-family second provider should union: " + lpField.get(panel));
                        }

                        // 3. FamilySyncPanel.startAuth() displays userCode prominently in authCodeView
                        Method startAuth = FamilySyncPanel.class.getDeclaredMethod("startAuth");
                        startAuth.setAccessible(true);
                        startAuth.invoke(panel);
                        Field codeViewField = FamilySyncPanel.class.getDeclaredField("authCodeView");
                        codeViewField.setAccessible(true);
                        long deadline = System.currentTimeMillis() + 3000L;
                        String codeText = "";
                        while (System.currentTimeMillis() < deadline) {
                            TextView tv = (TextView) codeViewField.get(panel);
                            if (tv != null && tv.lastText.contains("K7M-9P2")) {
                                codeText = tv.lastText;
                                break;
                            }
                            Thread.sleep(20L);
                        }
                        if (!codeText.contains("K7M-9P2")) {
                            throw new AssertionError("Expected userCode K7M-9P2 in authCodeView, got: " + codeText);
                        }

                        Method detach = FamilySyncPanel.class.getDeclaredMethod("onDetachedFromWindow");
                        detach.setAccessible(true);
                        detach.invoke(panel);
                        System.exit(0);
                    }
                }
            """,
        })
        compile_and_run_jvm(
            self,
            ["FamilyAuthClient.java", "FamilySyncPanel.java"],
            stubs,
            "com.supertws.dubokutv.PanelAndAuthRound3Harness",
        )

    def test_defect4_dbg_inner_classes_and_beacon_removed_and_guarded(self):
        c3 = PATCH / "smali_classes3/com/supertws/dubokutv"
        c6 = PATCH / "smali_classes6/com/supertws/dubokutv"
        self.assertEqual(list(PATCH.rglob("Dbg$*.smali")), [], "Dead Dbg$*.smali files must be deleted")
        self.assertTrue((c3 / "Dbg.smali").is_file())
        dbg_java = (PATCH / "shim/Dbg.java").read_text()
        self.assertNotIn("192.168.87.39", dbg_java)
        self.assertNotIn("HttpURLConnection", dbg_java)
        self.assertIn("public static void install()", dbg_java)
        self.assertIn("public static void stage(String s)", dbg_java)
        self.assertIn("public static void stage(String s, int v)", dbg_java)

        script = (PATCH / "build_universal_apks.sh").read_text()
        self.assertIn("Dbg$*.smali", script)
        self.assertIn('b"Dbg$"', script)
        self.assertIn('b"192.168.87.39"', script)

        # Byte-identical FamilyIdentity.smali across classes3 and classes6
        self.assertEqual((c3 / "FamilyIdentity.smali").read_bytes(), (c6 / "FamilyIdentity.smali").read_bytes())

    def test_doc_drifts_resolved(self):
        r2 = (PATCH / "R2_SYNC_IMPLEMENTATION.md").read_text()
        lan = (PATCH / "LAN_SYNC_DESIGN.md").read_text()
        rel = (PATCH / "SYNC_RELIABILITY_PLAN.md").read_text()
        self.assertIn("### `GET /v2/sync/{familyId}/{deviceId}`", r2)
        self.assertIn("### `PUT /v2/sync/{familyId}/{deviceId}`", r2)
        self.assertIn('"schemaVersion":2', r2)
        self.assertNotIn("### `GET /v1/sync/{familyId}/{deviceId}`", r2)
        self.assertNotIn("Worker 不为 PUT 额外 GET R2", r2)
        self.assertIn("HMAC-SHA256", r2)
        self.assertIn("HmacSHA256", lan)
        self.assertIn("enableSyncDefaultsIfUnset()", lan)
        self.assertNotIn("Build.MODEL + android_id", lan)
        self.assertNotIn("集数优先（Episode Number）", lan)
        self.assertNotIn("DELETE FROM records WHERE name = '测试同步剧'", lan)
        self.assertNotIn("smali_classes3/com/supertws/dubokutv/smali_classes3", lan)
        self.assertEqual(lan.count("LanSyncManager$1.smali`"), 1)
        self.assertIn("不发送 `PROGRESS_ACK`", rel)


if __name__ == "__main__":
    unittest.main()
