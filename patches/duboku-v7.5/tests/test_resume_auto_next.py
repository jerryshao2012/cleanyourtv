from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest


PATCH = Path(__file__).resolve().parents[1]


class ResumeAutoNextTest(unittest.TestCase):
    def test_java_and_smali_implement_option_a_lifecycle_and_hooks(self):
        java = (PATCH / "LanSyncManager.java").read_text()
        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
        lan2 = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        p0 = (PATCH / "smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/p0.smali").read_text()
        dash_j = (PATCH / "smali_classes3/com/supertws/dubokutv/presentation/screens/dashboard/j.smali").read_text()
        anim_c = (PATCH / "smali/androidx/compose/animation/c.smali").read_text()
        patcher = (PATCH / "patch_player_pause.py").read_text()

        self.assertIn("RESUME_AUTO_NEXT_THRESHOLD_MS = 100_000L", java)
        self.assertIn("querySavedProgress(", java)
        self.assertIn("querySavedDuration(", java)
        self.assertIn("applyLiveHandoffIfActive(", java)
        self.assertNotIn("dedupeOtherEpisodes(", java)
        self.assertIn("sResumeSyncHoldUntilMs", java)
        self.assertIn("maybeAutoNextOnResume(", java)
        self.assertIn("recordResumeStartOffset(", java)
        self.assertIn("unregisterActivePlayer(", java)
        self.assertIn("LinkageError", java)

        self.assertIn(".method public static recordResumeStartOffset(Ljava/lang/Object;J)V", smali)
        self.assertIn(".method public static unregisterActivePlayer(Ljava/lang/Object;)V", smali)
        self.assertIn(".method private static querySavedProgress(Ljava/lang/String;Ljava/lang/String;)J", smali)
        self.assertIn(".method private static querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J", smali)
        self.assertNotIn(".method private static dedupeOtherEpisodes(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V", smali)
        self.assertIn(".method public static applyLiveHandoffIfActive()V", smali)
        self.assertIn(".method static applyLiveHandoffOnMain()V", smali)
        self.assertIn(".method static shouldAutoNextOnResume(JJZLjava/lang/String;)Z", smali)
        self.assertRegex(smali, r"const-wide/32 [vp]\d+, 0x186a0")
        self.assertIn(".method public static maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z", smali)
        self.assertIn("Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I", smali)

        # Zero invoke-interface on concrete/abstract classes h0, s0, r2
        self.assertNotRegex(smali, r"invoke-interface[^\n]*(?:exoplayer/h0|layout/s0|flow/r2);->")

        # LAN live handoff wired in IncomingTask (LanSyncManager$2.smali)
        self.assertIn("LanSyncManager;->onRemoteProgress(", lan2)
        self.assertIn("LanSyncManager;->applyLiveHandoffIfActive()V", smali)

        # Back exit DisposableEffect cleanup in androidx/compose/animation/c.smali
        pswitch0 = anim_c.split(":pswitch_0", 1)[1].split(":pswitch_1", 1)[0]
        self.assertIn("LanSyncManager;->unregisterActivePlayer(Ljava/lang/Object;)V", pswitch0)

        # dashboard/j.smali must pass real qa/t->g without 0L reset or unconditional toast
        self.assertNotIn("const-wide/16 v3, 0x0", dash_j)
        self.assertNotIn("0x3fefae147ae147aeL", dash_j)
        self.assertNotIn("Toast;->makeText", dash_j)
        self.assertNotIn("\\u81ea\\u52a8\\u64ad\\u653e\\u4e0b\\u4e00\\u96c6", dash_j)
        self.assertEqual(dash_j.count("iget-wide v3, p1, Lqa/t;->g:J"), 3)

        self.assertIn("LanSyncManager;->recordResumeStartOffset(Ljava/lang/Object;J)V", p0)
        self.assertIn("LanSyncManager;->maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z", patcher)
        self.assertIn("const/4 v0, 0x4", patcher)

        self.assertNotIn("Lrb/k;->invoke(Ljava/lang/String;)", smali)
        method_start = smali.index(".method static applyLiveHandoffOnMain()V")
        method_end = smali.index(".end method", method_start)
        self.assertNotIn("sResumeSyncHoldUntilMs", smali[method_start:method_end])

    def test_option_a_unregister_and_writeback_guard_in_jvm(self):
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            stubs = {
                "android/app/Activity.java": "package android.app; public class Activity extends android.content.Context {}",
                "android/content/ContentValues.java": "package android.content; public class ContentValues { public void put(String k, String v) {} public void put(String k, Long v) {} }",
                "android/content/SharedPreferences.java": """
                    package android.content;
                    import java.util.*;
                    public class SharedPreferences {
                        private final Map<String, Object> m = new HashMap<>();
                        public boolean contains(String k) { return m.containsKey(k); }
                        public String getString(String k, String d) { return m.containsKey(k) ? (String) m.get(k) : d; }
                        public boolean getBoolean(String k, boolean d) { return m.containsKey(k) ? (Boolean) m.get(k) : d; }
                        public long getLong(String k, long d) { return m.containsKey(k) ? (Long) m.get(k) : d; }
                        public Editor edit() { return new Editor(); }
                        public class Editor {
                            public Editor putString(String k, String v) { m.put(k, v); return this; }
                            public Editor putBoolean(String k, boolean v) { m.put(k, v); return this; }
                            public Editor putLong(String k, long v) { m.put(k, v); return this; }
                            public Editor remove(String k) { m.remove(k); return this; }
                            public void apply() {}
                        }
                    }
                """,
                "android/content/Context.java": """
                    package android.content;
                    import android.database.sqlite.SQLiteDatabase;
                    public class Context {
                        public static final int MODE_PRIVATE = 0;
                        public static final String CONNECTIVITY_SERVICE = "connectivity";
                        private final SharedPreferences prefs = new SharedPreferences();
                        public SQLiteDatabase db;
                        public Context getApplicationContext() { return this; }
                        public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
                        public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return db; }
                        public Object getSystemService(String n) { return null; }
                    }
                """,
                "android/database/Cursor.java": "package android.database; public interface Cursor { boolean moveToFirst(); boolean moveToNext(); String getString(int i); long getLong(int i); void close(); }",
                "android/database/sqlite/SQLiteDatabase.java": """
                    package android.database.sqlite;
                    import android.content.ContentValues;
                    import android.database.Cursor;
                    public class SQLiteDatabase {
                        public static final int CONFLICT_ABORT = 2;
                        public long ownerUtc;
                        public int updates; public long savedProgress = 0L;
                        public long savedDuration = 0L;
                        public void beginTransaction() {}
                        public void setTransactionSuccessful() {}
                        public void endTransaction() {}
                        public void execSQL(String s, Object[] a) {}
                        public void close() {}
                        public int update(String t, ContentValues cv, String w, String[] a) { updates++; return 1; }
                        public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int c) { return 0; }
                        public long insertWithOnConflict(String t, String n, ContentValues cv, int c) { return 0L; }
                        public Cursor rawQuery(final String sql, String[] a) {
                            return new Cursor() {
                                boolean first = true;
                                public boolean moveToFirst() { return savedDuration > 0L || savedProgress > 0L; }
                                public boolean moveToNext() { return false; }
                                public String getString(int i) {
                                    if (sql.startsWith("SELECT id,name") && (i == 1 || i == 2)) return a[i-1];
                                    return "";
                                }
                                public long getLong(int i) {
                                    if (sql.startsWith("SELECT utcMillis")) return i == 0 ? ownerUtc : 1;
                                    if (i == 6) return 200L;
                                    return sql.contains("durationInMillis") ? savedDuration : savedProgress;
                                }
                                public void close() {}
                            };
                        }
                    }
                """,
                "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public static class NetworkCallback { public void onAvailable(Network n) {} } public void registerNetworkCallback(NetworkRequest r, NetworkCallback c) {} }",
                "android/net/Network.java": "package android.net; public class Network {}",
                "android/net/NetworkRequest.java": "package android.net; public class NetworkRequest { public static class Builder { public Builder addCapability(int c) { return this; } public NetworkRequest build() { return new NetworkRequest(); } } }",
                "android/os/Build.java": "package android.os; public class Build { public static final String MODEL = \"TV\", SERIAL = \"1\"; public static final class VERSION { public static final int SDK_INT = 28; } }",
                "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
                "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean post(Runnable r) { r.run(); return true; } }",
                "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 100_000L; public static long elapsedRealtime() { return now; } }",
                "android/util/Base64.java": "package android.util; public class Base64 { public static final int URL_SAFE=8, NO_WRAP=2, NO_PADDING=1; public static String encodeToString(byte[] b, int f) { return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(b); } public static byte[] decode(String s, int f) { return java.util.Base64.getUrlDecoder().decode(s); } }",
                "android/util/Log.java": """
                    package android.util;
                    import java.util.*;
                    public class Log {
                        public static final List<String> ERRORS = new ArrayList<>();
                        public static int d(String t, String m) { return 0; }
                        public static int i(String t, String m) { return 0; }
                        public static int w(String t, String m) { return 0; }
                        public static int w(String t, String m, Throwable e) { return 0; }
                        public static int e(String t, String m) { ERRORS.add(m); return 0; }
                        public static int e(String t, String m, Throwable e) { ERRORS.add(m + ":" + e.getClass().getSimpleName()); return 0; }
                    }
                """,
                "android/widget/Toast.java": """
                    package android.widget;
                    import android.content.Context;
                    import java.util.*;
                    public class Toast {
                        public static final int LENGTH_SHORT = 0;
                        public static final List<String> SHOWN = new ArrayList<>();
                        private final String text;
                        private Toast(String text) { this.text = text; }
                        public static Toast makeText(Context c, CharSequence s, int d) { return new Toast(String.valueOf(s)); }
                        public void show() { SHOWN.add(text); }
                    }
                """,
                "org/json/JSONArray.java": "package org.json; public class JSONArray { public JSONArray(){} public JSONArray(String s){} public int length(){return 0;} public String optString(int i, String d){return d;} public JSONArray put(Object v){return this;} }",
                "org/json/JSONObject.java": "package org.json; public class JSONObject { public JSONObject(){} public JSONObject(String s){} public String optString(String k){return \"\";} public String optString(String k, String d){return d;} public long optLong(String k, long d){return d;} public boolean optBoolean(String k, boolean d){return d;} public JSONObject optJSONObject(String k){return null;} public JSONArray optJSONArray(String k){return null;} public JSONObject put(String k, Object v){return this;} public JSONObject put(String k, long v){return this;} public JSONObject put(String k, boolean v){return this;} }",
                "pa/c.java": "package pa; public class c { public String a,b,c,h,i,j; public long d,e,f,g; public c(String a,String b,String c,long d,long e,long f,long g,String h,String i,String j){this.a=a;this.b=b;this.c=c;this.d=d;this.e=e;this.f=f;this.g=g;this.h=h;this.i=i;this.j=j;} }",
                "qa/f0.java": "package qa; import java.util.List; public class f0 { public String b, c, k; public List n; }",
                "qa/p.java": "package qa; public class p { public String a, b, f; }",
                "qa/s.java": "package qa; public class s { public String a, b; }",
                "rb/k.java": "package rb; public interface k { Object invoke(Object a); }",
                "androidx/compose/foundation/layout/s0.java": "package androidx.compose.foundation.layout; public abstract class s0 { public boolean m() { return false; } public void s(int a, long b) {} }",
                "androidx/media3/exoplayer/h0.java": "package androidx.media3.exoplayer; public class h0 extends androidx.compose.foundation.layout.s0 { public long M() { return 0L; } public long R() { return 0L; } public int T() { return 0; } }",
                "kotlinx/coroutines/flow/r2.java": "package kotlinx.coroutines.flow; public class r2 { private Object val; public r2() {} public r2(Object v) { this.val = v; } public Object getValue() { return val; } public void j(Object v) { this.val = v; } }",
                "kotlinx/coroutines/flow/j.java": "package kotlinx.coroutines.flow; public final class j { public static r2 b(Object v) { return new r2(v); } }",
                "com/supertws/dubokutv/CloudSyncClient.java": "package com.supertws.dubokutv; import android.content.Context; public final class CloudSyncClient { public static void initialize(Context c) {} public static void cancelPendingCloudSync() {} public static void fetchKnownPeers(Context c) {} public static void fetchOnStartup(Context c) {} public static void fetchOnResume(Context c) {} public static void fetchOnHistory(Context c) {} public static void markCloudDirty(Context c) {} public static long markCloudDirtyRevision(Context c) { return 1L; } public static void acknowledgeDirtyRevision(Context c, long r) {} public static void markPauseUrgent() {} public static void onActivityPause() {} public static void onCommittedSave() {} public static void onCommittedSave(boolean i) {} public static void onNetworkAvailable(Context c) {} public static boolean registerFamily(String f, String s) { return true; } }",
                "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 1L; } public static long uncertainty(Context c) { return 1L; } public static boolean isTrusted(Context c) { return true; } public static void observeLanTime(Context c, String p, long a, long b, long cc, long d, long u, boolean t) {} }",
                "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { public static void schedule(Context c) {} }",
                "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static SyncVersion fromJson(JSONObject o) { return null; } public static SyncVersion get(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0, dev); } public static SyncVersion localCommit(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 1, dev); } public static JSONObject toJson(SyncVersion v) { return new JSONObject(); } public static void rememberRemote(Context c, String n, String d, SyncVersion v, String dev) {} }",
                "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static SyncVersion get(SQLiteDatabase d,String n,String u,long m,String dev){return new SyncVersion(m,0,dev);} public static void rememberRemote(SQLiteDatabase d,String n,String u,SyncVersion v,long m){} }",
                "com/supertws/dubokutv/CloudSnapshotMerger.java": "package com.supertws.dubokutv; import org.json.JSONObject; public final class CloudSnapshotMerger { public static boolean merge(JSONObject s) { return false; } public static boolean isValidProgressFields(String n,long p,long d,long m,String du,String vu){return true;} public static boolean isHttpUrl(String u){return true;} public static String resolveHttpUrl(String r,String l){return r;} }",
                "com/supertws/dubokutv/OptionAHarness.java": """
                    package com.supertws.dubokutv;
                    import android.app.Activity;
                    import android.database.sqlite.SQLiteDatabase;
                    import android.os.SystemClock;
                    import android.widget.Toast;
                    import java.util.*;

                    public final class OptionAHarness {
                        enum PlayMode { AutoNext, Repeat, None }

                        static final class FakePlayer extends androidx.media3.exoplayer.h0 {
                            long pos;
                            long dur;
                            int state = 3;
                            boolean playing = true;
                            final List<Long> seeks = new ArrayList<>();
                            @Override public long M() { return pos; }
                            @Override public long R() { return dur; }
                            @Override public int T() { return state; }
                            @Override public boolean m() { return playing; }
                            @Override public void s(int a, long b) { seeks.add(b); pos = b; }
                        }

                        public static void main(String[] args) {
                            Activity act = new Activity();
                            SQLiteDatabase db = new SQLiteDatabase();
                            act.db = db;
                            act.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("lanSyncEnabled", false).apply();
                            LanSyncManager.getInstance(act);
                            LanSyncManager.sActiveActivity = act;

                            // 1) Case A1: near-end (2493s/2499s) with next ep + AutoNext -> jump to ep 20 + toast
                            qa.f0 va = new qa.f0();
                            va.b = "广州风云"; va.c = "第19集"; va.k = "https://duboku/ep20";
                            FakePlayer p1 = new FakePlayer(); p1.dur = 2_499_000L; p1.pos = 2_493_000L;
                            List<Object> refreshed = new ArrayList<>();
                            rb.k cb = url -> { refreshed.add(url); return null; };
                            Toast.SHOWN.clear();
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            boolean jumped = LanSyncManager.maybeAutoNextOnResume(p1, va, PlayMode.AutoNext, cb);
                            assert jumped : "Expected A1 jump";
                            assert refreshed.equals(Collections.singletonList("https://duboku/ep20")) : "Expected ep20";
                            assert Toast.SHOWN.equals(Collections.singletonList("自动播放下一集")) : "Expected toast: " + Toast.SHOWN;
                            assert p1.seeks.isEmpty() : "Should not seek current ep on A1 jump";

                            // 2) Case A2a: near-end final ep (va.k == "") -> seek to duration - 15s (2484s), NO toast
                            va.k = "";
                            FakePlayer p2 = new FakePlayer(); p2.dur = 2_499_000L; p2.pos = 2_493_000L; p2.state = 3;
                            refreshed.clear(); Toast.SHOWN.clear();
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            boolean r2 = LanSyncManager.maybeAutoNextOnResume(p2, va, PlayMode.AutoNext, cb);
                            assert !r2 : "Expected false on STATE_READY rewind";
                            assert refreshed.isEmpty() : "Final ep must not auto-next";
                            assert Toast.SHOWN.isEmpty() : "Final ep must not toast: " + Toast.SHOWN;
                            assert p2.seeks.equals(Collections.singletonList(2_484_000L)) : "Expected 2484s rewind, got " + p2.seeks;

                            // 3) Case A2a at 100% EOF skipping straight to STATE_ENDED (4) -> rewind 2484s and suppress STATE_ENDED (return true)
                            FakePlayer p2eof = new FakePlayer(); p2eof.dur = 2_499_000L; p2eof.pos = 2_499_000L; p2eof.state = 4;
                            refreshed.clear(); Toast.SHOWN.clear();
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.recordResumeStartOffset(va, 2_499_000L);
                            boolean r2eof = LanSyncManager.maybeAutoNextOnResume(p2eof, va, PlayMode.AutoNext, cb);
                            assert r2eof : "Expected true on STATE_ENDED rewind to suppress premature ended UI";
                            assert p2eof.seeks.equals(Collections.singletonList(2_484_000L)) : "Expected 2484s rewind on EOF";
                            assert Toast.SHOWN.isEmpty() : "No toast on final ep EOF";

                            // 4) Case A2b: near-end with AutoNext OFF -> rewind 2484s, no auto-next, no toast
                            va.k = "https://duboku/ep20";
                            FakePlayer p3 = new FakePlayer(); p3.dur = 2_499_000L; p3.pos = 2_493_000L; p3.state = 3;
                            refreshed.clear(); Toast.SHOWN.clear();
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            boolean r3 = LanSyncManager.maybeAutoNextOnResume(p3, va, PlayMode.None, cb);
                            assert !r3 : "AutoNext OFF should not jump";
                            assert refreshed.isEmpty() && Toast.SHOWN.isEmpty();
                            assert p3.seeks.equals(Collections.singletonList(2_484_000L)) : "Expected 2484s rewind";

                            // 5) Case A2c: AutoNext OFF with >15s remaining (2450s/2499s) -> keep 2450s (no forward push to 2484s)
                            FakePlayer p4 = new FakePlayer(); p4.dur = 2_499_000L; p4.pos = 2_450_000L; p4.state = 3;
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.recordResumeStartOffset(va, 2_450_000L);
                            boolean r4 = LanSyncManager.maybeAutoNextOnResume(p4, va, PlayMode.None, cb);
                            assert !r4 && p4.seeks.isEmpty() : "Should keep 2450s without extra seek: " + p4.seeks;

                            // 6) unregisterActivePlayer clears sLastResumeKey so re-opening same ep works, and ignores stale player
                            FakePlayer active = new FakePlayer(); active.dur = 2_499_000L;
                            FakePlayer stale = new FakePlayer();
                            LanSyncManager.registerActivePlayer(active, act, va, cb);
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            LanSyncManager.unregisterActivePlayer(stale);
                            assert LanSyncManager.sActiveExoPlayer == active : "Stale player must not clear active";
                            LanSyncManager.unregisterActivePlayer(active);
                            assert LanSyncManager.sActiveExoPlayer == null && LanSyncManager.sActiveVideoAddress == null;
                            refreshed.clear(); Toast.SHOWN.clear();
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            assert LanSyncManager.maybeAutoNextOnResume(active, va, PlayMode.AutoNext, cb) : "Re-opening same ep after Back must run Option A";

                            // 7) Near-end <15s writeback guard during first 10s of resumed session
                            db.savedProgress = 2_493_000L; db.savedDuration = 2_499_000L;
                            SystemClock.now = 200_000L;
                            LanSyncManager.unregisterActivePlayer(null);
                            LanSyncManager.registerActivePlayer(active, act, va, cb);
                            LanSyncManager.recordResumeStartOffset(va, 2_493_000L);
                            pa.c earlyZero = new pa.c("id19", "广州风云", "第19集", 3_000L, 2_499_000L, 1L, 2L, "", "", "");
                            assert LanSyncManager.skipUnchangedPlaybackSave(earlyZero) : "Must block <15s writeback of near-end ep within 10s";
                            pa.c nearEndSave = new pa.c("id19", "广州风云", "第19集", 2_484_000L, 2_499_000L, 1L, 3L, "", "", "");
                            assert !LanSyncManager.skipUnchangedPlaybackSave(nearEndSave) : "Must allow normal 2484s save";
                            SystemClock.now = 211_000L;
                            assert !LanSyncManager.skipUnchangedPlaybackSave(earlyZero) : "Must allow <15s save after 10s window expires";

                            active.playing = false;
                            active.state = 3;
                            active.pos = 90_000L;
                            db.savedProgress = 30_000L;
                            pa.c delayed = new pa.c("old", va.b, va.c, 40000L, 100000L, 1L, 100L, "", "", "");
                            LanSyncManager.rememberWrite(delayed, new SyncVersion(100, 1, ""));
                            SyncVersion remote = new SyncVersion(200L, 1, "peer");
                            synchronized (LanSyncManager.class) {
                                LanSyncManager.acceptRemote(va.b, va.c, 30_000L, "", 200L, remote);
                            }
                            LanSyncManager.applyLiveHandoffOnMain();
                            LanSyncManager.onActivityPause(act);
                            assert db.updates == 0 && PlaybackSaveGuard.INSTANCE.blocksFlush(va.b);
                            LanSyncManager.checkSyncOnPlay(active);
                            LanSyncManager.onActivityPause(act);
                            assert db.updates == 1 && !PlaybackSaveGuard.INSTANCE.blocksFlush(va.b);
                            db.ownerUtc = 201;
                            LanSyncManager.onPlaybackSaveCommitted(delayed);
                            assert !PlaybackSaveGuard.INSTANCE.isDuplicate(va.b, va.c, 40000L);
                            assert PlaybackSaveGuard.INSTANCE.isDuplicate(va.b, va.c, 90000L);
                            LanSyncManager.onRemoteProgress(va.b, remote);
                            assert !PlaybackSaveGuard.INSTANCE.blocksFlush(va.b);
                            LanSyncManager.sHandoff.offer(va.b, va.c, 120_000L, "", 202L);
                            LanSyncManager.checkSyncOnPlay(active);
                            assert active.pos == 120_000L;
                            active.pos = 10_000L;
                            LanSyncManager.checkSyncOnPlay(active);
                            assert active.pos == 10_000L;
                            pa.c newer = new pa.c("new", "other", "1", 50000L, 100000L, 1L, 301L, "", "", "");
                            pa.c older = new pa.c("old", "other", "1", 80000L, 100000L, 1L, 300L, "", "", "");
                            LanSyncManager.rememberWrite(older, new SyncVersion(300, 1, ""));
                            LanSyncManager.rememberWrite(newer, new SyncVersion(301, 1, ""));
                            db.ownerUtc = 301;
                            LanSyncManager.onPlaybackSaveCommitted(newer);
                            LanSyncManager.onPlaybackSaveCommitted(older);
                            assert PlaybackSaveGuard.INSTANCE.isDuplicate("other", "1", 50000L);
                            assert LanSyncManager.nextPlaybackRevision() < LanSyncManager.nextPlaybackRevision();
                        }
                    }
                """,
            }
            java_files = []
            for rel, content in stubs.items():
                p = root / "src" / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text(content, encoding="utf-8")
                java_files.append(str(p))

            for real_java in (
                "LanSyncManager.java",
                "FamilyIdentity.java",
                "HandoffProgress.java",
                "PlaybackEvent.java",
                "PlaybackSaveGuard.java",
                "SyncClockMath.java",
                "SyncDecision.java",
                "SyncVersion.java",
            ):
                java_files.append(str(PATCH / real_java))

            classes_dir = root / "classes"
            classes_dir.mkdir()
            subprocess.run(["javac", "-d", str(classes_dir)] + java_files, check=True)
            subprocess.run(["java", "-ea", "-cp", str(classes_dir), "com.supertws.dubokutv.OptionAHarness"], check=True)


if __name__ == "__main__":
    unittest.main()
