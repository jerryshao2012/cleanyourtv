from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

PATCH = Path(__file__).resolve().parents[1]
JOB_JAVA = (PATCH / "ProgressSyncJobService.java").read_text()
JOB_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/ProgressSyncJobService.smali").read_text()
PANEL_JAVA = (PATCH / "FamilySyncPanel.java").read_text()
PANEL_SMALI = (PATCH / "smali_classes6/com/supertws/dubokutv/FamilySyncPanel.smali").read_text()
MERGER_JAVA = (PATCH / "CloudSnapshotMerger.java").read_text()
MERGER_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/CloudSnapshotMerger.smali").read_text()
CLOCK_JAVA = (PATCH / "FamilyClock.java").read_text()
CLOCK_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/FamilyClock.smali").read_text()
MATH_JAVA = (PATCH / "SyncClockMath.java").read_text()
MATH_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/SyncClockMath.smali").read_text()
LAN_JAVA = (PATCH / "LanSyncManager.java").read_text()
LAN_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
LAN_INCOMING_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
LAN_PUBLISH_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$5.smali").read_text()
CLIENT_JAVA = (PATCH / "CloudSyncClient.java").read_text()
CLIENT_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
CLIENT_DRAIN_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$2.smali").read_text()
CLIENT_READ_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$3.smali").read_text()


def method_body(source, signature):
    start = source.index(signature)
    opening = source.index("{", start)
    depth = 0
    for index in range(opening, len(source)):
        depth += source[index] == "{"
        depth -= source[index] == "}"
        if depth == 0:
            return source[opening + 1:index]
    raise AssertionError(f"Unclosed method: {signature}")


