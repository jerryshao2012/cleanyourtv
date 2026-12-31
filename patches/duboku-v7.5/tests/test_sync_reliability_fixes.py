from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

PATCH = Path(__file__).resolve().parents[1]
IDENTITY_JAVA = (PATCH / "FamilyIdentity.java").read_text()
IDENTITY_SMALI_3 = (PATCH / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali").read_text()
IDENTITY_SMALI_6 = (PATCH / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali").read_text()
PANEL_JAVA = (PATCH / "FamilySyncPanel.java").read_text()
PANEL_SMALI = (PATCH / "smali_classes6/com/supertws/dubokutv/FamilySyncPanel.smali").read_text()
CLIENT_JAVA = (PATCH / "CloudSyncClient.java").read_text()
CLIENT_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
CLIENT_READ_SMALI = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$3.smali").read_text()
LAN_JAVA = (PATCH / "LanSyncManager.java").read_text()
LAN_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
ANNOUNCE_SMALI_PATH = PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$AnnounceRunnable.smali"
JOB_JAVA = (PATCH / "ProgressSyncJobService.java").read_text()
JOB_SMALI = (PATCH / "smali_classes3/com/supertws/dubokutv/ProgressSyncJobService.smali").read_text()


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


def smali_method(source, signature):
    start = source.index(signature)
    end = source.index(".end method", start)
    return source[start:end]


class SyncReliabilityFixesTest(unittest.TestCase):
    def test_1_qr_signin_and_lan_enable_announce_roster_and_preserve_same_family_peers(self):
        # FamilyIdentity.join preserves peers when re-signing into the same family
        join_java = method_body(IDENTITY_JAVA, "public void join(String family, String secret, JSONArray devices)")
        self.assertIn('family.equals(prefs.getString(FAMILY, "")) ? new TreeSet<>(peers()) : new TreeSet<>()', join_java)
        join_smali = smali_method(IDENTITY_SMALI_3, ".method public join(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONArray;)V")
        self.assertIn("FamilyIdentity;->peers()Ljava/util/Set;", join_smali)
        self.assertEqual(IDENTITY_SMALI_3, IDENTITY_SMALI_6)

        # FamilySyncPanel removes redundant direct requestSyncFromLan() after setLanSyncEnabled(true)
        poll_java = method_body(PANEL_JAVA, "private void pollAuth()")
        self.assertIn("identity.setLanSyncEnabled(true);", poll_java)
        self.assertNotIn("LanSyncManager.requestSyncFromLan()", poll_java)
        claim_idx = PANEL_SMALI.index("FamilyIdentity;->adoptSignedInFamily(Ljava/lang/String;Ljava/lang/String;)V")
        claim_start = PANEL_SMALI.rindex(".method ", 0, claim_idx)
        poll_smali = PANEL_SMALI[claim_start:PANEL_SMALI.index(".end method", claim_idx)]
        self.assertIn("FamilyIdentity;->setLanSyncEnabled(Z)V", poll_smali)
        self.assertNotIn("LanSyncManager;->requestSyncFromLan()V", poll_smali)

        # LanSyncManager.onLanSyncSettingChanged(true) sends FAMILY_DISCOVER (never dead proactive offer) before REQUEST_SYNC
        toggle_java = method_body(LAN_JAVA, "public static void onLanSyncSettingChanged(boolean enabled)")
        self.assertIn("new AnnounceRunnable(manager.mContext)", toggle_java)
        announce_java = method_body(LAN_JAVA, "static void announceFamilyAndSyncNow(Context context)")
        self.assertNotIn("identity.offer(", announce_java)
        self.assertLess(announce_java.index("identity.discover(registerDiscoveryNonce())"), announce_java.index("requestSyncFromLan();"))

        self.assertTrue(ANNOUNCE_SMALI_PATH.is_file())
        self.assertIn("LanSyncManager;->announceFamilyAndSyncNow(Landroid/content/Context;)V", ANNOUNCE_SMALI_PATH.read_text())
        toggle_smali = smali_method(LAN_SMALI, ".method public static onLanSyncSettingChanged(Z)V")
        self.assertIn("Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;", toggle_smali)
        announce_smali = smali_method(LAN_SMALI, ".method static announceFamilyAndSyncNow(Landroid/content/Context;)V")
        self.assertNotIn("FamilyIdentity;->offer(Ljava/lang/String;)Lorg/json/JSONObject;", announce_smali)
        self.assertLess(announce_smali.index("FamilyIdentity;->discover(Ljava/lang/String;)Lorg/json/JSONObject;"),
                        announce_smali.index("LanSyncManager;->requestSyncFromLan()V"))

        # Adopting a FAMILY_OFFER that adds peers also triggers LAN sync immediately
        offer_java = LAN_JAVA.split('if ("FAMILY_OFFER".equals(action))', 1)[1].split('if ("TIME_PROBE".equals(action))', 1)[0]
        self.assertIn("requestSyncFromLan();", offer_java)
        offer_smali = LAN_SMALI.split('"FAMILY_OFFER"', 1)[1].split('"TIME_PROBE"', 1)[0]
        self.assertIn("LanSyncManager;->requestSyncFromLan()V", offer_smali)

    def test_2_cloud_read_gate_checks_read_scheduled_first_and_uses_try_finally_under_lock(self):
        fetch_java = method_body(CLIENT_JAVA, "private static void fetchKnownPeers(Context context, String reason)")
        self.assertNotIn('!"peer".equals(reason)', fetch_java)
        self.assertLess(fetch_java.index("if (readScheduled) return;"), fetch_java.index("READ_GATE.requestRead();"))
        self.assertIn("} finally {", fetch_java)
        # scheduledRead assignment occurs before the outer LOCK synchronized block ends
        lock_block = fetch_java[fetch_java.index("synchronized (LOCK)"):]
        self.assertIn("scheduledRead = QUEUE.schedule(", lock_block)

        fetch_smali = smali_method(CLIENT_SMALI, ".method private static fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V")
        self.assertNotIn('const-string v0, "peer"', fetch_smali)
        self.assertLess(fetch_smali.index("Lcom/supertws/dubokutv/CloudSyncClient;->readScheduled:Z"),
                        fetch_smali.index("CloudSyncGate;->requestRead()V"))
        schedule_idx = fetch_smali.index("Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRead:Ljava/util/concurrent/ScheduledFuture;")
        normal_exit_idx = fetch_smali.index("monitor-exit", schedule_idx)
        self.assertLess(schedule_idx, normal_exit_idx)
        # Read runnable balances completeRead + readScheduled and retries on unchecked exceptions
        self.assertIn("catch (RuntimeException e)", fetch_java)
        self.assertIn("} else if (aborted || !cloudSyncEnabled()) {", fetch_java)
        self.assertIn("Cloud read deferred: ", fetch_java)
        self.assertIn("Ljava/lang/RuntimeException;", CLIENT_READ_SMALI)
        self.assertIn("Cloud read deferred: ", CLIENT_READ_SMALI)
        self.assertIn(".catchall {", CLIENT_READ_SMALI)
        self.assertGreaterEqual(CLIENT_READ_SMALI.count("CloudSyncGate;->completeRead(JZ)V"), 2)
        self.assertGreaterEqual(CLIENT_READ_SMALI.count("ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;"), 2)

    def test_3_family_identity_caches_per_app_context_and_synchronizes_on_static_lock(self):
        self.assertIn("private static final Object LOCK = new Object();", IDENTITY_JAVA)
        get_java = method_body(IDENTITY_JAVA, "public static FamilyIdentity get(Context context)")
        self.assertIn("synchronized (LOCK)", get_java)
        self.assertIn("cachedInstance == null || cachedContext != app", get_java)
        for sig in ("public void ensure()", "public Set<String> peers()", "public boolean adopt(JSONObject offer)",
                    "public void addPeer(String id)", "public void join(String family, String secret, JSONArray devices)"):
            self.assertIn("synchronized (LOCK)", method_body(IDENTITY_JAVA, sig), sig)
        # Toggle setters release LOCK before invoking CloudSyncClient / LanSyncManager
        set_cloud = method_body(IDENTITY_JAVA, "public void setCloudSyncEnabled(boolean enabled)")
        self.assertLess(set_cloud.rindex("}"), set_cloud.index("CloudSyncClient.cancelPendingCloudSync();"))
        set_lan = method_body(IDENTITY_JAVA, "public void setLanSyncEnabled(boolean enabled)")
        self.assertLess(set_lan.rindex("}"), set_lan.index("LanSyncManager.onLanSyncSettingChanged(enabled);"))

        self.assertIn(".field private static final LOCK:Ljava/lang/Object;", IDENTITY_SMALI_3)
        get_smali = smali_method(IDENTITY_SMALI_3, ".method public static get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;")
        self.assertIn("sget-object v1, Lcom/supertws/dubokutv/FamilyIdentity;->LOCK:Ljava/lang/Object;", get_smali)
        self.assertIn("monitor-enter v1", get_smali)
        self.assertIn("sget-object v2, Lcom/supertws/dubokutv/FamilyIdentity;->cachedInstance:Lcom/supertws/dubokutv/FamilyIdentity;", get_smali)

    def test_4_unicast_udp_replies_do_not_also_broadcast(self):
        send_java = method_body(LAN_JAVA, "private static boolean sendUdpPacketResult(String jsonStr, String directIp)")
        self.assertIn("if (directIp != null && !directIp.isEmpty())", send_java)
        self.assertIn("} else {", send_java)
        self.assertLess(send_java.index("} else {"), send_java.index('"255.255.255.255"'))

        send_smali = smali_method(LAN_SMALI, ".method private static sendUdpPacketResult(Ljava/lang/String;Ljava/lang/String;)Z")
        unicast_part = send_smali.split('"255.255.255.255"', 1)[0]
        self.assertRegex(unicast_part, r"goto :goto_\w+")

    def test_5_device_id_initialized_before_receiver_starts(self):
        get_inst_java = method_body(LAN_JAVA, "public static LanSyncManager getInstance(Context context)")
        self.assertLess(get_inst_java.index("sCurrentDeviceId = identity.deviceId();"),
                        get_inst_java.index("sInstance.startReceiver();"))
        start_java = method_body(LAN_JAVA, "public synchronized void startReceiver()")
        self.assertLess(start_java.index("sCurrentDeviceId = identity.deviceId();"),
                        start_java.index("mReceiverRunning = true;"))

        get_inst_smali = smali_method(LAN_SMALI, ".method public static getInstance(Landroid/content/Context;)Lcom/supertws/dubokutv/LanSyncManager;")
        self.assertLess(get_inst_smali.index("sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;"),
                        get_inst_smali.index("LanSyncManager;->startReceiver()V"))
        start_smali = smali_method(LAN_SMALI, ".method public declared-synchronized startReceiver()V")
        self.assertLess(start_smali.index("sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;"),
                        start_smali.index("iput-boolean v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z"))

    def test_6_pause_urgency_always_marked_and_resume_hold_uses_monotonic_clock(self):
        pause_java = method_body(LAN_JAVA, "public static void onActivityPause(Activity activity)")
        self.assertLess(pause_java.index("CloudSyncClient.markPauseUrgent();"),
                        pause_java.index("if (!flushActivePlayback()) CloudSyncClient.onActivityPause();"))
        mark_java = method_body(CLIENT_JAVA, "public static void markPauseUrgent()")
        self.assertIn("pauseUrgentUntilMs = SystemClock.elapsedRealtime() + 10_000L;", mark_java)

        pause_smali = smali_method(LAN_SMALI, ".method public static onActivityPause(Landroid/app/Activity;)V")
        self.assertLess(pause_smali.index("CloudSyncClient;->markPauseUrgent()V"),
                        pause_smali.index("LanSyncManager;->flushActivePlayback()Z"))
        self.assertIn(".method public static markPauseUrgent()V", CLIENT_SMALI)

        resume_java = method_body(LAN_JAVA, "public static void onActivityResume(Activity activity)")
        self.assertIn("SystemClock.elapsedRealtime() + RESUME_SYNC_HOLD_MS", resume_java)
        self.assertNotIn("currentTimeMillis", resume_java)
        skip_java = method_body(LAN_JAVA, "public static boolean skipUnchangedPlaybackSave(Object record)")
        self.assertIn("SystemClock.elapsedRealtime() < sResumeSyncHoldUntilMs", skip_java)
        self.assertNotIn("currentTimeMillis", skip_java)

        resume_smali = smali_method(LAN_SMALI, ".method public static onActivityResume(Landroid/app/Activity;)V")
        self.assertIn("Landroid/os/SystemClock;->elapsedRealtime()J", resume_smali)
        self.assertNotIn("currentTimeMillis", resume_smali)
        skip_smali = smali_method(LAN_SMALI, ".method public static skipUnchangedPlaybackSave(Ljava/lang/Object;)Z")
        self.assertIn("Landroid/os/SystemClock;->elapsedRealtime()J", skip_smali)
        self.assertNotIn("currentTimeMillis", skip_smali)

    def test_7_progress_sync_job_clears_reschedule_on_stop(self):
        stop_java = method_body(JOB_JAVA, "public boolean onStopJob(JobParameters params)")
        self.assertIn("reschedule = false;", stop_java)
        stop_smali = smali_method(JOB_SMALI, ".method public onStopJob(Landroid/app/job/JobParameters;)Z")
        self.assertRegex(stop_smali, r"sput-boolean [vp]\d+, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z")

    def test_runtime_behavior_in_jvm(self):
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            stubs = {
                "android/content/Context.java": """
                    package android.content;
                    public class Context {
                        public static final int MODE_PRIVATE = 0;
                        public static final String JOB_SCHEDULER_SERVICE = "jobscheduler";
                        private final SharedPreferences prefs = new SharedPreferences();
                        public Context getApplicationContext() { return this; }
                        public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                        public Object getSystemService(String name) { return null; }
                    }
                """,
                "android/content/SharedPreferences.java": """
                    package android.content;
                    import java.util.*;
                    public class SharedPreferences {
                        private final Map<String, Object> data = new HashMap<>();
                        public volatile boolean throwOnContains;
                        public synchronized boolean contains(String k) {
                            if (throwOnContains) throw new RuntimeException("simulated_unchecked_read_failure");
                            return data.containsKey(k);
                        }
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
                            public void apply() {
                                synchronized (SharedPreferences.this) {
                                    for (String r : removes) data.remove(r);
                                    data.putAll(puts);
                                }
                            }
                            public boolean commit() { apply(); return true; }
                        }
                    }
                """,
                "android/content/ComponentName.java": """
                    package android.content;
                    public class ComponentName { public ComponentName(Context c, Class<?> cls) {} }
                """,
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
                    public class JobScheduler {
                        public static final int RESULT_SUCCESS = 1;
                        public int schedule(JobInfo info) { return RESULT_SUCCESS; }
                    }
                """,
                "android/app/job/JobService.java": """
                    package android.app.job;
                    import android.content.Context;
                    public abstract class JobService extends Context {
                        public abstract boolean onStartJob(JobParameters p);
                        public abstract boolean onStopJob(JobParameters p);
                        public void jobFinished(JobParameters p, boolean needsReschedule) {}
                    }
                """,
                "android/os/SystemClock.java": """
                    package android.os;
                    public class SystemClock {
                        public static long now = 1000L;
                        public static long elapsedRealtime() { return now; }
                        public static void sleep(long ms) {}
                    }
                """,
                "android/util/Base64.java": """
                    package android.util;
                    public class Base64 {
                        public static final int URL_SAFE = 8, NO_WRAP = 2, NO_PADDING = 1;
                        public static String encodeToString(byte[] b, int flags) {
                            return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(b);
                        }
                        public static byte[] decode(String s, int flags) {
                            return java.util.Base64.getUrlDecoder().decode(s);
                        }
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
                        public JSONArray put(Object v) { items.add(v); return this; }
                        @Override public String toString() {
                            StringBuilder sb = new StringBuilder("[");
                            for (int i = 0; i < items.size(); i++) {
                                if (i > 0) sb.append(",");
                                sb.append("\\"").append(items.get(i)).append("\\"");
                            }
                            return sb.append("]").toString();
                        }
                    }
                """,
                "org/json/JSONObject.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONObject {
                        private final Map<String, Object> map = new HashMap<>();
                        public JSONObject put(String k, Object v) { map.put(k, v); return this; }
                        public String optString(String k, String d) { Object v = map.get(k); return v == null ? d : String.valueOf(v); }
                        public JSONArray optJSONArray(String k) { Object v = map.get(k); return v instanceof JSONArray ? (JSONArray) v : null; }
                    }
                """,
                "com/supertws/dubokutv/CloudSyncClient.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    public final class CloudSyncClient {
                        public static int historyFetches, cancels;
                        public static void fetchOnHistory(Context c) { historyFetches++; }
                        public static void cancelPendingCloudSync() { cancels++; }
                        public static void onNetworkAvailable(Context c) {}
                        public static boolean needsPersistentSync(Context c) { return false; }
                    }
                """,
                "com/supertws/dubokutv/LanSyncManager.java": """
                    package com.supertws.dubokutv;
                    public final class LanSyncManager {
                        public static int lanToggleCalls;
                        public static boolean lastLanEnabled;
                        public static void onLanSyncSettingChanged(boolean enabled) {
                            lanToggleCalls++;
                            lastLanEnabled = enabled;
                        }
                    }
                """,
                "com/supertws/dubokutv/RuntimeHarness.java": """
                    package com.supertws.dubokutv;
                    import android.app.job.JobParameters;
                    import android.content.Context;
                    import java.lang.reflect.Field;
                    import java.util.*;
                    import java.util.concurrent.*;
                    public final class RuntimeHarness {
                        public static void main(String[] args) throws Exception {
                            // 1 & 3: Singleton per ApplicationContext + test isolation + concurrency + same-family peer preservation
                            Context ctx1 = new Context();
                            Context ctx2 = new Context();
                            FamilyIdentity id1a = FamilyIdentity.get(ctx1);
                            FamilyIdentity id1b = FamilyIdentity.get(ctx1);
                            FamilyIdentity id2 = FamilyIdentity.get(ctx2);
                            if (id1a != id1b) throw new AssertionError("Expected same cached instance for same ApplicationContext");
                            if (id1a == id2) throw new AssertionError("Expected isolated instance for distinct Context");

                            String family1 = id1a.familyId();
                            String secret1 = id1a.familySecret();
                            String peerA = "00000000-0000-0000-0000-000000000001";
                            String peerB = "00000000-0000-0000-0000-000000000002";
                            id1a.addPeer(peerA);
                            id1a.addPeer(peerB);
                            // Re-sign into SAME family preserves peers
                            id1a.adoptSignedInFamily(family1, secret1);
                            if (!id1a.peers().contains(peerA) || !id1a.peers().contains(peerB)) {
                                throw new AssertionError("Same-family adoptSignedInFamily wiped peers: " + id1a.peers());
                            }
                            // Sign into DIFFERENT family clears old peers
                            String family2 = "00000000-0000-0000-0000-000000000099";
                            id1a.adoptSignedInFamily(family2, secret1);
                            if (!id1a.peers().isEmpty()) {
                                throw new AssertionError("Different-family adoptSignedInFamily kept stale peers: " + id1a.peers());
                            }

                            // Concurrent addPeer across multiple threads calling FamilyIdentity.get(ctx2)
                            ExecutorService pool = Executors.newFixedThreadPool(8);
                            List<String> expectedPeers = new ArrayList<>();
                            CountDownLatch start = new CountDownLatch(1);
                            List<Future<?>> futures = new ArrayList<>();
                            for (int i = 1; i <= 16; i++) {
                                final String peer = String.format(Locale.US, "00000000-0000-0000-0000-%012d", i);
                                expectedPeers.add(peer);
                                futures.add(pool.submit(() -> {
                                    try { start.await(); } catch (InterruptedException ignored) {}
                                    FamilyIdentity.get(ctx2).addPeer(peer);
                                }));
                            }
                            start.countDown();
                            for (Future<?> f : futures) f.get();
                            pool.shutdown();
                            Set<String> actualPeers = FamilyIdentity.get(ctx2).peers();
                            if (!actualPeers.containsAll(expectedPeers)) {
                                throw new AssertionError("Lost concurrent peer updates: got " + actualPeers.size());
                            }

                            // 7: ProgressSyncJobService.onStopJob clears reschedule flag
                            ProgressSyncJobService service = new ProgressSyncJobService();
                            Field runningF = ProgressSyncJobService.class.getDeclaredField("running");
                            Field rescheduleF = ProgressSyncJobService.class.getDeclaredField("reschedule");
                            runningF.setAccessible(true);
                            rescheduleF.setAccessible(true);
                            runningF.setBoolean(null, true);
                            ProgressSyncJobService.schedule(ctx1);
                            if (!rescheduleF.getBoolean(null)) throw new AssertionError("Expected reschedule=true while running");
                            boolean wantsReschedule = service.onStopJob(new JobParameters());
                            if (!wantsReschedule) throw new AssertionError("onStopJob must return true");
                            if (rescheduleF.getBoolean(null)) throw new AssertionError("onStopJob must clear static reschedule flag");
                            if (runningF.getBoolean(null)) throw new AssertionError("onStopJob must clear static running flag");
                        }
                    }
                """,
            }
            src_files = [str(PATCH / "FamilyIdentity.java"), str(PATCH / "ProgressSyncJobService.java")]
            for rel, content in stubs.items():
                target = root / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(content)
                src_files.append(str(target))
            out = root / "out"
            out.mkdir()
            compile_res = subprocess.run(
                ["javac", "-source", "8", "-target", "8", "-d", str(out)] + src_files,
                capture_output=True, text=True
            )
            self.assertEqual(compile_res.returncode, 0, compile_res.stderr)
            run_res = subprocess.run(
                ["java", "-ea", "-cp", str(out), "com.supertws.dubokutv.RuntimeHarness"],
                capture_output=True, text=True
            )
            self.assertEqual(run_res.returncode, 0, run_res.stderr + run_res.stdout)

    def test_cloud_sync_client_gate_and_pause_urgency_in_jvm(self):
        if not shutil.which("javac") or not shutil.which("java"):
            self.skipTest("JDK not available")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            stubs = {
                "android/content/Context.java": """
                    package android.content;
                    import android.database.sqlite.SQLiteDatabase;
                    public class Context {
                        public static final int MODE_PRIVATE = 0;
                        private final SharedPreferences prefs = new SharedPreferences();
                        public Context getApplicationContext() { return this; }
                        public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                        public SQLiteDatabase openOrCreateDatabase(String name, int mode, Object f) { return null; }
                        public android.content.res.Resources getResources() { return null; }
                        public String getPackageName() { return "com.supertws.dubokutv"; }
                    }
                """,
                "android/content/res/Resources.java": """
                    package android.content.res;
                    import java.io.InputStream;
                    public class Resources {
                        public int getIdentifier(String n, String t, String p) { return 0; }
                        public InputStream openRawResource(int id) { return null; }
                    }
                """,
                "android/content/SharedPreferences.java": """
                    package android.content;
                    import java.util.*;
                    public class SharedPreferences {
                        private final Map<String, Object> data = new HashMap<>();
                        public volatile boolean throwOnContains;
                        public synchronized boolean contains(String k) {
                            if (throwOnContains) throw new RuntimeException("simulated_unchecked_read_failure");
                            return data.containsKey(k);
                        }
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
                            public void apply() {
                                synchronized (SharedPreferences.this) {
                                    for (String r : removes) data.remove(r);
                                    data.putAll(puts);
                                }
                            }
                            public boolean commit() { apply(); return true; }
                        }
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
                        public Cursor rawQuery(String sql, String[] args) { return null; }
                        public void close() {}
                    }
                """,
                "android/os/Build.java": """
                    package android.os;
                    public class Build {
                        public static final String MANUFACTURER = "", BRAND = "", MODEL = "", DEVICE = "", PRODUCT = "";
                        public static final class VERSION { public static final int SDK_INT = 30; }
                        public static final class VERSION_CODES { public static final int LOLLIPOP_MR1 = 22; }
                    }
                """,
                "android/os/SystemClock.java": """
                    package android.os;
                    public class SystemClock {
                        public static volatile long now = 50_000L;
                        public static long elapsedRealtime() { return now; }
                        public static void sleep(long ms) {}
                    }
                """,
                "android/util/Base64.java": """
                    package android.util;
                    public class Base64 {
                        public static final int URL_SAFE = 8, NO_WRAP = 2, NO_PADDING = 1;
                        public static String encodeToString(byte[] b, int flags) {
                            return java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(b);
                        }
                        public static byte[] decode(String s, int flags) {
                            return java.util.Base64.getUrlDecoder().decode(s);
                        }
                    }
                """,
                "android/util/Log.java": """
                    package android.util;
                    public class Log {
                        public static int i(String t, String m) { return 0; }
                        public static int w(String t, String m) { return 0; }
                        public static int w(String t, String m, Throwable e) { return 0; }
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
                        public String optString(int i, String d) { return d; }
                        public JSONObject optJSONObject(int i) { return null; }
                        public JSONObject getJSONObject(int i) { return null; }
                        public JSONArray put(Object v) { items.add(v); return this; }
                    }
                """,
                "org/json/JSONObject.java": """
                    package org.json;
                    import java.util.*;
                    public class JSONObject {
                        private final Map<String, Object> map = new HashMap<>();
                        public JSONObject() {}
                        public JSONObject(String raw) {}
                        public JSONObject put(String k, Object v) { map.put(k, v); return this; }
                        public String optString(String k) { return optString(k, ""); }
                        public String optString(String k, String d) { Object v = map.get(k); return v == null ? d : String.valueOf(v); }
                        public JSONArray optJSONArray(String k) { Object v = map.get(k); return v instanceof JSONArray ? (JSONArray) v : null; }
                    }
                """,
                "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 0L; } public static void observeServerTime(Context c, long s, long a, long b) {} }",
                "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class LanSyncManager { public static Context getAppContext() { return null; } public static boolean mergeCloudSnapshot(JSONObject s, String p) { return false; } public static void syncLanClock() {} public static void onLanSyncSettingChanged(boolean e) {} }",
                "com/supertws/dubokutv/ProgressSnapshot.java": "package com.supertws.dubokutv; import org.json.*; public final class ProgressSnapshot { public final String familyId, deviceId; public ProgressSnapshot(String f, String d, long t, JSONArray r) { familyId = f; deviceId = d; } public JSONObject toJson() { return new JSONObject(); } public static boolean valid(JSONObject o) { return true; } public static String normalizeUrl(String u) { return u == null ? \"\" : u; } }",
                "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
                "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class SyncVersionStore { public static Object get(Context c, String n, String d, long m, String dev) { return null; } public static JSONObject toJson(Object v) { return new JSONObject(); } }",
                "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static Object get(SQLiteDatabase db,String n,String d,long m,String dev){return null;} }",
                "com/supertws/dubokutv/CloudClientHarness.java": """
                    package com.supertws.dubokutv;
                    import android.content.Context;
                    import android.os.SystemClock;
                    import java.lang.reflect.Field;
                    public final class CloudClientHarness {
                        public static void main(String[] args) throws Exception {
                            Context ctx = new Context();
                            FamilyIdentity id = FamilyIdentity.get(ctx);
                            id.ensure();
                            id.setCloudSyncEnabled(true);
                            CloudSyncClient.initialize(ctx);

                            // Finding 6: markPauseUrgent sets 10s window without incrementing captureVersion
                            Field pauseF = CloudSyncClient.class.getDeclaredField("pauseUrgentUntilMs");
                            Field capVerF = CloudSyncClient.class.getDeclaredField("captureVersion");
                            pauseF.setAccessible(true);
                            capVerF.setAccessible(true);
                            long beforeVer = capVerF.getLong(null);
                            SystemClock.now = 123_456L;
                            CloudSyncClient.markPauseUrgent();
                            if (pauseF.getLong(null) != 133_456L) throw new AssertionError("Wrong pauseUrgentUntilMs: " + pauseF.getLong(null));
                            if (capVerF.getLong(null) != beforeVer) throw new AssertionError("markPauseUrgent must not trigger duplicate flush");

                            // Finding 2: peer fetch while readScheduled==true must NOT advance READ_GATE.requested
                            Field gateF = CloudSyncClient.class.getDeclaredField("READ_GATE");
                            Field schedF = CloudSyncClient.class.getDeclaredField("readScheduled");
                            Field reqF = CloudSyncGate.class.getDeclaredField("requested");
                            gateF.setAccessible(true);
                            schedF.setAccessible(true);
                            reqF.setAccessible(true);
                            CloudSyncGate gate = (CloudSyncGate) gateF.get(null);

                            // Schedule startup read (2000ms delay), then invoke peer fetch while already scheduled
                            long reqBefore = reqF.getLong(gate);
                            CloudSyncClient.fetchOnStartup(ctx);
                            long reqAfterStartup = reqF.getLong(gate);
                            if (reqAfterStartup != reqBefore + 1) throw new AssertionError("Expected 1 requestRead on startup");
                            CloudSyncClient.fetchKnownPeers(ctx);
                            if (reqF.getLong(gate) != reqAfterStartup) {
                                throw new AssertionError("Peer fetch while readScheduled==true leaked READ_GATE.requested");
                            }
                            CloudSyncClient.cancelPendingCloudSync();

                            // Finding 2: early exit when cloudSyncEnabled turns false mid-read must release readScheduled & READ_GATE without scheduling a retry
                            Field futureF = CloudSyncClient.class.getDeclaredField("scheduledRead");
                            Field retryCountF = CloudSyncClient.class.getDeclaredField("readRetryCount");
                            Field genF = CloudSyncClient.class.getDeclaredField("cloudGeneration");
                            futureF.setAccessible(true);
                            retryCountF.setAccessible(true);
                            genF.setAccessible(true);

                            ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudSyncEnabled", true).apply();
                            CloudSyncClient.fetchOnHistory(ctx);
                            // Flip pref directly (bypassing cancelPendingCloudSync) so runnable hits !cloudSyncEnabled() early exit
                            ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudSyncEnabled", false).apply();
                            long deadline = System.currentTimeMillis() + 3000L;
                            while (schedF.getBoolean(null) && System.currentTimeMillis() < deadline) Thread.sleep(20L);
                            if (schedF.getBoolean(null)) throw new AssertionError("Early exit leaked readScheduled=true");
                            if (futureF.get(null) != null) throw new AssertionError("Early exit must not schedule retry");
                            if (retryCountF.getInt(null) != 0) throw new AssertionError("Early exit must not increment readRetryCount");
                            if (!gate.mayUpload()) throw new AssertionError("Early exit leaked READ_GATE.mayUpload()==false");

                            // Finding 2 follow-up: stale generation early exit must NOT schedule a retry or mutate newer generation state
                            Field lastFinF = CloudSyncClient.class.getDeclaredField("lastReadFinishedAt");
                            lastFinF.setAccessible(true);
                            lastFinF.setLong(null, SystemClock.now - 1_900L); // 100ms throttle delay so we can bump generation before run()
                            ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudSyncEnabled", true).apply();
                            CloudSyncClient.fetchOnHistory(ctx);
                            java.util.concurrent.ScheduledFuture<?> staleTask = (java.util.concurrent.ScheduledFuture<?>) futureF.get(null);
                            if (staleTask == null) throw new AssertionError("Expected scheduled read");
                            // Bump generation & reset state as a newer disable/enable cycle would, while letting the stale task execute
                            genF.setLong(null, genF.getLong(null) + 1L);
                            schedF.setBoolean(null, false);
                            futureF.set(null, null);
                            staleTask.get(3, java.util.concurrent.TimeUnit.SECONDS); // wait for stale runnable to run & exit early
                            if (schedF.getBoolean(null) || futureF.get(null) != null || retryCountF.getInt(null) != 0) {
                                throw new AssertionError("Stale generation unexpectedly scheduled retry or mutated state");
                            }
                            lastFinF.setLong(null, 0L);
                            CloudSyncClient.cancelPendingCloudSync();

                            // Finding 2 follow-up: unexpected RuntimeException in read body while active & enabled must completeRead(false) AND schedule backoff retry
                            android.content.SharedPreferences prefs = ctx.getSharedPreferences("r2_sync_identity", 0);
                            prefs.edit().putBoolean("cloudSyncEnabled", true).apply();
                            prefs.throwOnContains = true;
                            try {
                                CloudSyncClient.fetchOnHistory(ctx);
                                deadline = System.currentTimeMillis() + 3000L;
                                while (retryCountF.getInt(null) == 0 && System.currentTimeMillis() < deadline) Thread.sleep(20L);
                                if (retryCountF.getInt(null) != 1) {
                                    throw new AssertionError("Unchecked exception did not schedule backoff retry (readRetryCount=" + retryCountF.getInt(null) + ")");
                                }
                                if (!schedF.getBoolean(null)) throw new AssertionError("Expected readScheduled=true for scheduled retry");
                                java.util.concurrent.ScheduledFuture<?> retryFuture = (java.util.concurrent.ScheduledFuture<?>) futureF.get(null);
                                if (retryFuture == null) throw new AssertionError("Expected non-null scheduledRead retry future");
                                long delayMs = retryFuture.getDelay(java.util.concurrent.TimeUnit.MILLISECONDS);
                                if (delayMs < 30_000L) throw new AssertionError("Expected ~60s backoff delay, got " + delayMs + "ms");
                                if (gate.mayUpload()) throw new AssertionError("Expected READ_GATE.mayUpload()==false after failed read");
                            } finally {
                                prefs.throwOnContains = false;
                                CloudSyncClient.cancelPendingCloudSync();
                            }
                            System.exit(0);
                        }
                    }
                """,
            }
            src_files = [
                str(PATCH / "CloudSyncGate.java"),
                str(PATCH / "CloudSyncClient.java"),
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
                capture_output=True, text=True
            )
            self.assertEqual(compile_res.returncode, 0, compile_res.stderr)
            run_res = subprocess.run(
                ["java", "-ea", "-cp", str(out), "com.supertws.dubokutv.CloudClientHarness"],
                capture_output=True, text=True
            )
            self.assertEqual(run_res.returncode, 0, run_res.stderr + run_res.stdout)


if __name__ == "__main__":
    unittest.main()
