from pathlib import Path
import re
import hashlib
import os
import sqlite3
import shutil
import subprocess
import tempfile
import time
import unittest

PATCH = Path(__file__).resolve().parents[1]


def compile_and_run_jvm(test_case, real_sources, stubs, main_class, timeout=30):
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
        try:
            run_res = subprocess.run(
                ["java", "-ea", "-cp", str(out), main_class],
                capture_output=True, text=True, timeout=timeout,
            )
        except subprocess.TimeoutExpired as exc:
            stdout = exc.stdout.decode(errors="replace") if isinstance(exc.stdout, bytes) else (exc.stdout or "")
            stderr = exc.stderr.decode(errors="replace") if isinstance(exc.stderr, bytes) else (exc.stderr or "")
            test_case.fail(
                f"JVM test {main_class} timed out after {exc.timeout}s:\n"
                f"STDOUT:\n{stdout}\nSTDERR:\n{stderr}"
            )
        test_case.assertEqual(
            run_res.returncode, 0,
            f"JVM test {main_class} failed:\nSTDOUT:\n{run_res.stdout}\nSTDERR:\n{run_res.stderr}",
        )


COMMON_JSON_STUBS = {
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
            public int length() { return map.size(); }
            public Object opt(String k) { return map.get(k); }
            public JSONObject(String raw) {
                if (raw == null) return;
                String s = raw.trim();
                if (!s.startsWith("{") || !s.endsWith("}")) throw new IllegalArgumentException("Malformed JSON object");
                s = s.substring(1, s.length() - 1).trim();
                if (s.isEmpty()) return;
                // Minimal flat JSON parser for test payloads
                int i = 0;
                while (i < s.length()) {
                    while (i < s.length() && (s.charAt(i) == ' ' || s.charAt(i) == ',')) i++;
                    if (i >= s.length() || s.charAt(i) != '"') break;
                    int kEnd = s.indexOf('"', i + 1);
                    String key = s.substring(i + 1, kEnd);
                    i = s.indexOf(':', kEnd) + 1;
                    while (i < s.length() && s.charAt(i) == ' ') i++;
                    if (i < s.length() && s.charAt(i) == '"') {
                        int vEnd = s.indexOf('"', i + 1);
                        map.put(key, s.substring(i + 1, vEnd));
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
                if (i < s.length()) throw new IllegalArgumentException("Malformed JSON object");
            }
            public JSONObject put(String k, Object v) { map.put(k, v); return this; }
            public String getString(String k) {
                Object v = map.get(k);
                if (v == null) throw new RuntimeException("missing " + k);
                return String.valueOf(v);
            }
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


class SyncReviewFixesRuntimeTest(unittest.TestCase):
    def test_sql_metadata_cleanup_handles_delete_recreate_and_replace(self):
        source = (PATCH / "SyncVersionSqlStore.java").read_text()
        trigger = re.search(r'db\.execSQL\("(CREATE TRIGGER IF NOT EXISTS cloud_sync_versions_cleanup.*?)"\);', source)
        sweep_insert = re.search(r'db\.execSQL\("(INSERT OR IGNORE INTO cloud_sync_version_deletions.*?)"\);', source)
        sweep = re.search(r'db\.execSQL\("(DELETE FROM cloud_sync_versions WHERE rowName != .*?)"\);', source)
        self.assertIsNotNone(trigger)
        self.assertIsNotNone(sweep_insert)
        self.assertIsNotNone(sweep)
        db = sqlite3.connect(":memory:")
        db.executescript("CREATE TABLE records(id TEXT PRIMARY KEY,name TEXT,detailPageUrl TEXT);")
        db.executescript("CREATE TABLE cloud_sync_versions(rowKey TEXT PRIMARY KEY,utcMillis INTEGER,logicalCounter INTEGER,deviceId TEXT,recordModifiedAt INTEGER,rowName TEXT,rowDetail TEXT);")
        db.executescript("CREATE TABLE cloud_sync_version_deletions(rowName TEXT,rowDetail TEXT,PRIMARY KEY(rowName,rowDetail));")
        db.execute(trigger.group(1))

        db.execute("INSERT INTO records VALUES('id','show','detail-a')")
        db.execute("INSERT INTO cloud_sync_versions VALUES('clock',9,1,'peer',9,'show','detail-a')")
        db.execute("DELETE FROM records WHERE id='id'")
        self.assertEqual(db.execute("SELECT count(*) FROM cloud_sync_versions").fetchone()[0], 0)
        self.assertEqual(db.execute("SELECT rowName,rowDetail FROM cloud_sync_version_deletions").fetchone(), ("show", "detail-a"))
        # Recreating the same identity before preference migration must not restore its old SQL clock.
        db.execute("INSERT INTO records VALUES('id','show','detail-a')")
        self.assertEqual(db.execute("SELECT count(*) FROM cloud_sync_versions").fetchone()[0], 0)

        db.execute("INSERT INTO cloud_sync_versions VALUES('old-clock',10,1,'peer',10,'old-show','detail-old')")
        db.execute("INSERT INTO records VALUES('replace-id','new-show','detail-new')")
        db.execute("INSERT OR REPLACE INTO records VALUES('replace-id','new-show','detail-newer')")
        db.execute(sweep_insert.group(1))
        db.execute(sweep.group(1))
        self.assertEqual(db.execute("SELECT count(*) FROM cloud_sync_versions WHERE rowKey='old-clock'").fetchone()[0], 0)
        self.assertEqual(db.execute("SELECT rowName,rowDetail FROM cloud_sync_version_deletions WHERE rowName='old-show'").fetchone(), ("old-show", "detail-old"))
        db.close()

    def test_dirty_revision_serializes_competing_saves(self):
        source = (PATCH / "CloudSyncClient.java").read_text()
        marker = source[source.index("    private static long persistDirtyMarker"):source.index("    public static void markCloudDirty")]
        lock = re.search(r"private static final Object MARKER_LOCK = new Object\(\);", source).group()
        compile_and_run_jvm(self, [], {"Race.java": """
            import java.util.concurrent.*;
            public class Race {
                static final String TAG = "";
                static class Log { static void w(String tag, String message) { throw new AssertionError(message); } }
                static final CyclicBarrier start = new CyclicBarrier(2);
                static final Thread[] writers = new Thread[2];
                static class Context {
                    static final int MODE_PRIVATE = 0;
                    final SharedPreferences prefs = new SharedPreferences();
                    Context getApplicationContext() { return this; }
                    SharedPreferences getSharedPreferences(String key, int mode) {
                        try { start.await(); } catch (Exception e) { throw new AssertionError(e); }
                        return prefs;
                    }
                }
                static class SharedPreferences {
                    volatile long revision;
                    volatile boolean dirty;
                    long getLong(String key, long fallback) {
                        long snapshot = revision;
                        // Force both unlocked writers to read the same revision.
                        if (!Thread.holdsLock(MARKER_LOCK)) {
                            try { start.await(); } catch (Exception e) { throw new AssertionError(e); }
                        }
                        return snapshot;
                    }
                    Editor edit() { return new Editor(); }
                    class Editor {
                        long value;
                        Editor putLong(String k, long v) { value = v; return this; }
                        Editor putBoolean(String k, boolean v) { dirty = v; return this; }
                        void apply() { assert Thread.holdsLock(MARKER_LOCK); revision = value; }
                    }
                }
                """ + lock + marker + """
                public static void main(String[] args) throws Exception {
                    Context c = new Context();
                    for (int i = 0; i < 2; i++) {
                        writers[i] = new Thread(() -> persistDirtyMarker(c));
                        writers[i].start();
                    }
                    for (Thread writer : writers) writer.join();
                    assert c.prefs.revision == 2 && c.prefs.dirty;
                }
            }
        """}, "Race", timeout=10)
        smali = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
        body = smali.split(".method private static persistDirtyMarker(Landroid/content/Context;Z)J")[1].split(".end method")[0]
        self.assertRegex(body, r"(?s)->MARKER_LOCK:.*monitor-enter (v\d+).*->getLong.*->apply.*monitor-exit \1.*monitor-exit \1.*\.catchall")

    def test_ack_cannot_persist_a_clean_newer_revision(self):
        source = (PATCH / "CloudSyncClient.java").read_text()
        marker = source[source.index("    private static long persistDirtyMarker"):
                        source.index("    public static void markCloudDirty")]
        ack = source[source.index("    static void acknowledgeDirtyRevision"):
                     source.index("    public static void onNetworkAvailable")]
        compile_and_run_jvm(self, [], {"AckRace.java": """
            import java.util.*;
            import java.util.concurrent.*;
            public class AckRace {
                static final Object MARKER_LOCK = new Object();
                static final String TAG = "";
                static class Log { static void w(String t, String m) { throw new AssertionError(m); } }
                static class ProgressSyncJobService {
                    static int jobs;
                    static void schedule(Context c) { assert !Thread.holdsLock(MARKER_LOCK); jobs++; }
                }
                static final CountDownLatch compared = new CountDownLatch(1);
                static final CountDownLatch writerReady = new CountDownLatch(1);
                static class Context {
                    static final int MODE_PRIVATE = 0;
                    final SharedPreferences prefs = new SharedPreferences();
                    Context getApplicationContext() { return this; }
                    SharedPreferences getSharedPreferences(String key, int mode) {
                        if (compared.getCount() == 0) writerReady.countDown();
                        return prefs;
                    }
                }
                static class SharedPreferences {
                    long revision = 1;
                    boolean dirty = true;
                    Runnable listener;
                    int reads;
                    final List<String> snapshots = new ArrayList<>();
                    long getLong(String key, long fallback) {
                        assert Thread.holdsLock(MARKER_LOCK);
                        reads++;
                        return "cloudRequiredRevision".equals(key) ? 0L : revision;
                    }
                    boolean getBoolean(String key, boolean fallback) {
                        assert Thread.holdsLock(MARKER_LOCK);
                        compared.countDown();
                        try { writerReady.await(); } catch (InterruptedException e) { throw new AssertionError(e); }
                        return dirty;
                    }
                    Editor edit() { return new Editor(); }
                    class Editor {
                        Long next;
                        boolean flag;
                        Editor putLong(String key, long v) { next = v; return this; }
                        Editor putBoolean(String key, boolean v) { flag = v; return this; }
                        void apply() {
                            assert Thread.holdsLock(MARKER_LOCK);
                            if (next != null) revision = next;
                            dirty = flag;
                            // A crash can leave any one of these writes as the last durable state.
                            snapshots.add(revision + "/" + dirty);
                            if (listener != null) listener.run();
                        }
                    }
                }
                """ + marker + ack + """
                public static void main(String[] args) throws Exception {
                    Context c = new Context();
                    FutureTask<Long> writer = new FutureTask<>(() -> {
                        compared.await();
                        return persistDirtyMarker(c);
                    });
                    new Thread(writer).start();
                    acknowledgeDirtyRevision(c, 1);
                    assert writer.get() == 2;
                    assert c.prefs.reads == 5 : "reads=" + c.prefs.reads;
                    acknowledgeDirtyRevision(c, 1);
                    acknowledgeDirtyRevision(c, -1);
                    assert c.prefs.snapshots.equals(Arrays.asList("1/false", "2/true")) : c.prefs.snapshots;
                    assert c.prefs.dirty;

                    Thread caller = Thread.currentThread();
                    c.prefs.listener = () -> {
                        assert Thread.currentThread() == caller;
                        assert !c.prefs.dirty;
                        c.prefs.listener = null;
                        long revision = persistDirtyMarker(c);
                        assert revision == 3;
                    };
                    acknowledgeDirtyRevision(c, 2);
                    assert c.prefs.revision == 3 && c.prefs.dirty;
                    assert c.prefs.snapshots.equals(Arrays.asList(
                        "1/false", "2/true", "2/false", "3/true", "3/true")) : c.prefs.snapshots;
                    assert ProgressSyncJobService.jobs == 1;
                }
            }
        """}, "AckRace", timeout=10)
        smali = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
        body = smali.split(".method private static acknowledgeDirtyRevision")[1].split(".end method")[0]
        self.assertNotIn("->LOCK:", body)
        self.assertRegex(body, r"(?s)->MARKER_LOCK:.*monitor-enter (v\d+).*->getLong.*->apply.*->getLong.*monitor-exit \1.*\.catchall.*monitor-exit \1")

    def test_incoming_transaction_cleanup_on_return_and_throw(self):
        source = (PATCH / "LanSyncManager.java").read_text()
        tx = source.split("db.beginTransaction();", 1)[1].split('if ("applied".equals(ackStatus))', 1)[0]
        self.assertRegex(tx, r"(?s)^\s*try \{.*if \(!isLanSyncEnabled\(\)\) return;.*db.setTransactionSuccessful\(\);\s*\} finally \{\s*db.endTransaction\(\);\s*\}\s*$")
        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        early = smali.split("->beginTransaction()V", 1)[1].split("->isLanSyncEnabled()Z", 1)[1].split("->close()V", 1)[0]
        self.assertRegex(early, r"(?s)if-nez .*?->endTransaction\(\)V")
        for label in ("catchall_4", "catchall_5", "catchall_6"):
            handler = smali.split("\n    :" + label + "\n")[1].split("\n    :", 1)[0]
            self.assertIn("goto :goto_18", handler)
        self.assertRegex(smali, r"(?s):catchall_7\s+move-exception v0\s+move-object v4, v5\s+:goto_18\s+:try_start_18\s+invoke-virtual \{v4\}, .*?->endTransaction\(\)V\s+.line \d+\s+throw v0")

    def test_dirty_marker_never_commits_or_runs_under_client_lock(self):
        source = (PATCH / "CloudSyncClient.java").read_text()
        dirty = source.split("private static void markDirtyLocked()", 1)[1].split("public static void onNetworkAvailable", 1)[0]
        self.assertNotIn(".commit()", dirty)
        self.assertIn(".apply()", dirty)
        self.assertIn("persistDirtyMarker(context, required);", dirty)
        self.assertIn("persistDirtyMarker(context, true);", source.split("public static void onCommittedSave(boolean immediate)", 1)[1])
        smali = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali").read_text()
        marker = smali.split(".method private static persistDirtyMarker(Landroid/content/Context;Z)J", 1)[1].split(".end method", 1)[0]
        self.assertIn("SharedPreferences$Editor;->apply()V", marker)
        self.assertNotIn("SharedPreferences$Editor;->commit()Z", marker)

    @staticmethod
    def sql_stubs():
        return {
            "android/util/Base64.java": COMMON_JSON_STUBS["android/util/Base64.java"],
            "android/content/Context.java": """
                package android.content;
                import android.database.sqlite.SQLiteDatabase;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    public final SharedPreferences prefs = new SharedPreferences();
                    public SQLiteDatabase db = new SQLiteDatabase();
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String n, int m) { return prefs; }
                    public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) { return db; }
                }
            """,
            "android/content/SharedPreferences.java": """
                package android.content;
                import java.util.*;
                public class SharedPreferences {
                    private final Map<String,Object> values = new HashMap<>();
                    public boolean failCommit;
                    public synchronized Map<String,?> getAll() { return new HashMap<>(values); }
                    public synchronized String getString(String k, String d) { return (String) values.getOrDefault(k, d); }
                    public synchronized long getLong(String k, long d) { return values.containsKey(k) ? (Long) values.get(k) : d; }
                    public Editor edit() { return new Editor(); }
                    public class Editor {
                        private final Map<String,Object> put = new HashMap<>();
                        public Editor putString(String k, String v) { put.put(k,v); return this; }
                        public Editor putLong(String k, long v) { put.put(k,v); return this; }
                        public Editor remove(String k) { put.put(k, null); return this; }
                        public void apply() { synchronized (SharedPreferences.this) { values.putAll(put); } }
                        public boolean commit() { if (failCommit) return false; apply(); return true; }
                    }
                }
            """,
            "android/database/Cursor.java": """
                package android.database;
                public interface Cursor {
                    boolean moveToFirst(); boolean moveToNext(); String getString(int i); long getLong(int i); void close();
                }
            """,
            "com/supertws/dubokutv/FamilyClock.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                public final class FamilyClock { static long now(Context context) { return 1000L; } }
            """,
            "com/supertws/dubokutv/FamilyIdentity.java": """
                package com.supertws.dubokutv;
                import java.util.UUID;
                public final class FamilyIdentity {
                    public static boolean validId(String value) {
                        try { return value != null && UUID.fromString(value).toString().equals(value); }
                        catch (Exception ignored) { return false; }
                    }
                }
            """,
        }

    def test_legacy_migration_on_disk(self):
        """Set DUBOKU_TEST_JARS to the directory described in tests/migration.md."""
        folder = os.getenv("DUBOKU_TEST_JARS")
        if not folder:
            self.skipTest("Set DUBOKU_TEST_JARS for Android JSON and SQLite (tests/migration.md)")
        jars = {
            "android-json-0.0.20131108.vaadin1.jar": "dfb7bae2f404cfe0b72b4d23944698cb716b7665171812a0a4d0f5926c0fac79",
            "sqlite-jdbc-3.42.0.0.jar": "53174d76087bb73cc29db9c02766fb921fd7fc652f7952f3609e0018e3dd5ded",
        }
        paths = [Path(folder).resolve() / name for name in jars]
        for path in paths:
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), jars[path.name])
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            cp = os.pathsep.join(map(str, [root, *paths]))
            sources = [PATCH / name for name in ("SyncVersion.java", "SyncVersionStore.java",
                       "SyncVersionSqlStore.java", "tests/SQLiteDatabase.java", "tests/LegacyMigration.java")]
            sources += [PATCH / "RoomClock.java", PATCH / "tests/RoomClockTest.java"]
            stubs = self.sql_stubs()
            identity = "com/supertws/dubokutv/FamilyIdentity.java"
            stubs[identity] = stubs[identity].replace("public static boolean validId", """
                    static FamilyIdentity get(android.content.Context ctx) { return new FamilyIdentity(); }
                    String deviceId() { return "local"; }
                    public static boolean validId""")
            stubs.update({
                "w5/a.java": "package w5; public interface a { c r0(String sql); }",
                "w5/c.java": "package w5; public interface c { void close(); void z(int i,String v); void a(int i,long v); boolean k0(); long getLong(int i); }",
                "pa/c.java": 'package pa; public class c { public String b="title", i="detail"; public long g; }',
                "com/supertws/dubokutv/LanSyncManager.java": """
                    package com.supertws.dubokutv;
                    class LanSyncManager {
                        static SyncVersion token;
                        static void rememberWrite(pa.c row, SyncVersion version) { token = version; }
                        static android.content.Context getAppContext() { return null; }
                    }
                """,
            })
            for name, source in stubs.items():
                target = root / name
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(source)
                sources.append(target)
            subprocess.run(["javac", "-cp", cp, "-d", tmp, *sources], cwd=root, check=True, timeout=30)
            subprocess.run(["java", "-ea", "-cp", cp, "com.supertws.dubokutv.LegacyMigration"],
                           cwd=root, check=True, timeout=30)
            (root / "room").mkdir()
            subprocess.run(["java", "-ea", "-cp", cp, "com.supertws.dubokutv.RoomClockTest"],
                           cwd=root / "room", check=True, timeout=30)
            db = sqlite3.connect((root / "clock.db").as_uri() + "?mode=ro", uri=True)
            try:
                rows = db.execute("SELECT rowName,rowDetail,utcMillis,logicalCounter,deviceId,recordModifiedAt "
                                  "FROM cloud_sync_versions ORDER BY rowName").fetchall()
            finally:
                db.close()
            device = "00000000-0000-0000-0000-000000000001"
            self.assertEqual(rows, [("old", "detail", 77, 9, "existing", 45),
                                    ("row0", "detail", 100, 2, device, 0),
                                    ("row8", "detail", 100, 2, device, 0)])

    def test_sql_hlc_survives_crash_before_legacy_preferences_flush_and_restart(self):
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update(self.sql_stubs())
        stubs.update({
            "android/database/sqlite/SQLiteDatabase.java": """
                package android.database.sqlite;
                import android.database.Cursor;
                import java.util.*;
                public class SQLiteDatabase {
                    private final Map<String,Object[]> clocks = new HashMap<>();
                    public final Map<String,String> records = new HashMap<>();
                    public final Map<String,Long> modified = new HashMap<>();
                    private Map<String,Object[]> clocksBefore; private Map<String,String> recordsBefore;
                    private boolean successful;
                    public void execSQL(String sql) {}
                    public void execSQL(String sql, Object[] args) {
                        if (sql.startsWith("INSERT OR REPLACE INTO cloud_sync_versions")) clocks.put((String) args[0], args.clone());
                        if (sql.startsWith("MERGE_RECORD")) records.put((String) args[0], (String) args[1]);
                    }
                    public void beginTransaction() { clocksBefore = new HashMap<>(clocks); recordsBefore = new HashMap<>(records); successful = false; }
                    public void setTransactionSuccessful() { successful = true; }
                    public void endTransaction() { if (!successful) { clocks.clear(); clocks.putAll(clocksBefore); records.clear(); records.putAll(recordsBefore); } }
                    public void close() {}
                    public Cursor rawQuery(String sql, String[] args) {
                        if (sql.startsWith("SELECT name,detailPageUrl,modifiedAt FROM records")) {
                            final java.util.List<Object[]> rows = new java.util.ArrayList<>();
                            for (Map.Entry<String,String> entry : records.entrySet()) rows.add(new Object[]{entry.getValue(), entry.getKey(), modified.getOrDefault(entry.getKey(), 0L)});
                            return new Cursor() {
                                int pos = -1;
                                public boolean moveToFirst() { pos = 0; return !rows.isEmpty(); }
                                public boolean moveToNext() { pos++; return pos < rows.size(); }
                                public String getString(int i) { return (String) rows.get(pos)[i]; }
                                public long getLong(int i) { return ((Number) rows.get(pos)[i]).longValue(); }
                                public void close() {}
                            };
                        }
                        if (sql.startsWith("SELECT rowName,rowDetail FROM cloud_sync_version_deletions")) return emptyCursor();
                        final Object[] row = args == null || args.length == 0 ? null : clocks.get(args[0]);
                        return new Cursor() {
                            public boolean moveToFirst() { return row != null; }
                            public boolean moveToNext() { return false; }
                            public String getString(int i) { return (String) row[i + 1]; }
                            public long getLong(int i) { return ((Number) row[i + 1]).longValue(); }
                            public void close() {}
                        };
                    }
                    private Cursor emptyCursor() { return new Cursor() {
                        public boolean moveToFirst() { return false; } public boolean moveToNext() { return false; }
                        public String getString(int i) { return null; } public long getLong(int i) { return 0L; } public void close() {}
                    }; }
                }
            """,
            "com/supertws/dubokutv/SqlHlcCrashHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.security.MessageDigest;
                import android.util.Base64;
                import org.json.JSONObject;
                public final class SqlHlcCrashHarness {
                    static String key(String n, String d) throws Exception {
                        return "row." + Base64.encodeToString(MessageDigest.getInstance("SHA-256").digest((n + String.valueOf((char) 0) + d).getBytes("UTF-8")), Base64.URL_SAFE | Base64.NO_WRAP | Base64.NO_PADDING);
                    }
                    public static void main(String[] args) throws Exception {
                        Context before = new Context();
                        String name = "show", detail = "https://host/show";
                        before.db.records.put(detail, name); before.db.modified.put(detail, 0L);
                        String badName = "bad-show", badDetail = "https://host/bad-show";
                        before.db.records.put(badDetail, badName); before.db.modified.put(badDetail, 0L);
                        String validLegacy = "{\\\"utcMillis\\\":100,\\\"logicalCounter\\\":2,\\\"deviceId\\\":\\\"00000000-0000-0000-0000-000000000001\\\"}";
                        before.prefs.edit().putString(key(name, detail), validLegacy)
                                .putString(key(badName, badDetail), "{\\\"utcMillis\\\":\\\"100\\\",\\\"logicalCounter\\\":2,\\\"deviceId\\\":\\\"00000000-0000-0000-0000-000000000001\\\"}").apply();
                        SyncVersion parsed = SyncVersionStore.fromJson(new JSONObject(validLegacy));
                        if (parsed == null || parsed.utcMillis != 100L || parsed.logicalCounter != 2L) throw new AssertionError("Production fromJson rejected valid JSON");
                        if (SyncVersionStore.fromJson(new JSONObject("{\\\"utcMillis\\\":\\\"100\\\",\\\"logicalCounter\\\":2,\\\"deviceId\\\":\\\"00000000-0000-0000-0000-000000000001\\\"}")) != null) throw new AssertionError("Production fromJson accepted a string number");
                        if (SyncVersionStore.fromJson(new JSONObject("{\\\"utcMillis\\\":100,\\\"logicalCounter\\\":2,\\\"deviceId\\\":\\\"not-a-uuid\\\"}")) != null) throw new AssertionError("Production fromJson accepted malformed legacy identity");
                        if (SyncVersionStore.fromJson(new JSONObject("{\\\"utcMillis\\\":-1,\\\"logicalCounter\\\":2,\\\"deviceId\\\":\\\"00000000-0000-0000-0000-000000000001\\\"}")) != null) throw new AssertionError("Production fromJson accepted negative legacy time");
                        boolean malformedJsonRejected = false;
                        try { new JSONObject(validLegacy + " trailing"); } catch (IllegalArgumentException expected) { malformedJsonRejected = true; }
                        if (!malformedJsonRejected) throw new AssertionError("JSON parser accepted trailing garbage");
                        SyncVersionSqlStore.migrateLegacy(before);
                        SyncVersion migrated = SyncVersionSqlStore.get(before.db, name, detail, 0L, "local");
                        if (migrated.utcMillis != 100L || migrated.logicalCounter != 2L || !migrated.deviceId.equals("00000000-0000-0000-0000-000000000001")) throw new AssertionError("Valid legacy JSON did not persist through SQL migration");
                        SyncVersion malformedMigrated = SyncVersionSqlStore.get(before.db, badName, badDetail, 0L, "local");
                        if (malformedMigrated.utcMillis != 0L || malformedMigrated.logicalCounter != 0L || !malformedMigrated.deviceId.equals("local")) throw new AssertionError("Malformed legacy JSON was persisted through SQL migration");
                        SyncVersion incoming = new SyncVersion(500L, 7L, "remote");
                        before.db.beginTransaction();
                        try {
                            before.db.execSQL("MERGE_RECORD", new Object[]{name, "new-progress"});
                            SyncVersionSqlStore.rememberRemote(before.db, name, detail, incoming, 500L);
                            before.db.setTransactionSuccessful();
                        } finally { before.db.endTransaction(); }
                        // Crash now, before the legacy SharedPreferences mirror is flushed.
                        Context afterRestart = new Context();
                        afterRestart.db.records.putAll(before.db.records);
                        afterRestart.db = before.db;
                        afterRestart.prefs.edit().putString(key(name, detail), validLegacy).apply();
                        SyncVersion recovered = SyncVersionSqlStore.get(afterRestart.db, name, detail, 500L, "local");
                        if (recovered.utcMillis != incoming.utcMillis || recovered.logicalCounter != incoming.logicalCounter || !recovered.deviceId.equals(incoming.deviceId)) throw new AssertionError("Restart did not prefer transactionally committed HLC");
                        SyncVersion staleLan = new SyncVersion(100L, 1L, "stale-peer");
                        if (SyncVersion.compare(staleLan.utcMillis, staleLan.logicalCounter, staleLan.deviceId,
                                recovered.utcMillis, recovered.logicalCounter, recovered.deviceId) >= 0) throw new AssertionError("Stale LAN progress would be accepted after restart");
                        SyncVersionSqlStore.migrateLegacy(afterRestart);
                        if (!"1".equals(afterRestart.prefs.getString("sql_version_migrated", "0"))) throw new AssertionError("Legacy migration marker was not committed");
                        SyncVersion unchangedStartup = SyncVersionSqlStore.get(afterRestart.db, name, detail, 500L, "local");
                        if (unchangedStartup.logicalCounter != incoming.logicalCounter) throw new AssertionError("Startup recapture advanced an unchanged peer row");
                        SyncVersion localWriteRecovery = SyncVersionSqlStore.get(afterRestart.db, name, detail, 501L, "local");
                        if (localWriteRecovery.logicalCounter != SyncVersion.MAX_COUNTER || !localWriteRecovery.deviceId.equals("local")) throw new AssertionError("Unclocked newer Room row was not protected from stale peers");
                        before.db.beginTransaction();
                        try {
                            before.db.execSQL("MERGE_RECORD", new Object[]{"rolled-back", "bad"});
                            SyncVersionSqlStore.rememberRemote(before.db, "rolled-back", detail, new SyncVersion(900L, 1L, "remote"), 900L);
                        } finally { before.db.endTransaction(); }
                        if (before.db.records.containsKey("rolled-back")) throw new AssertionError("Row escaped rollback");
                        SyncVersion absent = SyncVersionSqlStore.get(before.db, "rolled-back", detail, 0L, "local");
                        if (absent.utcMillis == 900L) throw new AssertionError("HLC escaped row transaction rollback");
                        System.out.println("SQL_HLC_CRASH_RECOVERY_OK");
                    }
                }
            """,
        })
        merger = (PATCH / "CloudSnapshotMerger.java").read_text()
        self.assertLess(merger.index("SyncVersionSqlStore.rememberRemote(db"), merger.index("db.setTransactionSuccessful();"))
        lan = (PATCH / "LanSyncManager.java").read_text()
        incoming = lan.split("sIncomingExecutor.execute(", 1)[1].split("private void respondAllRecords", 1)[0]
        self.assertIn("SyncVersionSqlStore.get(db, name", incoming)
        self.assertLess(incoming.index("db.beginTransaction();"), incoming.index("SyncVersionSqlStore.get(db, name"))
        self.assertLess(incoming.index("SyncVersionSqlStore.rememberRemote(db"), incoming.index("db.setTransactionSuccessful();"))
        self.assertLess(incoming.index("db.endTransaction();"), incoming.index("sendProgressAck("))
        lan_smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        sql_get = lan_smali.index("SyncVersionSqlStore;->get(Landroid/database/sqlite/SQLiteDatabase;")
        sql_remember = lan_smali.index("SyncVersionSqlStore;->rememberRemote(Landroid/database/sqlite/SQLiteDatabase;")
        sql_begin = lan_smali.index("SQLiteDatabase;->beginTransaction()V")
        sql_commit = lan_smali.index("SQLiteDatabase;->setTransactionSuccessful()V")
        sql_end = lan_smali.index("SQLiteDatabase;->endTransaction()V", sql_commit)
        self.assertLess(sql_begin, sql_get)
        self.assertLess(sql_get, sql_remember)
        self.assertLess(sql_remember, sql_commit)
        self.assertLess(sql_end, lan_smali.index("LanSyncManager;->sendProgressAck("))
        sql_source = (PATCH / "SyncVersionSqlStore.java").read_text()
        sql_smali = (PATCH / "smali_classes4/com/supertws/dubokutv/SyncVersionSqlStore.smali").read_text()
        self.assertIn("CREATE TRIGGER IF NOT EXISTS cloud_sync_versions_cleanup AFTER DELETE ON records", sql_source)
        self.assertIn("sql_version_migrated", sql_source)
        self.assertIn("cloud_sync_version_deletions", sql_source)
        self.assertIn("NOT EXISTS (SELECT 1 FROM records WHERE records.name = cloud_sync_versions.rowName", sql_source)
        self.assertIn("cloud_sync_version_deletions", sql_smali)
        self.assertIn("sql_version_migrated", sql_smali)
        compile_and_run_jvm(self, ["SyncVersion.java", "SyncVersionStore.java", "SyncVersionSqlStore.java"], stubs,
                            "com.supertws.dubokutv.SqlHlcCrashHarness")

    def test_cloud_sync_client_family_switch_partial_peer_and_permanent_rejection_in_jvm(self):
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update({
            "android/content/Context.java": """
                package android.content;
                import android.database.sqlite.SQLiteDatabase;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    private final SharedPreferences prefs = new SharedPreferences();
                    public SQLiteDatabase db;
                    public Runnable onOpenDb;
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                    public SQLiteDatabase openOrCreateDatabase(String name, int mode, Object f) {
                        if (onOpenDb != null) onOpenDb.run();
                        return db;
                    }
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
                    boolean moveToFirst();
                    boolean moveToNext();
                    String getString(int i);
                    long getLong(int i);
                    void close();
                }
            """,
            "android/database/sqlite/SQLiteDatabase.java": """
                package android.database.sqlite;
                import android.database.Cursor;
                public class SQLiteDatabase {
                    public Cursor rawQuery(String sql, String[] args) {
                        return new Cursor() {
                            @Override public boolean moveToFirst() { return false; }
                            @Override public boolean moveToNext() { return false; }
                            @Override public String getString(int i) { return ""; }
                            @Override public long getLong(int i) { return 0L; }
                            @Override public void close() {}
                        };
                    }
                    public void execSQL(String sql) {}
                    public void execSQL(String sql, Object[] args) {}
                    public void beginTransaction() {}
                    public void setTransactionSuccessful() {}
                    public void endTransaction() {}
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
                    public static volatile long now = 100_000L;
                    public static long elapsedRealtime() { return now; }
                    public static void sleep(long ms) {}
                }
            """,
            "com/supertws/dubokutv/FamilyClock.java": "package com.supertws.dubokutv; import android.content.Context; public final class FamilyClock { public static long now(Context c) { return 1_700_000_000_000L; } public static void observeServerTime(Context c, long s, long a, long b) {} }",
            "com/supertws/dubokutv/LanSyncManager.java": "package com.supertws.dubokutv; import android.content.Context; import org.json.JSONObject; public final class LanSyncManager { public static Context getAppContext() { return null; } public static int mergedCount; public static boolean mergeCloudSnapshot(JSONObject s, String p) { mergedCount++; return true; } public static void syncLanClock() {} public static void onLanSyncSettingChanged(boolean e) {} }",
            "com/supertws/dubokutv/ProgressSnapshot.java": """
                package com.supertws.dubokutv;
                import org.json.*;
                public final class ProgressSnapshot {
                    public final String familyId, deviceId;
                    public final JSONObject payload;
                    public ProgressSnapshot(String f, String d, long t, JSONArray r) {
                        familyId = f; deviceId = d;
                        payload = new JSONObject().put("familyId", f).put("deviceId", d).put("records", r == null ? new JSONArray() : r);
                    }
                    public JSONObject toJson() { return payload; }
                    public static boolean valid(JSONObject o) { return true; }
                    public static String normalizeUrl(String u) { return u == null ? "" : u; }
                }
            """,
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; import org.json.JSONObject; public final class SyncVersionStore { public static void migrateLegacy(Context c) {} public static Object get(Context c, String n, String d, long m, String dev) { return null; } public static Object get(SQLiteDatabase db, Context c, String n, String d, long m, String dev) { return null; } public static JSONObject toJson(Object v) { return new JSONObject(); } }",
            "com/supertws/dubokutv/SyncVersionSqlStore.java": "package com.supertws.dubokutv; import android.content.Context; import android.database.sqlite.SQLiteDatabase; public final class SyncVersionSqlStore { public static void migrateLegacy(Context c) {} public static Object get(SQLiteDatabase db,String n,String d,long m,String dev){return null;} }",
            "com/supertws/dubokutv/CloudSyncReviewHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                import android.os.SystemClock;
                import org.json.JSONArray;
                import org.json.JSONObject;
                import java.io.*;
                import java.lang.reflect.Field;
                import java.net.*;
                import java.nio.charset.StandardCharsets;
                import java.util.*;
                import java.util.concurrent.*;

                public final class CloudSyncReviewHarness {
                    static final List<String> REQUESTS = Collections.synchronizedList(new ArrayList<>());
                    static volatile int registerStatus = 200;
                    static volatile int putStatus = 204;
                    static volatile String putErrorBody = "";
                    static final Map<String, Integer> peerStatus = new ConcurrentHashMap<>();
                    static final Map<String, String> peerBody = new ConcurrentHashMap<>();
                    static volatile CountDownLatch putLatch;

                    static final class FakeConn extends HttpURLConnection {
                        private final ByteArrayOutputStream out = new ByteArrayOutputStream();
                        private int code = 200;
                        private String body = "{}";
                        private boolean executed;

                        FakeConn(URL u) { super(u); }
                        @Override public void disconnect() {}
                        @Override public boolean usingProxy() { return false; }
                        @Override public void connect() {}
                        @Override public OutputStream getOutputStream() { return out; }

                        private void ensureExecuted() {
                            if (executed) return;
                            executed = true;
                            String method = getRequestMethod();
                            String path = getURL().getPath();
                            String auth = getRequestProperty("Authorization");
                            REQUESTS.add(method + " " + path + " auth=" + auth);
                            if ("POST".equals(method) && "/v1/families".equals(path)) {
                                code = registerStatus;
                                body = code == 200 ? "{}" : "{\\"error\\":\\"internal_error\\"}";
                            } else if ("GET".equals(method) && path.startsWith("/v2/sync/")) {
                                String[] parts = path.split("/");
                                String peer = parts[parts.length - 1];
                                code = peerStatus.getOrDefault(peer, 404);
                                body = peerBody.getOrDefault(peer, "{\\"error\\":\\"not_found\\"}");
                            } else if ("PUT".equals(method) && path.startsWith("/v2/sync/")) {
                                code = putStatus;
                                body = code == 204 ? "" : putErrorBody;
                                CountDownLatch l = putLatch;
                                if (l != null) l.countDown();
                            }
                        }

                        @Override public int getResponseCode() { ensureExecuted(); return code; }
                        @Override public InputStream getInputStream() { ensureExecuted(); return new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)); }
                        @Override public InputStream getErrorStream() { ensureExecuted(); return new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)); }
                    }

                    static void waitUntil(Callable<Boolean> cond, String msg) throws Exception {
                        long deadline = System.currentTimeMillis() + 5000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.call()) return;
                            Thread.sleep(15L);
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
                        FamilyIdentity id = FamilyIdentity.get(ctx);
                        id.ensure();
                        id.setCloudSyncEnabled(true);
                        CloudSyncClient.initialize(ctx);

                        Field genF = CloudSyncClient.class.getDeclaredField("cloudGeneration");
                        Field gateF = CloudSyncClient.class.getDeclaredField("READ_GATE");
                        Field retrySnapF = CloudSyncClient.class.getDeclaredField("retrySnapshot");
                        Field schedDrainF = CloudSyncClient.class.getDeclaredField("scheduledDrain");
                        Field schedBackoffF = CloudSyncClient.class.getDeclaredField("scheduledRetryBackoff");
                        Field drainingF = CloudSyncClient.class.getDeclaredField("draining");
                        Field peerRetryF = CloudSyncClient.class.getDeclaredField("scheduledPeerRetry");
                        Field capPendingF = CloudSyncClient.class.getDeclaredField("capturePending");
                        Field capVerF = CloudSyncClient.class.getDeclaredField("captureVersion");
                        Field latestF = CloudSyncClient.class.getDeclaredField("latest");
                        for (Field f : new Field[]{genF, gateF, retrySnapF, schedDrainF, schedBackoffF, drainingF, peerRetryF, capPendingF, capVerF, latestF}) {
                            f.setAccessible(true);
                        }
                        CloudSyncGate gate = (CloudSyncGate) gateF.get(null);

                        // === Finding 1: Family switch invalidates pending cloud state and never pairs old familyId with new secret ===
                        String oldFamily = id.familyId();
                        String newFamily = "00000000-0000-0000-0000-000000000001"; // lexicographically smaller for adopt()
                        String newSecret = android.util.Base64.encodeToString(new byte[32], android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);
                        String newSecret2 = android.util.Base64.encodeToString(new byte[]{
                                1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32
                        }, android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);

                        // Queue a failing upload on oldFamily so retrySnapshot is populated
                        putStatus = 500;
                        putErrorBody = "{\\"error\\":\\"internal_error\\"}";
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(oldFamily, id.deviceId(), 1L, new JSONArray()), true);
                        waitUntil(() -> retrySnapF.get(null) != null && schedDrainF.get(null) != null, "retrySnapshot populated");
                        long genBeforeAdopt = genF.getLong(null);

                        // Adopt new family via LAN offer -> must cancel pending cloud sync!
                        JSONObject offer = new JSONObject()
                                .put("familyId", newFamily)
                                .put("familySecret", newSecret)
                                .put("from", "00000000-0000-0000-0000-000000000002");
                        boolean adopted = id.adopt(offer);
                        if (!adopted) throw new AssertionError("Expected adopt() to succeed");
                        if (genF.getLong(null) <= genBeforeAdopt) throw new AssertionError("adopt() did not cancelPendingCloudSync");
                        if (retrySnapF.get(null) != null) throw new AssertionError("adopt() left old retrySnapshot");
                        if (schedDrainF.get(null) != null) throw new AssertionError("adopt() left old scheduledDrain");

                        // Enqueueing a stale old-family snapshot directly must be rejected immediately
                        REQUESTS.clear();
                        putStatus = 204;
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(oldFamily, id.deviceId(), 2L, new JSONArray()), true);
                        Thread.sleep(100L);
                        for (String req : REQUESTS) {
                            if (req.contains(oldFamily)) throw new AssertionError("Old familyId was sent after switch: " + req);
                        }

                        // Also verify join() cancels pending cloud sync when secret/family changes
                        long genBeforeJoin = genF.getLong(null);
                        id.join(newFamily, newSecret2, new JSONArray());
                        if (genF.getLong(null) <= genBeforeJoin) throw new AssertionError("join() did not cancelPendingCloudSync on secret rotation");

                        // === Finding 6: cancelPendingCloudSync resets capture state and binds in-flight capture to generation ===
                        CountDownLatch enteredOldCapture = new CountDownLatch(1);
                        CountDownLatch releaseOldCapture = new CountDownLatch(1);
                        ctx.onOpenDb = () -> {
                            enteredOldCapture.countDown();
                            try { releaseOldCapture.await(3, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                        };
                        CloudSyncClient.onCommittedSave(true);
                        if (!enteredOldCapture.await(2, TimeUnit.SECONDS)) throw new AssertionError("Old capture did not start");
                        long ordinary = CloudSyncClient.markCloudDirtyRevision(ctx);
                        CloudSyncClient.acknowledgeDirtyRevision(ctx, ordinary);
                        if (!CloudSyncClient.needsPersistentSync(ctx)) throw new AssertionError("LAN ACK retired critical capture");
                        long required = ctx.getSharedPreferences("r2_sync_identity", 0).getLong("cloudRequiredRevision", 0L);
                        if (required <= 0L) throw new AssertionError("Missing durable cloud watermark");
                        CloudSyncClient.cancelPendingCloudSync();
                        CloudSyncClient.initialize(ctx);
                        if (!CloudSyncClient.needsPersistentSync(ctx)) throw new AssertionError("Restart lost critical retry");
                        if (capPendingF.getBoolean(null)) throw new AssertionError("cancelPendingCloudSync did not reset capturePending");
                        if (capVerF.getLong(null) != 0L) throw new AssertionError("cancelPendingCloudSync did not reset captureVersion");
                        // Start a new-generation capture while old capture is still blocked
                        ctx.onOpenDb = null;
                        CloudSyncClient.onCommittedSave(false);
                        if (!capPendingF.getBoolean(null)) throw new AssertionError("Expected new-generation capturePending=true");
                        // Release old capture -> must NOT enqueue stale snapshot for old generation nor corrupt new generation
                        releaseOldCapture.countDown();
                        waitUntil(() -> !capPendingF.getBoolean(null), "new capture finishes");
                        CloudSyncClient.cancelPendingCloudSync();

                        // === Finding 3: Single persistently failing peer must NOT block uploads forever ===
                        String goodPeer = "00000000-0000-0000-0000-000000000010";
                        String badPeer = "00000000-0000-0000-0000-000000000011";
                        id.addPeer(goodPeer);
                        id.addPeer(badPeer);
                        peerStatus.put(goodPeer, 200);
                        peerBody.put(goodPeer, new JSONObject().put("familyId", newFamily).put("deviceId", goodPeer).put("records", new JSONArray()).toString());
                        peerStatus.put(badPeer, 500);
                        peerBody.put(badPeer, "{\\"error\\":\\"internal_error\\"}");
                        registerStatus = 200;
                        putStatus = 204;
                        LanSyncManager.mergedCount = 0;
                        REQUESTS.clear();
                        putLatch = new CountDownLatch(1);
                        ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudDirty", true).apply();
                        CloudSyncClient.fetchOnHistory(ctx);
                        waitUntil(() -> gate.mayUpload() && peerRetryF.get(null) != null, "READ_GATE opens and peer retry schedules despite one persistently failing peer");
                        if (LanSyncManager.mergedCount < 1) throw new AssertionError("Good peer snapshot was not merged");
                        if (!putLatch.await(3, TimeUnit.SECONDS)) throw new AssertionError("Dirty upload remained blocked after single-peer read failure");

                        waitUntil(() -> !CloudSyncClient.needsPersistentSync(ctx), "successful cloud delivery retires required watermark");
                        if (ctx.getSharedPreferences("r2_sync_identity", 0).getLong("cloudRequiredRevision", 0L) != 0L) throw new AssertionError("Cloud watermark not retired");
                        CloudSyncClient.markCloudDirty(ctx);
                        long ordinaryMarker = ctx.getSharedPreferences("r2_sync_identity", 0).getLong("cloudDirtyRevision", 0L);
                        CloudSyncClient.acknowledgeDirtyRevision(ctx, ordinaryMarker);
                        if (CloudSyncClient.needsPersistentSync(ctx)) throw new AssertionError("Ordinary pre-save marker could not retire by LAN ACK");

                        // Verify that family registration failure STILL keeps READ_GATE closed!
                        CloudSyncClient.cancelPendingCloudSync();
                        registerStatus = 500;
                        Field lastReadFinF = CloudSyncClient.class.getDeclaredField("lastReadFinishedAt");
                        lastReadFinF.setAccessible(true);
                        lastReadFinF.setLong(null, 0L);
                        CloudSyncClient.fetchOnHistory(ctx);
                        Thread.sleep(200L);
                        if (gate.mayUpload()) throw new AssertionError("READ_GATE must stay closed when family registration fails");
                        CloudSyncClient.cancelPendingCloudSync();

                        // === Finding 10: Permanent 4xx / oversized 413 stops infinite retry; transient 5xx / 429 retries ===
                        registerStatus = 200;
                        // 10a: Permanent HTTP 400
                        putStatus = 400;
                        putErrorBody = "{\\"error\\":\\"invalid_snapshot\\"}";
                        ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudDirty", true).apply();
                        putLatch = new CountDownLatch(1);
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(newFamily, id.deviceId(), 3L, new JSONArray()), true);
                        if (!putLatch.await(3, TimeUnit.SECONDS)) throw new AssertionError("Expected PUT attempt for 400 test");
                        waitUntil(() -> !drainingF.getBoolean(null), "drain stops cleanly on permanent 400");
                        if (retrySnapF.get(null) != null) throw new AssertionError("Permanent 400 kept retrySnapshot!");
                        if (schedDrainF.get(null) != null) throw new AssertionError("Permanent 400 scheduled infinite retry!");
                        if (ctx.getSharedPreferences("r2_sync_identity", 0).getBoolean("cloudDirty", true)) {
                            throw new AssertionError("Permanent 400 left cloudDirty=true");
                        }

                        // A permanent rejection is not delivery of a critical obligation.
                        putLatch = new CountDownLatch(1);
                        CloudSyncClient.onCommittedSave(true);
                        if (!putLatch.await(3, TimeUnit.SECONDS)) throw new AssertionError("Expected critical rejection");
                        waitUntil(() -> !drainingF.getBoolean(null), "critical rejection stops drain");
                        if (!CloudSyncClient.needsPersistentSync(ctx)) throw new AssertionError("Rejection retired cloud obligation");
                        putStatus = 204;
                        putLatch = new CountDownLatch(1);
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(newFamily, id.deviceId(), 3L, new JSONArray()), true);
                        if (!putLatch.await(3, TimeUnit.SECONDS)) throw new AssertionError("Expected recovery upload");
                        waitUntil(() -> !CloudSyncClient.needsPersistentSync(ctx), "successful recovery retires critical obligation");

                        // 10b: Oversized snapshot exceeding 65536 bytes after fitPayload (local 413)
                        StringBuilder hugeName = new StringBuilder();
                        for (int i = 0; i < 70_000; i++) hugeName.append('a');
                        JSONArray hugeRecords = new JSONArray().put(new JSONObject().put("name", hugeName.toString()));
                        ctx.getSharedPreferences("r2_sync_identity", 0).edit().putBoolean("cloudDirty", true).apply();
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(newFamily, id.deviceId(), 4L, hugeRecords), true);
                        waitUntil(() -> !drainingF.getBoolean(null), "drain stops cleanly on local 413");
                        if (retrySnapF.get(null) != null) throw new AssertionError("Local 413 kept retrySnapshot!");
                        if (schedDrainF.get(null) != null) throw new AssertionError("Local 413 scheduled infinite retry!");

                        // 10c: Transient 429 MUST retry with backoff
                        putStatus = 429;
                        putErrorBody = "{\\"error\\":\\"rate_limited\\"}";
                        putLatch = new CountDownLatch(1);
                        CloudSyncClient.enqueueUpload(ctx, new ProgressSnapshot(newFamily, id.deviceId(), 5L, new JSONArray()), true);
                        if (!putLatch.await(3, TimeUnit.SECONDS)) throw new AssertionError("Expected PUT attempt for 429 test");
                        waitUntil(() -> retrySnapF.get(null) != null && schedDrainF.get(null) != null, "429 schedules retry backoff");
                        if (!schedBackoffF.getBoolean(null)) throw new AssertionError("429 should set scheduledRetryBackoff=true");
                        CloudSyncClient.cancelPendingCloudSync();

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
            ["CloudSyncClient.java", "CloudSyncGate.java", "FamilyIdentity.java"],
            stubs,
            "com.supertws.dubokutv.CloudSyncReviewHarness",
        )

    def test_family_sync_panel_detach_safety_and_cancel_in_jvm(self):
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update({
            "android/content/Context.java": """
                package android.content;
                import android.content.res.Resources;
                public class Context {
                    public Context getApplicationContext() { return this; }
                    public Resources getResources() { return new Resources(); }
                    public String getPackageName() { return "com.supertws.dubokutv"; }
                }
            """,
            "android/content/ContextWrapper.java": "package android.content; public class ContextWrapper extends Context { public Context getBaseContext() { return this; } }",
            "android/content/res/ColorStateList.java": "package android.content.res; public class ColorStateList {}",
            "android/content/res/Resources.java": """
                package android.content.res;
                public class Resources {
                    public int getIdentifier(String n, String t, String p) { return 1; }
                    public ColorStateList getColorStateList(int id) { return new ColorStateList(); }
                }
            """,
            "android/app/Activity.java": """
                package android.app;
                import android.content.Context;
                public class Activity extends Context {
                    public void runOnUiThread(Runnable r) { r.run(); }
                }
            """,
            "android/graphics/Color.java": "package android.graphics; public class Color { public static final int TRANSPARENT = 0, WHITE = -1, BLACK = -16777216; }",
            "android/graphics/Rect.java": "package android.graphics; public class Rect {}",
            "android/graphics/Typeface.java": "package android.graphics; public class Typeface { public static final Typeface DEFAULT = new Typeface(); public static final int BOLD = 1; }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/Handler.java": """
                package android.os;
                public class Handler {
                    public Handler(Looper l) {}
                    public boolean postDelayed(Runnable r, long ms) { return true; }
                    public void removeCallbacksAndMessages(Object token) {}
                }
            """,
            "android/text/TextUtils.java": "package android.text; public class TextUtils { public enum TruncateAt { END } }",
            "android/view/Gravity.java": "package android.view; public class Gravity { public static final int CENTER_VERTICAL = 16; }",
            "android/view/KeyEvent.java": "package android.view; public class KeyEvent { public static final int ACTION_DOWN = 0, KEYCODE_BACK = 4; public int getAction() { return 0; } public int getKeyCode() { return 0; } }",
            "android/view/View.java": """
                package android.view;
                import android.content.Context;
                import android.graphics.Rect;
                public class View {
                    public interface OnClickListener { void onClick(View v); }
                    public interface OnFocusChangeListener { void onFocusChange(View v, boolean hasFocus); }
                    public View(Context c) {}
                    public void setFocusable(boolean f) {}
                    public void setFocusableInTouchMode(boolean f) {}
                    public void setClickable(boolean c) {}
                    public void setBackgroundColor(int c) {}
                    public void setBackgroundResource(int r) {}
                    public void setPadding(int l, int t, int r, int b) {}
                    public void setMinimumHeight(int h) {}
                    public void setEnabled(boolean e) {}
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
                    public static final int FOCUS_AFTER_DESCENDANTS = 262144;
                    public static class LayoutParams {
                        public static final int MATCH_PARENT = -1, WRAP_CONTENT = -2;
                        public int bottomMargin;
                        public LayoutParams(int w, int h) {}
                        public LayoutParams(int w, int h, float weight) {}
                    }
                    public ViewGroup(Context c) { super(c); }
                    public void setDescendantFocusability(int f) {}
                    public void addView(View v) {}
                    public void addView(View v, LayoutParams lp) {}
                    public void removeAllViews() {}
                    protected boolean onRequestFocusInDescendants(int d, Rect r) { return false; }
                }
            """,
            "android/widget/LinearLayout.java": """
                package android.widget;
                import android.content.Context;
                import android.view.ViewGroup;
                public class LinearLayout extends ViewGroup {
                    public static final int VERTICAL = 1, HORIZONTAL = 0;
                    public static class LayoutParams extends ViewGroup.LayoutParams {
                        public LayoutParams(int w, int h) { super(w, h); }
                        public LayoutParams(int w, int h, float weight) { super(w, h, weight); }
                    }
                    public LinearLayout(Context c) { super(c); }
                    public void setOrientation(int o) {}
                    public void setGravity(int g) {}
                }
            """,
            "android/widget/ScrollView.java": """
                package android.widget;
                import android.content.Context;
                import android.view.ViewGroup;
                public class ScrollView extends ViewGroup {
                    public ScrollView(Context c) { super(c); }
                    public void setFillViewport(boolean f) {}
                }
            """,
            "android/widget/TextView.java": """
                package android.widget;
                import android.content.Context;
                import android.content.res.ColorStateList;
                import android.graphics.Typeface;
                import android.text.TextUtils;
                import android.view.View;
                public class TextView extends View {
                    public TextView(Context c) { super(c); }
                    public void setText(CharSequence t) {}
                    public void setTextColor(int c) {}
                    public void setTextColor(ColorStateList c) {}
                    public void setTextSize(float s) {}
                    public void setTypeface(Typeface tf, int style) {}
                    public void setSingleLine(boolean s) {}
                    public void setEllipsize(TextUtils.TruncateAt t) {}
                }
            """,
            "android/widget/Button.java": "package android.widget; import android.content.Context; public class Button extends TextView { public Button(Context c) { super(c); } }",
            "android/webkit/WebSettings.java": """
                package android.webkit;
                public class WebSettings {
                    public void setJavaScriptEnabled(boolean v) {}
                    public void setDomStorageEnabled(boolean v) {}
                    public void setAllowFileAccess(boolean v) {}
                    public void setSupportZoom(boolean v) {}
                }
            """,
            "android/webkit/WebView.java": """
                package android.webkit;
                import android.content.Context;
                import android.view.View;
                public class WebView extends View {
                    public WebView(Context c) { super(c); }
                    public WebSettings getSettings() { return new WebSettings(); }
                    public void loadDataWithBaseURL(String b, String d, String m, String e, String h) {}
                    public void destroy() {}
                }
            """,
            "com/supertws/dubokutv/CloudSyncClient.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.util.*;
                public final class CloudSyncClient {
                    public static final String BASE_URL = "https://example.invalid";
                    public static final List<String> EVENTS = Collections.synchronizedList(new ArrayList<>());
                    public static void initialize(Context c) {}
                    public static void cancelPendingCloudSync() { EVENTS.add("cancel"); }
                    public static void fetchOnHistory(Context c) { EVENTS.add("fetchOnHistory"); }
                }
            """,
            "com/supertws/dubokutv/FamilyIdentity.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                public final class FamilyIdentity {
                    private static final FamilyIdentity INST = new FamilyIdentity();
                    private String fam = "00000000-0000-0000-0000-000000000001";
                    private String sec = "secret";
                    private boolean cloud, lan;
                    public static FamilyIdentity get(Context c) { return INST; }
                    public String familyId() { return fam; }
                    public String familySecret() { return sec; }
                    public boolean isCloudSyncEnabled() { return cloud; }
                    public boolean isLanSyncEnabled() { return lan; }
                    public void setCloudSyncEnabled(boolean v) { cloud = v; }
                    public void setLanSyncEnabled(boolean v) { lan = v; }
                    public void enableSyncDefaultsIfUnset(Context c) {}
                    public void adoptSignedInFamily(String f, String s) { fam = f; sec = s; }
                }
            """,
            "com/supertws/dubokutv/FamilyAuthClient.java": """
                package com.supertws.dubokutv;
                import org.json.JSONObject;
                import java.util.concurrent.CountDownLatch;
                public final class FamilyAuthClient {
                    public static volatile CountDownLatch cancelLatch;
                    public static volatile String cancelledSession;
                    public static volatile CountDownLatch createHoldLatch;
                    public static volatile CountDownLatch createEnteredLatch;
                    public static volatile String nextStatus = "pending";
                    public static JSONObject create(String f, String s) throws Exception {
                        if (createEnteredLatch != null) createEnteredLatch.countDown();
                        if (createHoldLatch != null) createHoldLatch.await();
                        return new JSONObject().put("sessionId", "sess-123").put("pollSecret", "poll-456");
                    }
                    public static String qrImageDataUri(String id) { return "data:image/svg+xml;base64,AA=="; }
                    public static JSONObject status(String id, String p) {
                        return new JSONObject().put("status", nextStatus).put("provider", "google")
                                .put("displayName", "User").put("familyTicket", "tkt-1");
                    }
                    public static JSONObject claimFamily(String id, String t) {
                        return new JSONObject().put("familyId", "00000000-0000-0000-0000-000000000099")
                                .put("familySecret", "new-secret");
                    }
                    public static void cancel(String id, String p) {
                        cancelledSession = id + ":" + p;
                        if (cancelLatch != null) cancelLatch.countDown();
                    }
                    public static JSONObject accounts(String f, String s) { return new JSONObject(); }
                }
            """,
            "com/supertws/dubokutv/FamilyPanelHarness.java": """
                package com.supertws.dubokutv;
                import android.app.Activity;
                import java.lang.reflect.Method;
                import java.util.concurrent.*;
                public final class FamilyPanelHarness {
                    public static void main(String[] args) {
                        try {
                        Activity act = new Activity();
                        FamilySyncPanel panel = new FamilySyncPanel(act);

                        Method startAuth = FamilySyncPanel.class.getDeclaredMethod("startAuth");
                        Method pollAuth = FamilySyncPanel.class.getDeclaredMethod("pollAuth");
                        Method refresh = FamilySyncPanel.class.getDeclaredMethod("refreshLinkedProviders");
                        Method detach = FamilySyncPanel.class.getDeclaredMethod("onDetachedFromWindow");
                        startAuth.setAccessible(true);
                        pollAuth.setAccessible(true);
                        refresh.setAccessible(true);
                        detach.setAccessible(true);

                        // 1. Verify QR adoption cancels pending cloud sync before fetchOnHistory
                        CloudSyncClient.EVENTS.clear();
                        FamilyAuthClient.nextStatus = "linked";
                        startAuth.invoke(panel);
                        long deadline = System.currentTimeMillis() + 3000L;
                        while (CloudSyncClient.EVENTS.size() < 2 && System.currentTimeMillis() < deadline) Thread.sleep(15L);
                        int cancelIdx = CloudSyncClient.EVENTS.indexOf("cancel");
                        int fetchIdx = CloudSyncClient.EVENTS.indexOf("fetchOnHistory");
                        if (cancelIdx < 0 || fetchIdx < 0 || cancelIdx >= fetchIdx) {
                            throw new AssertionError("Expected cancelPendingCloudSync before fetchOnHistory: " + CloudSyncClient.EVENTS);
                        }

                        // 2. Start another auth session, then detach -> work.shutdownNow() must NOT discard cancel or throw RejectedExecutionException
                        FamilyAuthClient.nextStatus = "pending";
                        FamilyAuthClient.cancelLatch = new CountDownLatch(1);
                        FamilyAuthClient.cancelledSession = null;
                        startAuth.invoke(panel);
                        Thread.sleep(150L);
                        detach.invoke(panel);
                        if (!FamilyAuthClient.cancelLatch.await(3, TimeUnit.SECONDS)) {
                            throw new AssertionError("Teardown auth cancel was discarded by work.shutdownNow()!");
                        }
                        if (!"sess-123:poll-456".equals(FamilyAuthClient.cancelledSession)) {
                            throw new AssertionError("Unexpected cancelled session: " + FamilyAuthClient.cancelledSession);
                        }

                        // 3. Subsequent calls after detach/shutdown must NEVER throw RejectedExecutionException
                        startAuth.invoke(panel);
                        pollAuth.invoke(panel);
                        refresh.invoke(panel);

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
            ["FamilySyncPanel.java"],
            stubs,
            "com.supertws.dubokutv.FamilyPanelHarness",
        )

    def test_lan_sync_manager_queue_recovery_dedupe_and_lock_narrowing_in_jvm(self):
        client = (PATCH / "CloudSyncClient.java").read_text()
        marker_methods = client[client.index("    private static long persistDirtyMarker"):
                                client.index("    public static void onNetworkAvailable")]
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update({
            "android/app/Activity.java": "package android.app; public class Activity extends android.content.Context {}",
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
                    public static final String CONNECTIVITY_SERVICE = "connectivity";
                    public final SharedPreferences prefs = new SharedPreferences();
                    public SQLiteDatabase db;
                    public volatile RuntimeException throwRuntimeOnOpenDb;
                    public volatile Error throwErrorOnOpenDb;
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                    public Object getSystemService(String name) { return null; }
                    public SQLiteDatabase openOrCreateDatabase(String n, int m, Object f) {
                        if (throwErrorOnOpenDb != null) throw throwErrorOnOpenDb;
                        if (throwRuntimeOnOpenDb != null) throw throwRuntimeOnOpenDb;
                        return db;
                    }
                }
            """,
            "android/content/SharedPreferences.java": """
                package android.content;
                import java.util.*;
                import java.util.concurrent.atomic.AtomicInteger;
                public class SharedPreferences {
                    private final Map<String, Object> data = new HashMap<>();
                    public final AtomicInteger lanEnabledReads = new AtomicInteger();
                    public volatile int failLanEnabledOnRead = -1;
                    public volatile Runnable onLanEnabledRead;
                    public synchronized boolean contains(String k) { return data.containsKey(k); }
                    public synchronized String getString(String k, String d) { return data.containsKey(k) ? (String) data.get(k) : d; }
                    public boolean getBoolean(String k, boolean d) {
                        boolean val;
                        synchronized (this) {
                            if ("lanSyncEnabled".equals(k)) {
                                int n = lanEnabledReads.incrementAndGet();
                                if (failLanEnabledOnRead > 0 && n >= failLanEnabledOnRead) return false;
                            }
                            val = data.containsKey(k) ? (Boolean) data.get(k) : d;
                        }
                        if ("lanSyncEnabled".equals(k)) {
                            Runnable hook = onLanEnabledRead;
                            if (hook != null) hook.run();
                        }
                        return val;
                    }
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
                public class SQLiteDatabase {
                    public static final int CONFLICT_ABORT = 2;
                    public static final int CONFLICT_REPLACE = 5;
                    public volatile int inserts;
                    public long committedFloor, ownerUtc;
                    public long ownerModified = -1L;
                    public volatile String events = "";
                    public Runnable onQuery;
                    public void beginTransaction() { events += "begin "; }
                    public void setTransactionSuccessful() { events += "success "; }
                    public void endTransaction() { events += "end "; }
                    public void execSQL(String sql, Object[] args) {}
                    public void close() { events += "close"; }
                    public Cursor rawQuery(String sql, String[] args) {
                        if (onQuery != null) onQuery.run();
                        return new Cursor() {
                            @Override public boolean moveToFirst() { return sql.startsWith("SELECT MAX(modifiedAt)") || (sql.startsWith("SELECT utcMillis,logicalCounter,deviceId FROM records JOIN") && (ownerModified < 0L || Long.toString(ownerModified).equals(args[3]))); }
                            @Override public boolean moveToNext() { return false; }
                            @Override public String getString(int i) { return ""; }
                            @Override public long getLong(int i) { return sql.startsWith("SELECT MAX(modifiedAt)") ? committedFloor : (i == 0 ? ownerUtc : 0L); }
                            @Override public void close() {}
                        };
                    }
                    public int update(String t, ContentValues cv, String w, String[] a) { return 1; }
                    public int updateWithOnConflict(String t, ContentValues cv, String w, String[] a, int c) { return 0; }
                    public long insertWithOnConflict(String t, String n, ContentValues cv, int c) { inserts++; return 1L; }
                }
            """,
            "android/net/ConnectivityManager.java": "package android.net; public class ConnectivityManager { public static class NetworkCallback { public void onAvailable(Network n) {} } public void registerNetworkCallback(NetworkRequest r, NetworkCallback c) {} }",
            "android/net/Network.java": "package android.net; public class Network {}",
            "android/net/NetworkRequest.java": "package android.net; public class NetworkRequest { public static class Builder { public Builder addCapability(int c) { return this; } public NetworkRequest build() { return new NetworkRequest(); } } }",
            "android/os/Build.java": "package android.os; public class Build { public static final String MODEL = \"Test\", SERIAL = \"1\"; public static final class VERSION { public static final int SDK_INT = 22; } }",
            "android/os/Looper.java": "package android.os; public class Looper { public static Looper getMainLooper() { return new Looper(); } }",
            "android/os/Handler.java": "package android.os; public class Handler { public Handler(Looper l) {} public boolean post(Runnable r) { r.run(); return true; } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 100_000L; public static long elapsedRealtime() { return now; } }",
            "android/widget/Toast.java": "package android.widget; import android.content.Context; public class Toast { public static final int LENGTH_SHORT = 0; public static Toast makeText(Context c, CharSequence s, int d) { return new Toast(); } public void show() {} }",
            "pa/c.java": "package pa; public class c { public String a,b,c,h,i,j; public long d,e,f,g; public c(String a,String b,String c,long d,long e,long f,long g,String h,String i,String j){this.a=a;this.b=b;this.c=c;this.d=d;this.e=e;this.f=f;this.g=g;this.h=h;this.i=i;this.j=j;} }",
            "qa/f0.java": "package qa; import java.util.List; public class f0 { public String b, c, k; public List n; }",
            "qa/p.java": "package qa; public class p { public String b, f; }",
            "qa/s.java": "package qa; public class s { public String a, b; }",
            "rb/k.java": "package rb; public interface k { Object invoke(Object a); }",
            "androidx/compose/foundation/layout/s0.java": "package androidx.compose.foundation.layout; public abstract class s0 { public boolean m() { return false; } public void s(int a, long b) {} }",
            "androidx/media3/exoplayer/h0.java": "package androidx.media3.exoplayer; public class h0 extends androidx.compose.foundation.layout.s0 { public Runnable durationHook; public int seeks; public long M() { return 0L; } public long R() { if (durationHook != null) durationHook.run(); return 120000L; } public void s(int a, long b) { seeks++; } public int T() { return 0; } }",
            "kotlinx/coroutines/flow/r2.java": "package kotlinx.coroutines.flow; public class r2 { private Object val; public r2() {} public r2(Object v) { this.val = v; } public Object getValue() { return val; } public void j(Object v) { this.val = v; } }",
            "kotlinx/coroutines/flow/j.java": "package kotlinx.coroutines.flow; public final class j { public static r2 b(Object init) { return new r2(init); } }",
            "com/supertws/dubokutv/CloudSyncClient.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.content.SharedPreferences;
                import android.util.Log;
                import java.util.*;
                public final class CloudSyncClient {
                    public static final List<String> EVENTS = Collections.synchronizedList(new ArrayList<>());
                    public static void initialize(Context c) {}
                    public static void cancelPendingCloudSync() { EVENTS.add("cancel"); }
                    public static void fetchKnownPeers(Context c) { EVENTS.add("fetchKnownPeers"); }
                    public static void fetchOnStartup(Context c) {}
                    public static void fetchOnResume(Context c) {}
                    public static void fetchOnHistory(Context c) {}
                    static final String TAG = "test";
                    static final Object LOCK = new Object(), MARKER_LOCK = new Object();
                    static boolean cloudSyncEnabled() { return true; }
                    static void markDirtyLocked() {}
                    """ + marker_methods + """
                    public static void markPauseUrgent() {}
                    public static void onActivityPause() {}
                    public static void onCommittedSave() {}
                    public static void onCommittedSave(boolean imm) { EVENTS.add("onCommittedSave:" + imm); }
                    public static void onNetworkAvailable(Context c) {}
                    public static boolean registerFamily(String f, String s) { return true; }
                }
            """,
            "com/supertws/dubokutv/FamilyClock.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                public final class FamilyClock {
                    public static long now(Context c) { return 1_700_000_000_000L; }
                    public static long uncertainty(Context c) { return 100L; }
                    public static boolean isTrusted(Context c) { return true; }
                    public static void observeLanTime(Context c, String p, long t1, long t2, long t3, long t4, long u, boolean tr) {}
                }
            """,
            "com/supertws/dubokutv/PlaybackSaveGuard.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                public enum PlaybackSaveGuard {
                    INSTANCE;
                    public volatile boolean sawLockHeldInRemoteUpdated;
                    public volatile int remoteUpdatedCalls;
                    public void initialize(Context c) {}
                    public void onUserPlay(String n) {}
                    public void committed(String n, String e, long p) {}
                    public boolean shouldSkip(String n, String e, long p, boolean playing) { return false; }
                    final java.util.concurrent.CountDownLatch notified = new java.util.concurrent.CountDownLatch(1);
                    final java.util.concurrent.CountDownLatch resumeNotification = new java.util.concurrent.CountDownLatch(1);
                    public void persistBlock() {
                        if (Thread.holdsLock(LanSyncManager.class)) throw new AssertionError("preference lock");
                        notified.countDown();
                        try {
                            if (!resumeNotification.await(5, java.util.concurrent.TimeUnit.SECONDS)) throw new AssertionError();
                        } catch (InterruptedException e) { throw new AssertionError(e); }
                    }
                    public void block(String n, long m) {
                        sawLockHeldInRemoteUpdated |= Thread.holdsLock(LanSyncManager.class);
                        remoteUpdatedCalls++;
                    }
                    public boolean isNewPlaybackEvent(String n, String e) { return false; }
                    public boolean blocksFlush(String n) { return remoteUpdatedCalls > 0; } public boolean committedIfCurrent(String n, String e, long p, long m) { return true; }
                }
            """,
            "com/supertws/dubokutv/ProgressSyncJobService.java": "package com.supertws.dubokutv; import android.content.Context; public final class ProgressSyncJobService { static void schedule(Context c) {} }",
            "com/supertws/dubokutv/SyncVersionStore.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                import org.json.JSONObject;
                public final class SyncVersionStore {
                    public static volatile boolean sawLockHeldInRememberRemote;
                    public static volatile int rememberRemoteCalls;
                    public static SyncVersion fromJson(JSONObject o) { return null; }
                    public static SyncVersion get(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0L, dev); }
                    public static void migrateLegacy(Context c) {}
                    public static SyncVersion get(SQLiteDatabase db, Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 0L, dev); }
                    public static void rememberRemote(SQLiteDatabase db, String n, String d, SyncVersion v, long modified) {}
                    public static SyncVersion localCommit(Context c, String n, String d, long m, String dev) { return new SyncVersion(m, 1L, dev); }
                    public static JSONObject toJson(SyncVersion v) { return new JSONObject(); }
                    public static void rememberRemote(Context c, String n, String d, SyncVersion v, String dev) {
                        sawLockHeldInRememberRemote |= Thread.holdsLock(LanSyncManager.class);
                        rememberRemoteCalls++;
                    }
                }
            """,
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
            "com/supertws/dubokutv/LanReviewHarness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.database.sqlite.SQLiteDatabase;
                import org.json.JSONObject;
                import java.lang.reflect.*;
                import java.util.concurrent.*;

                public final class LanReviewHarness {
                    public static final class FakeTracker {
                        public volatile boolean sawLockHeld;
                        public volatile int calls;
                        public void b() {
                            sawLockHeld |= Thread.holdsLock(LanSyncManager.class);
                            calls++;
                        }
                    }
                    public static final class FakeRoomDb {
                        public final FakeTracker tracker = new FakeTracker();
                        public FakeTracker g() { return tracker; }
                    }

                    static void waitUntil(Callable<Boolean> cond, String msg) throws Exception {
                        long deadline = System.currentTimeMillis() + 5000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.call()) return;
                            Thread.sleep(15L);
                        }
                        throw new AssertionError("Timed out waiting for: " + msg);
                    }

                    public static void main(String[] args) {
                        try {
                        // Deterministic in-JVM DatagramSocket impl so tests never depend on host UDP broadcast routing
                        final java.util.List<String> sentDatagrams = java.util.Collections.synchronizedList(new java.util.ArrayList<>());
                        java.net.DatagramSocket.setDatagramSocketImplFactory(() -> new java.net.DatagramSocketImpl() {
                            @Override protected void create() {}
                            @Override protected void bind(int lport, java.net.InetAddress laddr) {}
                            @Override protected void send(java.net.DatagramPacket p) throws java.io.IOException {
                                sentDatagrams.add(p.getAddress().getHostAddress() + ":" + p.getPort());
                            }
                            @Override protected int peek(java.net.InetAddress i) { return 0; }
                            @Override protected int peekData(java.net.DatagramPacket p) { return 0; }
                            @Override protected void receive(java.net.DatagramPacket p) {}
                            @Override @SuppressWarnings("deprecation") protected void setTTL(byte ttl) {}
                            @Override @SuppressWarnings("deprecation") protected byte getTTL() { return 0; }
                            @Override protected void setTimeToLive(int ttl) {}
                            @Override protected int getTimeToLive() { return 0; }
                            @Override protected void join(java.net.InetAddress inetaddr) {}
                            @Override protected void leave(java.net.InetAddress inetaddr) {}
                            @Override protected void joinGroup(java.net.SocketAddress mcastaddr, java.net.NetworkInterface netIf) {}
                            @Override protected void leaveGroup(java.net.SocketAddress mcastaddr, java.net.NetworkInterface netIf) {}
                            @Override protected void close() {}
                            @Override public void setOption(int optID, Object value) {}
                            @Override public Object getOption(int optID) { return null; }
                        });

                        Context ctx = new Context();
                        ctx.db = new SQLiteDatabase();
                        FamilyIdentity id = FamilyIdentity.get(ctx);
                        id.ensure();
                        // Enable LAN sync without starting real UDP receiver first
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        LanSyncManager mgr = LanSyncManager.getInstance(ctx);
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();

                        // Reopen/backward skew: allocate from committed global floor,
                        // including a new episode; retain enqueue order across a merge.
                        java.lang.reflect.Field floor = LanSyncManager.class.getDeclaredField("lastRevision");
                        floor.setAccessible(true);
                        ctx.db.committedFloor = 1_700_000_300_000L;
                        floor.setLong(null, 0L);
                        long first = LanSyncManager.nextPlaybackRevision();
                        long second = LanSyncManager.nextPlaybackRevision();
                        assert first == ctx.db.committedFloor + 1L && second == first + 1L;
                        ctx.db.committedFloor = second + 500_000L;
                        LanSyncManager.acceptRemote("new-episode", "2", 0L, "", ctx.db.committedFloor,
                            new SyncVersion(ctx.db.committedFloor, 0L, "peer"));
                        long afterMerge = LanSyncManager.nextPlaybackRevision();
                        assert afterMerge > ctx.db.committedFloor && first < second && second < ctx.db.committedFloor;
                        floor.setLong(null, 0L);
                        assert LanSyncManager.nextPlaybackRevision() > ctx.db.committedFloor;
                        ctx.db.committedFloor = 0L;
                        pa.c olderSample = new pa.c("sample", "queued-samples", "new-episode", 10000L, 120000L, 1L, first, "", "", "");
                        pa.c newerSample = new pa.c("sample", "queued-samples", "new-episode", 20000L, 120000L, 1L, second, "", "", "");
                        SyncVersion olderVersion = new SyncVersion(first, 0L, "");
                        SyncVersion newerVersion = new SyncVersion(second, 0L, "");
                        LanSyncManager.rememberWrite(olderSample, olderVersion);
                        LanSyncManager.rememberWrite(newerSample, newerVersion);
                        ctx.db.ownerModified = ctx.db.ownerUtc = second;
                        LanSyncManager.onPlaybackSaveCommitted(newerSample);
                        LanSyncManager.onPlaybackSaveCommitted(olderSample);
                        assert LanSyncManager.sHandoff.owns("queued-samples", newerVersion);
                        // A pre-merge queued completion cannot claim ownership after the merge.
                        LanSyncManager.rememberWrite(newerSample, newerVersion);
                        SyncVersion peerVersion = new SyncVersion(afterMerge, 0L, "");
                        LanSyncManager.acceptRemote("queued-samples", "new-episode", 0L, "", afterMerge, peerVersion);
                        ctx.db.ownerModified = ctx.db.ownerUtc = afterMerge;
                        LanSyncManager.onPlaybackSaveCommitted(newerSample);
                        assert LanSyncManager.sHandoff.owns("queued-samples", peerVersion);
                        ctx.db.ownerModified = -1L; ctx.db.ownerUtc = 0L;

                        // A duration lookup may synchronously deliver a newer rewind.
                        qa.f0 address = new qa.f0(); address.b = "handoff-duration"; address.c = "1"; address.k = "next";
                        androidx.media3.exoplayer.h0 player = new androidx.media3.exoplayer.h0();
                        final int[] refreshes = {0};
                        LanSyncManager.sActiveVideoAddress = address;
                        LanSyncManager.sActiveExoPlayer = player;
                        LanSyncManager.sActiveRefreshCallback = (rb.k) value -> { assert !Thread.holdsLock(LanSyncManager.class); refreshes[0]++; return null; };
                        LanSyncManager.sHandoff.offer(address.b, "1", 119000L, "", 1L);
                        player.durationHook = () -> LanSyncManager.sHandoff.offer(address.b, "1", 0L, "", 2L);
                        LanSyncManager.applyLiveHandoffOnMain();
                        assert refreshes[0] == 0 && player.seeks == 0;
                        player.durationHook = null;

                        // Resolving an episode may also deliver a newer rewind.
                        address.b = "handoff-episode";
                        LanSyncManager.sHandoff.offer(address.b, "2", 30000L, "", 1L);
                        address.n = new java.util.AbstractList<qa.s>() {
                            public int size() { return 1; }
                            public qa.s get(int i) {
                                LanSyncManager.sHandoff.offer(address.b, "1", 0L, "", 2L);
                                qa.s ep = new qa.s(); ep.a = "episode-2"; ep.b = "2"; return ep;
                            }
                        };
                        assert !LanSyncManager.checkSyncOnPlay(player);
                        assert refreshes[0] == 0 && player.seeks == 0;
                        // A claimed cross-episode continuation is invalidated by a newer record.
                        HandoffProgress handoff = new HandoffProgress();
                        handoff.offer("show", "2", 30000L, "", 1L);
                        HandoffProgress.Record selected = handoff.select("show", "1", 0L);
                        assert handoff.claim("show", selected, true);
                        handoff.offer("show", "1", 0L, "", 2L);
                        assert !handoff.claimPending("show", selected);
                        LanSyncManager.sActiveVideoAddress = LanSyncManager.sActiveExoPlayer = LanSyncManager.sActiveRefreshCallback = null;

                        Method handle = LanSyncManager.class.getDeclaredMethod("handleIncomingJson", String.class, String.class);
                        handle.setAccessible(true);

                        // === Finding 5: Slow periodic receiver retry after initial 6 exponential backoff attempts ===
                        long[] expected = {1_000L, 2_000L, 4_000L, 8_000L, 16_000L, 30_000L, 60_000L, 60_000L, 60_000L};
                        for (int i = 0; i < expected.length; i++) {
                            long got = LanSyncManager.receiverRetryDelayMs(i);
                            if (got != expected[i]) {
                                throw new AssertionError("Attempt " + i + " expected " + expected[i] + " got " + got);
                            }
                        }
                        if (LanSyncManager.receiverRetryDelayMs(100) != 60_000L) {
                            throw new AssertionError("Expected steady 60s retry at attempt 100");
                        }
                        synchronized (mgr) {
                            for (int i = 0; i < 8; i++) mgr.scheduleReceiverRestartLocked();
                            if (mgr.mReceiverRestart == null) throw new AssertionError("Expected scheduled restart even after 8 attempts");
                        }
                        mgr.stopReceiver();
                        if (mgr.mReceiverRestart != null || mgr.mReceiverRetryCount != 0) {
                            throw new AssertionError("stopReceiver must cancel restart and reset retry count");
                        }

                        // === Finding 1 (LAN FAMILY_OFFER adoption invalidates pending cloud state) ===
                        CloudSyncClient.EVENTS.clear();
                        String peerId = "00000000-0000-0000-0000-000000000002";
                        String smallerFamily = "00000000-0000-0000-0000-000000000001";
                        String secret = android.util.Base64.encodeToString(new byte[32], android.util.Base64.URL_SAFE | android.util.Base64.NO_WRAP | android.util.Base64.NO_PADDING);
                        String offerNonce = LanSyncManager.registerDiscoveryNonce();
                        String offerJson = new JSONObject()
                                .put("action", "FAMILY_OFFER")
                                .put("from", peerId)
                                .put("nonce", offerNonce)
                                .put("familyId", smallerFamily)
                                .put("familySecret", secret)
                                .toString();
                        handle.invoke(mgr, offerJson, "127.0.0.1");
                        int cancelIdx = CloudSyncClient.EVENTS.indexOf("cancel");
                        int fetchIdx = CloudSyncClient.EVENTS.indexOf("fetchKnownPeers");
                        if (cancelIdx < 0 || fetchIdx < 0 || cancelIdx >= fetchIdx) {
                            throw new AssertionError("FAMILY_OFFER adoption must cancelPendingCloudSync before fetchKnownPeers: " + CloudSyncClient.EVENTS);
                        }

                        // === Finding 4a: Evicted oldest bounded-queue task & shutdown-rejected task clear "pending" ===
                        LanSyncManager.sIncomingProgress.clear();
                        CountDownLatch blockerEntered = new CountDownLatch(1);
                        CountDownLatch blockerRelease = new CountDownLatch(1);
                        LanSyncManager.sIncomingExecutor.execute(() -> {
                            blockerEntered.countDown();
                            try { blockerRelease.await(5, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                        });
                        if (!blockerEntered.await(2, TimeUnit.SECONDS)) throw new AssertionError("Blocker task did not start");

                        for (int i = 0; i < 64; i++) {
                            String key = "peer:msg-" + i;
                            LanSyncManager.sIncomingProgress.put(key, "pending");
                            LanSyncManager.sIncomingExecutor.execute(new LanSyncManager.IncomingTask(key) {
                                @Override public void run() { LanSyncManager.sIncomingProgress.replace(claimKey, "pending", "applied"); }
                            });
                        }
                        if (!"pending".equals(LanSyncManager.sIncomingProgress.get("peer:msg-0"))) {
                            throw new AssertionError("Expected msg-0 pending before overflow");
                        }
                        // Submit 65th task -> must evict msg-0 and immediately clear its "pending" key!
                        String key64 = "peer:msg-64";
                        LanSyncManager.sIncomingProgress.put(key64, "pending");
                        LanSyncManager.sIncomingExecutor.execute(new LanSyncManager.IncomingTask(key64) {
                            @Override public void run() { LanSyncManager.sIncomingProgress.replace(claimKey, "pending", "applied"); }
                        });
                        if (LanSyncManager.sIncomingProgress.containsKey("peer:msg-0")) {
                            throw new AssertionError("Evicted oldest task left peer:msg-0 stuck at pending!");
                        }
                        blockerRelease.countDown();
                        waitUntil(() -> "applied".equals(LanSyncManager.sIncomingProgress.get(key64)), "msg-64 applied");

                        // Also test shutdown rejection clears pending
                        ThreadPoolExecutor shutPool = new ThreadPoolExecutor(
                                1, 1, 0L, TimeUnit.MILLISECONDS,
                                new LinkedBlockingQueue<Runnable>(1),
                                new LanSyncManager.IncomingRejectedHandler());
                        shutPool.shutdown();
                        String shutKey = "peer:shut-msg";
                        LanSyncManager.sIncomingProgress.put(shutKey, "pending");
                        shutPool.execute(new LanSyncManager.IncomingTask(shutKey) {
                            @Override public void run() {}
                        });
                        if (LanSyncManager.sIncomingProgress.containsKey(shutKey)) {
                            throw new AssertionError("Shutdown-rejected task left key stuck at pending!");
                        }

                        // === Finding 4b: Uncaught worker exception/Error clears "pending" so retry succeeds ===
                        String msgId = "00000000-0000-0000-0000-0000000000aa";
                        String claimKey = peerId + ":" + msgId;
                        String progressPacket = new JSONObject()
                                .put("from", peerId)
                                .put("id", "ep1")
                                .put("name", "TestDrama")
                                .put("episode", "1")
                                .put("progressInMillis", 12_000L)
                                .put("durationInMillis", 60_000L)
                                .put("modifiedAt", 1_700_000_000_000L)
                                .put("messageId", msgId)
                                .put("videoPageUrl", "https://video.example.org/v1")
                                .put("detailPageUrl", "https://video.example.org/d1")
                                .put("posterUrl", "https://video.example.org/p1.jpg")
                                .toString();

                        // First attempt throws RuntimeException before DB commit -> must clear pending!
                        ctx.throwRuntimeOnOpenDb = new RuntimeException("db_boom");
                        handle.invoke(mgr, progressPacket, "127.0.0.1");
                        waitUntil(() -> !LanSyncManager.sIncomingProgress.containsKey(claimKey), "pending cleared after RuntimeException");
                        ctx.throwRuntimeOnOpenDb = null;

                        // Second attempt throws Error (Throwable!) before DB commit -> must ALSO clear pending!
                        ctx.throwErrorOnOpenDb = new AssertionError("fatal_boom");
                        handle.invoke(mgr, progressPacket, "127.0.0.1");
                        waitUntil(() -> !LanSyncManager.sIncomingProgress.containsKey(claimKey), "pending cleared after Error");
                        ctx.throwErrorOnOpenDb = null;

                        // Exercise both exits after begin through the actual incoming worker.
                        ctx.db = new SQLiteDatabase();
                        ctx.db.onQuery = () -> { throw new IllegalStateException("query failed"); };
                        handle.invoke(mgr, progressPacket, "127.0.0.1");
                        waitUntil(() -> !LanSyncManager.sIncomingProgress.containsKey(claimKey), "query rollback");
                        assert ctx.db.events.equals("begin end close") : ctx.db.events;

                        ctx.db = new SQLiteDatabase();
                        ctx.db.onQuery = () -> ctx.prefs.edit().putBoolean("lanSyncEnabled", false).apply();
                        handle.invoke(mgr, progressPacket, "127.0.0.1");
                        waitUntil(() -> !LanSyncManager.sIncomingProgress.containsKey(claimKey), "disabled rollback");
                        assert ctx.db.events.equals("begin end close") : ctx.db.events;
                        assert ctx.db.inserts == 0;
                        ctx.prefs.edit().putBoolean("lanSyncEnabled", true).apply();
                        ctx.db = new SQLiteDatabase();

                        // === Finding 9: Post-commit side effects run OUTSIDE LanSyncManager.class monitor ===
                        qa.f0 activeAddr = new qa.f0();
                        activeAddr.b = "TestDrama";
                        LanSyncManager.sActiveVideoAddress = activeAddr;
                        FakeRoomDb fakeRoom = new FakeRoomDb();
                        LanSyncManager.sRoomDb = fakeRoom;
                        PlaybackSaveGuard.INSTANCE.sawLockHeldInRemoteUpdated = false;
                        PlaybackSaveGuard.INSTANCE.remoteUpdatedCalls = 0;
                        SyncVersionStore.sawLockHeldInRememberRemote = false;
                        SyncVersionStore.rememberRemoteCalls = 0;

                        // Retransmission of same messageId now succeeds!
                        handle.invoke(mgr, progressPacket, "127.0.0.1");
                        assert PlaybackSaveGuard.INSTANCE.notified.await(3, TimeUnit.SECONDS);
                        synchronized (LanSyncManager.class) {
                            assert ctx.db.events.equals("begin success end close");
                            assert PlaybackSaveGuard.INSTANCE.blocksFlush("TestDrama");
                        }
                        PlaybackSaveGuard.INSTANCE.resumeNotification.countDown();
                        waitUntil(() -> "applied".equals(LanSyncManager.sIncomingProgress.get(claimKey)) && fakeRoom.tracker.calls > 0, "retransmission applied and UI bumped");
                        assert ctx.db.events.equals("begin success end close") : ctx.db.events;
                        if (PlaybackSaveGuard.INSTANCE.remoteUpdatedCalls != 1) throw new AssertionError("Expected onRemoteProgress call");
                        if (!PlaybackSaveGuard.INSTANCE.sawLockHeldInRemoteUpdated) throw new AssertionError("flush block missing inside merge monitor");
                        if (SyncVersionStore.rememberRemoteCalls != 1) throw new AssertionError("Expected rememberRemote call");
                        if (SyncVersionStore.sawLockHeldInRememberRemote) throw new AssertionError("rememberRemote ran while holding LanSyncManager.class lock!");
                        if (fakeRoom.tracker.sawLockHeld) throw new AssertionError("bumpSyncVersion ran while holding LanSyncManager.class lock!");

                        // === Finding 8: Dedupe keys NOT updated when sendUdpPacketResult fails ===
                        LanSyncManager.sLastSentName = null;
                        LanSyncManager.sLastSentEpisode = null;
                        LanSyncManager.sLastSentProgressMs = -1L;
                        // Allow initial isLanSyncEnabled() checks (outer + worker start), fail inside sendUdpPacketResult()
                        ctx.prefs.lanEnabledReads.set(0);
                        ctx.prefs.failLanEnabledOnRead = 3;
                        pa.c rec = new pa.c("ep1", "TestDrama", "1", 15_000L, 60_000L, 1L, 2L, "", "", "");
                        LanSyncManager.broadcastProgress(rec);
                        Thread.sleep(200L);
                        ctx.prefs.failLanEnabledOnRead = -1;
                        if (LanSyncManager.sLastSentName != null || LanSyncManager.sLastSentEpisode != null || LanSyncManager.sLastSentProgressMs != -1L) {
                            throw new AssertionError("Failed UDP send poisoned sLastSent* dedupe state: "
                                    + LanSyncManager.sLastSentName + "/" + LanSyncManager.sLastSentEpisode + "/" + LanSyncManager.sLastSentProgressMs);
                        }

                        // Pause the sender before it reads the record. A second marker
                        // must never be attributed to this delayed packet.
                        CountDownLatch paused = new CountDownLatch(1), resume = new CountDownLatch(1);
                        Thread caller = Thread.currentThread();
                        ctx.prefs.onLanEnabledRead = () -> {
                            if (Thread.currentThread() != caller && paused.getCount() > 0) {
                                paused.countDown();
                                try { resume.await(); } catch (InterruptedException e) { throw new AssertionError(e); }
                            }
                        };
                        LanSyncManager.broadcastProgress(rec);
                        assert paused.await(2, TimeUnit.SECONDS);
                        long old = ctx.prefs.getLong("cloudDirtyRevision", -1);
                        long newer = CloudSyncClient.markCloudDirtyRevision(ctx);
                        assert newer == old + 1;
                        ctx.prefs.onLanEnabledRead = null;
                        resume.countDown();
                        waitUntil(() -> LanSyncManager.sLastSentProgressMs == 15_000L, "delayed payload sent");
                        String pending = LanSyncManager.sPendingProgressRevision.keys().nextElement();
                        assert LanSyncManager.sPendingProgressRevision.get(pending)[0] == old;
                        String ack = new JSONObject().put("action", "PROGRESS_ACK").put("from", peerId)
                                .put("to", LanSyncManager.sCurrentDeviceId).put("status", "applied")
                                .put("messageId", pending).toString();
                        handle.invoke(mgr, ack, "127.0.0.1");
                        assert !LanSyncManager.sPendingProgressRevision.containsKey(pending);
                        assert ctx.prefs.getBoolean("cloudDirty", false);

                        // === Polish 3: Concurrent dedupe check -> send -> sLastSent* update serialized under sSendDedupeLock ===
                        // 3a: Concurrent identical/within-2s broadcasts send only once (no duplicate send) without holding LanSyncManager.class
                        LanSyncManager.sLastSentName = null;
                        LanSyncManager.sLastSentEpisode = null;
                        LanSyncManager.sLastSentProgressMs = -1L;
                        CloudSyncClient.EVENTS.clear();
                        ctx.prefs.lanEnabledReads.set(0);
                        final java.util.concurrent.atomic.AtomicInteger sendCalls = new java.util.concurrent.atomic.AtomicInteger();
                        final boolean[] sawDedupeLock = {false};
                        final boolean[] sawClassLock = {false};
                        CountDownLatch enteredSend1 = new CountDownLatch(1);
                        CountDownLatch releaseSend1 = new CountDownLatch(1);
                        ctx.prefs.onLanEnabledRead = () -> {
                            if (Thread.holdsLock(LanSyncManager.sSendDedupeLock)) {
                                sawDedupeLock[0] = true;
                                sawClassLock[0] |= Thread.holdsLock(LanSyncManager.class);
                                if (sendCalls.incrementAndGet() == 1) {
                                    enteredSend1.countDown();
                                    try { releaseSend1.await(3, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                                }
                            }
                        };
                        LanSyncManager.broadcastProgress(new pa.c("ep1", "RaceDrama", "1", 20_000L, 60_000L, 1L, 2L, "", "", ""));
                        if (!enteredSend1.await(2, TimeUnit.SECONDS)) throw new AssertionError("First broadcast never entered sendUdpPacketResult");
                        LanSyncManager.broadcastProgress(new pa.c("ep1", "RaceDrama", "1", 20_500L, 60_000L, 1L, 3L, "", "", ""));
                        waitUntil(() -> ctx.prefs.lanEnabledReads.get() >= 5, "second broadcast reached sSendDedupeLock");
                        Thread.sleep(80L);
                        if (sendCalls.get() != 1) throw new AssertionError("Concurrent duplicate broadcast entered send before first completed: " + sendCalls.get());
                        releaseSend1.countDown();
                        waitUntil(() -> LanSyncManager.sLastSentProgressMs == 20_000L && CloudSyncClient.EVENTS.contains("onCommittedSave:false"),
                                "second broadcast deduped after first finished");
                        if (sendCalls.get() != 1) throw new AssertionError("Expected 1 UDP send for concurrent duplicate broadcasts, got " + sendCalls.get());
                        if (!sawDedupeLock[0]) throw new AssertionError("sendUdpPacketResult did not hold sSendDedupeLock");
                        if (sawClassLock[0]) throw new AssertionError("sendUdpPacketResult must NOT hold LanSyncManager.class monitor");

                        // 3b: Concurrent distinct-progress broadcasts serialize without stale sLastSent* overwrite
                        sendCalls.set(0);
                        ctx.prefs.lanEnabledReads.set(0);
                        CountDownLatch enteredOlder = new CountDownLatch(1);
                        CountDownLatch releaseOlder = new CountDownLatch(1);
                        ctx.prefs.onLanEnabledRead = () -> {
                            if (Thread.holdsLock(LanSyncManager.sSendDedupeLock)) {
                                if (sendCalls.incrementAndGet() == 1) {
                                    enteredOlder.countDown();
                                    try { releaseOlder.await(3, TimeUnit.SECONDS); } catch (InterruptedException ignored) {}
                                }
                            }
                        };
                        LanSyncManager.broadcastProgress(new pa.c("ep1", "RaceDrama", "1", 30_000L, 60_000L, 1L, 4L, "", "", ""));
                        if (!enteredOlder.await(2, TimeUnit.SECONDS)) throw new AssertionError("Older broadcast never entered send");
                        LanSyncManager.broadcastProgress(new pa.c("ep1", "RaceDrama", "1", 50_000L, 60_000L, 1L, 5L, "", "", ""));
                        waitUntil(() -> ctx.prefs.lanEnabledReads.get() >= 5, "newer broadcast reached sSendDedupeLock");
                        Thread.sleep(80L);
                        if (sendCalls.get() != 1) throw new AssertionError("Newer broadcast bypassed sSendDedupeLock while older send active");
                        releaseOlder.countDown();
                        waitUntil(() -> sendCalls.get() == 2 && LanSyncManager.sLastSentProgressMs == 50_000L,
                                "newer broadcast completed after older without stale overwrite");
                        ctx.prefs.onLanEnabledRead = null;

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
                "FamilyIdentity.java",
                "CloudSnapshotMerger.java",
                "HandoffProgress.java",
                "PlaybackEvent.java",
                "SyncClockMath.java",
                "SyncDecision.java",
                "SyncVersion.java",
            ],
            stubs,
            "com.supertws.dubokutv.LanReviewHarness",
        )

    def test_progress_sync_job_service_throwable_and_stop_serialization_in_jvm(self):
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update({
            "android/content/ComponentName.java": "package android.content; public class ComponentName { public ComponentName(Context c, Class<?> cls) {} }",
            "android/content/Context.java": """
                package android.content;
                public class Context {
                    public static final String JOB_SCHEDULER_SERVICE = "jobscheduler";
                    public Object jobScheduler;
                    public Context getApplicationContext() { return this; }
                    public Object getSystemService(String name) { return JOB_SCHEDULER_SERVICE.equals(name) ? jobScheduler : null; }
                }
            """,
            "android/app/job/JobParameters.java": "package android.app.job; public class JobParameters { public final int tag; public JobParameters(int t) { tag = t; } }",
            "android/app/job/JobInfo.java": """
                package android.app.job;
                import android.content.ComponentName;
                public class JobInfo {
                    public static final int NETWORK_TYPE_ANY = 1, BACKOFF_POLICY_EXPONENTIAL = 1;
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
                    public volatile Object lockToInspect;
                    public volatile boolean sawLockInSchedule;
                    public synchronized int schedule(JobInfo info) {
                        if (lockToInspect != null) sawLockInSchedule |= Thread.holdsLock(lockToInspect);
                        scheduleCount++;
                        return RESULT_SUCCESS;
                    }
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
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 100_000L; public static long elapsedRealtime() { return now; } public static void sleep(long ms) { try { Thread.sleep(Math.min(ms, 20L)); } catch (InterruptedException ignored) {} } }",
            "com/supertws/dubokutv/CloudSyncClient.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import java.util.concurrent.CountDownLatch;
                public final class CloudSyncClient {
                    public static volatile Throwable throwOnNetwork;
                    public static volatile boolean dirty;
                    public static volatile boolean sawLockInNetwork;
                    public static volatile Object lockToInspect;
                    public static volatile CountDownLatch enteredNetwork;
                    public static volatile CountDownLatch releaseNetwork;
                    public static void onNetworkAvailable(Context c) {
                        if (lockToInspect != null) sawLockInNetwork |= Thread.holdsLock(lockToInspect);
                        if (enteredNetwork != null) enteredNetwork.countDown();
                        if (releaseNetwork != null) { try { releaseNetwork.await(); } catch (InterruptedException ignored) {} }
                        Throwable t = throwOnNetwork;
                        if (t instanceof RuntimeException) throw (RuntimeException) t;
                        if (t instanceof Error) throw (Error) t;
                    }
                    public static boolean needsPersistentSync(Context c) { return dirty; }
                }
            """,
            "com/supertws/dubokutv/JobReviewHarness.java": """
                package com.supertws.dubokutv;
                import android.app.job.JobParameters;
                import android.app.job.JobScheduler;
                import java.lang.reflect.Field;
                import java.util.concurrent.*;

                public final class JobReviewHarness {
                    static void waitUntil(Callable<Boolean> cond, String msg) throws Exception {
                        long deadline = System.currentTimeMillis() + 3000L;
                        while (System.currentTimeMillis() < deadline) {
                            if (cond.call()) return;
                            Thread.sleep(10L);
                        }
                        throw new AssertionError("Timed out: " + msg);
                    }

                    public static void main(String[] args) {
                        try {
                        Field lockF = ProgressSyncJobService.class.getDeclaredField("LOCK");
                        Field runningF = ProgressSyncJobService.class.getDeclaredField("running");
                        Field rescheduleF = ProgressSyncJobService.class.getDeclaredField("reschedule");
                        lockF.setAccessible(true);
                        runningF.setAccessible(true);
                        rescheduleF.setAccessible(true);
                        Object lock = lockF.get(null);
                        CloudSyncClient.lockToInspect = lock;

                        JobScheduler scheduler = new JobScheduler();
                        scheduler.lockToInspect = lock;
                        ProgressSyncJobService svc = new ProgressSyncJobService();
                        svc.jobScheduler = scheduler;

                        // 7a: RuntimeException fallback still calls jobFinished + schedules retry
                        CloudSyncClient.throwOnNetwork = new RuntimeException("boom_runtime");
                        svc.onStartJob(new JobParameters(101));
                        waitUntil(() -> svc.finishedTags.contains(101) && scheduler.scheduleCount == 1 && !runningF.getBoolean(null), "RuntimeException fallback");

                        // 7b: Error (Throwable) fallback still calls jobFinished + schedules retry
                        CloudSyncClient.throwOnNetwork = new AssertionError("boom_error");
                        svc.onStartJob(new JobParameters(102));
                        waitUntil(() -> svc.finishedTags.contains(102) && scheduler.scheduleCount == 2 && !runningF.getBoolean(null), "Error fallback");

                        // 7c: LOCK is NOT held during network I/O, IS held during jobFinished transition, and onStopJob prevents stale jobFinished
                        CloudSyncClient.throwOnNetwork = null;
                        CloudSyncClient.dirty = false;
                        CloudSyncClient.sawLockInNetwork = false;
                        final boolean[] sawLockInFinish = {false};
                        svc.onJobFinishedHook = () -> sawLockInFinish[0] = Thread.holdsLock(lock);
                        svc.onStartJob(new JobParameters(103));
                        waitUntil(() -> svc.finishedTags.contains(103) && !runningF.getBoolean(null), "normal finish");
                        if (CloudSyncClient.sawLockInNetwork) throw new AssertionError("LOCK must NOT be held across blocking network I/O");
                        if (!sawLockInFinish[0]) throw new AssertionError("jobFinished transition must serialize under LOCK");

                        // 7d: onStopJob while worker is blocked in network prevents stale jobFinished
                        svc.onJobFinishedHook = null;
                        CountDownLatch entered = new CountDownLatch(1);
                        CountDownLatch release = new CountDownLatch(1);
                        CloudSyncClient.enteredNetwork = entered;
                        CloudSyncClient.releaseNetwork = release;
                        svc.onStartJob(new JobParameters(104));
                        if (!entered.await(2, TimeUnit.SECONDS)) throw new AssertionError("Worker never entered network");
                        svc.onStopJob(new JobParameters(104));
                        release.countDown();
                        Thread.sleep(100L);
                        if (svc.finishedTags.contains(104)) throw new AssertionError("Stopped job 104 must not call jobFinished");

                        // 7e: jobFinished throwing RuntimeException still clears running and schedules retry outside LOCK
                        CloudSyncClient.enteredNetwork = null;
                        CloudSyncClient.releaseNetwork = null;
                        CloudSyncClient.throwOnNetwork = new RuntimeException("net_fail_for_retry");
                        CloudSyncClient.dirty = false;
                        scheduler.sawLockInSchedule = false;
                        int countBefore7e = scheduler.scheduleCount;
                        svc.onJobFinishedHook = () -> { throw new RuntimeException("job_finished_runtime_boom"); };
                        svc.onStartJob(new JobParameters(105));
                        waitUntil(() -> svc.finishedTags.contains(105) && scheduler.scheduleCount == countBefore7e + 1 && !runningF.getBoolean(null),
                                "reschedule after jobFinished RuntimeException");
                        if (scheduler.sawLockInSchedule) throw new AssertionError("schedule() ran while holding LOCK");

                        // 7f: jobFinished throwing Error still clears running/reschedule and calls schedule() when rescheduled mid-run
                        CloudSyncClient.throwOnNetwork = null;
                        CloudSyncClient.dirty = false;
                        CountDownLatch entered7f = new CountDownLatch(1);
                        CountDownLatch release7f = new CountDownLatch(1);
                        CloudSyncClient.enteredNetwork = entered7f;
                        CloudSyncClient.releaseNetwork = release7f;
                        int countBefore7f = scheduler.scheduleCount;
                        svc.onJobFinishedHook = () -> { throw new AssertionError("job_finished_error_boom"); };
                        svc.onStartJob(new JobParameters(106));
                        if (!entered7f.await(2, TimeUnit.SECONDS)) throw new AssertionError("Job 106 never entered network");
                        ProgressSyncJobService.schedule(svc); // sets reschedule=true while running
                        release7f.countDown();
                        waitUntil(() -> svc.finishedTags.contains(106) && scheduler.scheduleCount == countBefore7f + 1
                                && !runningF.getBoolean(null) && !rescheduleF.getBoolean(null),
                                "reschedule after jobFinished Error");
                        if (scheduler.sawLockInSchedule) throw new AssertionError("schedule() ran while holding LOCK after Error");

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
            ["ProgressSyncJobService.java"],
            stubs,
            "com.supertws.dubokutv.JobReviewHarness",
        )

    def test_family_clock_api22_boot_id_and_boot_epoch_in_jvm(self):
        stubs = dict(COMMON_JSON_STUBS)
        stubs.update({
            "android/content/ContentResolver.java": "package android.content; public class ContentResolver {}",
            "android/content/Context.java": """
                package android.content;
                public class Context {
                    public static final int MODE_PRIVATE = 0;
                    public final SharedPreferences prefs = new SharedPreferences();
                    public Context getApplicationContext() { return this; }
                    public SharedPreferences getSharedPreferences(String name, int mode) { return prefs; }
                    public ContentResolver getContentResolver() { return new ContentResolver(); }
                }
            """,
            "android/content/SharedPreferences.java": """
                package android.content;
                import java.util.*;
                public class SharedPreferences {
                    private final Map<String, Object> data = new HashMap<>();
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
            "android/os/Build.java": "package android.os; public class Build { public static class VERSION { public static int SDK_INT = 22; } }",
            "android/os/SystemClock.java": "package android.os; public class SystemClock { public static volatile long now = 100_000L; public static long elapsedRealtime() { return now; } }",
            "android/provider/Settings.java": "package android.provider; import android.content.ContentResolver; public class Settings { public static class Global { public static final String BOOT_COUNT = \"boot_count\"; public static int getInt(ContentResolver cr, String k, int d) { return d; } } }",
            "com/supertws/dubokutv/FamilyIdentity.java": "package com.supertws.dubokutv; import android.content.Context; import java.util.*; public final class FamilyIdentity { public static FamilyIdentity get(Context c) { return new FamilyIdentity(); } public static boolean validId(String v) { return true; } public Set<String> peers() { return Collections.emptySet(); } public String deviceId() { return \"dev\"; } }",
            "com/supertws/dubokutv/ClockApi22Harness.java": """
                package com.supertws.dubokutv;
                import android.content.Context;
                import android.os.Build;
                import android.os.SystemClock;
                import java.io.File;
                import java.io.FileOutputStream;
                import java.nio.charset.StandardCharsets;

                public final class ClockApi22Harness {
                    public static void main(String[] args) {
                        try {
                        Build.VERSION.SDK_INT = 22;
                        File bootIdFile = File.createTempFile("boot_id_", ".txt");
                        bootIdFile.deleteOnExit();

                        // 1. API 22 reboot detected via /proc/sys/kernel/random/boot_id change even when currentElapsed > floorElapsed and small backward step (15s)
                        try (FileOutputStream fos = new FileOutputStream(bootIdFile)) {
                            fos.write("boot-uuid-after-reboot\\n".getBytes(StandardCharsets.UTF_8));
                        }
                        FamilyClock.sBootIdPath = bootIdFile.getAbsolutePath();
                        FamilyClock.sBootId = null;

                        Context ctx = new Context();
                        long wallNow = System.currentTimeMillis();
                        long staleFloor = wallNow + 15_000L; // only 15s ahead (< MAX_BACKWARD_FLOOR_MS)
                        SystemClock.now = 200_000L; // GREATER than saved floorElapsed (100_000L)!
                        ctx.prefs.edit()
                                .putLong("lastEffective", staleFloor)
                                .putLong("floorElapsed", 100_000L)
                                .putInt("floorBootCount", -1)
                                .putString("floorBootId", "boot-uuid-before-reboot")
                                .putLong("floorBootEpoch", wallNow - 100_000L)
                                .apply();
                        long tAfterReboot = FamilyClock.now(ctx);
                        if (tAfterReboot >= staleFloor - 2_000L) {
                            throw new AssertionError("API 22 boot_id change failed to reset stale floor: " + tAfterReboot + " vs " + staleFloor);
                        }
                        if (!"boot-uuid-after-reboot".equals(ctx.prefs.getString("floorBootId", ""))) {
                            throw new AssertionError("FamilyClock did not persist new floorBootId");
                        }

                        // 2. API 22 same boot_id preserves floor across small backward wall step (15s)
                        Context ctxSame = new Context();
                        wallNow = System.currentTimeMillis();
                        staleFloor = wallNow + 15_000L;
                        SystemClock.now = 200_000L;
                        ctxSame.prefs.edit()
                                .putLong("lastEffective", staleFloor)
                                .putLong("floorElapsed", 100_000L)
                                .putInt("floorBootCount", -1)
                                .putString("floorBootId", "boot-uuid-after-reboot")
                                .putLong("floorBootEpoch", wallNow - 200_000L)
                                .apply();
                        long tSameBoot = FamilyClock.now(ctxSame);
                        if (tSameBoot < staleFloor) {
                            throw new AssertionError("Same boot_id should keep monotonic floor: " + tSameBoot + " vs " + staleFloor);
                        }

                        // 3. API 22 unreadable boot_id (SELinux fallback) detects reboot via bootEpoch shift even when currentElapsed > floorElapsed
                        FamilyClock.sBootIdPath = "/nonexistent/path/boot_id_blocked";
                        FamilyClock.sBootId = null;
                        Context ctxFallback = new Context();
                        wallNow = System.currentTimeMillis();
                        staleFloor = wallNow + 15_000L;
                        SystemClock.now = 150_000L; // > saved 100_000L
                        // Saved bootEpoch was 60s earlier than current bootEpoch (wallNow - 150_000L)
                        long oldBootEpoch = (wallNow - 150_000L) - 60_000L;
                        ctxFallback.prefs.edit()
                                .putLong("lastEffective", staleFloor)
                                .putLong("floorElapsed", 100_000L)
                                .putInt("floorBootCount", -1)
                                .putString("floorBootId", "")
                                .putLong("floorBootEpoch", oldBootEpoch)
                                .apply();
                        long tEpochReboot = FamilyClock.now(ctxFallback);
                        if (tEpochReboot >= staleFloor - 2_000L) {
                            throw new AssertionError("API 22 bootEpoch fallback failed to reset stale floor: " + tEpochReboot + " vs " + staleFloor);
                        }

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
            ["FamilyClock.java", "SyncClockMath.java"],
            stubs,
            "com.supertws.dubokutv.ClockApi22Harness",
        )

    def test_jvm_harness_fails_fast_with_stack_trace_and_timeout_reports_output(self):
        # 1. A failing harness with live non-daemon executor threads must exit 1 immediately with stack trace (no 30s hang)
        fast_fail_stubs = {
            "com/supertws/dubokutv/FastFailHarness.java": """
                package com.supertws.dubokutv;
                import java.util.concurrent.Executors;
                public final class FastFailHarness {
                    public static void main(String[] args) {
                        try {
                            // Keep a live non-daemon thread alive (like CloudSyncClient executors)
                            Executors.newSingleThreadExecutor().execute(() -> {});
                            throw new AssertionError("intentional_fast_fail");
                        } catch (Throwable t) {
                            t.printStackTrace();
                            System.exit(1);
                        }
                    }
                }
            """,
        }
        start = time.monotonic()
        with self.assertRaises(AssertionError) as ctx:
            compile_and_run_jvm(self, [], fast_fail_stubs, "com.supertws.dubokutv.FastFailHarness", timeout=15)
        elapsed = time.monotonic() - start
        msg = str(ctx.exception)
        self.assertLess(elapsed, 5.0, f"Failing harness hung instead of exiting immediately ({elapsed:.2f}s)")
        self.assertNotIn("timed out", msg)
        self.assertIn("java.lang.AssertionError: intentional_fast_fail", msg)
        self.assertIn("FastFailHarness.main", msg)

        # 2. A truly hung harness triggers TimeoutExpired diagnostic including captured stdout/stderr
        hang_stubs = {
            "com/supertws/dubokutv/HangHarness.java": """
                package com.supertws.dubokutv;
                public final class HangHarness {
                    public static void main(String[] args) throws Exception {
                        System.out.println("hang_stdout_marker");
                        System.err.println("hang_stderr_marker");
                        System.out.flush();
                        System.err.flush();
                        Thread.sleep(10_000L);
                    }
                }
            """,
        }
        with self.assertRaises(AssertionError) as timeout_ctx:
            compile_and_run_jvm(self, [], hang_stubs, "com.supertws.dubokutv.HangHarness", timeout=1)
        timeout_msg = str(timeout_ctx.exception)
        self.assertIn("timed out after 1s", timeout_msg)
        self.assertIn("hang_stdout_marker", timeout_msg)
        self.assertIn("hang_stderr_marker", timeout_msg)


if __name__ == "__main__":
    unittest.main()
