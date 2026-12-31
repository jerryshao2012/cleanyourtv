from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

PATCH = Path(__file__).resolve().parents[1]


def compile_and_run_jvm(test_case, real_sources, stubs, main_class, timeout=30, check_classes=None):
    if not shutil.which("javac") or not shutil.which("java"):
        test_case.skipTest("JDK not available")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        src_files = [str(PATCH / name) for name in real_sources]
        for rel, content in stubs.items():
            target = root / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(content)
            src_files.append(str(target))
        out = root / "out"
        out.mkdir()
        compile_res = subprocess.run(
            ["javac", "-source", "8", "-target", "8", "-d", str(out)] + src_files,
            capture_output=True, text=True,
        )
        test_case.assertEqual(compile_res.returncode, 0, f"javac failed:\n{compile_res.stderr}")
        if check_classes:
            check_classes(out)
        run_res = subprocess.run(
            ["java", "-ea", "-cp", str(out), main_class],
            capture_output=True, text=True, timeout=timeout,
        )
        test_case.assertEqual(
            run_res.returncode, 0,
            f"JVM test {main_class} failed:\nSTDOUT:\n{run_res.stdout}\nSTDERR:\n{run_res.stderr}",
        )


JSON_STUBS = {
    "org/json/JSONException.java": """
        package org.json;
        public class JSONException extends Exception {
            public JSONException(String msg) { super(msg); }
        }
    """,
    "org/json/JSONArray.java": """
        package org.json;
        import java.util.*;
        public class JSONArray {
            private final List<Object> items = new ArrayList<>();
            public JSONArray() {}
            public JSONArray(String raw) {
                String s = raw == null ? "" : raw.trim();
                if (s.startsWith("[") && s.endsWith("]")) {
                    s = s.substring(1, s.length() - 1).trim();
                    if (!s.isEmpty()) for (String part : s.split(",")) {
                        part = part.trim();
                        if (part.startsWith("\\"") && part.endsWith("\\"")) part = part.substring(1, part.length() - 1);
                        items.add(part);
                    }
                }
            }
            public int length() { return items.size(); }
            public String optString(int i, String d) { return i < items.size() && items.get(i) != null ? String.valueOf(items.get(i)) : d; }
            public JSONObject optJSONObject(int i) { Object v = i < items.size() ? items.get(i) : null; return v instanceof JSONObject ? (JSONObject) v : null; }
            public JSONObject getJSONObject(int i) { return (JSONObject) items.get(i); }
            public JSONArray put(Object v) { items.add(v); return this; }
            @Override public String toString() {
                StringBuilder sb = new StringBuilder("[");
                for (int i = 0; i < items.size(); i++) {
                    if (i > 0) sb.append(",");
                    Object v = items.get(i);
                    if (v instanceof JSONObject || v instanceof JSONArray || v instanceof Number || v instanceof Boolean) sb.append(v);
                    else sb.append("\\"").append(v).append("\\"");
                }
                return sb.append("]").toString();
            }
        }
    """,
    "org/json/JSONObject.java": """
        package org.json;
        import java.util.*;
        public class JSONObject {
            private final Map<String, Object> map = new LinkedHashMap<>();
            public JSONObject() {}
            public JSONObject(String raw) throws JSONException {
                if (raw == null) throw new JSONException("null");
                String s = raw.trim();
                if (!s.startsWith("{") || !s.endsWith("}")) throw new JSONException("not an object: " + s);
                s = s.substring(1, s.length() - 1).trim();
                if (s.isEmpty()) return;
                int i = 0;
                while (i < s.length()) {
                    while (i < s.length() && (s.charAt(i) == ' ' || s.charAt(i) == ',')) i++;
                    if (i >= s.length()) break;
                    if (s.charAt(i) != '"') throw new JSONException("expected quote");
                    int kEnd = s.indexOf('"', i + 1);
                    if (kEnd < 0) throw new JSONException("unterminated key");
                    String key = s.substring(i + 1, kEnd);
                    int colon = s.indexOf(':', kEnd);
                    if (colon < 0) throw new JSONException("missing colon");
                    i = colon + 1;
                    while (i < s.length() && s.charAt(i) == ' ') i++;
                    if (i < s.length() && s.charAt(i) == '"') {
                        int vEnd = i + 1;
                        StringBuilder val = new StringBuilder();
                        while (vEnd < s.length() && s.charAt(vEnd) != '"') {
                            if (s.charAt(vEnd) == '\\\\' && vEnd + 1 < s.length()) {
                                val.append(s.charAt(vEnd + 1));
                                vEnd += 2;
                            } else {
                                val.append(s.charAt(vEnd));
                                vEnd++;
                            }
                        }
                        if (vEnd >= s.length()) throw new JSONException("unterminated value");
                        map.put(key, val.toString());
                        i = vEnd + 1;
                    } else if (i < s.length() && s.charAt(i) == '[') {
                        int vEnd = s.indexOf(']', i + 1);
                        map.put(key, new JSONArray(s.substring(i, vEnd + 1)));
                        i = vEnd + 1;
                    } else {
                        int vEnd = i;
                        while (vEnd < s.length() && s.charAt(vEnd) != ',' && s.charAt(vEnd) != '}') vEnd++;
                        String tok = s.substring(i, vEnd).trim();
                        if ("true".equals(tok) || "false".equals(tok)) map.put(key, Boolean.valueOf(tok));
                        else {
                            try { map.put(key, Long.valueOf(tok)); } catch (Exception e) { map.put(key, tok); }
                        }
                        i = vEnd;
                    }
                }
            }
            public JSONObject put(String k, Object v) { map.put(k, v); return this; }
            public String optString(String k) { return optString(k, ""); }
            public String optString(String k, String d) { Object v = map.get(k); return v == null ? d : String.valueOf(v); }
            public long optLong(String k, long d) { Object v = map.get(k); return v instanceof Number ? ((Number) v).longValue() : d; }
            public boolean optBoolean(String k, boolean d) { Object v = map.get(k); return v instanceof Boolean ? (Boolean) v : d; }
            public JSONArray optJSONArray(String k) { Object v = map.get(k); return v instanceof JSONArray ? (JSONArray) v : null; }
            public JSONObject optJSONObject(String k) { Object v = map.get(k); return v instanceof JSONObject ? (JSONObject) v : null; }
            @Override public String toString() {
                StringBuilder sb = new StringBuilder("{");
                boolean first = true;
                for (Map.Entry<String, Object> e : map.entrySet()) {
                    if (!first) sb.append(",");
                    first = false;
                    sb.append("\\"").append(e.getKey()).append("\\":");
                    Object v = e.getValue();
                    if (v instanceof JSONObject || v instanceof JSONArray || v instanceof Number || v instanceof Boolean) sb.append(v);
                    else sb.append("\\"").append(v).append("\\"");
                }
                return sb.append("}").toString();
            }
        }
    """,
    "android/util/Base64.java": """
        package android.util;
        public class Base64 {
            public static final int URL_SAFE = 8, NO_WRAP = 2, NO_PADDING = 1;
            public static String encodeToString(byte[] b, int f) { return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(b); }
            public static byte[] decode(String s, int f) { return java.util.Base64.getUrlDecoder().decode(s); }
        }
    """,
    "android/util/Log.java": """
        package android.util;
        public class Log {
            public static int d(String t, String m) { return 0; }
            public static int i(String t, String m) { return 0; }
            public static int w(String t, String m) { return 0; }
            public static int w(String t, String m, Throwable e) { return 0; }
            public static int e(String t, String m) { return 0; }
            public static int e(String t, String m, Throwable e) { return 0; }
        }
    """,
}