class SyncHardeningFixesTest(unittest.TestCase):
    def test_1_progress_sync_job_uses_shared_lock_and_generation_token(self):
        self.assertIn("private static final Object LOCK = new Object();", JOB_JAVA)
        self.assertIn("private static long activeGeneration;", JOB_JAVA)
        self.assertIn("boolean[] runStopped = new boolean[1];", JOB_JAVA)
        schedule = method_body(JOB_JAVA, "static void schedule(Context context)")
        self.assertIn("synchronized (LOCK)", schedule)
        start = method_body(JOB_JAVA, "public boolean onStartJob(final JobParameters params)")
        self.assertIn("generation = ++activeGeneration;", start)
        self.assertIn("activeGeneration == generation", start)
        stop = method_body(JOB_JAVA, "public boolean onStopJob(JobParameters params)")
        self.assertIn("activeGeneration++;", stop)

        self.assertIn("activeGeneration:J", JOB_SMALI)
        self.assertIn("currentRunStopped:[Z", JOB_SMALI)
        self.assertGreaterEqual(JOB_SMALI.count("monitor-enter"), 5)

    def test_2_family_sync_panel_validates_auth_generation_and_session_before_claim(self):
        self.assertIn("private final Object authLock = new Object();", PANEL_JAVA)
        self.assertIn("private long authGeneration;", PANEL_JAVA)
        self.assertIn("private String activeAuthSessionId = \"\";", PANEL_JAVA)
        poll = method_body(PANEL_JAVA, "private void pollAuth()")
        claim_idx = poll.index("FamilyAuthClient.claimFamily(id, ticket)")
        adopt_idx = poll.index("identity.adoptSignedInFamily(")
        self.assertIn("authGeneration != generation", poll[claim_idx:adopt_idx])
        self.assertIn("!id.equals(activeAuthSessionId)", poll[claim_idx:adopt_idx])
        stop = method_body(PANEL_JAVA, "private void stopAuthPolling(boolean cancel)")
        self.assertIn("authGeneration++;", stop)
        self.assertIn('activeAuthSessionId = "";', stop)

        self.assertIn("authGeneration:J", PANEL_SMALI)
        self.assertIn("activeAuthSessionId:Ljava/lang/String;", PANEL_SMALI)
        claim_smali_idx = PANEL_SMALI.index("FamilyAuthClient;->claimFamily")
        adopt_smali_idx = PANEL_SMALI.index("FamilyIdentity;->adoptSignedInFamily", claim_smali_idx)
        self.assertIn("authGeneration:J", PANEL_SMALI[claim_smali_idx:adopt_smali_idx])
        self.assertIn("activeAuthSessionId:Ljava/lang/String;", PANEL_SMALI[claim_smali_idx:adopt_smali_idx])

    def test_3_on_remote_progress_called_only_after_db_commit_and_close(self):
        merge = method_body(MERGER_JAVA, "static boolean merge(JSONObject snapshot)")
        self.assertGreater(merge.index("LanSyncManager.onRemoteProgress("), merge.index("db.setTransactionSuccessful();"))
        self.assertGreater(MERGER_SMALI.index("LanSyncManager;->onRemoteProgress("),
                           MERGER_SMALI.index("SQLiteDatabase;->setTransactionSuccessful()V"))

        lan_worker = LAN_JAVA.split("sIncomingExecutor.execute(", 1)[1].split("private void respondAllRecords", 1)[0]
        self.assertLess(lan_worker.index("db.insertWithOnConflict("), lan_worker.index("onRemoteProgress("))
        self.assertLess(lan_worker.index("db.close();"), lan_worker.index("onRemoteProgress("))
        self.assertLess(LAN_INCOMING_SMALI.index("SQLiteDatabase;->insertWithOnConflict"),
                        LAN_INCOMING_SMALI.index("LanSyncManager;->onRemoteProgress("))
        self.assertLess(LAN_INCOMING_SMALI.index("SQLiteDatabase;->close()V"),
                        LAN_INCOMING_SMALI.index("LanSyncManager;->onRemoteProgress("))

    def test_4_lan_inbound_packets_share_cloud_validation_and_http_url_rules(self):
        handle = method_body(LAN_JAVA, "private void handleIncomingJson(String jsonStr, String senderIp)")
        self.assertIn('json.optLong("progressInMillis", -1L)', handle)
        self.assertIn('json.optLong("durationInMillis", -1L)', handle)
        self.assertIn('json.optLong("modifiedAt", -1L)', handle)
        self.assertIn("CloudSnapshotMerger.isValidProgressFields(", handle)
        self.assertIn("CloudSnapshotMerger.resolveHttpUrl(posterUrl", handle)
        self.assertIn("CloudSnapshotMerger.resolveHttpUrl(detailPageUrl", handle)
        self.assertIn("CloudSnapshotMerger.resolveHttpUrl(videoPageUrl", handle)

        self.assertIn("CloudSnapshotMerger;->isValidProgressFields(", LAN_SMALI)
        self.assertIn("CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;", LAN_INCOMING_SMALI)

    def test_5_resume_hold_is_scoped_to_resumed_item(self):
        self.assertIn("private static volatile String sResumeSyncHoldKey = null;", LAN_JAVA)
        resume = method_body(LAN_JAVA, "public static void onActivityResume(Activity activity)")
        self.assertIn("sResumeSyncHoldKey = holdKey;", resume)
        skip = method_body(LAN_JAVA, "public static boolean skipUnchangedPlaybackSave(Object record)")
        self.assertIn("isResumeHoldMatch(sResumeSyncHoldKey, rec.b, rec.c)", skip)

        self.assertIn("sResumeSyncHoldKey:Ljava/lang/String;", LAN_SMALI)
        self.assertIn("isResumeHoldMatch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z", LAN_SMALI)

    def test_6_family_clock_binds_floor_to_boot_session_and_stays_api22_safe(self):
        self.assertIn("sessionMonotonicFloor(", CLOCK_JAVA)
        self.assertIn('"floorElapsed"', CLOCK_JAVA)
        self.assertIn('"floorBootCount"', CLOCK_JAVA)
        self.assertIn('"floorBootId"', CLOCK_JAVA)
        self.assertIn('"floorBootEpoch"', CLOCK_JAVA)
        self.assertIn("Build.VERSION.SDK_INT < 24", CLOCK_JAVA)
        self.assertIn("Settings.Global.BOOT_COUNT", CLOCK_JAVA)
        self.assertIn("sessionMonotonicFloor(", MATH_JAVA)

        self.assertIn("SyncClockMath;->sessionMonotonicFloor(JJJJJIILjava/lang/String;Ljava/lang/String;J)J", CLOCK_SMALI)
        self.assertIn('"floorElapsed"', CLOCK_SMALI)
        self.assertIn('"floorBootCount"', CLOCK_SMALI)
        self.assertIn('"floorBootId"', CLOCK_SMALI)
        self.assertIn('"floorBootEpoch"', CLOCK_SMALI)
        self.assertRegex(CLOCK_SMALI, r"const/16 [vp]\d+, 0x18")
        self.assertIn(".method static sessionMonotonicFloor(JJJJJIILjava/lang/String;Ljava/lang/String;J)J", MATH_SMALI)

    def test_7_lan_receiver_recovers_with_backoff_and_inbound_uses_bounded_executor(self):
        self.assertIn("new ThreadPoolExecutor(", LAN_JAVA)
        self.assertIn("new LinkedBlockingQueue<Runnable>(MAX_INCOMING_QUEUE)", LAN_JAVA)
        self.assertIn("new IncomingRejectedHandler()", LAN_JAVA)
        self.assertIn("sIncomingExecutor.execute(new IncomingTask(", LAN_JAVA)
        self.assertIn("scheduleReceiverRestartLocked()", LAN_JAVA)
        self.assertIn("ReceiverRestartRunnable", LAN_JAVA)
        stop = method_body(LAN_JAVA, "public synchronized void stopReceiver()")
        self.assertIn("mReceiverRestart.cancel(false)", stop)
        self.assertIn("mReceiverGeneration++", stop)

        self.assertTrue((PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable.smali").is_file())
        self.assertTrue((PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$IncomingTask.smali").is_file())
        self.assertTrue((PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$IncomingRejectedHandler.smali").is_file())
        self.assertIn("Ljava/util/concurrent/ThreadPoolExecutor;", LAN_SMALI)
        self.assertIn("scheduleReceiverRestartLocked()V", LAN_SMALI)

    def test_8_lan_dedupe_branch_triggers_throttled_cloud_save(self):
        publish = method_body(LAN_JAVA, "private static void publishPlaybackProgress(")
        dedupe = publish.split("Math.abs(progressMs - sLastSentProgressMs) < 2000", 1)[1].split("sLastSentName =", 1)[0]
        self.assertIn("CloudSyncClient.onCommittedSave(false);", dedupe)
        self.assertGreaterEqual(LAN_PUBLISH_SMALI.count("CloudSyncClient;->onCommittedSave(Z)V"), 3)

    def test_9_cloud_sync_client_decouples_read_upload_capture_and_caches_registration(self):
        self.assertIn("private static final ScheduledExecutorService UPLOAD_QUEUE", CLIENT_JAVA)
        self.assertIn("private static final ExecutorService CAPTURE_QUEUE", CLIENT_JAVA)
        self.assertIn("private static long drainGeneration;", CLIENT_JAVA)
        self.assertIn("private static volatile String registeredFamilyKey;", CLIENT_JAVA)
        drain_sched = method_body(CLIENT_JAVA, "private static void scheduleDrainLocked(long delayMs, boolean retryBackoff)")
        self.assertIn("UPLOAD_QUEUE.schedule(", drain_sched)
        self.assertIn("UPLOAD_QUEUE.execute(", drain_sched)
        reg = method_body(CLIENT_JAVA, "public static boolean registerFamily(String familyId, String secret)")
        self.assertNotIn("SystemClock.sleep(", reg)
        self.assertIn("registeredFamilyKey", reg)

        self.assertIn("UPLOAD_QUEUE:Ljava/util/concurrent/ScheduledExecutorService;", CLIENT_SMALI)
        self.assertIn("CAPTURE_QUEUE:Ljava/util/concurrent/ExecutorService;", CLIENT_SMALI)
        self.assertIn("drainGeneration:J", CLIENT_SMALI)
        self.assertIn("registeredFamilyKey:Ljava/lang/String;", CLIENT_SMALI)
        self.assertIn("CloudSyncClient;->access$", CLIENT_DRAIN_SMALI)
        self.assertIn("CloudSyncClient;->access$", CLIENT_READ_SMALI)

    def test_runtime_regression_behaviors_in_jvm(self):
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            stubs = {
                "android/content/ContentResolver.java": "package android.content; public class ContentResolver {}",
                "android/content/ContentValues.java": """
                    package android.content;
                    import java.util.*;
                    public class ContentValues {
                        public final Map<String, Object> values = new HashMap<>();
                        public void put(String k, String v) { values.put(k, v); }
                        public void put(String k, Long v) { values.put(k, v); }
                    }
                """,
                "android/content/Context.java": """
                    package android.content;
                    import android.database.sqlite.SQLiteDatabase;
                    public class Context {
                        public static final int MODE_PRIVATE = 0;
                        public static final String JOB_SCHEDULER_SERVICE = "jobscheduler";
                        private final SharedPreferences prefs = new SharedPreferences();
                        public final ContentResolver resolver = new ContentResolver();
                        public Object jobScheduler;
                        public SQLiteDatabase db;
                        public Context getApplicationContext() { return this; }
                        public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                        public Object getSystemService(String name) { return JOB_SCHEDULER_SERVICE.equals(name) ? jobScheduler : null; }
                        public ContentResolver getContentResolver() { return resolver; }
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
                        public synchronized int getInt(String k, int d) { return data.containsKey(k) ? (Integer) data.get(k) : d; }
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
                                    for (String r : removes) data.remove(r);
                                    data.putAll(puts);
                                }
                            }
                        }
                    }
                """,
                "android/content/ComponentName.java": "package android.content; public class ComponentName { public ComponentName(Context c, Class<?> cls) {} }",
                "android/app/job/JobParameters.java": "package android.app.job; public class JobParameters { public final int tag; public JobParameters(int t) { tag = t; } }",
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
                    public class JobScheduler {
                        public static final int RESULT_SUCCESS = 1;
                        public int scheduleCount;
                        public synchronized int schedule(JobInfo info) { scheduleCount++; return RESULT_SUCCESS; }
                    }
                """,
                "android/app/job/JobService.java": """
                    package android.app.job;
                    import android.content.Context;
                    import java.util.*;
                    public abstract class JobService extends Context {
                        public final List<Integer> finishedTags = Collections.synchronizedList(new ArrayList<>());
                        public Runnable onJobFinishedHook;
                        public abstract boolean onStartJob(JobParameters p);
                        public abstract boolean onStopJob(JobParameters p);
                        public void jobFinished(JobParameters p, boolean needsReschedule) {
                            finishedTags.add(p.tag);
                            if (onJobFinishedHook != null) onJobFinishedHook.run();
                        }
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
                    public class SQLiteDatabase {
                        public static final int CONFLICT_REPLACE = 5;
                        public boolean committed;
                        public boolean closed;
                        public void beginTransaction() { committed = false; }
                        public void setTransactionSuccessful() { committed = true; }
                        public void endTransaction() {}
                        public void close() { closed = true; }
                        public Cursor rawQuery(String sql, String[] args) {
                            return new Cursor() {
                                @Override public boolean moveToFirst() { return false; }
                                @Override public String getString(int i) { return ""; }
                                @Override public long getLong(int i) { return 0L; }
                                @Override public void close() {}
                            };
                        }
                        public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int c) { return 0; }
                        public long insertWithOnConflict(String t, String n, ContentValues cv, int c) { return 1L; }
                    }
                """,
                "android/os/Build.java": """
                    package android.os;
                    public class Build {
                        public static class VERSION { public static int SDK_INT = 22; }
                    }
                """,
                "android/os/SystemClock.java": """
                    package android.os;
                    public class SystemClock {
                        public static volatile long now = 100_000L;
                        public static long elapsedRealtime() { return now; }
                        public static void sleep(long ms) { try { Thread.sleep(Math.min(ms, 20L)); } catch (InterruptedException ignored) {} }
                    }
                """,
                "android/provider/Settings.java": """
                    package android.provider;
                    import android.content.ContentResolver;
                    public class Settings {
                        public static class Global {
                            public static final String BOOT_COUNT = "boot_count";
                            public static int mockBootCount = 1;
                            public static int getInt(ContentResolver cr, String key, int def) {
                                return BOOT_COUNT.equals(key) ? mockBootCount : def;
                            }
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
                        public static int i(String t, String m) { return 0; }
                        public static int w(String t, String m) { return 0; }
                    }
                """,
                "org/json/JSONArray.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONArray {
                        private final List<Object> items = new ArrayList<>();
                        public JSONArray() {}
                        public JSONArray(String raw) {}
                        public int length() { return items.size(); }
                        public JSONObject optJSONObject(int i) { Object v = i < items.size() ? items.get(i) : null; return v instanceof JSONObject ? (JSONObject) v : null; }
                        public String optString(int i, String d) { return i < items.size() && items.get(i) != null ? String.valueOf(items.get(i)) : d; }
                        public JSONArray put(Object v) { items.add(v); return this; }
                    }
                """,
                "org/json/JSONObject.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONObject {
                        private final Map<String, Object> map = new HashMap<>();
                        public JSONObject put(String k, Object v) { map.put(k, v); return this; }
                        public String optString(String k, String d) { Object v = map.get(k); return v == null ? d : String.valueOf(v); }
                        public long optLong(String k, long d) { Object v = map.get(k); return v instanceof Number ? ((Number) v).longValue() : d; }
                        public JSONArray optJSONArray(String k) { Object v = map.get(k); return v instanceof JSONArray ? (JSONArray) v : null; }
                        public JSONObject optJSONObject(String k) { Object v = map.get(k); return v instanceof JSONObject ? (JSONObject) v : null; }
                    }
                """,
                "com/supertws/dubokutv/CloudSyncClient.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import java.util.concurrent.CountDownLatch;
                    public final class CloudSyncClient {
                        public static volatile CountDownLatch blockNetworkLatch;
                        public static volatile CountDownLatch enteredNetworkLatch;
                        public static volatile boolean dirty;
                        public static void onNetworkAvailable(Context c) {
                            // Capture this run's gate before the caller can reset it for run 2.
                            CountDownLatch latch = blockNetworkLatch;
                            if (enteredNetworkLatch != null) enteredNetworkLatch.countDown();
                            if (latch != null) { try { latch.await(); } catch (InterruptedException ignored) {} }
                        }
                        public static boolean needsPersistentSync(Context c) { return dirty; }
                        public static void fetchOnHistory(Context c) {}
                        public static void cancelPendingCloudSync() {}
                    }
                """,
                "com/supertws/dubokutv/LanSyncManager.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    public final class LanSyncManager {
                        public static Context appCtx;
                        public static int remoteProgressCalls;
                        public static int handoffCalls;
                        public static int bumpCalls;
                        public static Context getAppContext() { return appCtx; }
                        public static void prepareRemote(Context c) {}
                        public static void acceptRemote(String n,String e,long p,String u,long m,SyncVersion v) {
                            if (!Thread.holdsLock(LanSyncManager.class)) throw new AssertionError("missing merge lock");
                            PlaybackSaveGuard.INSTANCE.block(n, m);
                            handoffCalls++;
                        }
                        public static void onRemoteProgress(String n, SyncVersion m) { remoteProgressCalls++; }
                        public static void bumpSyncVersion() { bumpCalls++; }
                        public static void onLanSyncSettingChanged(boolean e) {}
                    }
                """,
                "com/supertws/dubokutv/SyncVersion.java": """
                    package com.supertws.dubokutv;
                    public final class SyncVersion {
                        public final long utcMillis, logicalCounter;
                        public final String deviceId;
                        public SyncVersion(long u, long c, String d) { utcMillis = u; logicalCounter = c; deviceId = d; }
                        public static int compare(long u1, long c1, String d1, long u2, long c2, String d2) {
                            return Long.compare(u1, u2);
                        }
                    }
                """,
                "com/supertws/dubokutv/SyncVersionStore.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import org.json.JSONObject;
                    public final class SyncVersionStore {
                        public static SyncVersion fromJson(JSONObject o) { return null; }
                        public static SyncVersion get(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0, dev); }
                        static final java.util.concurrent.CountDownLatch bookkeeping = new java.util.concurrent.CountDownLatch(1);
                        static final java.util.concurrent.CountDownLatch resume = new java.util.concurrent.CountDownLatch(1);
                        public static void rememberRemote(Context c, String n, String d, SyncVersion v, String dev) {
                            if (Thread.holdsLock(LanSyncManager.class)) throw new AssertionError("preference lock");
                            bookkeeping.countDown();
                            try {
                                if (!resume.await(5, java.util.concurrent.TimeUnit.SECONDS)) throw new AssertionError();
                            } catch (InterruptedException e) { throw new AssertionError(e); }
                        }
                    }
                """,
                "com/supertws/dubokutv/SyncVersionSqlStore.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import android.database.sqlite.SQLiteDatabase;
                    public final class SyncVersionSqlStore {
                        public static void migrateLegacy(Context c) {}
                        public static SyncVersion get(SQLiteDatabase db, String n, String d, long m, String dev) { return new SyncVersion(m, 0, dev); }
                        public static void rememberRemote(SQLiteDatabase db, String n, String d, SyncVersion v, long m) {}
                    }
                """,
                "com/supertws/dubokutv/HardeningHarness.java": """
                    package com.supertws.dubokutv;
                    import android.app.job.JobParameters;
                    import android.app.job.JobScheduler;
                    import android.content.Context;
                    import android.database.sqlite.SQLiteDatabase;
                    import android.os.Build;
                    import android.os.SystemClock;
                    import android.provider.Settings;
                    import org.json.JSONArray;
                    import org.json.JSONObject;
                    import java.util.concurrent.CountDownLatch;
                    import java.util.concurrent.TimeUnit;
                    public final class HardeningHarness {
                        public static void main(String[] args) throws Exception {
                            // Finding 1a: schedule() arriving during jobFinished window must NOT be lost
                            JobScheduler scheduler = new JobScheduler();
                            ProgressSyncJobService svc = new ProgressSyncJobService();
                            svc.jobScheduler = scheduler;
                            CloudSyncClient.dirty = false;
                            CloudSyncClient.blockNetworkLatch = null;
                            CloudSyncClient.enteredNetworkLatch = null;
                            svc.onJobFinishedHook = () -> ProgressSyncJobService.schedule(svc);
                            svc.onStartJob(new JobParameters(1));
                            long deadline = System.currentTimeMillis() + 3000L;
                            while (scheduler.scheduleCount == 0 && System.currentTimeMillis() < deadline) Thread.sleep(10L);
                            if (scheduler.scheduleCount != 1) throw new AssertionError("Lost concurrent schedule() during jobFinished: " + scheduler.scheduleCount);

                            // Finding 1b: stale worker from run #1 must NOT call jobFinished after run #2 starts on same service
                            svc.onJobFinishedHook = null;
                            svc.finishedTags.clear();
                            scheduler.scheduleCount = 0;
                            CountDownLatch entered1 = new CountDownLatch(1);
                            CountDownLatch release1 = new CountDownLatch(1);
                            CloudSyncClient.enteredNetworkLatch = entered1;
                            CloudSyncClient.blockNetworkLatch = release1;
                            svc.onStartJob(new JobParameters(10));
                            if (!entered1.await(2, TimeUnit.SECONDS)) throw new AssertionError("Run 1 never started");
                            // Run 2 starts on the same service instance while Run 1 is still blocked
                            CloudSyncClient.enteredNetworkLatch = null;
                            CloudSyncClient.blockNetworkLatch = null;
                            svc.onStartJob(new JobParameters(20));
                            deadline = System.currentTimeMillis() + 3000L;
                            while (!svc.finishedTags.contains(20) && System.currentTimeMillis() < deadline) Thread.sleep(10L);
                            release1.countDown();
                            Thread.sleep(100L);
                            if (svc.finishedTags.contains(10)) throw new AssertionError("Stale worker called jobFinished for superseded run 10!");
                            if (!svc.finishedTags.contains(20)) throw new AssertionError("Active run 20 did not finish");

                            // Finding 3: CloudSnapshotMerger rollback must NOT invoke onRemoteProgress
                            Context mergeCtx = new Context();
                            mergeCtx.db = new SQLiteDatabase();
                            LanSyncManager.appCtx = mergeCtx;
                            LanSyncManager.remoteProgressCalls = 0;
                            LanSyncManager.handoffCalls = 0;
                            JSONObject validRow = new JSONObject().put("id", "ep1").put("name", "ShowA").put("episode", "1")
                                    .put("progressInMillis", 1000L).put("durationInMillis", 5000L).put("modifiedAt", 200L)
                                    .put("videoPageUrl", "https://video.example.org/1")
                                    .put("detailPageUrl", "https://video.example.org/detail")
                                    .put("posterUrl", "https://video.example.org/p.jpg");
                            JSONArray badRows = new JSONArray().put(validRow).put("not_an_object");
                            boolean threw = false;
                            try {
                                CloudSnapshotMerger.merge(new JSONObject().put("records", badRows));
                            } catch (IllegalArgumentException expected) {
                                threw = true;
                            }
                            if (!threw) throw new AssertionError("Expected merge rollback exception");
                            if (LanSyncManager.remoteProgressCalls != 0) throw new AssertionError("onRemoteProgress called before commit!");
                            if (LanSyncManager.handoffCalls != 0) throw new AssertionError("offerCloudHandoff called on rollback!");
                            // Valid commit invokes onRemoteProgress AFTER commit
                            assert !PlaybackSaveGuard.INSTANCE.blocksFlush("ShowA");
                            JSONObject snapshot = new JSONObject().put("records", new JSONArray().put(validRow));
                            Thread merger = new Thread(() -> CloudSnapshotMerger.merge(snapshot));
                            merger.start();
                            if (!SyncVersionStore.bookkeeping.await(3, TimeUnit.SECONDS)) throw new AssertionError("no commit");
                            synchronized (LanSyncManager.class) {
                                if (!PlaybackSaveGuard.INSTANCE.blocksFlush("ShowA")) throw new AssertionError("pause gap");
                                PlaybackSaveGuard.INSTANCE.onUserPlay("ShowA");
                            }
                            SyncVersionStore.resume.countDown();
                            merger.join(5000);
                            assert !PlaybackSaveGuard.INSTANCE.blocksFlush("ShowA");
                            if (LanSyncManager.remoteProgressCalls != 1) throw new AssertionError("Expected 1 onRemoteProgress after commit, got " + LanSyncManager.remoteProgressCalls);

                            // Finding 4: Shared progress & URL validation helpers
                            if (CloudSnapshotMerger.isValidProgressFields("Show", -1L, 100L, 100L, "", "")) throw new AssertionError("Negative progress accepted");
                            if (CloudSnapshotMerger.isValidProgressFields("Show", 10L, -1L, 100L, "", "")) throw new AssertionError("Negative duration accepted");
                            if (CloudSnapshotMerger.isValidProgressFields("Show", 10L, 100L, -1L, "", "")) throw new AssertionError("Negative modifiedAt accepted");
                            if (CloudSnapshotMerger.isHttpUrl("javascript:alert(1)")) throw new AssertionError("javascript: URL accepted");
                            if (CloudSnapshotMerger.isHttpUrl("file:///etc/passwd")) throw new AssertionError("file: URL accepted");
                            if (CloudSnapshotMerger.isHttpUrl("https://example.com/a")) throw new AssertionError("example.com URL accepted");
                            if (!"https://good.org/old".equals(CloudSnapshotMerger.resolveHttpUrl("javascript:bad", "https://good.org/old"))) {
                                throw new AssertionError("Fallback URL not preserved");
                            }
                            if (!"".equals(CloudSnapshotMerger.resolveHttpUrl("javascript:bad", null))) {
                                throw new AssertionError("Null fallback must yield empty string");
                            }

                            // Finding 6: FamilyClock resets persisted floor across API 22 reboot (elapsedRealtime drop) and API 24+ boot_count change
                            Context clockCtx = new Context();
                            Build.VERSION.SDK_INT = 22;
                            SystemClock.now = 50_000L;
                            long futureFloor = System.currentTimeMillis() + 3_600_000L;
                            clockCtx.getSharedPreferences("r2_sync_clock", 0).edit()
                                    .putLong("lastEffective", futureFloor)
                                    .putLong("floorElapsed", 90_000L) // > current 50_000L => reboot!
                                    .putInt("floorBootCount", -1)
                                    .apply();
                            long afterApi22Reboot = FamilyClock.now(clockCtx);
                            if (afterApi22Reboot >= futureFloor - 1_000_000L) {
                                throw new AssertionError("API 22 reboot kept stale future floor: " + afterApi22Reboot);
                            }

                            // API 24+ boot count change resets floor even when elapsedRealtime is larger
                            Build.VERSION.SDK_INT = 28;
                            Settings.Global.mockBootCount = 5;
                            SystemClock.now = 200_000L;
                            clockCtx.getSharedPreferences("r2_sync_clock", 0).edit()
                                    .putLong("lastEffective", futureFloor)
                                    .putLong("floorElapsed", 100_000L)
                                    .putInt("floorBootCount", 4)
                                    .apply();
                            long afterApi24Reboot = FamilyClock.now(clockCtx);
                            if (afterApi24Reboot >= futureFloor - 1_000_000L) {
                                throw new AssertionError("API 24+ boot count change kept stale future floor: " + afterApi24Reboot);
                            }
                        }
                    }
                """,
            }
            src_files = [
                str(PATCH / "ProgressSyncJobService.java"),
                str(PATCH / "CloudSnapshotMerger.java"),
                str(PATCH / "PlaybackSaveGuard.java"),
                str(PATCH / "PlaybackEvent.java"),
                str(PATCH / "FamilyClock.java"),
                str(PATCH / "SyncClockMath.java"),
                str(PATCH / "FamilyIdentity.java"),
            ]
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
            self.assertEqual(compile_res.returncode, 0, compile_res.stderr)
            run_res = subprocess.run(
                ["java", "-ea", "-cp", str(out), "com.supertws.dubokutv.HardeningHarness"],
                capture_output=True, text=True,
            )
            self.assertEqual(run_res.returncode, 0, run_res.stderr + run_res.stdout)


if __name__ == "__main__":
    unittest.main()
