from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

PATCH = Path(__file__).resolve().parents[1]
CLIENT_JAVA = (PATCH / "CloudSyncClient.java").read_text()
CLIENT_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
CLIENT_CAPTURE_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$1.smali").read_text()
CLIENT_DRAIN_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$2.smali").read_text()


class CloudSyncRaceFixesTest(unittest.TestCase):
    def test_static_java_and_smali_invariants(self):
        self.assertNotIn("DiscardPolicy", CLIENT_JAVA)
        self.assertNotIn("DiscardPolicy", CLIENT_SMALI)
        self.assertIn("private static void markDirtyLocked()", CLIENT_JAVA)
        self.assertIn("private static boolean captureWorkerScheduled;", CLIENT_JAVA)
        self.assertIn("private static long latestVersion;", CLIENT_JAVA)
        self.assertIn("private static long retryVersion;", CLIENT_JAVA)
        merger = (PATCH / "CloudSnapshotMerger.java").read_text()
        capture = CLIENT_JAVA[CLIENT_JAVA.index("private static void captureCommittedSnapshot"):CLIENT_JAVA.index("private static String boundedText")]
        merge_lock = merger.index("synchronized (LanSyncManager.class)")
        self.assertGreater(merger.index("SyncVersionSqlStore.rememberRemote(db"), merge_lock)
        self.assertLess(merger.index("SyncVersionSqlStore.rememberRemote(db"), merger.index("db.setTransactionSuccessful();"))
        self.assertGreater(merger.index("SyncVersionStore.rememberRemote"), merge_lock)
        self.assertGreater(merger.index("SyncVersionStore.rememberRemote"), merger.index("\n        }\n        // Keep global HLC preference bookkeeping off the merge lock."))
        self.assertIn("synchronized (LanSyncManager.class)", capture)
        self.assertIn("cursor.close(); cursor = null;", capture)
        self.assertIn("db.close(); db = null;", capture)
        dirty_path = CLIENT_JAVA[CLIENT_JAVA.index("private static void markDirtyLocked"):CLIENT_JAVA.index("public static void onNetworkAvailable")]
        self.assertNotIn(".commit();", dirty_path)
        self.assertIn(".apply();", dirty_path)
        self.assertIn("persistDirtyMarker(context, required);", dirty_path)
        startup = CLIENT_JAVA.split("public static void fetchOnStartup", 1)[1].split("public static void fetchOnResume", 1)[0]
        self.assertIn("onCommittedSave(true);", startup)
        self.assertIn("markDirtyLocked()V", CLIENT_SMALI)
        self.assertIn("captureWorkerScheduled:Z", CLIENT_SMALI)
        self.assertIn("latestVersion:J", CLIENT_SMALI)
        self.assertIn("retryVersion:J", CLIENT_SMALI)
        self.assertRegex(CLIENT_SMALI, r"const-class v\d+, Lcom/supertws/dubokutv/LanSyncManager;")
        marker_smali = CLIENT_SMALI.split(".method private static persistDirtyMarker(Landroid/content/Context;Z)J", 1)[1].split(".end method", 1)[0]
        self.assertIn("SharedPreferences$Editor;->apply()V", marker_smali)
        self.assertNotIn("SharedPreferences$Editor;->commit()Z", marker_smali)
        startup_smali = CLIENT_SMALI.split(".method public static fetchOnStartup", 1)[1].split(".end method", 1)[0]
        self.assertIn("CloudSyncClient;->onCommittedSave(Z)V", startup_smali)
        lan_java = (PATCH / "LanSyncManager.java").read_text()
        self.assertIn("acknowledgeDirtyRevision(mContext, acknowledgedRevision)", lan_java)
        save_smali = (PATCH / "smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/VideoPlayerScreenViewModel$saveRecord$2.smali").read_text()
        self.assertLess(save_smali.index("CloudSyncClient;->markCloudDirty"), save_smali.index("Landroidx/room/util/a;->m"))
        self.assertGreater(save_smali.index("LanSyncManager;->onPlaybackSaveCommitted"), save_smali.index("Landroidx/room/util/a;->m"))

    def test_capture_cannot_cross_merge_commit_to_hlc_window(self):
        merger = (PATCH / "CloudSnapshotMerger.java").read_text()
        capture = CLIENT_JAVA[CLIENT_JAVA.index("private static void captureCommittedSnapshot"):CLIENT_JAVA.index("private static String boundedText")]
        self.assertIn("synchronized (LanSyncManager.class)", merger)
        self.assertIn("synchronized (LanSyncManager.class)", capture)
        self.assertLess(merger.index("SyncVersionSqlStore.rememberRemote(db"), merger.index("db.setTransactionSuccessful();"))
        self.assertGreater(merger.index("SyncVersionStore.rememberRemote"), merger.index("\n        }\n        // Keep global HLC preference bookkeeping off the merge lock."))
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / "MergeCaptureRace.java"
            source.write_text("""
                import java.util.concurrent.*;
                public final class MergeCaptureRace {
                    static final class LanSyncManager {}
                    static volatile long progress = 100L, version = 1L;
                    public static void main(String[] args) throws Exception {
                        CountDownLatch mergedRow = new CountDownLatch(1), releaseHlc = new CountDownLatch(1);
                        CountDownLatch captureAttempted = new CountDownLatch(1), captureDone = new CountDownLatch(1);
                        final long[] captured = new long[2];
                        Thread merge = new Thread(() -> {
                            synchronized (LanSyncManager.class) {
                                progress = 200L;
                                mergedRow.countDown();
                                try { releaseHlc.await(); } catch (InterruptedException e) { throw new AssertionError(e); }
                                version = 2L;
                            }
                        });
                        Thread capture = new Thread(() -> {
                            try { mergedRow.await(); } catch (InterruptedException e) { throw new AssertionError(e); }
                            captureAttempted.countDown();
                            synchronized (LanSyncManager.class) { captured[0] = progress; captured[1] = version; }
                            captureDone.countDown();
                        });
                        merge.start();
                        if (!mergedRow.await(2, TimeUnit.SECONDS)) throw new AssertionError("merge did not reach HLC window");
                        capture.start();
                        if (!captureAttempted.await(2, TimeUnit.SECONDS)) throw new AssertionError("capture did not contend");
                        if (captureDone.await(100, TimeUnit.MILLISECONDS)) throw new AssertionError("capture crossed row/HLC window");
                        releaseHlc.countDown();
                        if (!captureDone.await(2, TimeUnit.SECONDS)) throw new AssertionError("capture did not resume");
                        if (captured[0] != 200L || captured[1] != 2L) throw new AssertionError("mixed progress/HLC snapshot");
                    }
                }
            """)
            compile_res = subprocess.run(["javac", str(source)], capture_output=True, text=True)
            self.assertEqual(compile_res.returncode, 0, compile_res.stderr)
            run_res = subprocess.run(["java", "-cp", str(root), "MergeCaptureRace"], capture_output=True, text=True, timeout=5)
            self.assertEqual(run_res.returncode, 0, run_res.stderr)
        self.assertIn("Capture worker failed: ", CLIENT_CAPTURE_SMALI)
        self.assertIn("CloudSyncClient;->access$", CLIENT_CAPTURE_SMALI)
        self.assertIn("CloudSyncClient;->access$", CLIENT_DRAIN_SMALI)
        self.assertIn("Capture submission deferred: ", CLIENT_SMALI)

    def test_p1_and_p2_runtime_concurrency_in_jvm(self):
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            stubs = {
                "android/content/ContentResolver.java": "package android.content; public class ContentResolver {}",
                "android/provider/Settings.java": """
                    package android.provider;
                    import android.content.ContentResolver;
                    public class Settings {
                        public static class Global {
                            public static final String BOOT_COUNT = "boot_count";
                            public static int getInt(ContentResolver cr, String k, int d) { return d; }
                        }
                    }
                """,
                "android/content/Context.java": """
                    package android.content;
                    import android.database.sqlite.SQLiteDatabase;
                    public class Context {
                        public static final int MODE_PRIVATE = 0;
                        public static final String JOB_SCHEDULER_SERVICE = "jobscheduler";
                        private final SharedPreferences prefs = new SharedPreferences();
                        private final ContentResolver resolver = new ContentResolver();
                        public Object jobScheduler;
                        public SQLiteDatabase db;
                        public volatile Runnable onOpenDb;
                        public Context getApplicationContext() { return this; }
                        public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                        public ContentResolver getContentResolver() { return resolver; }
                        public Object getSystemService(String name) { return JOB_SCHEDULER_SERVICE.equals(name) ? jobScheduler : null; }
                        public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) {
                            Runnable r = onOpenDb;
                            if (r != null) r.run();
                            return db;
                        }
                        public String getPackageName() { return "com.supertws.dubokutv"; }
                        public android.content.res.Resources getResources() { return null; }
                    }
                """,
                "android/content/res/Resources.java": """
                    package android.content.res;
                    import java.io.InputStream;
                    public class Resources {
                        public int getIdentifier(String n, String d, String p) { return 0; }
                        public InputStream openRawResource(int id) { return null; }
                    }
                """,
                "android/content/SharedPreferences.java": """
                    package android.content;
                    import java.util.*;
                    import java.util.function.Consumer;
                    public class SharedPreferences {
                        private final Map<String, Object> data = new HashMap<>();
                        private final Map<String, Object> durable = new HashMap<>();
                        public volatile boolean loseNextApply;
                        public volatile boolean commitFails;
                        public volatile Consumer<Map<String, Object>> onApply;
                        public synchronized boolean contains(String k) { return data.containsKey(k); }
                        public synchronized String getString(String k, String d) { return data.containsKey(k) ? (String) data.get(k) : d; }
                        public synchronized boolean getBoolean(String k, boolean d) { return data.containsKey(k) ? (Boolean) data.get(k) : d; }
                        public synchronized long getLong(String k, long d) { return data.containsKey(k) ? (Long) data.get(k) : d; }
                        public synchronized int getInt(String k, int d) { return data.containsKey(k) ? (Integer) data.get(k) : d; }
                        public synchronized Map<String, ?> getAll() { return new HashMap<>(data); }
                        public synchronized void dropUncommittedAndRestart() { data.clear(); data.putAll(durable); }
                        public Editor edit() { return new Editor(); }
                        public class Editor {
                            private final Map<String, Object> puts = new HashMap<>();
                            private final Set<String> removes = new HashSet<>();
                            public Editor putString(String k, String v) { puts.put(k, v); return this; }
                            public Editor putBoolean(String k, boolean v) { puts.put(k, v); return this; }
                            public Editor putLong(String k, long v) { puts.put(k, v); return this; }
                            public Editor putInt(String k, int v) { puts.put(k, v); return this; }
                            public Editor remove(String k) { removes.add(k); return this; }
                            public void apply() {
                                synchronized (SharedPreferences.this) {
                                    for (String r : removes) { data.remove(r); if (!loseNextApply) durable.remove(r); }
                                    data.putAll(puts);
                                    if (!loseNextApply) durable.putAll(puts);
                                    loseNextApply = false;
                                }
                                Consumer<Map<String, Object>> hook = onApply;
                                if (hook != null) hook.accept(new HashMap<>(puts));
                            }
                            public boolean commit() {
                                if (commitFails) return false;
                                synchronized (SharedPreferences.this) {
                                    for (String r : removes) { data.remove(r); durable.remove(r); }
                                    data.putAll(puts);
                                    durable.putAll(puts);
                                }
                                Consumer<Map<String, Object>> hook = onApply;
                                if (hook != null) hook.accept(new HashMap<>(puts));
                                return true;
                            }
                        }
                    }
                """,
                "android/content/ComponentName.java": "package android.content; public class ComponentName { public ComponentName(Context c, Class<?> cls) {} }",
                "android/app/job/JobParameters.java": "package android.app.job; public class JobParameters {}",
                "android/app/job/JobInfo.java": """
                    package android.app.job;
                    import android.content.ComponentName;
                    public class JobInfo {
                        public static final int NETWORK_TYPE_ANY = 1;
                        public static final int BACKOFF_POLICY_EXPONENTIAL = 1;
                        public static class Builder {
                            public Builder(int id, ComponentName c) {}
                            public Builder setRequiredNetworkType(int t) { return this; }
                            public Builder setPersisted(boolean p) { return this; }
                            public Builder setMinimumLatency(long ms) { return this; }
                            public Builder setBackoffCriteria(long ms, int p) { return this; }
                            public JobInfo build() { return new JobInfo(); }
                        }
                    }
                """,
                "android/app/job/JobScheduler.java": """
                    package android.app.job;
                    import java.util.concurrent.atomic.AtomicInteger;
                    public class JobScheduler {
                        public static final int RESULT_SUCCESS = 1;
                        public final AtomicInteger scheduleCalls = new AtomicInteger();
                        public int schedule(JobInfo j) { scheduleCalls.incrementAndGet(); return RESULT_SUCCESS; }
                    }
                """,
                "android/app/job/JobService.java": """
                    package android.app.job;
                    import android.content.Context;
                    public class JobService {
                        public Context getApplicationContext() { return null; }
                        public boolean onStartJob(JobParameters p) { return false; }
                        public boolean onStopJob(JobParameters p) { return false; }
                        public void jobFinished(JobParameters p, boolean needsReschedule) {}
                    }
                """,
                "android/database/Cursor.java": """
                    package android.database;
                    public interface Cursor {
                        boolean moveToNext();
                        String getString(int i);
                        long getLong(int i);
                        void close();
                    }
                """,
                "android/database/sqlite/SQLiteDatabase.java": """
                    package android.database.sqlite;
                    import android.database.Cursor;
                    public class SQLiteDatabase { public void beginTransaction() {} public void setTransactionSuccessful() {} public void endTransaction() {}
                        public Cursor rawQuery(String sql, String[] args) {
                            return new Cursor() {
                                public boolean moveToNext() { return false; }
                                public String getString(int i) { return ""; }
                                public long getLong(int i) { return 0L; }
                                public void close() {}
                            };
                        }
                        public void close() {}
                    }
                """,
                "android/os/Build.java": """
                    package android.os;
                    public class Build {
                        public static final String MANUFACTURER = "test";
                        public static final String BRAND = "test";
                        public static final String MODEL = "test";
                        public static final String DEVICE = "test";
                        public static final String PRODUCT = "test";
                        public static class VERSION { public static final int SDK_INT = 30; }
                        public static class VERSION_CODES { public static final int LOLLIPOP_MR1 = 22; }
                    }
                """,
                "android/os/SystemClock.java": """
                    package android.os;
                    public class SystemClock {
                        public static volatile long nowMs = 100_000L;
                        public static long elapsedRealtime() { return nowMs; }
                        public static void sleep(long ms) { try { Thread.sleep(Math.min(ms, 10L)); } catch (InterruptedException ignored) {} }
                    }
                """,
                "android/util/Log.java": """
                    package android.util;
                    public class Log {
                        public static int i(String t, String m) { return 0; }
                        public static int w(String t, String m) { return 0; }
                        public static int w(String t, String m, Throwable tr) { return 0; }
                        public static int e(String t, String m) { return 0; }
                    }
                """,
                "android/util/Base64.java": """
                    package android.util;
                    public class Base64 {
                        public static final int URL_SAFE = 8;
                        public static final int NO_WRAP = 2;
                        public static final int NO_PADDING = 1;
                        public static String encodeToString(byte[] data, int flags) {
                            return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(data);
                        }
                        public static byte[] decode(String s, int flags) {
                            return java.util.Base64.getUrlDecoder().decode(s);
                        }
                    }
                """,
                "org/json/JSONArray.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONArray {
                        private final List<Object> items = new ArrayList<>();
                        public JSONArray() {}
                        public JSONArray(String s) {}
                        public int length() { return items.size(); }
                        public JSONArray put(Object v) { items.add(v); return this; }
                        public String optString(int i, String d) { return i < items.size() && items.get(i) != null ? String.valueOf(items.get(i)) : d; }
                        public JSONObject optJSONObject(int i) { return i < items.size() && items.get(i) instanceof JSONObject ? (JSONObject) items.get(i) : null; }
                        public JSONObject getJSONObject(int i) { return (JSONObject) items.get(i); }
                        public String toString() {
                            StringBuilder sb = new StringBuilder("[");
                            for (int i = 0; i < items.size(); i++) {
                                if (i > 0) sb.append(',');
                                Object v = items.get(i);
                                sb.append(v instanceof String ? "\\"" + v + "\\"" : String.valueOf(v));
                            }
                            return sb.append(']').toString();
                        }
                    }
                """,
                "org/json/JSONObject.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONObject {
                        private final Map<String, Object> map = new LinkedHashMap<>();
                        public JSONObject() {}
                        public JSONObject(String raw) {
                            if (raw != null && raw.contains("\\"error\\":")) {
                                int i = raw.indexOf("\\"error\\":\\"");
                                if (i >= 0) {
                                    int s = i + 9;
                                    int e = raw.indexOf('"', s);
                                    if (e > s) map.put("error", raw.substring(s, e));
                                }
                            }
                        }
                        public JSONObject put(String k, Object v) { map.put(k, v); return this; }
                        public JSONObject put(String k, long v) { map.put(k, v); return this; }
                        public JSONObject put(String k, int v) { map.put(k, v); return this; }
                        public int length() { return map.size(); }
                        public Object opt(String k) { return map.get(k); }
                        public String optString(String k) { return optString(k, ""); }
                        public String optString(String k, String d) { Object v = map.get(k); return v == null ? d : String.valueOf(v); }
                        public long optLong(String k) { return optLong(k, 0L); }
                        public long optLong(String k, long d) { Object v = map.get(k); return v instanceof Number ? ((Number) v).longValue() : d; }
                        public int optInt(String k, int d) { Object v = map.get(k); return v instanceof Number ? ((Number) v).intValue() : d; }
                        public JSONObject optJSONObject(String k) { Object v = map.get(k); return v instanceof JSONObject ? (JSONObject) v : null; }
                        public JSONArray optJSONArray(String k) { Object v = map.get(k); return v instanceof JSONArray ? (JSONArray) v : null; }
                        public String toString() {
                            StringBuilder sb = new StringBuilder("{");
                            boolean first = true;
                            for (Map.Entry<String, Object> e : map.entrySet()) {
                                if (!first) sb.append(',');
                                first = false;
                                sb.append('"').append(e.getKey()).append("\\":");
                                Object v = e.getValue();
                                sb.append(v instanceof String ? "\\"" + v + "\\"" : String.valueOf(v));
                            }
                            return sb.append('}').toString();
                        }
                    }
                """,
                "com/supertws/dubokutv/LanSyncManager.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import org.json.JSONObject;
                    public final class LanSyncManager {
                        public static Context getAppContext() { return null; }
                        public static void syncLanClock() {}
                        public static void onLanSyncSettingChanged(boolean enabled) {}
                        public static boolean mergeCloudSnapshot(JSONObject s, String peer) { return true; }
                    }
                """,
                "com/supertws/dubokutv/SyncVersionSqlStore.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import android.database.sqlite.SQLiteDatabase;
                    public final class SyncVersionSqlStore {
                        public static void migrateLegacy(Context c) {}
                        public static SyncVersion get(SQLiteDatabase db, String n, String d, long m, String dev) { return new SyncVersion(m, 0L, dev); }
                    }
                """,
            }
            for rel, code in stubs.items():
                target = root / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(code)

            for name in (
                "CloudSyncClient.java",
                "CloudSyncGate.java",
                "FamilyIdentity.java",
                "FamilyClock.java",
                "SyncClockMath.java",
                "ProgressSnapshot.java",
                "ProgressSyncJobService.java",
                "SyncVersion.java",
                "SyncVersionStore.java",
            ):
                dst = root / "com/supertws/dubokutv" / name
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(PATCH / name, dst)

            # Instrument only the temporary JVM copy. Block at either completion
            # boundary until the fake server's ACK has been processed.
            client = root / "com/supertws/dubokutv/CloudSyncClient.java"
            code = client.read_text()
            for anchor, hook in [
                ("captureCommittedSnapshot(captureContext, urgent, generation, version);", 'RaceTestDriver.barrier("worker");'),
                ("// Serialize marker writers, but never do preference I/O under LOCK.", 'RaceTestDriver.barrier("marker");'),
                ("reconcile(generation, sentVersion);", 'RaceTestDriver.acked.countDown();'),
            ]:
                self.assertIn(anchor, code)
                code = code.replace(anchor, anchor + "\n" + hook)
            client.write_text(code)

            driver = root / "com/supertws/dubokutv/RaceTestDriver.java"
            driver.write_text("""
                package com.supertws.dubokutv;

                import android.app.job.JobScheduler;
                import android.content.Context;
                import android.content.SharedPreferences;
                import android.database.sqlite.SQLiteDatabase;
                import android.os.SystemClock;
                import java.io.*;
                import java.lang.reflect.Field;
                import java.net.*;
                import java.nio.charset.StandardCharsets;
                import java.util.*;
                import java.util.concurrent.*;
                import java.util.concurrent.atomic.*;

                public final class RaceTestDriver {
                    static final AtomicInteger putCount = new AtomicInteger();
                    static volatile CountDownLatch putEntered;
                    static volatile CountDownLatch putRelease;
                    static volatile CountDownLatch putFinished;

                    static final class FakeConn extends HttpURLConnection {
                        private final String path;
                        private int code = 200;
                        private String body = "{}";
                        private boolean executed;

                        FakeConn(URL u) { super(u); this.path = u.getPath(); }
                        @Override public void connect() {}
                        @Override public void disconnect() {}
                        @Override public boolean usingProxy() { return false; }
                        @Override public OutputStream getOutputStream() { return new ByteArrayOutputStream(); }

                        private void ensureExecuted() {
                            if (executed) return;
                            executed = true;
                            if ("POST".equals(method) && "/v1/families".equals(path)) {
                                code = 200;
                                body = "{}";
                            } else if ("PUT".equals(method) && path.startsWith("/v2/sync/")) {
                                CountDownLatch entered = putEntered;
                                CountDownLatch release = putRelease;
                                if (entered != null) entered.countDown();
                                if (release != null) {
                                    try {
                                        if (!release.await(5, TimeUnit.SECONDS)) {
                                            throw new RuntimeException("Timed out waiting for putRelease");
                                        }
                                    } catch (InterruptedException e) {
                                        Thread.currentThread().interrupt();
                                    }
                                }
                                code = 204;
                                body = "";
                                putCount.incrementAndGet();
                                CountDownLatch fin = putFinished;
                                if (fin != null) fin.countDown();
                            }
                        }

                        @Override public int getResponseCode() { ensureExecuted(); return code; }
                        @Override public InputStream getInputStream() { ensureExecuted(); return new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)); }
                        @Override public InputStream getErrorStream() { ensureExecuted(); return new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)); }
                    }

                    static volatile String blocked;
                    static volatile CountDownLatch acked = new CountDownLatch(0);
                    static volatile CountDownLatch release;
                    static volatile CountDownLatch entered;
                    static void barrier(String point) {
                        if (!point.equals(blocked)) return;
                        blocked = null;
                        entered.countDown();
                        try {
                            if (!release.await(5, TimeUnit.SECONDS)) throw new AssertionError(point);
                        } catch (InterruptedException e) { throw new AssertionError(e); }
                    }
                    static boolean idle(Object lock, Field... flags) throws Exception {
                        synchronized (lock) {
                            for (Field flag : flags) if (flag.getBoolean(null)) return false;
                            return true;
                        }
                    }

                    static void waitUntil(Callable<Boolean> cond, String msg) throws Exception {
                        long deadline = System.currentTimeMillis() + 5000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.call()) return;
                            Thread.sleep(10L);
                        }
                        throw new AssertionError("Timed out waiting for: " + msg);
                    }

                    public static void main(String[] args) {
                        try {
                            URL.setURLStreamHandlerFactory(protocol -> "https".equals(protocol) ? new URLStreamHandler() {
                                @Override protected URLConnection openConnection(URL u) { return new FakeConn(u); }
                            } : null);

                            Context ctx = new Context();
                            ctx.db = new SQLiteDatabase();
                            JobScheduler scheduler = new JobScheduler();
                            ctx.jobScheduler = scheduler;
                            FamilyIdentity id = FamilyIdentity.get(ctx);
                            id.ensure();
                            id.setCloudSyncEnabled(true);
                            CloudSyncClient.initialize(ctx);

                            Field lockF = CloudSyncClient.class.getDeclaredField("LOCK");
                            Field capPendingF = CloudSyncClient.class.getDeclaredField("capturePending");
                            Field capWorkerF = CloudSyncClient.class.getDeclaredField("captureWorkerScheduled");
                            Field capVerF = CloudSyncClient.class.getDeclaredField("captureVersion");
                            Field drainingF = CloudSyncClient.class.getDeclaredField("draining");
                            Field latestF = CloudSyncClient.class.getDeclaredField("latest");
                            Field retryF = CloudSyncClient.class.getDeclaredField("retrySnapshot");
                            Field capQueueF = CloudSyncClient.class.getDeclaredField("CAPTURE_QUEUE");
                            for (Field f : new Field[]{lockF, capPendingF, capWorkerF, capVerF, drainingF, latestF, retryF, capQueueF}) {
                                f.setAccessible(true);
                            }
                            final Object lock = lockF.get(null);
                            final ThreadPoolExecutor capQueue = (ThreadPoolExecutor) capQueueF.get(null);
                            final SharedPreferences prefs = ctx.getSharedPreferences("r2_sync_identity", 0);

                            // A failing synchronous commit must be irrelevant: the
                            // playback path uses apply() outside LOCK and still proceeds.
                            prefs.commitFails = true;
                            AtomicBoolean markerAppliedOutsideLock = new AtomicBoolean(false);
                            prefs.onApply = values -> {
                                if (Thread.holdsLock(lock)) throw new AssertionError("Dirty marker wrote prefs under LOCK");
                                if (Boolean.TRUE.equals(values.get("cloudDirty"))) markerAppliedOutsideLock.set(true);
                            };
                            CloudSyncClient.markCloudDirty(ctx);
                            prefs.commitFails = false;
                            if (!markerAppliedOutsideLock.get() || !prefs.getBoolean("cloudDirty", false)) {
                                throw new AssertionError("P2: asynchronous dirty marker failed to allow save preparation");
                            }

                            // =========================================================================
                            // P1a: Concurrent new onCommittedSave while an older PUT is completing 204
                            // =========================================================================
                            CountDownLatch put1Entered = new CountDownLatch(1);
                            CountDownLatch put1Release = new CountDownLatch(1);
                            CountDownLatch put1Done = new CountDownLatch(1);
                            putEntered = put1Entered;
                            putRelease = put1Release;
                            putFinished = put1Done;

                            CloudSyncClient.onCommittedSave(true);
                            if (!put1Entered.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1a: PUT 1 did not enter");
                            waitUntil(() -> idle(lock, capPendingF, capWorkerF), "P1a: capture 1 finishes");

                            // Block capture 2 in DB open to simulate process death before save 2 uploads
                            CountDownLatch capture2Entered = new CountDownLatch(1);
                            CountDownLatch capture2Release = new CountDownLatch(1);
                            ctx.onOpenDb = () -> {
                                capture2Entered.countDown();
                                try { capture2Release.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                            };

                            // Hook SharedPreferences.apply(): when save 2 applies cloudDirty=true,
                            // verify LOCK is not held and release PUT 1 concurrently so ACK races the marker.
                            final AtomicBoolean heldLockOnDirtyWrite = new AtomicBoolean(false);
                            final AtomicBoolean sawPut1Race = new AtomicBoolean(false);
                            prefs.onApply = puts -> {
                                if (Boolean.TRUE.equals(puts.get("cloudDirty")) && sawPut1Race.compareAndSet(false, true)) {
                                    heldLockOnDirtyWrite.set(Thread.holdsLock(lock));
                                    put1Release.countDown();
                                    // Give PUT 1 thread time to hit synchronized(LOCK) while save 2 holds LOCK
                                    try { Thread.sleep(40L); } catch (InterruptedException ignored) {}
                                }
                            };

                            // Trigger save 2 while PUT 1 completes 204
                            CloudSyncClient.onCommittedSave(false);
                            if (!put1Done.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1a: PUT 1 did not finish");
                            waitUntil(() -> idle(lock, drainingF), "P1a: PUT 1 drain finishes");
                            if (heldLockOnDirtyWrite.get()) {
                                throw new AssertionError("P1a: onCommittedSave wrote cloudDirty=true under LOCK");
                            }
                            if (!prefs.getBoolean("cloudDirty", false)) {
                                throw new AssertionError("P1a: Older PUT 1 cleared cloudDirty for concurrent newer save 2!");
                            }
                            if (!capture2Entered.await(5, TimeUnit.SECONDS)) {
                                throw new AssertionError("P1a: capture 2 did not start");
                            }

                            // Simulate restart semantics before save 2 uploads: reset in-memory state, keep persisted prefs
                            prefs.onApply = null;
                            putEntered = null;
                            putRelease = null;
                            putFinished = null;
                            ctx.onOpenDb = null;
                            CloudSyncClient.cancelPendingCloudSync();
                            capture2Release.countDown();
                            waitUntil(() -> idle(lock, capWorkerF), "P1a: capture 2 worker exits after cancel");
                            if (!CloudSyncClient.needsPersistentSync(ctx)) {
                                throw new AssertionError("P1a: Persisted dirty state lost across restart semantics!");
                            }

                            // =========================================================================
                            // P1b: Sibling caller markCloudDirty vs in-flight HTTP 204 PUT
                            // =========================================================================
                            SystemClock.nowMs += 60_000L;
                            CountDownLatch p1bEntered = new CountDownLatch(1);
                            CountDownLatch p1bRelease = new CountDownLatch(1);
                            CountDownLatch p1bDone = new CountDownLatch(1);
                            putEntered = p1bEntered;
                            putRelease = p1bRelease;
                            putFinished = p1bDone;

                            CloudSyncClient.onCommittedSave(true);
                            if (!p1bEntered.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1b: PUT did not enter");
                            waitUntil(() -> idle(lock, capPendingF), "P1b: capture finishes");

                            final AtomicBoolean markHeldLock = new AtomicBoolean(false);
                            prefs.onApply = puts -> {
                                if (Boolean.TRUE.equals(puts.get("cloudDirty"))) {
                                    markHeldLock.set(Thread.holdsLock(lock));
                                }
                            };
                            CloudSyncClient.markCloudDirty(ctx);
                            prefs.onApply = null;
                            p1bRelease.countDown();
                            if (!p1bDone.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1b: PUT did not finish");
                            waitUntil(() -> idle(lock, drainingF), "P1b: drain finishes");
                            if (markHeldLock.get()) throw new AssertionError("P1b: markCloudDirty wrote cloudDirty under LOCK");
                            if (!prefs.getBoolean("cloudDirty", false) || !CloudSyncClient.needsPersistentSync(ctx)) {
                                throw new AssertionError("P1b: Older PUT cleared cloudDirty set by markCloudDirty!");
                            }

                            // =========================================================================
                            // P1c: Stale capture (version 1) completes after save 2 (version 2) whose capture fails
                            // =========================================================================
                            CloudSyncClient.cancelPendingCloudSync();
                            SystemClock.nowMs += 60_000L;
                            putEntered = null;
                            putRelease = null;
                            CountDownLatch p1cPutDone = new CountDownLatch(1);
                            putFinished = p1cPutDone;
                            CountDownLatch cap1InDb = new CountDownLatch(1);
                            CountDownLatch cap1Release = new CountDownLatch(1);
                            AtomicInteger dbOpens = new AtomicInteger();
                            ctx.onOpenDb = () -> {
                                int n = dbOpens.incrementAndGet();
                                if (n == 1) {
                                    cap1InDb.countDown();
                                    try { cap1Release.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                                } else {
                                    throw new RuntimeException("simulated_transient_db_busy");
                                }
                            };

                            CloudSyncClient.onCommittedSave(true); // version 1
                            if (!cap1InDb.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1c: capture 1 did not open DB");
                            CloudSyncClient.onCommittedSave(true); // version 2 while capture 1 is in DB
                            cap1Release.countDown();
                            if (!p1cPutDone.await(5, TimeUnit.SECONDS)) throw new AssertionError("P1c: snapshot 1 PUT did not complete");
                            waitUntil(() -> idle(lock, capPendingF, capWorkerF, drainingF),
                                    "P1c: capture and drain settle");
                            ctx.onOpenDb = null;
                            if (!prefs.getBoolean("cloudDirty", false)) {
                                throw new AssertionError("P1c: Stale snapshot (v1) cleared cloudDirty even though v2 capture failed!");
                            }

                            // =========================================================================
                            // P2a: Rapid generation churn (>8 queue capacity) while G0 capture is blocked
                            // =========================================================================
                            CloudSyncClient.cancelPendingCloudSync();
                            SystemClock.nowMs += 60_000L;
                            putEntered = null;
                            putRelease = null;
                            CountDownLatch p2aPutDone = new CountDownLatch(1);
                            putFinished = p2aPutDone;

                            CountDownLatch g0InDb = new CountDownLatch(1);
                            CountDownLatch g0Release = new CountDownLatch(1);
                            AtomicBoolean firstOpen = new AtomicBoolean(true);
                            ctx.onOpenDb = () -> {
                                if (firstOpen.compareAndSet(true, false)) {
                                    g0InDb.countDown();
                                    try { g0Release.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                                }
                            };

                            CloudSyncClient.onCommittedSave(true); // G0 starts and blocks in DB
                            if (!g0InDb.await(5, TimeUnit.SECONDS)) throw new AssertionError("P2a: G0 did not enter DB");

                            // Churn 16 generations (2x the 8-entry queue cap) while G0 is still blocked
                            for (int i = 0; i < 16; i++) {
                                CloudSyncClient.cancelPendingCloudSync();
                                CloudSyncClient.onCommittedSave(true);
                            }
                            if (capQueue.getQueue().size() != 0) {
                                throw new AssertionError("P2a: Expected coalesced queue size 0, got " + capQueue.getQueue().size());
                            }
                            if (idle(lock, capPendingF)) {
                                throw new AssertionError("P2a: Expected current generation capturePending=true");
                            }

                            // Release G0 -> current generation (G16) MUST capture and upload!
                            g0Release.countDown();
                            if (!p2aPutDone.await(5, TimeUnit.SECONDS)) {
                                throw new AssertionError("P2a: Current generation capture/upload was dropped or stranded!");
                            }
                            waitUntil(() -> idle(lock, capPendingF, capWorkerF, drainingF),
                                    "P2a: current generation settles");
                            ctx.onOpenDb = null;
                            if (prefs.getBoolean("cloudDirty", true)) {
                                throw new AssertionError("P2a: Expected cloudDirty=false after G16 upload succeeded");
                            }

                            // =========================================================================
                            // P2b: Direct executor saturation -> explicit rejection clears capturePending
                            // =========================================================================
                            CloudSyncClient.cancelPendingCloudSync();
                            SystemClock.nowMs += 60_000L;
                            CountDownLatch blockerEntered = new CountDownLatch(1);
                            CountDownLatch blockerRelease = new CountDownLatch(1);
                            capQueue.execute(() -> {
                                blockerEntered.countDown();
                                try { blockerRelease.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                            });
                            if (!blockerEntered.await(5, TimeUnit.SECONDS)) throw new AssertionError("P2b: blocker did not start");
                            for (int i = 0; i < 8; i++) { // fill all 8 queue slots while worker thread is blocked
                                capQueue.execute(() -> {
                                    try { blockerRelease.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                                });
                            }
                            waitUntil(() -> capQueue.getQueue().size() == 8, "P2b: capture queue saturated to 8/8");

                            int jobsBefore = scheduler.scheduleCalls.get();
                            CloudSyncClient.onCommittedSave(true); // must reject cleanly, NOT silently strand capturePending
                            if (!idle(lock, capPendingF)) {
                                throw new AssertionError("P2b: capturePending stranded true after executor rejection!");
                            }
                            if (!idle(lock, capWorkerF)) {
                                throw new AssertionError("P2b: captureWorkerScheduled stranded true after executor rejection!");
                            }
                            if (!prefs.getBoolean("cloudDirty", false)) {
                                throw new AssertionError("P2b: cloudDirty lost on executor rejection!");
                            }
                            if (scheduler.scheduleCalls.get() <= jobsBefore) {
                                throw new AssertionError("P2b: ProgressSyncJobService.schedule not called on executor rejection!");
                            }

                            // Release blockers and confirm subsequent save captures & uploads cleanly
                            blockerRelease.countDown();
                            waitUntil(() -> capQueue.getQueue().isEmpty() && capQueue.getActiveCount() == 0,
                                    "P2b: blockers drained");
                            CountDownLatch p2bPutDone = new CountDownLatch(1);
                            putFinished = p2bPutDone;
                            CloudSyncClient.onCommittedSave(true);
                            if (!p2bPutDone.await(5, TimeUnit.SECONDS)) {
                                throw new AssertionError("P2b: Recovery upload after executor rejection did not run!");
                            }
                            waitUntil(() -> idle(lock, capPendingF, capWorkerF, drainingF),
                                    "P2b: recovery settles");
                            if (prefs.getBoolean("cloudDirty", true)) {
                                throw new AssertionError("P2b: Expected cloudDirty=false after recovery upload");
                            }

                            for (String point : new String[]{"worker", "marker"}) {
                                for (boolean newer : new boolean[]{false, true}) {
                                    SystemClock.nowMs += 60_000L;
                                    ctx.onOpenDb = null;
                                    acked = new CountDownLatch(1);
                                    entered = new CountDownLatch(1);
                                    release = new CountDownLatch(1);
                                    blocked = point;
                                    Thread caller = new Thread(() -> CloudSyncClient.onCommittedSave(true));
                                    caller.start();
                                    if (!entered.await(5, TimeUnit.SECONDS) || !acked.await(5, TimeUnit.SECONDS))
                                        throw new AssertionError("ACK did not precede " + point);
                                    if (newer) {
                                        ctx.onOpenDb = () -> { throw new RuntimeException("busy"); };
                                        CloudSyncClient.onCommittedSave(true);
                                    }
                                    release.countDown();
                                    caller.join(5000);
                                    if (caller.isAlive()) throw new AssertionError("marker deadlock");
                                    waitUntil(() -> idle(lock, capPendingF, capWorkerF, drainingF), point);
                                    if (prefs.getBoolean("cloudDirty", !newer) != newer)
                                        throw new AssertionError("wrong dirty state " + point + " newer=" + newer);
                                }
                            }

                            System.out.println("ALL_P1_P2_RACE_TESTS_OK");
                            System.exit(0);
                        } catch (Throwable t) {
                            t.printStackTrace();
                            System.exit(1);
                        }
                    }
                }
            """)

            java_files = sorted(str(p) for p in root.rglob("*.java"))
            compile_res = subprocess.run(
                ["javac", "-d", str(root)] + java_files,
                capture_output=True,
                text=True,
            )
            self.assertEqual(compile_res.returncode, 0, compile_res.stderr)

            run_res = subprocess.run(
                ["java", "-cp", str(root), "com.supertws.dubokutv.RaceTestDriver"],
                capture_output=True,
                text=True,
                timeout=30,
            )
            self.assertEqual(
                run_res.returncode,
                0,
                f"RaceTestDriver failed:\nSTDOUT:\n{run_res.stdout}\nSTDERR:\n{run_res.stderr}",
            )
            self.assertIn("ALL_P1_P2_RACE_TESTS_OK", run_res.stdout)


if __name__ == "__main__":
    unittest.main()