class DubokuAuditFixesTest(unittest.TestCase):
    def check_lan_abi(self, out):
        from test_smali_invoke_abi import _parse_jvm_class_bytes, parse_smali_declaration

        name = "com/supertws/dubokutv/LanSyncManager"
        java = _parse_jvm_class_bytes((out / (name + ".class")).read_bytes())
        smali = parse_smali_declaration((PATCH / "smali_classes3" / (name + ".smali")).read_text())
        self.assertEqual(java.descriptor, smali.descriptor)
        for kind in ("static_methods", "instance_methods", "static_fields", "instance_fields"):
            # javac and D8 generate different synthetic accessors and lambdas.
            def declared(info):
                return {sig for sig in getattr(info, kind) if not sig[0].startswith(("access$", "lambda$", "$"))}
            self.assertEqual(declared(java), declared(smali), kind)

    def test_item3_udp_send_isolates_global_interface_and_per_port_failures(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/app/Activity.java": "package android.app; public class Activity extends android.content.Context {}",
            "android/content/ContentValues.java": "package android.content; public class ContentValues { public void put(String k, String v) {} public void put(String k, Long v) {} }",
            "android/content/Context.java": """
                package android.content;
                import android.database.sqlite.SQLiteDatabase;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    public static final String CONNECTIVITY_SERVICE = "connectivity";
                    public final SharedPreferences prefs = new SharedPreferences();
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
                    public Object getSystemService(String n) { return null; }
                    public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return null; }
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
                    public Editor edit() { return new Editor(); }
                    public class Editor {
                        private final Map<String, Object> puts = new HashMap<>();
                        private final Set<String> removes = new HashSet<>();
                        public Editor putString(String k, String v) { puts.put(k, v); return this; }
                        public Editor putBoolean(String k, boolean v) { puts.put(k, v); return this; }
                        public Editor putLong(String k, long v) { puts.put(k, v); return this; }
                        public Editor remove(String k) { removes.add(k); return this; }
                        public void apply() { synchronized (SharedPreferences.this) { for (String r : removes) data.remove(r); data.putAll(puts); } }
                    }
                }
            """,
            "android/database/Cursor.java": "package android.database; public interface Cursor { boolean moveToFirst(); boolean moveToNext(); String getString(int i); long getLong(int i); void close(); }",
            "android/database/sqlite/SQLiteDatabase.java": "package android.database.sqlite; import android.content.ContentValues; import android.database.Cursor; public class SQLiteDatabase { public static final int CONFLICT_ABORT = 2; public static final int CONFLICT_REPLACE = 5; public void beginTransaction() {} public void setTransactionSuccessful() {} public void endTransaction() {} public void execSQL(String s, Object[] a) {} public void close() {} public Cursor rawQuery(String s, String[] a) { return null; } public int update(String t, ContentValues cv, String w, String[] a) { return 0; } public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int c) { return 0; } public long insertWithOnConflict(String t, String n, ContentValues cv, int c) { return 0L; } }",
            "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public static class NetworkCallback { public void onAvailable(Network n) {} } public void registerNetworkCallback(NetworkRequest r, NetworkCallback c) {} }",
            "android/net/Network.java": "package android.net; public class Network {}",
            "android/net/NetworkRequest.java": "package android.net; public class NetworkRequest { public static class Builder { public Builder addCapability(int c) { return this; } public NetworkRequest build() { return new NetworkRequest(); } } }",
            "android/os/Build.java": "package android.os; public class Build { public static final String MODEL = \"T\", SERIAL = \"1\"; public static final class VERSION { public static final int SDK_INT = 22; } }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean post(Runnable r) { r.run(); return true; } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static long elapsedRealtime() { return 1000L; } }",
            "android/widget/Toast.java": "package android.widget; import android.content.Context; public class Toast { public static final int LENGTH_SHORT = 0; public static Toast makeText(Context c, CharSequence s, int d) { return new Toast(); } public void show() {} }",
            "pa/c.java": "package pa; public class c { public String a,b,c,h,i,j; public long d,e,f,g; public c(String a,String b,String c,long d,long e,long f,long g,String h,String i,String j){} }",
            "qa/f0.java": "package qa; import java.util.List; public class f0 { public String b, c, k; public List n; }",
            "qa/p.java": "package qa; public class p { public String b, f; }",
            "qa/s.java": "package qa; public class s { public String a, b; }",
            "rb/k.java": "package rb; public interface k { Object invoke(Object a); }",
            "androidx/compose/foundation/layout/s0.java": "package androidx.compose.foundation.layout; public abstract class s0 { public boolean m() { return false; } public void s(int a, long b) {} }",
            "androidx/media3/exoplayer/h0.java": "package androidx.media3.exoplayer; public class h0 extends androidx.compose.foundation.layout.s0 { public long M() { return 0L; } public long R() { return 0L; } public int T() { return 0; } }",
            "kotlinx/coroutines/flow/r2.java": "package kotlinx.coroutines.flow; public class r2 { private Object val; public r2() {} public r2(Object v) { this.val = v; } public Object getValue() { return val; } public void j(Object v) { this.val = v; } }",
            "kotlinx/coroutines/flow/j.java": "package kotlinx.coroutines.flow; public final class j { public static r2 b(Object init) { return new r2(init); } }",
            "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; public final class CloudSyncClient { public static void initialize(Context c) {} public static void cancelPendingCloudSync() {} public static void fetchKnownPeers(Context c) {} public static void fetchOnStartup(Context c) {} public static void fetchOnResume(Context c) {} public static void fetchOnHistory(Context c) {} public static void markCloudDirty(Context c) {} public static long markCloudDirtyRevision(Context c) { return 1L; } public static void acknowledgeDirtyRevision(Context c, long r) {} public static void markPauseUrgent() {} public static void onActivityPause() {} public static void onCommittedSave() {} public static void onCommittedSave(boolean i) {} public static void onNetworkAvailable(Context c) {} public static boolean registerFamily(String f, String s) { return true; } }",
            "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 1L; } public static long uncertainty(Context c) { return 1L; } public static boolean isTrusted(Context c) { return true; } public static void observeLanTime(Context c, String p, long a, long b, long cc, long d, long u, boolean t) {} }",
            "com/supertws/dubokutv/PlaybackSaveGuard.java": "package com.supertws.dubokutv; import android.content.Context; public enum PlaybackSaveGuard { INSTANCE; public void initialize(Context c) {} public void onUserPlay(String n) {} public void committed(String n, String e, long p) {} public boolean shouldSkip(String n, String e, long p, boolean pl) { return false; } public void block(String n,long m){remoteUpdated(n,m);} public void persistBlock(){} public void remoteUpdated(String n, long m) {} public boolean isNewPlaybackEvent(String n, String e) { return false; } public boolean blocksFlush(String n) { return false; } public boolean committedIfCurrent(String n, String e, long p, long m) { return true; } }",
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static SyncVersion fromJson(JSONObject o) { return null; } public static SyncVersion get(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0, dev); } public static SyncVersion localCommit(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 1, dev); } public static JSONObject toJson(SyncVersion v) { return new JSONObject(); } public static void rememberRemote(Context c, String n, String d, SyncVersion v, String dev) {} }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static SyncVersion get(SQLiteDatabase db,String n,String d,long m,String dev){return new SyncVersion(m,0,dev);} public static void rememberRemote(SQLiteDatabase db,String n,String d,SyncVersion v,long m){} }",
            "com/supertws/dubokutv/UdpIsolationHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.io.IOException;
                import java.lang.reflect.Method;
                import java.net.*;
                import java.util.*;

                public final class UdpIsolationHarness {
                    static volatile Set<String> failTargets = new HashSet<>();
                    static final List<String> attempts = Collections.synchronizedList(new ArrayList<>());

                    public static void main(String[] args) throws Exception {
                        DatagramSocket.setDatagramSocketImplFactory(() -> new DatagramSocketImpl() {
                            @Override protected void create() {}
                            @Override protected void bind(int lport, InetAddress laddr) {}
                            @Override protected void send(DatagramPacket p) throws IOException {
                                String key = p.getAddress().getHostAddress() + ":" + p.getPort();
                                attempts.add(key);
                                if (failTargets.contains(key) || failTargets.contains(p.getAddress().getHostAddress()) || failTargets.contains("*")) {
                                    throw new NoRouteToHostException("simulated failure for " + key);
                                }
                            }
                            @Override protected int peek(InetAddress i) { return 0; }
                            @Override protected int peekData(DatagramPacket p) { return 0; }
                            @Override protected void receive(DatagramPacket p) {}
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
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        LanSyncManager.getInstance(ctx);
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();

                        Method send = LanSyncManager.class.getDeclaredMethod("sendUdpPacketResult", String.class, String.class);
                        send.setAccessible(true);

                        // 1. Global broadcast port 9876 fails -> port 9877 still runs and returns true
                        attempts.clear();
                        failTargets = new HashSet<>(Arrays.asList("255.255.255.255:9876"));
                        boolean ok = (Boolean) send.invoke(null, "{}", null);
                        if (!ok) throw new AssertionError("Expected true when global 9876 failed but 9877 succeeded");
                        if (!attempts.contains("255.255.255.255:9877")) throw new AssertionError("Port 9877 was skipped after 9876 failed: " + attempts);

                        // 2. Global broadcast completely fails -> interface loop still executes!
                        attempts.clear();
                        failTargets = new HashSet<>(Arrays.asList("255.255.255.255"));
                        boolean hasIfaceBroadcast = false;
                        Enumeration<NetworkInterface> ifaces = NetworkInterface.getNetworkInterfaces();
                        while (ifaces != null && ifaces.hasMoreElements()) {
                            NetworkInterface iface = ifaces.nextElement();
                            if (iface.isLoopback() || !iface.isUp()) continue;
                            for (InterfaceAddress ia : iface.getInterfaceAddresses()) {
                                if (ia.getBroadcast() != null) hasIfaceBroadcast = true;
                            }
                        }
                        boolean okIface = (Boolean) send.invoke(null, "{}", null);
                        if (hasIfaceBroadcast) {
                            if (!okIface) throw new AssertionError("Expected true via interface broadcast fallback when 255.255.255.255 fails");
                            boolean sawNonGlobal = false;
                            for (String a : attempts) if (!a.startsWith("255.255.255.255:")) sawNonGlobal = true;
                            if (!sawNonGlobal) throw new AssertionError("Interface broadcast fallback never ran: " + attempts);
                        }

                        // 3. Unicast: port 9876 succeeds, port 9877 fails -> still returns true!
                        attempts.clear();
                        failTargets = new HashSet<>(Arrays.asList("127.0.0.1:9877"));
                        if (!(Boolean) send.invoke(null, "{}", "127.0.0.1")) {
                            throw new AssertionError("Second-port failure masked first-port unicast success");
                        }

                        // 4. Unicast: port 9876 fails, port 9877 succeeds -> still returns true!
                        attempts.clear();
                        failTargets = new HashSet<>(Arrays.asList("127.0.0.1:9876"));
                        if (!(Boolean) send.invoke(null, "{}", "127.0.0.1")) {
                            throw new AssertionError("First-port failure prevented second-port unicast send");
                        }

                        // 5. All sends fail -> returns false
                        attempts.clear();
                        failTargets = new HashSet<>(Arrays.asList("*"));
                        if ((Boolean) send.invoke(null, "{}", "127.0.0.1")) {
                            throw new AssertionError("Expected false when every send failed");
                        }
                        System.exit(0);
                    }
                }
            """,
        })
        compile_and_run_jvm(
            self,
            [
                "LanSyncManager.java",
                "FamilyIdentity.java",
                "CloudSnapshotMerger.java",
                "HandoffProgress.java",
                "PlaybackEvent.java",
                "SyncClockMath.java",
                "SyncDecision.java",
                "SyncVersion.java",
            ],
            stubs,
            "com.supertws.dubokutv.UdpIsolationHarness", check_classes=self.check_lan_abi,
        )

    def test_item4_family_identity_losing_offer_does_not_mutate_peers_and_caps_roster(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/content/Context.java": """
                package android.content;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    public final SharedPreferences prefs = new SharedPreferences();
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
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
                    public Editor edit() { return new Editor(); }
                    public class Editor {
                        private final Map<String, Object> puts = new HashMap<>();
                        private final Set<String> removes = new HashSet<>();
                        public Editor putString(String k, String v) { puts.put(k, v); return this; }
                        public Editor putBoolean(String k, boolean v) { puts.put(k, v); return this; }
                        public Editor putLong(String k, long v) { puts.put(k, v); return this; }
                        public Editor remove(String k) { removes.add(k); return this; }
                        public void apply() { synchronized (SharedPreferences.this) { for (String r : removes) data.remove(r); data.putAll(puts); } }
                    }
                }
            """,
            "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; public final class CloudSyncClient { public static int cancels; public static void cancelPendingCloudSync() { cancels++; } public static void fetchOnHistory(Context c) {} }",
            "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; public final class LanSyncManager { public static void onLanSyncSettingChanged(boolean e) {} }",
            "com/supertws/dubokutv/FamilyAdoptHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import org.json.JSONArray;
                import org.json.JSONObject;
                import java.util.*;

                public final class FamilyAdoptHarness {
                    public static void main(String[] args) throws Exception {
                        Context ctx = new Context();
                        FamilyIdentity id = FamilyIdentity.get(ctx);
                        String lowFamily = "10000000-0000-0000-0000-000000000001";
                        String highFamily = "ffffffff-ffff-ffff-ffff-ffffffffffff";
                        String secretA = android.util.Base64.encodeToString(new byte[32], 0);
                        String secretB = android.util.Base64.encodeToString(new byte[]{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32}, 0);
                        id.join(lowFamily, secretA, new JSONArray());
                        CloudSyncClient.cancels = 0;

                        // Losing offer (higher familyId) must return false and NOT mutate peers or family
                        JSONArray rogueDevices = new JSONArray()
                                .put("00000000-0000-0000-0000-000000000011")
                                .put("00000000-0000-0000-0000-000000000012");
                        JSONObject losingOffer = new JSONObject()
                                .put("familyId", highFamily)
                                .put("familySecret", secretB)
                                .put("from", "00000000-0000-0000-0000-000000000099")
                                .put("devices", rogueDevices);
                        if (id.adopt(losingOffer)) throw new AssertionError("Losing offer returned true!");
                        if (!id.peers().isEmpty()) throw new AssertionError("Losing offer mutated peers: " + id.peers());
                        if (!lowFamily.equals(id.familyId())) throw new AssertionError("Losing offer mutated familyId");
                        if (CloudSyncClient.cancels != 0) throw new AssertionError("Losing offer cancelled cloud sync");

                        // Winning/same-family authenticated offer with 100 peers must cap roster at 64
                        JSONArray manyDevices = new JSONArray();
                        for (int i = 1; i <= 100; i++) {
                            manyDevices.put(String.format(Locale.US, "00000000-0000-0000-0000-%012d", i));
                        }
                        String offerNonce = "00000000-0000-0000-0000-000000000777";
                        String offerFrom = "00000000-0000-0000-0000-000000000999";
                        JSONObject bigOffer = new JSONObject()
                                .put("familyId", lowFamily)
                                .put("nonce", offerNonce)
                                .put("from", offerFrom)
                                .put("proof", FamilyIdentity.discoveryProof(secretA, "OFFER", lowFamily, offerFrom, offerNonce))
                                .put("peers", manyDevices);
                        if (!id.adopt(bigOffer)) throw new AssertionError("Same-family offer should succeed");
                        if (id.peers().size() > 64) throw new AssertionError("Peer roster exceeded cap: " + id.peers().size());
                        if (!id.peers().contains("00000000-0000-0000-0000-000000000999")) throw new AssertionError("Sender from missing from roster");

                        // addPeer beyond cap is ignored
                        id.addPeer("00000000-0000-0000-0000-999999999999");
                        if (id.peers().size() > 64) throw new AssertionError("addPeer exceeded cap: " + id.peers().size());
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["FamilyIdentity.java"], stubs, "com.supertws.dubokutv.FamilyAdoptHarness")
        c3 = (PATCH / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali").read_bytes()
        c6 = (PATCH / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali").read_bytes()
        self.assertEqual(c3, c6, "classes3 and classes6 FamilyIdentity.smali must be byte-identical")

    def test_non_china_branch_has_no_image_proxy_or_china_redirect_logic(self):
        self.assertFalse((PATCH / "netlify-img-proxy").exists(), "netlify-img-proxy must live only on hisense-suzhou")
        self.assertFalse((PATCH / "res/xml/network_security_config.xml").exists(), "cleartext network_security_config must live only on hisense-suzhou")
        self.assertFalse((PATCH / "smali/androidx/appcompat/widget/s.smali").exists(), "OkHttp DNS override s.smali must live only on hisense-suzhou")
        self.assertFalse(
            (PATCH / "smali_classes3/com/supertws/dubokutv/presentation/update/UpdateScreenViewModel$checkUpdate$1.smali").exists(),
            "China update suppression must live only on hisense-suzhou",
        )
        self.assertFalse((PATCH / "tests/test_image_dns_fallback.py").exists(), "China DNS/proxy test must live only on hisense-suzhou")
        forbidden = (
            "cleanyourtv-img-proxy",
            "wsrv.nl",
            "weserv.nl",
            "119.29.29.29",
            "executeImageRequest",
            "resolveHost",
            "isChinaEnvironment",
            "rewriteChinaImageUrl",
            "duboku_net_cache.properties",
            "DubokuCompat;->init",
        )
        source_exts = {".java", ".smali", ".py", ".ts", ".js", ".mjs", ".xml", ".toml"}
        offenders = []
        for path in sorted(PATCH.rglob("*")):
            if not path.is_file():
                continue
            rel = path.relative_to(PATCH).as_posix()
            if rel.startswith("tests/") or rel == "build_universal_apks.sh" or path.suffix not in source_exts:
                continue
            text = path.read_text(encoding="utf-8", errors="ignore")
            for token in forbidden:
                if token in text:
                    offenders.append(f"{rel}: {token}")
        self.assertEqual(offenders, [], "Forbidden China image proxy/redirect tokens found:\n" + "\n".join(offenders))

    def test_item7_legacy_family_sync_activity_removed_and_docs_updated(self):
        self.assertFalse((PATCH / "FamilySyncActivity.java").exists())
        self.assertFalse(list((PATCH / "smali_classes4/com/supertws/dubokutv").glob("FamilySyncActivity*.smali")))
        self.assertNotIn("FamilySyncActivity", (PATCH / "AndroidManifest.xml").read_text())
        self.assertIn('rm -f "$SRC/smali_classes3/com/supertws/dubokutv/LanSyncManager"*.smali', (PATCH / "build_universal_apks.sh").read_text())
        self.assertIn('"$SRC/smali_classes4/com/supertws/dubokutv/FamilySyncActivity"*.smali', (PATCH / "build_universal_apks.sh").read_text())
        self.assertIn("smali_classes6/com/supertws/dubokutv/FamilySyncPanel*.smali", (PATCH / "LAN_SYNC_DESIGN.md").read_text())
        r2_doc = (PATCH / "R2_SYNC_IMPLEMENTATION.md").read_text()
        self.assertNotIn("smali_classes5` 实际类", r2_doc)
        self.assertNotIn("保留的非导出旧 Activity", r2_doc)

    def test_item8_family_auth_client_size_cap_and_non_json_error_handling(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/os/Build.java": "package android.os; public final class Build { public static String MODEL = \"TestTV\"; }",
            "com/supertws/dubokutv/CloudSyncClient.java": """
                package com.supertws.dubokutv;
                import java.net.HttpURLConnection;
                public final class CloudSyncClient {
                    public static final String BASE_URL = "https://worker.invalid";
                    public static void configureTls(HttpURLConnection c) {}
                    public static void registerFamilyForAuth(String f, String s) {}
                }
            """,
            "com/supertws/dubokutv/AuthClientHarness.java": """
                package com.supertws.dubokutv;
                import java.io.*;
                import java.net.*;
                import java.nio.charset.StandardCharsets;

                public final class AuthClientHarness {
                    static volatile int nextCode = 200;
                    static volatile byte[] nextBody = "{}".getBytes(StandardCharsets.UTF_8);

                    static final class FakeConn extends HttpURLConnection {
                        FakeConn(URL u) { super(u); }
                        @Override public void disconnect() {}
                        @Override public boolean usingProxy() { return false; }
                        @Override public void connect() {}
                        @Override public OutputStream getOutputStream() { return new ByteArrayOutputStream(); }
                        @Override public int getResponseCode() { return nextCode; }
                        @Override public InputStream getInputStream() { return new ByteArrayInputStream(nextBody); }
                        @Override public InputStream getErrorStream() { return new ByteArrayInputStream(nextBody); }
                    }

                    public static void main(String[] args) throws Exception {
                        URL.setURLStreamHandlerFactory(p -> "https".equals(p) ? new URLStreamHandler() {
                            @Override protected URLConnection openConnection(URL u) { return new FakeConn(u); }
                        } : null);

                        // 1. Non-JSON HTML 502 error falls back cleanly without throwing JSONException
                        nextCode = 502;
                        nextBody = "<html><head><title>502 Bad Gateway</title></head><body>Cloudflare</body></html>".getBytes(StandardCharsets.UTF_8);
                        try {
                            FamilyAuthClient.status("sess", "poll");
                            throw new AssertionError("Expected exception on 502");
                        } catch (IllegalStateException e) {
                            if (!e.getMessage().startsWith("http_502")) {
                                throw new AssertionError("Expected http_502 summary, got: " + e.getMessage());
                            }
                            if (e.getMessage().contains("<html>")) {
                                throw new AssertionError("HTML tags not stripped: " + e.getMessage());
                            }
                        }

                        // 2. JSON worker error code still surfaces cleanly
                        nextCode = 404;
                        nextBody = "{\\"error\\":\\"family_unavailable\\"}".getBytes(StandardCharsets.UTF_8);
                        try {
                            FamilyAuthClient.status("sess", "poll");
                            throw new AssertionError("Expected exception on 404");
                        } catch (IllegalStateException e) {
                            if (!"family_unavailable".equals(e.getMessage())) {
                                throw new AssertionError("Expected family_unavailable, got: " + e.getMessage());
                            }
                        }

                        // 3. Oversized >64KB response body is rejected
                        nextCode = 200;
                        nextBody = new byte[70_000];
                        java.util.Arrays.fill(nextBody, (byte) 'a');
                        try {
                            FamilyAuthClient.status("sess", "poll");
                            throw new AssertionError("Expected response_too_large");
                        } catch (IllegalStateException e) {
                            if (!"response_too_large".equals(e.getMessage())) {
                                throw new AssertionError("Expected response_too_large, got: " + e.getMessage());
                            }
                        }
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["FamilyAuthClient.java"], stubs, "com.supertws.dubokutv.AuthClientHarness")
        smali = (PATCH / "smali_classes6/com/supertws/dubokutv/FamilyAuthClient.smali").read_text()
        self.assertIn("response_too_large", smali)
        self.assertIn("Lorg/json/JSONException;", smali)

    def test_item9_cloud_sync_client_safe_worker_error_body_accepts_all_valid_codes(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
            "android/content/Context.java": "package android.content; import android.database.sqlite.SQLiteDatabase; public class Context { public static final int MODE_PRIVATE = 0; public Context getApplicationContext() { return this; } public SharedPreferences getSharedPreferences(String n, int m) { return null; } public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return null; } public android.content.res.Resources getResources() { return null; } public String getPackageName() { return \"\"; } }",
            "android/content/SharedPreferences.java": "package android.content; public class SharedPreferences { public String getString(String k, String d) { return d; } public boolean getBoolean(String k, boolean d) { return d; } public long getLong(String k, long d) { return d; } public Editor edit() { return new Editor(); } public static class Editor { public Editor putString(String k, String v){return this;} public Editor putBoolean(String k, boolean v){return this;} public Editor putLong(String k, long v){return this;} public Editor remove(String k){return this;} public void apply(){} public boolean commit(){apply();return true;} } }",
            "android/content/res/Resources.java": "package android.content.res; import java.io.InputStream; public class Resources { public int getIdentifier(String n, String t, String p) { return 0; } public InputStream openRawResource(int i) { return null; } }",
            "android/database/Cursor.java": "package android.database; public interface Cursor { boolean moveToNext(); String getString(int i); long getLong(int i); void close(); }",
            "android/database/sqlite/SQLiteDatabase.java": "package android.database.sqlite; import android.database.Cursor; public class SQLiteDatabase { public void beginTransaction() {} public void setTransactionSuccessful() {} public void endTransaction() {} public Cursor rawQuery(String s, String[] a) { return null; } public void close() {} }",
            "android/os/Build.java": "package android.os; public class Build { public static final String MANUFACTURER=\"\", BRAND=\"\", MODEL=\"\", DEVICE=\"\", PRODUCT=\"\"; public static final class VERSION { public static final int SDK_INT = 30; } public static final class VERSION_CODES { public static final int LOLLIPOP_MR1 = 22; } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static long elapsedRealtime() { return 0L; } public static void sleep(long ms) {} }",
            "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 0L; } public static void observeServerTime(Context c, long a, long b, long d) {} }",
            "com/supertws/dubokutv/FamilyIdentity.java": "package com.supertws.dubokutv; import android.content.Context; import java.util.*; public final class FamilyIdentity { public static FamilyIdentity get(Context c) { return null; } public void ensure() {} public String familyId() { return \"\"; } public String familySecret() { return \"\"; } public String deviceId() { return \"\"; } public Set<String> peers() { return Collections.emptySet(); } public boolean isCloudSyncEnabled() { return false; } }",
            "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class LanSyncManager { public static Context getAppContext() { return null; } public static boolean mergeCloudSnapshot(JSONObject o, String p) { return false; } public static void syncLanClock() {} }",
            "com/supertws/dubokutv/ProgressSnapshot.java": "package com.supertws.dubokutv; import org.json.*; public final class ProgressSnapshot { public final String familyId=\"\", deviceId=\"\"; public ProgressSnapshot(String f, String d, long t, JSONArray r) {} public JSONObject toJson() { return new JSONObject(); } public static boolean valid(JSONObject o) { return true; } public static String normalizeUrl(String u) { return u; } }",
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static Object get(Context c, String n, String d, long m, String dev) { return null; } public static JSONObject toJson(Object v) { return new JSONObject(); } }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static Object get(SQLiteDatabase db,String n,String d,long m,String dev){return null;} }",
            "com/supertws/dubokutv/SafeErrorBodyHarness.java": """
                package com.supertws.dubokutv;
                import java.lang.reflect.Method;

                public final class SafeErrorBodyHarness {
                    public static void main(String[] args) throws Exception {
                        Method m = CloudSyncClient.class.getDeclaredMethod("safeWorkerErrorBody", String.class);
                        m.setAccessible(true);
                        String[] validCodes = {
                            "family_unavailable", "invalid_session", "account_already_linked",
                            "credential_unavailable", "provider_unconfigured", "family_revoked",
                            "invalid_state", "merge_state_failed", "authorization_unavailable",
                            "rate_limited", "invalid_snapshot"
                        };
                        for (String code : validCodes) {
                            String out = (String) m.invoke(null, "{\\"error\\":\\"" + code + "\\"}");
                            String expected = "{\\"error\\":\\"" + code + "\\"}";
                            if (!expected.equals(out)) {
                                throw new AssertionError("Code " + code + " collapsed to " + out);
                            }
                        }
                        String[] badInputs = {
                            "{\\"error\\":\\"\\"}",
                            "{\\"error\\":\\"BadUpper\\"}",
                            "{\\"error\\":\\"with space\\"}",
                            "{\\"error\\":\\"a\\".repeat\\"}",
                            "{\\"error\\":\\"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\\"}", // 49 chars
                            "<html>502</html>"
                        };
                        for (String bad : badInputs) {
                            String out = (String) m.invoke(null, bad);
                            if (!"{\\"error\\":\\"unknown\\"}".equals(out)) {
                                throw new AssertionError("Expected unknown for " + bad + ", got " + out);
                            }
                        }
                        String tooLong = "{\\"error\\":\\"" + new String(new char[300]).replace('\\0', 'a') + "\\"}";
                        if (!"{\\"error\\":\\"unavailable\\"}".equals(m.invoke(null, tooLong))) {
                            throw new AssertionError("Oversized error body should return unavailable");
                        }
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["CloudSyncClient.java", "CloudSyncGate.java"], stubs, "com.supertws.dubokutv.SafeErrorBodyHarness")
        smali = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
        self.assertIn("[a-z0-9_]+", smali)

    def test_item10_cloud_snapshot_merger_prevents_cross_show_pk_collision_while_preserving_same_show_episode_id(self):
        stubs = dict(JSON_STUBS)
        stubs.update({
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
                    public SQLiteDatabase db;
                    public Context getApplicationContext() { return this; }
                    public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return db; }
                }
            """,
            "android/database/Cursor.java": """
                package android.database;
                public interface Cursor {
                    boolean moveToFirst();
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
                    public static final int CONFLICT_REPLACE = 5;
                    public static final class Row {
                        public String id, name, episode, video, detail, poster;
                        public long progress, duration, modified, created;
                    }
                    public final Map<String, Row> rowsById = new LinkedHashMap<>();

                    public void beginTransaction() {}
                    public void setTransactionSuccessful() {}
                    public void endTransaction() {}
                    public void close() {}

                    public Cursor rawQuery(String sql, String[] args) {
                        if (sql.startsWith("SELECT name FROM records WHERE id = ?")) {
                            Row r = rowsById.get(args[0]);
                            return new Cursor() {
                                @Override public boolean moveToFirst() { return r != null; }
                                @Override public String getString(int i) { return r.name; }
                                @Override public long getLong(int i) { return 0L; }
                                @Override public void close() {}
                            };
                        }
                        Row match = null;
                        for (Row r : rowsById.values()) {
                            if (r.name.equals(args[0]) || (!args[1].isEmpty() && args[1].equals(r.detail))) {
                                if (match == null || r.modified > match.modified) match = r;
                            }
                        }
                        final Row found = match;
                        return new Cursor() {
                            @Override public boolean moveToFirst() { return found != null; }
                            @Override public String getString(int i) {
                                switch (i) {
                                    case 0: return found.id;
                                    case 1: return found.episode;
                                    case 5: return found.video;
                                    case 6: return found.detail;
                                    case 7: return found.poster;
                                    default: return "";
                                }
                            }
                            @Override public long getLong(int i) {
                                switch (i) {
                                    case 2: return found.progress;
                                    case 3: return found.modified;
                                    case 4: return found.duration;
                                    case 8: return found.created;
                                    default: return 0L;
                                }
                            }
                            @Override public void close() {}
                        };
                    }

                    private Row fromCv(ContentValues cv) {
                        Row r = new Row();
                        r.id = cv.getAsString("id");
                        r.name = cv.getAsString("name");
                        r.episode = cv.getAsString("episode");
                        r.progress = cv.getAsLong("progressInMillis");
                        r.duration = cv.getAsLong("durationInMillis");
                        r.created = cv.getAsLong("createdAt");
                        r.modified = cv.getAsLong("modifiedAt");
                        r.video = cv.getAsString("videoPageUrl");
                        r.detail = cv.getAsString("detailPageUrl");
                        r.poster = cv.getAsString("posterUrl");
                        return r;
                    }

                    public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int c) {
                        Row old = rowsById.remove(a[0]);
                        if (old == null) return 0;
                        Row updated = fromCv(cv);
                        // Emulate SQLite CONFLICT_REPLACE deleting any other row sharing updated.id
                        rowsById.put(updated.id, updated);
                        return 1;
                    }

                    public long insertWithOnConflict(String t, String n, ContentValues cv, int c) {
                        Row inserted = fromCv(cv);
                        rowsById.put(inserted.id, inserted);
                        return 1L;
                    }
                }
            """,
            "com/supertws/dubokutv/FamilyIdentity.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyIdentity { public static FamilyIdentity get(Context c) { return new FamilyIdentity(); } public String deviceId() { return \"dev-local\"; } }",
            "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; import android.content.Context; public final class LanSyncManager { public static Context appCtx; public static Context getAppContext() { return appCtx; } public static void prepareRemote(Context c) {} public static void acceptRemote(String n,String e,long p,String u,long m,SyncVersion v) {offerCloudHandoff(n,e,p,u,m);} public static void onRemoteProgress(String n, SyncVersion m) {} public static void offerCloudHandoff(String n, String e, long p, String v, long m) {} public static void bumpSyncVersion() {} }",
            "com/supertws/dubokutv/SyncVersion.java": "package com.supertws.dubokutv; public final class SyncVersion { public final long utcMillis, logicalCounter; public final String deviceId; public SyncVersion(long u, long c, String d) { utcMillis=u; logicalCounter=c; deviceId=d; } public static int compare(long u1, long c1, String d1, long u2, long c2, String d2) { return Long.compare(u1, u2); } }",
            "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static SyncVersion fromJson(JSONObject o) { return null; } public static SyncVersion get(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0, dev); } public static void rememberRemote(Context c, String n, String d, SyncVersion v, String dev) {} }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static SyncVersion get(SQLiteDatabase db,String n,String d,long m,String dev){return new SyncVersion(m,0,dev);} public static void rememberRemote(SQLiteDatabase db,String n,String d,SyncVersion v,long m){} }",
            "com/supertws/dubokutv/MergerCollisionHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                import org.json.*;

                public final class MergerCollisionHarness {
                    static JSONObject rec(String id, String name, String ep, long mod) {
                        return new JSONObject().put("id", id).put("name", name).put("episode", ep)
                                .put("progressInMillis", 1000L).put("durationInMillis", 10000L)
                                .put("createdAt", 100L).put("modifiedAt", mod)
                                .put("videoPageUrl", "").put("detailPageUrl", "").put("posterUrl", "");
                    }

                    public static void main(String[] args) {
                        Context ctx = new Context();
                        SQLiteDatabase db = new SQLiteDatabase();
                        ctx.db = db;
                        LanSyncManager.appCtx = ctx;

                        // Seed ShowA (ep-1) and ShowB (ep-99)
                        CloudSnapshotMerger.merge(new JSONObject().put("records", new JSONArray()
                                .put(rec("ep-1", "ShowA", "第1集", 100L))
                                .put(rec("ep-99", "ShowB", "第9集", 100L))));
                        if (db.rowsById.size() != 2) throw new AssertionError("Expected 2 seeded rows");

                        // 1. Same-show episode update (ShowA ep-1 -> ep-2) MUST update primary key to ep-2
                        CloudSnapshotMerger.merge(new JSONObject().put("records", new JSONArray()
                                .put(rec("ep-2", "ShowA", "第2集", 200L))));
                        if (!db.rowsById.containsKey("ep-2") || db.rowsById.containsKey("ep-1")) {
                            throw new AssertionError("Same-show episode update did not update PK to ep-2: " + db.rowsById.keySet());
                        }
                        if (!"ShowB".equals(db.rowsById.get("ep-99").name)) throw new AssertionError("ShowB missing");

                        // 2. Cross-show collision on update: ShowA tries to claim remoteId="ep-99" owned by ShowB
                        CloudSnapshotMerger.merge(new JSONObject().put("records", new JSONArray()
                                .put(rec("ep-99", "ShowA", "第3集", 300L))));
                        if (db.rowsById.size() != 2) throw new AssertionError("Cross-show collision deleted a row! " + db.rowsById.keySet());
                        if (!"ShowB".equals(db.rowsById.get("ep-99").name)) throw new AssertionError("ShowB was overwritten by ShowA!");
                        if (!"第3集".equals(db.rowsById.get("ep-2").episode)) throw new AssertionError("ShowA should preserve local id ep-2 while updating progress");

                        // 3. Cross-show collision on new insert: ShowC claims remoteId="ep-99" owned by ShowB
                        CloudSnapshotMerger.merge(new JSONObject().put("records", new JSONArray()
                                .put(rec("ep-99", "ShowC", "第1集", 400L))));
                        if (db.rowsById.size() != 3) throw new AssertionError("Insert collision clobbered ShowB! " + db.rowsById.keySet());
                        if (!"ShowB".equals(db.rowsById.get("ep-99").name)) throw new AssertionError("ShowB overwritten on insert collision!");
                        if (!"ShowC".equals(db.rowsById.get("ShowC").name)) throw new AssertionError("ShowC should fall back to name key on PK collision");
                    }
                }
            """,
        })
        compile_and_run_jvm(self, ["CloudSnapshotMerger.java"], stubs, "com.supertws.dubokutv.MergerCollisionHarness")
        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/CloudSnapshotMerger.smali").read_text()
        self.assertIn("SELECT name FROM records WHERE id = ? LIMIT 1", smali)

    def test_item11_shim2_arm32_ucontext_layout_and_compile(self):
        c_src = (PATCH / "shim/shim2.c").read_text()
        self.assertIn("uc_mcontext.arm_pc", c_src)
        self.assertIn("uc_mcontext.arm_sp", c_src)
        self.assertIn("uc_mcontext.arm_lr", c_src)
        self.assertIn("uc_mcontext.arm_r0", c_src)
        self.assertIn("uc_mcontext.fault_address", c_src)
        self.assertIn("__builtin_offsetof(ucontext_t, uc_mcontext.arm_pc) == 92", c_src)
        if shutil.which("clang"):
            with tempfile.TemporaryDirectory() as td:
                obj = Path(td) / "shim2.o"
                res = subprocess.run(
                    ["clang", "--target=armv7a-linux-androideabi21", "-O2", "-fPIC", "-c", str(PATCH / "shim/shim2.c"), "-o", str(obj)],
                    capture_output=True, text=True,
                )
                self.assertEqual(res.returncode, 0, f"clang armv7a failed:\n{res.stderr}")


if __name__ == "__main__":
    unittest.main()
