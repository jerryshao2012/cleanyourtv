from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from test_audit_fixes import compile_and_run_jvm
from test_sync_review_fixes import COMMON_JSON_STUBS as JSON_STUBS

PATCH = Path(__file__).resolve().parents[1]
LLVM_BIN = Path("/opt/homebrew/opt/llvm/bin")


class AuditRound2FixesTest(unittest.TestCase):
    def test_01_shim2_arm64_arm32_compile_offsets_decimal_and_so_binaries(self):
        c_src = (PATCH / "shim/shim2.c").read_text()
        self.assertIn("__builtin_offsetof(ucontext_t, uc_mcontext.fault_address) == 176", c_src)
        self.assertIn("__builtin_offsetof(ucontext_t, uc_mcontext.regs[30]) == 424", c_src)
        self.assertIn("__builtin_offsetof(ucontext_t, uc_mcontext.sp) == 432", c_src)
        self.assertIn("__builtin_offsetof(ucontext_t, uc_mcontext.pc) == 440", c_src)
        self.assertIn("__builtin_offsetof(struct shim_sigaction, sa_flags) == 0", c_src)
        self.assertIn("__builtin_offsetof(struct shim_sigaction, sa_sigaction) == 8", c_src)
        self.assertIn("__builtin_offsetof(struct shim_sigaction, sa_sigaction) == 0", c_src)
        self.assertIn("__builtin_offsetof(struct shim_sigaction, sa_flags) == 8", c_src)
        self.assertIn('"/proc/self/comm"', c_src)
        self.assertIn("decu((unsigned int)tid", c_src)
        self.assertNotIn("sa256", c_src)

        clang = str(LLVM_BIN / "clang") if (LLVM_BIN / "clang").exists() else shutil.which("clang")
        if clang:
            with tempfile.TemporaryDirectory() as td:
                for target in ("aarch64-linux-android22", "armv7a-linux-androideabi22"):
                    obj = Path(td) / f"shim2_{target}.o"
                    res = subprocess.run(
                        [clang, f"--target={target}", "-O2", "-fPIC", "-fno-builtin", "-c",
                         str(PATCH / "shim/shim2.c"), "-o", str(obj)],
                        capture_output=True, text=True,
                    )
                    self.assertEqual(res.returncode, 0, f"clang {target} failed:\n{res.stderr}")

        readelf = str(LLVM_BIN / "llvm-readelf") if (LLVM_BIN / "llvm-readelf").exists() else shutil.which("readelf")
        if readelf:
            for name, arch in (("libdubokushim.arm64.so", "AArch64"), ("libdubokushim.v7a.so", "ARM")):
                so = PATCH / "shim" / name
                self.assertTrue(so.is_file(), f"Missing {so}")
                out = subprocess.run([readelf, "-h", "-d", "--dyn-syms", str(so)], capture_output=True, text=True, check=True).stdout
                self.assertIn(arch, out)
                self.assertIn("Shared library: [libc.so]", out)
                self.assertIn("Library soname: [libdubokushim.so]", out)
                self.assertIn("(HASH)", out)
                self.assertIn("(INIT_ARRAY)", out)
                for sym in ("mbsnrtowcs", "wcsnrtombs", "__register_atfork", "dbg_ensure", "_exit", "kill", "tgkill", "abort"):
                    self.assertIn(sym, out)
                self.assertNotIn("memset", out)
                self.assertNotIn("__aeabi_", out)

        build_sh = (PATCH / "build_universal_apks.sh").read_text()
        self.assertIn('cp "$PATCH_DIR/shim/libdubokushim.arm64.so" "$SRC/lib/arm64-v8a/libdubokushim.so"', build_sh)
        self.assertIn('cp "$PATCH_DIR/shim/libdubokushim.v7a.so" "$SRC/lib/armeabi-v7a/libdubokushim.so"', build_sh)

    def test_02_03_07_10_11_13_lan_sync_manager_defects_and_improvements_in_jvm(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/app/Activity.java": "package android.app; public class Activity extends android.content.Context {}",
            "android/content/ContentValues.java": """
                package android.content;
                import java.util.*;
                public class ContentValues {
                    public final Map<String, Object> values = new HashMap<>();
                    public void put(String k, String v) { values.put(k, v); }
                    public void put(String k, Long v) { values.put(k, v); }
                    public String getAsString(String k) { Object v = values.get(k); return v == null ? null : String.valueOf(v); }
                    public long getAsLong(String k) { Object v = values.get(k); return v instanceof Number ? ((Number) v).longValue() : 0L; }
                }
            """,
            "android/content/Context.java": """
                package android.content;
                import android.database.sqlite.SQLiteDatabase;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    public static final String CONNECTIVITY_SERVICE = "connectivity";
                    public final SharedPreferences prefs = new SharedPreferences();
                    public SQLiteDatabase db;
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
                    public Object getSystemService(String n) { return null; }
                    public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return db; }
                }
            """,
            "android/content/SharedPreferences.java": """
                package android.content;
                import java.util.*;
                public class SharedPreferences {
                    private final Map<String, Object> data = new HashMap<>();
                    public synchronized boolean contains(String k) { return data.containsKey(k); }
                    public synchronized String getString(String k, String d) { return data.containsKey(k) ? (String) data.get(k) : d; }
                    public synchronized boolean getBoolean(String k, boolean d) { return data.containsKey(k) ? (Boolean) data.get(k) : d; }
                    public synchronized long getLong(String k, long d) { return data.containsKey(k) ? (Long) data.get(k) : d; }
                    public synchronized Map<String, ?> getAll() { return new HashMap<>(data); }
                    public Editor edit() { return new Editor(); }
                    public class Editor {
                        private final Map<String, Object> puts = new HashMap<>();
                        private final Set<String> removes = new HashSet<>();
                        public Editor putString(String k, String v) { puts.put(k, v); return this; }
                        public Editor putBoolean(String k, boolean v) { puts.put(k, v); return this; }
                        public Editor putLong(String k, long v) { puts.put(k, v); return this; }
                        public Editor remove(String k) { removes.add(k); return this; }
                        public void apply() {
                            synchronized (SharedPreferences.this) {
                                for (String r : removes) data.remove(r);
                                data.putAll(puts);
                            }
                        }
                    }
                }
            """,
            "android/database/Cursor.java": """
                package android.database;
                public interface Cursor {
                    boolean moveToFirst();
                    boolean moveToNext();
                    String getString(int i);
                    long getLong(int i);
                    void close();
                }
            """,
            "android/database/sqlite/SQLiteDatabase.java": """
                package android.database.sqlite;
                import android.content.ContentValues;
                import android.database.Cursor;
                import java.util.*;

                public class SQLiteDatabase {
                    public static final int CONFLICT_ABORT = 2;
                    public static final int CONFLICT_REPLACE = 5;
                    public static final class Row {
                        public String id, name, episode, video, detail, poster;
                        public long progress, duration, created, modified;
                    }
                    public final Map<String, Row> rowsById = new LinkedHashMap<>();
                    public volatile boolean throwInRespondCursor;
                    public volatile int openCursors;
                    public volatile int conflictReplaceUsed;

                    public void beginTransaction() {}
                    public void setTransactionSuccessful() {}
                    public void endTransaction() {}
                    public void close() {}
                    public void execSQL(String sql, Object[] args) {
                        if (sql.startsWith("DELETE FROM records WHERE id = ? AND name = ?")) {
                            Row r = rowsById.get(String.valueOf(args[0]));
                            if (r != null && String.valueOf(args[1]).equals(r.name)) rowsById.remove(r.id);
                        }
                    }

                    public Cursor rawQuery(String sql, String[] args) {
                        openCursors++;
                        if (sql.startsWith("SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl, utcMillis, logicalCounter, deviceId FROM records LEFT JOIN")) {
                            return new Cursor() {
                                boolean closed;
                                @Override public boolean moveToFirst() { return false; }
                                @Override public boolean moveToNext() {
                                    if (throwInRespondCursor) throw new RuntimeException("boom_in_respond");
                                    return false;
                                }
                                @Override public String getString(int i) { return ""; }
                                @Override public long getLong(int i) { return 0L; }
                                @Override public void close() { if (!closed) { closed = true; openCursors--; } }
                            };
                        }
                        if (sql.startsWith("SELECT name FROM records WHERE id = ?")) {
                            final Row r = rowsById.get(args[0]);
                            return new Cursor() {
                                boolean closed;
                                @Override public boolean moveToFirst() { return r != null; }
                                @Override public boolean moveToNext() { return false; }
                                @Override public String getString(int i) { return r.name; }
                                @Override public long getLong(int i) { return 0L; }
                                @Override public void close() { if (!closed) { closed = true; openCursors--; } }
                            };
                        }
                        if (sql.startsWith("SELECT id,name,episode,progressInMillis,durationInMillis,createdAt,modifiedAt,videoPageUrl,detailPageUrl,posterUrl FROM records WHERE name = ? AND episode = ?")) {
                            Row match = null;
                            for (Row r : rowsById.values()) {
                                if (r.name.equals(args[0]) && r.episode.equals(args[1])) match = r;
                            }
                            final Row f = match;
                            return new Cursor() {
                                boolean closed;
                                @Override public boolean moveToFirst() { return f != null; }
                                @Override public boolean moveToNext() { return false; }
                                @Override public String getString(int i) {
                                    switch (i) {
                                        case 0: return f.id; case 1: return f.name; case 2: return f.episode;
                                        case 7: return f.video; case 8: return f.detail; case 9: return f.poster;
                                        default: return "";
                                    }
                                }
                                @Override public long getLong(int i) {
                                    switch (i) {
                                        case 3: return f.progress; case 4: return f.duration;
                                        case 5: return f.created; case 6: return f.modified;
                                        default: return 0L;
                                    }
                                }
                                @Override public void close() { if (!closed) { closed = true; openCursors--; } }
                            };
                        }
                        Row match = null;
                        for (Row r : rowsById.values()) {
                            if (r.name.equals(args[0]) || (args.length > 1 && !args[1].isEmpty() && args[1].equals(r.detail))) {
                                if (match == null || r.modified > match.modified) match = r;
                            }
                        }
                        final Row found = match;
                        return new Cursor() {
                            boolean closed;
                            @Override public boolean moveToFirst() { return found != null; }
                            @Override public boolean moveToNext() { return false; }
                            @Override public String getString(int i) {
                                switch (i) {
                                    case 0: return found.id; case 1: return found.episode;
                                    case 5: return found.video; case 6: return found.detail; case 7: return found.poster;
                                    default: return "";
                                }
                            }
                            @Override public long getLong(int i) {
                                switch (i) {
                                    case 2: return found.progress; case 3: return found.modified; case 4: return found.duration;
                                    default: return 0L;
                                }
                            }
                            @Override public void close() { if (!closed) { closed = true; openCursors--; } }
                        };
                    }

                    private Row fromCv(ContentValues cv) {
                        Row r = new Row();
                        r.id = cv.getAsString("id"); r.name = cv.getAsString("name"); r.episode = cv.getAsString("episode");
                        r.progress = cv.getAsLong("progressInMillis"); r.duration = cv.getAsLong("durationInMillis");
                        r.created = cv.getAsLong("createdAt"); r.modified = cv.getAsLong("modifiedAt");
                        r.video = cv.getAsString("videoPageUrl"); r.detail = cv.getAsString("detailPageUrl"); r.poster = cv.getAsString("posterUrl");
                        return r;
                    }

                    public int update(String t, ContentValues cv, String w, String[] a) {
                        Row r = rowsById.get(a[0]);
                        if (r == null) return 0;
                        if (cv.values.containsKey("progressInMillis")) r.progress = cv.getAsLong("progressInMillis");
                        if (cv.values.containsKey("modifiedAt")) r.modified = cv.getAsLong("modifiedAt");
                        return 1;
                    }

                    public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int conflict) {
                        if (conflict == CONFLICT_REPLACE) conflictReplaceUsed++;
                        Row old = rowsById.get(a[0]);
                        if (old == null) return 0;
                        Row updated = fromCv(cv);
                        if (!updated.id.equals(a[0]) && rowsById.containsKey(updated.id)) {
                            throw new RuntimeException("UNIQUE constraint failed: records.id");
                        }
                        rowsById.remove(a[0]);
                        rowsById.put(updated.id, updated);
                        return 1;
                    }

                    public long insertWithOnConflict(String t, String n, ContentValues cv, int conflict) {
                        if (conflict == CONFLICT_REPLACE) conflictReplaceUsed++;
                        Row inserted = fromCv(cv);
                        if (rowsById.containsKey(inserted.id)) {
                            throw new RuntimeException("UNIQUE constraint failed: records.id");
                        }
                        rowsById.put(inserted.id, inserted);
                        return 1L;
                    }
                }
            """,
            "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public static class NetworkCallback { public void onAvailable(Network n) {} } public void registerNetworkCallback(NetworkRequest r, NetworkCallback c) {} }",
            "android/net/Network.java": "package android.net; public class Network {}",
            "android/net/NetworkRequest.java": "package android.net; public class NetworkRequest { public static class Builder { public Builder addCapability(int c) { return this; } public NetworkRequest build() { return new NetworkRequest(); } } }",
            "android/os/Build.java": "package android.os; public class Build { public static final String MODEL = \"T\", SERIAL = \"1\"; public static final class VERSION { public static final int SDK_INT = 22; } }",
            "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean post(Runnable r) { r.run(); return true; } }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 10_000L; public static long elapsedRealtime() { return now; } }",
            "android/util/Base64.java": "package android.util; public class Base64 { public static final int URL_SAFE=8, NO_WRAP=2, NO_PADDING=1; public static String encodeToString(byte[] b, int f) { return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(b); } public static byte[] decode(String s, int f) { return java.util.Base64.getUrlDecoder().decode(s); } }",
            "android/util/Log.java": "package android.util; public class Log { public static int i(String t, String m) { return 0; } public static int w(String t, String m) { return 0; } public static int w(String t, String m, Throwable e) { return 0; } public static int e(String t, String m) { return 0; } public static int e(String t, String m, Throwable e) { return 0; } public static int d(String t, String m) { return 0; } }",
            "android/widget/Toast.java": "package android.widget; import android.content.Context; public class Toast { public static final int LENGTH_SHORT = 0; public static Toast makeText(Context c, CharSequence s, int d) { return new Toast(); } public void show() {} }",
            "pa/c.java": "package pa; public class c { public String a,b,c,h,i,j; public long d,e,f,g; public c(String a,String b,String c,long d,long e,long f,long g,String h,String i,String j){this.a=a;this.b=b;this.c=c;this.d=d;this.e=e;this.f=f;this.g=g;this.h=h;this.i=i;this.j=j;} }",
            "qa/f0.java": "package qa; import java.util.List; public class f0 { public String b,c,k; public List n; }",
            "qa/p.java": "package qa; public class p { public String a,b,f; }",
            "qa/s.java": "package qa; public class s { public String a,b; }",
            "rb/k.java": "package rb; public interface k { Object invoke(Object a); }",
            "androidx/compose/foundation/layout/s0.java": "package androidx.compose.foundation.layout; public abstract class s0 { public boolean m() { return false; } public void s(int a, long b) {} }",
            "androidx/media3/exoplayer/h0.java": "package androidx.media3.exoplayer; public class h0 extends androidx.compose.foundation.layout.s0 { public long M() { return 0L; } public long R() { return 0L; } public int T() { return 0; } }",
            "kotlinx/coroutines/flow/r2.java": "package kotlinx.coroutines.flow; public class r2 { private Object val; public r2() {} public r2(Object v) { this.val = v; } public Object getValue() { return val; } public void j(Object v) { this.val = v; } }",
            "kotlinx/coroutines/flow/j.java": "package kotlinx.coroutines.flow; public final class j { public static r2 b(Object v) { return new r2(v); } }",
            "com/supertws/dubokutv/CloudSyncClient.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.util.*;
                public final class CloudSyncClient {
                    public static final List<Boolean> COMMIT_CALLS = Collections.synchronizedList(new ArrayList<>());
                    public static void initialize(Context c) {}
                    public static void markCloudDirty(Context c) {} public static long markCloudDirtyRevision(Context c) { return 1L; } public static void acknowledgeDirtyRevision(Context c, long r) {}
                    public static void onCommittedSave() { COMMIT_CALLS.add(false); }
                    public static void onCommittedSave(boolean immediate) { COMMIT_CALLS.add(immediate); }
                    public static void fetchKnownPeers(Context c) {}
                    public static void fetchOnStartup(Context c) {}
                    public static void fetchOnResume(Context c) {}
                    public static void fetchOnHistory(Context c) {}
                    public static void registerFamily(String f, String s) {}
                    public static void onNetworkAvailable(Context c) {}
                    public static void markPauseUrgent() {}
                    public static void onActivityPause() {}
                    public static void cancelPendingCloudSync() {}
                }
            """,
            "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 1000L; } public static long uncertainty(Context c) { return 0L; } public static boolean isTrusted(Context c) { return true; } public static void observeLanTime(Context c, String p, long t1, long t2, long t3, long t4, long u, boolean tr) {} }",
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                public final class SyncVersionSqlStore {
                    public static void migrateLegacy(Context c) {}
                    public static SyncVersion get(SQLiteDatabase db, String n, String d, long m, String dev) { return new SyncVersion(m, 0L, dev); }
                    public static void rememberRemote(SQLiteDatabase db, String n, String d, SyncVersion v, long m) {}
                }
            """,
            "com/supertws/dubokutv/LanRound2Harness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                import android.os.SystemClock;
                import org.json.*;
                import java.lang.reflect.*;
                import java.util.*;
                import java.util.concurrent.*;

                public final class LanRound2Harness {
                    static void waitUntil(Callable<Boolean> cond, String msg) throws Exception {
                        long deadline = System.currentTimeMillis() + 5000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.call()) return;
                            Thread.sleep(15L);
                        }
                        throw new AssertionError("Timed out: " + msg);
                    }

                    public static void main(String[] args) throws Exception {
                        try {
                        // Disable real UDP I/O
                        java.net.DatagramSocket.setDatagramSocketImplFactory(() -> new java.net.DatagramSocketImpl() {
                            @Override protected void create() {}
                            @Override protected void bind(int lport, java.net.InetAddress laddr) {}
                            @Override protected void send(java.net.DatagramPacket p) {}
                            @Override protected int peek(java.net.InetAddress i) { return 0; }
                            @Override protected int peekData(java.net.DatagramPacket p) { return 0; }
                            @Override protected void receive(java.net.DatagramPacket p) {}
                            @Override @SuppressWarnings("deprecation") protected void setTTL(byte ttl) {}
                            @Override @SuppressWarnings("deprecation") protected byte getTTL() { return 0; }
                            @Override protected void setTimeToLive(int ttl) {}
                            @Override protected int getTimeToLive() { return 0; }
                            @Override protected void join(java.net.InetAddress a) {}
                            @Override protected void leave(java.net.InetAddress a) {}
                            @Override protected void joinGroup(java.net.SocketAddress m, java.net.NetworkInterface n) {}
                            @Override protected void leaveGroup(java.net.SocketAddress m, java.net.NetworkInterface n) {}
                            @Override protected void close() {}
                            @Override public void setOption(int optID, Object value) {}
                            @Override public Object getOption(int optID) { return null; }
                        });

                        Context ctx = new Context();
                        SQLiteDatabase db = new SQLiteDatabase();
                        ctx.db = db;
                        FamilyIdentity id = FamilyIdentity.get(ctx);
                        id.ensure();
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        LanSyncManager mgr = LanSyncManager.getInstance(ctx);
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();

                        Method handle = LanSyncManager.class.getDeclaredMethod("handleIncomingJson", String.class, String.class);
                        handle.setAccessible(true);

                        String peerA = "00000000-0000-0000-0000-0000000000aa";
                        String lowFam = "00000000-0000-0000-0000-000000000001";
                        String lowerFam = "00000000-0000-0000-0000-000000000000";
                        String secA = android.util.Base64.encodeToString(new byte[32], android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);
                        byte[] b2 = new byte[32]; Arrays.fill(b2, (byte) 7);
                        String secB = android.util.Base64.encodeToString(b2, android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);

                        // === Item 3: Unsolicited / empty / expired FAMILY_OFFER rejected ===
                        String origFamily = id.familyId();
                        handle.invoke(mgr, new JSONObject().put("action", "FAMILY_OFFER").put("from", peerA)
                                .put("familyId", lowFam).put("familySecret", secA).toString(), "127.0.0.1");
                        if (!origFamily.equals(id.familyId())) throw new AssertionError("Accepted FAMILY_OFFER without nonce");

                        handle.invoke(mgr, new JSONObject().put("action", "FAMILY_OFFER").put("from", peerA)
                                .put("nonce", "00000000-0000-0000-0000-00000000dead")
                                .put("familyId", lowFam).put("familySecret", secA).toString(), "127.0.0.1");
                        if (!origFamily.equals(id.familyId())) throw new AssertionError("Accepted FAMILY_OFFER with unknown nonce");

                        String expNonce = LanSyncManager.registerDiscoveryNonce();
                        SystemClock.now += 20_000L; // expire TTL (15s)
                        handle.invoke(mgr, new JSONObject().put("action", "FAMILY_OFFER").put("from", peerA)
                                .put("nonce", expNonce).put("familyId", lowFam).put("familySecret", secA).toString(), "127.0.0.1");
                        if (!origFamily.equals(id.familyId())) throw new AssertionError("Accepted expired FAMILY_OFFER");

                        // Active discovery nonce succeeds for unlinked device
                        String validNonce = LanSyncManager.registerDiscoveryNonce();
                        handle.invoke(mgr, new JSONObject().put("action", "FAMILY_OFFER").put("from", peerA)
                                .put("nonce", validNonce).put("familyId", lowFam).put("familySecret", secA).toString(), "127.0.0.1");
                        if (!lowFam.equals(id.familyId()) || !secA.equals(id.familySecret())) {
                            throw new AssertionError("Expected valid discovery-nonce FAMILY_OFFER adoption");
                        }

                        // Same familyId + mismatched secret must be rejected (never overwrite secret or add peer)
                        String roguePeer = "00000000-0000-0000-0000-0000000000ff";
                        boolean badSecretAdopted = id.adopt(new JSONObject().put("from", roguePeer)
                                .put("familyId", lowFam).put("familySecret", secB));
                        if (badSecretAdopted) throw new AssertionError("Same-family mismatched secret was accepted!");
                        if (!secA.equals(id.familySecret())) throw new AssertionError("Same-family mismatched secret overwrote familySecret!");
                        if (id.peers().contains(roguePeer)) throw new AssertionError("Same-family mismatched secret added rogue peer!");

                        // Same familyId + matching secret still registers peer
                        String peerB = "00000000-0000-0000-0000-0000000000bb";
                        if (!id.adopt(new JSONObject().put("from", peerB).put("familyId", lowFam).put("familySecret", secA))) {
                            throw new AssertionError("Same-family matching secret peer registration failed");
                        }
                        if (!id.peers().contains(peerB)) throw new AssertionError("Expected peerB in roster");

                        // Explicitly linked/joined family rejects lower-UUID unauthenticated LAN offer
                        id.adoptSignedInFamily(lowFam, secA);
                        if (id.adopt(new JSONObject().put("from", roguePeer).put("familyId", lowerFam).put("familySecret", secB))) {
                            throw new AssertionError("Explicitly linked family accepted lower-UUID unauthenticated offer!");
                        }
                        if (!lowFam.equals(id.familyId())) throw new AssertionError("Linked familyId was hijacked!");

                        // === Item 2: LAN merge record-ID collision & no CONFLICT_REPLACE ===
                        SQLiteDatabase.Row rowA = new SQLiteDatabase.Row();
                        rowA.id = "ep-1"; rowA.name = "ShowA"; rowA.episode = "第1集"; rowA.progress = 1000L; rowA.duration = 10000L; rowA.modified = 100L;
                        SQLiteDatabase.Row rowB = new SQLiteDatabase.Row();
                        rowB.id = "ep-99"; rowB.name = "ShowB"; rowB.episode = "第9集"; rowB.progress = 2000L; rowB.duration = 10000L; rowB.modified = 100L;
                        db.rowsById.put(rowA.id, rowA);
                        db.rowsById.put(rowB.id, rowB);

                        // 2a. Same-show episode update updates PK ep-1 -> ep-2
                        handle.invoke(mgr, new JSONObject().put("from", peerA).put("messageId", "00000000-0000-0000-0000-000000000101")
                                .put("id", "ep-2").put("name", "ShowA").put("episode", "第2集")
                                .put("progressInMillis", 3000L).put("durationInMillis", 10000L).put("modifiedAt", 200L)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "").toString(), "127.0.0.1");
                        waitUntil(() -> db.rowsById.containsKey("ep-2") && !db.rowsById.containsKey("ep-1"), "same-show PK update");

                        // 2b. Cross-show collision: ShowA claims ShowB's id="ep-99" -> must preserve ShowB & keep ShowA id="ep-2"
                        handle.invoke(mgr, new JSONObject().put("from", peerA).put("messageId", "00000000-0000-0000-0000-000000000102")
                                .put("id", "ep-99").put("name", "ShowA").put("episode", "第3集")
                                .put("progressInMillis", 4000L).put("durationInMillis", 10000L).put("modifiedAt", 300L)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "").toString(), "127.0.0.1");
                        waitUntil(() -> "第3集".equals(db.rowsById.get("ep-2").episode), "cross-show collision fallback");
                        if (db.rowsById.size() != 2 || !"ShowB".equals(db.rowsById.get("ep-99").name)) {
                            throw new AssertionError("Cross-show collision clobbered ShowB: " + db.rowsById.keySet());
                        }
                        if (db.conflictReplaceUsed != 0) throw new AssertionError("CONFLICT_REPLACE was used!");

                        // 2c. Invalid control-char remote id falls back to existingId
                        handle.invoke(mgr, new JSONObject().put("from", peerA).put("messageId", "00000000-0000-0000-0000-000000000103")
                                .put("id", "bad\\nid").put("name", "ShowA").put("episode", "第4集")
                                .put("progressInMillis", 5000L).put("durationInMillis", 10000L).put("modifiedAt", 400L)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "").toString(), "127.0.0.1");
                        waitUntil(() -> "第4集".equals(db.rowsById.get("ep-2").episode), "invalid id fallback");

                        // === Item 7: respondAllRecords closes cursor on exception ===
                        db.openCursors = 0;
                        db.throwInRespondCursor = true;
                        Method respond = LanSyncManager.class.getDeclaredMethod("respondAllRecords", String.class);
                        respond.setAccessible(true);
                        respond.invoke(mgr, "127.0.0.1");
                        Thread.sleep(150L);
                        if (db.openCursors != 0) throw new AssertionError("respondAllRecords leaked cursor: " + db.openCursors);
                        db.throwInRespondCursor = false;

                        // === Item 10: Delayed remote notification cannot undo user play ===
                        qa.f0 activeAddr = new qa.f0();
                        activeAddr.b = "ShowA"; activeAddr.c = "第4集";
                        LanSyncManager.sActiveVideoAddress = activeAddr;
                        PlaybackSaveGuard.INSTANCE.initialize(ctx);
                        SyncVersion accepted = new SyncVersion(999_999L, 1L, "peer");
                        synchronized (LanSyncManager.class) {
                            LanSyncManager.acceptRemote("ShowA", "第4集", 6000L, "", 999_999L, accepted);
                        }
                        assert PlaybackSaveGuard.INSTANCE.blocksFlush("ShowA");
                        PlaybackSaveGuard.INSTANCE.onUserPlay("ShowA");
                        LanSyncManager.onRemoteProgress("ShowA", accepted);
                        if (PlaybackSaveGuard.INSTANCE.isBlockedByRemote("ShowA", 999_999L)) {
                            throw new AssertionError("delayed notification blocked user play!");
                        }

                        // === Item 11: Final flush calls CloudSyncClient.onCommittedSave(true) ONCE when LAN disabled ===
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        CloudSyncClient.COMMIT_CALLS.clear();
                        LanSyncManager.sActiveExoPlayer = new androidx.media3.exoplayer.h0() {
                            @Override public long M() { return 6000L; }
                            @Override public long R() { return 10000L; }
                            @Override public int T() { return 3; } // STATE_READY
                            @Override public boolean m() { return true; }
                            @Override public void s(int a, long b) {}
                        };
                        Method flush = LanSyncManager.class.getDeclaredMethod("flushActivePlayback");
                        flush.setAccessible(true);
                        boolean flushed = (Boolean) flush.invoke(null);
                        if (!flushed) throw new AssertionError("Expected flushActivePlayback() to succeed");
                        if (CloudSyncClient.COMMIT_CALLS.size() != 1 || !Boolean.TRUE.equals(CloudSyncClient.COMMIT_CALLS.get(0))) {
                            throw new AssertionError("Expected single onCommittedSave(true) with LAN disabled, got: " + CloudSyncClient.COMMIT_CALLS);
                        }

                        // === Item 13: Bounded dedupe eviction preserves pending entries & ACK cancels timeout future ===
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        LanSyncManager.sIncomingProgress.clear();
                        LanSyncManager.sIncomingProgressAt.clear();
                        Method claim = LanSyncManager.class.getDeclaredMethod("claimIncomingProgress", String.class, String.class, String.class, String.class);
                        claim.setAccessible(true);
                        LanSyncManager.sIncomingProgress.put(peerA + ":active-pending", "pending");
                        LanSyncManager.sIncomingProgressAt.put(peerA + ":active-pending", 1L);
                        for (int i = 0; i < 260; i++) {
                            String k = peerA + ":done-" + i;
                            LanSyncManager.sIncomingProgress.put(k, "applied");
                            LanSyncManager.sIncomingProgressAt.put(k, 100L + i);
                        }
                        SystemClock.now = 5000L;
                        boolean claimed = (Boolean) claim.invoke(null, peerA, "fresh-msg", null, "127.0.0.1");
                        if (!claimed) throw new AssertionError("Expected fresh-msg claim to succeed");
                        if (!"pending".equals(LanSyncManager.sIncomingProgress.get(peerA + ":active-pending"))) {
                            throw new AssertionError("Bounded eviction dropped active pending entry!");
                        }
                        if (LanSyncManager.sIncomingProgress.size() > 256) {
                            throw new AssertionError("Dedupe map exceeded cap 256: " + LanSyncManager.sIncomingProgress.size());
                        }
                        if (LanSyncManager.sIncomingProgress.containsKey(peerA + ":done-0")) {
                            throw new AssertionError("Oldest completed entry done-0 was not evicted");
                        }
                        if (!"applied".equals(LanSyncManager.sIncomingProgress.get(peerA + ":done-259"))) {
                            throw new AssertionError("Newest completed entry done-259 was wrongly wiped");
                        }

                        // ACK cancels ScheduledFuture
                        final boolean[] cancelled = {false};
                        ScheduledFuture<?> fakeFuture = new ScheduledFuture<Object>() {
                            @Override public long getDelay(TimeUnit u) { return 1000L; }
                            @Override public int compareTo(Delayed o) { return 0; }
                            @Override public boolean cancel(boolean mayInterrupt) { cancelled[0] = true; return true; }
                            @Override public boolean isCancelled() { return cancelled[0]; }
                            @Override public boolean isDone() { return cancelled[0]; }
                            @Override public Object get() { return null; }
                            @Override public Object get(long t, TimeUnit u) { return null; }
                        };
                        String ackMsgId = "00000000-0000-0000-0000-000000000777";
                        LanSyncManager.sPendingProgress.put(ackMsgId, fakeFuture);
                        handle.invoke(mgr, new JSONObject().put("action", "PROGRESS_ACK")
                                .put("from", peerA).put("to", id.deviceId())
                                .put("messageId", ackMsgId).put("status", "applied").toString(), "127.0.0.1");
                        if (!cancelled[0]) throw new AssertionError("PROGRESS_ACK did not cancel timeout ScheduledFuture!");

                        System.exit(0);
                        } catch (Throwable t) {
                            t.printStackTrace();
                            System.exit(1);
                        }
                    }
                }
            """,
        })
        compile_and_run_jvm(
            self,
            [
                "LanSyncManager.java",
                "CloudSnapshotMerger.java",
                "FamilyIdentity.java",
                "HandoffProgress.java",
                "PlaybackEvent.java",
                "PlaybackSaveGuard.java",
                "SyncClockMath.java",
                "SyncDecision.java",
                "SyncVersion.java",
                "SyncVersionStore.java",
            ],
            stubs,
            "com.supertws.dubokutv.LanRound2Harness",
        )

    def test_04_cloud_sync_client_bounded_response_read_in_jvm(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/content/Context.java": "package android.content; import android.database.sqlite.SQLiteDatabase; public class Context { public static final int MODE_PRIVATE = 0; public Context getApplicationContext() { return this; } public SharedPreferences getSharedPreferences(String n, int m) { return null; } public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return null; } public android.content.res.Resources getResources() { return null; } public String getPackageName() { return \"\"; } }",
            "android/content/SharedPreferences.java": "package android.content; public class SharedPreferences { public String getString(String k, String d) { return d; } public boolean getBoolean(String k, boolean d) { return d; } public long getLong(String k, long d) { return d; } public Editor edit() { return new Editor(); } public static class Editor { public Editor putString(String k, String v){return this;} public Editor putBoolean(String k, boolean v){return this;} public Editor putLong(String k, long v){return this;} public Editor remove(String k){return this;} public void apply(){} public boolean commit(){apply();return true;} } }",
            "android/content/res/Resources.java": "package android.content.res; import java.io.InputStream; public class Resources { public int getIdentifier(String n, String t, String p) { return 0; } public InputStream openRawResource(int i) { return null; } }",
            "android/database/Cursor.java": "package android.database; public interface Cursor { boolean moveToNext(); String getString(int i); long getLong(int i); void close(); }",
            "android/database/sqlite/SQLiteDatabase.java": "package android.database.sqlite; import android.database.Cursor; public class SQLiteDatabase { public void beginTransaction() {} public void setTransactionSuccessful() {} public void endTransaction() {} public Cursor rawQuery(String s, String[] a) { return null; } public void close() {} }",
            "android/os/Build.java": "package android.os; public class Build { public static final String MANUFACTURER=\"\", BRAND=\"\", MODEL=\"\", DEVICE=\"\", PRODUCT=\"\"; public static final class VERSION { public static final int SDK_INT = 30; } public static final class VERSION_CODES { public static final int LOLLIPOP_MR1 = 22; } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static long elapsedRealtime() { return 0L; } public static void sleep(long ms) {} }",
            "android/util/Log.java": "package android.util; public class Log { public static int i(String t, String m) { return 0; } public static int w(String t, String m) { return 0; } public static int w(String t, String m, Throwable e) { return 0; } }",
            "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 0L; } public static void observeServerTime(Context c, long a, long b, long d) {} }",
            "com/supertws/dubokutv/FamilyIdentity.java": "package com.supertws.dubokutv; import android.content.Context; import java.util.*; public final class FamilyIdentity { public static FamilyIdentity get(Context c) { return null; } public void ensure() {} public String familyId() { return \"\"; } public String familySecret() { return \"\"; } public String deviceId() { return \"\"; } public Set<String> peers() { return Collections.emptySet(); } public boolean isCloudSyncEnabled() { return false; } }",
            "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class LanSyncManager { public static Context getAppContext() { return null; } public static boolean mergeCloudSnapshot(JSONObject o, String p) { return false; } public static void syncLanClock() {} }",
            "com/supertws/dubokutv/ProgressSnapshot.java": "package com.supertws.dubokutv; import org.json.*; public final class ProgressSnapshot { public final String familyId=\"\", deviceId=\"\"; public ProgressSnapshot(String f, String d, long t, JSONArray r) {} public JSONObject toJson() { return new JSONObject(); } public static boolean valid(JSONObject o) { return true; } public static String normalizeUrl(String u) { return u; } }",
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static Object get(Context c, String n, String d, long m, String dev) { return null; } public static JSONObject toJson(Object v) { return new JSONObject(); } }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static Object get(SQLiteDatabase db,String n,String d,long m,String dev){return null;} }",
            "com/supertws/dubokutv/BoundedReadHarness.java": """
                package com.supertws.dubokutv;
                import java.io.*;
                import java.lang.reflect.*;
                import java.util.Arrays;

                public final class BoundedReadHarness {
                    static final class TrackingInputStream extends ByteArrayInputStream {
                        boolean closed;
                        TrackingInputStream(byte[] data) { super(data); }
                        @Override public void close() throws IOException { closed = true; super.close(); }
                    }

                    public static void main(String[] args) throws Exception {
                        Method read = CloudSyncClient.class.getDeclaredMethod("read", InputStream.class);
                        read.setAccessible(true);

                        // Valid 128KB payload succeeds and closes stream
                        byte[] okBytes = new byte[128 * 1024];
                        Arrays.fill(okBytes, (byte) 'x');
                        TrackingInputStream okIn = new TrackingInputStream(okBytes);
                        String out = (String) read.invoke(null, okIn);
                        if (out.length() != okBytes.length || !okIn.closed) {
                            throw new AssertionError("Expected 128KB read to succeed and close stream");
                        }

                        // Oversized 300KB payload throws IOException and still closes stream
                        byte[] bigBytes = new byte[300 * 1024];
                        Arrays.fill(bigBytes, (byte) 'a');
                        TrackingInputStream bigIn = new TrackingInputStream(bigBytes);
                        try {
                            read.invoke(null, bigIn);
                            throw new AssertionError("Expected IOException for oversized response");
                        } catch (InvocationTargetException e) {
                            if (!(e.getCause() instanceof IOException)) {
                                throw new AssertionError("Expected IOException cause, got: " + e.getCause());
                            }
                        }
                        if (!bigIn.closed) throw new AssertionError("Oversized read did not close stream in finally!");
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["CloudSyncClient.java", "CloudSyncGate.java"], stubs, "com.supertws.dubokutv.BoundedReadHarness")
        smali = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
        self.assertIn("response_too_large", smali)

    def test_05_09_family_sync_panel_reattach_stale_refresh_and_focus_null_guard_in_jvm(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/content/Context.java": "package android.content; import android.content.res.Resources; public class Context { public Context getApplicationContext() { return this; } public Resources getResources() { return new Resources(); } public String getPackageName() { return \"pkg\"; } }",
            "android/content/ContextWrapper.java": "package android.content; public class ContextWrapper extends Context { public Context getBaseContext() { return this; } }",
            "android/content/res/Resources.java": "package android.content.res; public class Resources { public int getIdentifier(String n, String t, String p) { return 1; } public ColorStateList getColorStateList(int i) { return new ColorStateList(); } }",
            "android/content/res/ColorStateList.java": "package android.content.res; public class ColorStateList {}",
            "android/app/Activity.java": "package android.app; import android.content.Context; public class Activity extends Context { public void runOnUiThread(Runnable r) { r.run(); } }",
            "android/graphics/Color.java": "package android.graphics; public class Color { public static final int TRANSPARENT=0, WHITE=-1, BLACK=-16777216; }",
            "android/graphics/Rect.java": "package android.graphics; public class Rect {}",
            "android/graphics/Typeface.java": "package android.graphics; public class Typeface { public static final Typeface DEFAULT = new Typeface(); public static final int BOLD = 1; }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean postDelayed(Runnable r, long d) { return true; } public void removeCallbacksAndMessages(Object t) {} }",
            "android/text/TextUtils.java": "package android.text; public class TextUtils { public enum TruncateAt { END } }",
            "android/view/Gravity.java": "package android.view; public class Gravity { public static final int CENTER_VERTICAL = 16; }",
            "android/view/KeyEvent.java": "package android.view; public class KeyEvent { public static final int ACTION_DOWN=0, KEYCODE_BACK=4; public int getAction(){return 0;} public int getKeyCode(){return 0;} }",
            "android/view/View.java": """
                package android.view;
                import android.content.Context;
                import android.graphics.Rect;
                public class View {
                    public interface OnClickListener { void onClick(View v); }
                    public interface OnFocusChangeListener { void onFocusChange(View v, boolean focused); }
                    public View(Context c) {}
                    public void setFocusable(boolean f) {}
                    public void setFocusableInTouchMode(boolean f) {}
                    public void setClickable(boolean c) {}
                    public void setEnabled(boolean e) {}
                    public void setBackgroundColor(int c) {}
                    public void setBackgroundResource(int r) {}
                    public void setPadding(int l, int t, int r, int b) {}
                    public void setMinimumHeight(int h) {}
                    public void setOnClickListener(OnClickListener l) {}
                    public void setOnFocusChangeListener(OnFocusChangeListener l) {}
                    public boolean requestFocus() { return true; }
                    public boolean requestFocus(int d, Rect r) { return true; }
                    public void scrollTo(int x, int y) {}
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
            "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; public final class CloudSyncClient { public static final String BASE_URL = \"https://example.invalid\"; public static void initialize(Context c) {} public static void cancelPendingCloudSync() {} public static void fetchOnHistory(Context c) {} }",
            "com/supertws/dubokutv/FamilyIdentity.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyIdentity { private static final FamilyIdentity INST = new FamilyIdentity(); public static FamilyIdentity get(Context c) { return INST; } public String familyId() { return \"00000000-0000-0000-0000-000000000001\"; } public String familySecret() { return \"sec\"; } public boolean isCloudSyncEnabled() { return true; } public boolean isLanSyncEnabled() { return true; } public void setCloudSyncEnabled(boolean e) {} public void setLanSyncEnabled(boolean e) {} public void enableSyncDefaultsIfUnset(Context c) {} public void adoptSignedInFamily(String f, String s) {} }",
            "com/supertws/dubokutv/FamilyAuthClient.java": """
                package com.supertws.dubokutv;
                import org.json.*;
                import java.util.concurrent.*;
                public final class FamilyAuthClient {
                    public static volatile int accountsCalls;
                    public static volatile CountDownLatch firstEnter;
                    public static volatile CountDownLatch firstRelease;
                    public static volatile String nextName = "Alice";
                    public static JSONObject create(String f, String s) { return new JSONObject().put("sessionId", "s1").put("pollSecret", "p1"); }
                    public static String qrImageDataUri(String id) { return "data:image/svg+xml;base64,QQ=="; }
                    public static JSONObject status(String id, String p) { return new JSONObject().put("status", "pending"); }
                    public static void cancel(String id, String p) {}
                    public static JSONObject claimFamily(String id, String t) { return new JSONObject(); }
                    public static JSONObject accounts(String f, String s) throws Exception {
                        int n = ++accountsCalls;
                        if (n == 1 && firstEnter != null) {
                            firstEnter.countDown();
                            firstRelease.await(3, TimeUnit.SECONDS);
                            return new JSONObject().put("accounts", new JSONArray()
                                    .put(new JSONObject().put("provider", "google").put("displayName", "StaleOld")));
                        }
                        return new JSONObject().put("accounts", new JSONArray()
                                .put(new JSONObject().put("provider", "github").put("displayName", nextName)));
                    }
                }
            """,
            "com/supertws/dubokutv/PanelRound2Harness.java": """
                package com.supertws.dubokutv;
                import android.app.Activity;
                import android.graphics.Rect;
                import java.lang.reflect.*;
                import java.util.concurrent.*;

                public final class PanelRound2Harness {
                    static void waitUntil(Callable<Boolean> c, String msg) throws Exception {
                        long end = System.currentTimeMillis() + 3000L;
                        while (System.currentTimeMillis() < end) {
                            if (c.call()) return;
                            Thread.sleep(15L);
                        }
                        throw new AssertionError("Timed out: " + msg);
                    }

                    public static void main(String[] args) throws Exception {
                        try {
                        Activity act = new Activity();
                        FamilyAuthClient.firstEnter = new CountDownLatch(1);
                        FamilyAuthClient.firstRelease = new CountDownLatch(1);
                        FamilyAuthClient.nextName = "FreshBob";
                        FamilySyncPanel panel = new FamilySyncPanel(act);

                        Field linkedNameF = FamilySyncPanel.class.getDeclaredField("linkedDisplayName");
                        Field accountLinkedF = FamilySyncPanel.class.getDeclaredField("accountLinked");
                        Field cloudToggleF = FamilySyncPanel.class.getDeclaredField("cloudSyncToggle");
                        Field workF = FamilySyncPanel.class.getDeclaredField("work");
                        linkedNameF.setAccessible(true);
                        accountLinkedF.setAccessible(true);
                        cloudToggleF.setAccessible(true);
                        workF.setAccessible(true);

                        Method refresh = FamilySyncPanel.class.getDeclaredMethod("refreshLinkedProviders");
                        Method detach = FamilySyncPanel.class.getDeclaredMethod("onDetachedFromWindow");
                        Method attach = FamilySyncPanel.class.getDeclaredMethod("onAttachedToWindow");
                        Method focus = FamilySyncPanel.class.getDeclaredMethod("onRequestFocusInDescendants", int.class, Rect.class);
                        refresh.setAccessible(true); detach.setAccessible(true); attach.setAccessible(true); focus.setAccessible(true);

                        // Item 9a: Stale refresh response must NOT overwrite newer generation
                        if (!FamilyAuthClient.firstEnter.await(2, TimeUnit.SECONDS)) throw new AssertionError("First refresh never started");
                        // Trigger a second refresh (bumps providerRefreshGeneration) before first finishes
                        refresh.invoke(panel);
                        FamilyAuthClient.firstRelease.countDown();
                        waitUntil(() -> "FreshBob".equals(linkedNameF.get(panel)), "second refresh applied");
                        Thread.sleep(100L);
                        if (!"FreshBob".equals(linkedNameF.get(panel))) {
                            throw new AssertionError("Stale refresh overwrote newer state: " + linkedNameF.get(panel));
                        }

                        // Item 9b: onRequestFocusInDescendants null-guards cloudSyncToggle when accountLinked=true
                        accountLinkedF.setBoolean(panel, true);
                        cloudToggleF.set(panel, null);
                        focus.invoke(panel, 0, null); // must NOT throw NPE

                        // Item 5: Detach shuts down executor & nulls it, reattach recreates executor and refreshes!
                        detach.invoke(panel);
                        if (workF.get(panel) != null) throw new AssertionError("onDetachedFromWindow leaked executor reference");
                        // Submitting work while detached must not recreate executor
                        refresh.invoke(panel);
                        if (workF.get(panel) != null) throw new AssertionError("submitWork while detached spawned executor!");

                        // Reattach!
                        FamilyAuthClient.nextName = "ReattachedCarol";
                        attach.invoke(panel);
                        waitUntil(() -> "ReattachedCarol".equals(linkedNameF.get(panel)), "reattached panel executor works");
                        if (workF.get(panel) == null) throw new AssertionError("Expected lazily recreated executor after reattach");

                        detach.invoke(panel);
                        System.exit(0);
                        } catch (Throwable t) {
                            t.printStackTrace();
                            System.exit(1);
                        }
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["FamilySyncPanel.java"], stubs, "com.supertws.dubokutv.PanelRound2Harness")

    def test_06_build_script_overlays_all_patch_res_files(self):
        build_sh = (PATCH / "build_universal_apks.sh").read_text()
        for res_file in sorted((PATCH / "res").rglob("*")):
            if res_file.is_file():
                rel = res_file.relative_to(PATCH).as_posix()
                self.assertIn(rel, build_sh, f"build_universal_apks.sh missing overlay for {rel}")

    def test_08_progress_sync_job_service_stop_and_schedule_race_in_jvm(self):
        stubs = {
            "android/content/Context.java": "package android.content; public class Context { public static final String JOB_SCHEDULER_SERVICE = \"jobscheduler\"; public Object jobScheduler; public Context getApplicationContext() { return this; } public Object getSystemService(String n) { return JOB_SCHEDULER_SERVICE.equals(n) ? jobScheduler : null; } }",
            "android/content/ComponentName.java": "package android.content; public class ComponentName { public ComponentName(Context c, Class<?> cls) {} }",
            "android/app/job/JobParameters.java": "package android.app.job; public class JobParameters {}",
            "android/app/job/JobInfo.java": "package android.app.job; import android.content.ComponentName; public class JobInfo { public static final int NETWORK_TYPE_ANY=1, BACKOFF_POLICY_EXPONENTIAL=1; public static class Builder { public Builder(int i, ComponentName c){} public Builder setRequiredNetworkType(int t){return this;} public Builder setPersisted(boolean p){return this;} public Builder setMinimumLatency(long m){return this;} public Builder setBackoffCriteria(long m,int p){return this;} public JobInfo build(){return new JobInfo();} } }",
            "android/app/job/JobScheduler.java": "package android.app.job; public class JobScheduler { public static final int RESULT_SUCCESS=1; public Runnable onScheduleHook; public int count; public int schedule(JobInfo i) { count++; if (onScheduleHook != null) onScheduleHook.run(); return RESULT_SUCCESS; } }",
            "android/app/job/JobService.java": "package android.app.job; import android.content.Context; public abstract class JobService extends Context { public abstract boolean onStartJob(JobParameters p); public abstract boolean onStopJob(JobParameters p); public void jobFinished(JobParameters p, boolean r) {} }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static long elapsedRealtime() { return 0L; } public static void sleep(long ms) {} }",
            "android/util/Log.java": "package android.util; public class Log { public static int i(String t, String m){return 0;} public static int w(String t, String m){return 0;} }",
            "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; public final class CloudSyncClient { public static volatile boolean dirty; public static void onNetworkAvailable(Context c) {} public static boolean needsPersistentSync(Context c) { return dirty; } }",
            "com/supertws/dubokutv/JobRaceHarness.java": """
                package com.supertws.dubokutv;
                import android.app.job.*;
                import java.lang.reflect.Field;

                public final class JobRaceHarness {
                    public static void main(String[] args) throws Exception {
                        Field runningF = ProgressSyncJobService.class.getDeclaredField("running");
                        Field rescheduleF = ProgressSyncJobService.class.getDeclaredField("reschedule");
                        Field genF = ProgressSyncJobService.class.getDeclaredField("activeGeneration");
                        runningF.setAccessible(true); rescheduleF.setAccessible(true); genF.setAccessible(true);

                        ProgressSyncJobService svc = new ProgressSyncJobService();
                        JobScheduler sched = new JobScheduler();
                        svc.jobScheduler = sched;

                        // 1. onStopJob returns false when clean and reschedule==false (no spurious reschedule)
                        runningF.setBoolean(null, true);
                        rescheduleF.setBoolean(null, false);
                        CloudSyncClient.dirty = false;
                        if (svc.onStopJob(new JobParameters())) {
                            throw new AssertionError("onStopJob must return false when clean and reschedule==false");
                        }

                        // 2. onStopJob returns true when dirty even if reschedule==false
                        runningF.setBoolean(null, true);
                        rescheduleF.setBoolean(null, false);
                        CloudSyncClient.dirty = true;
                        if (!svc.onStopJob(new JobParameters())) {
                            throw new AssertionError("onStopJob must return true when needsPersistentSync is true");
                        }

                        // 3. Concurrent job start during scheduler.schedule() sets reschedule=true via generation check
                        runningF.setBoolean(null, false);
                        rescheduleF.setBoolean(null, false);
                        CloudSyncClient.dirty = false;
                        sched.onScheduleHook = () -> {
                            try {
                                genF.setLong(null, genF.getLong(null) + 1L);
                                runningF.setBoolean(null, true);
                            } catch (Exception e) { throw new RuntimeException(e); }
                        };
                        ProgressSyncJobService.schedule(svc);
                        if (!rescheduleF.getBoolean(null)) {
                            throw new AssertionError("Concurrent onStartJob during schedule() failed to set reschedule=true!");
                        }
                    }
                }
            """,
        }
        compile_and_run_jvm(self, ["ProgressSyncJobService.java"], stubs, "com.supertws.dubokutv.JobRaceHarness")

    def test_12_duboku_compat_cache_write_dedupe_cap_and_reader_close_in_jvm(self):
        stubs = {
            "android/content/Context.java": "package android.content; import java.io.File; public class Context { public File filesDir; public File getFilesDir() { return filesDir; } }",
            "android/content/res/Resources.java": "package android.content.res; import android.graphics.drawable.Drawable; public class Resources { public static class Theme {} public Drawable getDrawable(int i){return null;} public Drawable getDrawable(int i, Theme t){return null;} public int getColor(int i){return 0;} public int getColor(int i, Theme t){return 0;} }",
            "android/graphics/Point.java": "package android.graphics; public class Point { public Point(){} public Point(int x,int y){} }",
            "android/graphics/drawable/Drawable.java": "package android.graphics.drawable; public class Drawable {}",
            "android/media/AudioAttributes.java": "package android.media; public class AudioAttributes { public static final int USAGE_MEDIA=1, USAGE_ALARM=4, USAGE_NOTIFICATION_RINGTONE=6, USAGE_NOTIFICATION=5, USAGE_VOICE_COMMUNICATION=2; public int getUsage(){return USAGE_MEDIA;} }",
            "android/media/AudioFormat.java": "package android.media; public class AudioFormat { public static class Builder { public Builder setSampleRate(int r){return this;} public Builder setChannelMask(int m){return this;} public Builder setEncoding(int e){return this;} public AudioFormat build(){return new AudioFormat();} } }",
            "android/media/AudioManager.java": "package android.media; public class AudioManager { public static final int STREAM_MUSIC=3, STREAM_ALARM=4, STREAM_RING=2, STREAM_NOTIFICATION=5, STREAM_VOICE_CALL=0; }",
            "android/media/AudioTrack.java": "package android.media; import java.nio.ByteBuffer; public class AudioTrack { public AudioTrack(int s,int r,int c,int e,int b,int m,int id){} public int write(ByteBuffer b,int s,int m){return 0;} public static class Builder { public Builder setAudioAttributes(AudioAttributes a){return this;} public Builder setAudioFormat(AudioFormat f){return this;} public Builder setTransferMode(int m){return this;} public Builder setBufferSizeInBytes(int b){return this;} public Builder setSessionId(int s){return this;} public AudioTrack build(){return new AudioTrack(0,0,0,0,0,0,0);} } }",
            "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public Network getActiveNetwork(){return null;} }",
            "android/net/Network.java": "package android.net; public class Network {}",
            "android/os/Build.java": "package android.os; public class Build { public static final class VERSION { public static final int SDK_INT = 30; } }",
            "android/util/Log.java": "package android.util; public class Log { public static int e(String t, String m){return 0;} public static int w(String t, String m){return 0;} }",
            "android/view/Display.java": "package android.view; import android.graphics.Point; public class Display { public static class Mode { public int getPhysicalWidth(){return 0;} public int getPhysicalHeight(){return 0;} } public Mode getMode(){return new Mode();} public void getRealSize(Point p){} }",
            "okhttp3/i.java": "package okhttp3; public interface i extends Cloneable {}",
            "okhttp3/l0.java": "package okhttp3; public abstract class l0 implements java.io.Closeable { public void close(){} }",
            "okhttp3/s.java": "package okhttp3; public final class s { public final String a(String n){return null;} }",
            "okhttp3/i0.java": "package okhttp3; public final class i0 implements java.io.Closeable { public int d; public s g; public l0 i; public final boolean i(){return false;} public final void close(){} public static String g(String n, i0 r){return null;} }",
            "okhttp3/b0.java": "package okhttp3; public final class b0 { public final void f(String s){} public final c0 b(){return null;} }",
            "okhttp3/c0.java": "package okhttp3; public final class c0 { public final b0 b(){return null;} }",
            "okhttp3/internal/connection/i.java": "package okhttp3.internal.connection; public final class i implements okhttp3.i {}",
            "okhttp3/z.java": "package okhttp3; public final class z implements Cloneable { public final okhttp3.internal.connection.i a(c0 c){return null;} }",
            "com/google/firebase/perf/network/FirebasePerfOkHttpClient.java": "package com.google.firebase.perf.network; public class FirebasePerfOkHttpClient { public static okhttp3.i0 execute(okhttp3.i i) throws java.io.IOException { return null; } }",
            "com/supertws/dubokutv/CompatCacheHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.io.*;
                import java.lang.reflect.Field;
                import java.nio.file.Files;
                import java.util.Properties;

                public final class CompatCacheHarness {
                    public static void main(String[] args) throws Exception {
                        File tmpDir = Files.createTempDirectory("compat-cache").toFile();
                        Context ctx = new Context();
                        ctx.filesDir = tmpDir;
                        DubokuCompat.init(ctx);
                        File cacheFile = new File(tmpDir, "duboku_net_cache.properties");

                        // 1. Built-in proxy host must not trigger a disk write
                        DubokuCompat.markProxyHost("img.iyf.tv");
                        if (cacheFile.exists()) throw new AssertionError("Built-in proxy host wrote cache file!");

                        // 2. First mark writes cache; repeat mark does NOT rewrite file
                        DubokuCompat.markProxyHost("cdn.example.net");
                        if (!cacheFile.exists()) throw new AssertionError("Expected cache file to be created");
                        if (!cacheFile.setLastModified(1_000_000_000L)) throw new AssertionError("setLastModified failed");
                        DubokuCompat.markProxyHost("CDN.EXAMPLE.NET");
                        if (cacheFile.lastModified() != 1_000_000_000L) {
                            throw new AssertionError("Repeat markProxyHost amplified disk writes!");
                        }

                        // 3. Writing >64 distinct hosts caps cache size at 64 during writes
                        Field propsF = DubokuCompat.class.getDeclaredField("sCacheProps");
                        propsF.setAccessible(true);
                        Properties props = (Properties) propsF.get(null);
                        for (int i = 0; i < 80; i++) {
                            DubokuCompat.markProxyHost("h" + i + ".cdn.org");
                        }
                        if (props.size() > 64) {
                            throw new AssertionError("Cache exceeded 64 cap during writes: " + props.size());
                        }
                        if (!DubokuCompat.isProxyHost("h79.cdn.org")) {
                            throw new AssertionError("Newest marked host was evicted!");
                        }
                    }
                }
            """,
        }
        compile_and_run_jvm(self, ["shim/DubokuCompat.java"], stubs, "com.supertws.dubokutv.CompatCacheHarness")
        java = (PATCH / "shim/DubokuCompat.java").read_text()
        http_dns = java.split("private static InetAddress[] queryHttpDns(", 1)[1].split("private static byte[] parseIpv4Bytes(", 1)[0]
        self.assertIn("finally {", http_dns)
        self.assertIn("reader.close()", http_dns)


if __name__ == "__main__":
    unittest.main()
