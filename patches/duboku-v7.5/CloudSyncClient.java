package com.supertws.dubokutv;

import android.content.Context;
import android.content.SharedPreferences;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.os.Build;
import android.os.SystemClock;
import android.util.Log;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.security.KeyStore;
import java.security.cert.CertificateException;
import java.security.cert.CertificateFactory;
import java.security.cert.X509Certificate;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;
import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SSLContext;
import javax.net.ssl.TrustManager;
import javax.net.ssl.TrustManagerFactory;
import javax.net.ssl.X509TrustManager;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

/** Native HTTPS transport. Network errors never escape to playback callers. */
public final class CloudSyncClient {
    public static final String BASE_URL = "https://cleantv-r2-sync.jerry-shao.workers.dev";
    private static final String TAG = "R2Sync";
    private static final int MAX_BODY_BYTES = 65_536;
    private static final int MAX_RESPONSE_BYTES = 262_144;
    private static final ScheduledExecutorService QUEUE = Executors.newSingleThreadScheduledExecutor();
    private static final ScheduledExecutorService UPLOAD_QUEUE = Executors.newSingleThreadScheduledExecutor();
    private static final ExecutorService CAPTURE_QUEUE = new ThreadPoolExecutor(
            1, 1, 0L, TimeUnit.MILLISECONDS,
            new LinkedBlockingQueue<Runnable>(8));
    private static final Object MARKER_LOCK = new Object();
    private static final Object LOCK = new Object();
    private static final CloudSyncGate READ_GATE = new CloudSyncGate();
    private static boolean readScheduled;
    private static ScheduledFuture<?> scheduledRead;
    private static ScheduledFuture<?> scheduledPeerRetry;
    private static int readRetryCount;
    private static int peerRetryCount;
    private static long lastReadFinishedAt;
    private static volatile Context appContext;
    private static volatile ProgressSnapshot latest;
    private static volatile ProgressSnapshot retrySnapshot;
    private static volatile boolean draining;
    private static volatile boolean latestImmediate;
    private static volatile int retryCount;
    private static volatile long lastUploadAt;
    private static volatile long pauseUrgentUntilMs;
    private static long captureVersion;
    // Joined under LOCK, reset on every save and generation change.
    private static long completedVersion = -1L;
    private static long publishedRevision = -1L;
    private static long latestVersion;
    private static long retryVersion;
    private static boolean capturePending;
    private static boolean captureWorkerScheduled;
    private static boolean captureImmediate;
    private static Runnable drainRunnable;
    private static ScheduledFuture<?> scheduledDrain;
    private static boolean scheduledRetryBackoff;
    private static long drainGeneration;
    private static volatile long cloudGeneration;
    private static volatile String registeredFamilyKey;

    private CloudSyncClient() { }

    public static void initialize(Context context) {
        if (context != null) appContext = context.getApplicationContext();
    }

    public static void cancelPendingCloudSync() {
        synchronized (LOCK) {
            cloudGeneration++;
            drainGeneration++;
            registeredFamilyKey = null;
            if (scheduledDrain != null) scheduledDrain.cancel(false);
            if (scheduledRead != null) scheduledRead.cancel(false);
            if (scheduledPeerRetry != null) scheduledPeerRetry.cancel(false);
            scheduledDrain = null;
            scheduledRead = null;
            scheduledPeerRetry = null;
            readScheduled = false;
            latest = null;
            latestVersion = 0L;
            retrySnapshot = null;
            retryVersion = 0L;
            latestImmediate = false;
            draining = false;
            drainRunnable = null;
            scheduledRetryBackoff = false;
            retryCount = 0;
            readRetryCount = 0;
            peerRetryCount = 0;
            capturePending = false;
            captureImmediate = false;
            captureVersion = 0L;
            completedVersion = publishedRevision = -1L;
            READ_GATE.requestRead();
            READ_GATE.completeRead(READ_GATE.beginRead(), true);
        }
    }

    private static boolean cloudSyncEnabled() {
        Context context = appContext;
        return context != null && FamilyIdentity.get(context).isCloudSyncEnabled();
    }

    private static void requireCloudSyncEnabled() {
        if (!cloudSyncEnabled()) throw new IllegalStateException("cloud_sync_disabled");
    }

    /** Queue a committed DB snapshot without doing SQLite work on the caller thread. */
    public static void onCommittedSave() {
        onCommittedSave(false);
    }

    private static void markDirtyLocked() {
        captureVersion++;
        completedVersion = publishedRevision = -1L;
    }

    private static long persistDirtyMarker(final Context context) {
        if (context == null) return -1L;
        try {
            SharedPreferences prefs = context.getApplicationContext()
                    .getSharedPreferences("r2_sync_identity", Context.MODE_PRIVATE);
            synchronized (MARKER_LOCK) {
                long revision = prefs.getLong("cloudDirtyRevision", 0L) + 1L;
                // apply() updates memory immediately and queues disk I/O asynchronously.
                // Callers invoke this only after releasing LOCK; a failed preference
                // write cannot abort the Room save and the post-save callback retries.
                prefs.edit().putLong("cloudDirtyRevision", revision)
                        .putBoolean("cloudDirty", true).apply();
                return revision;
            }
        } catch (RuntimeException e) {
            Log.w(TAG, "Dirty marker persistence deferred: " + e.getClass().getSimpleName());
            return -1L;
        }
    }

    public static void markCloudDirty(Context context) {
        long revision = markCloudDirtyRevision(context);
        if (revision >= 0L) {
            synchronized (MARKER_LOCK) {
                SharedPreferences prefs = context.getSharedPreferences("r2_sync_identity", Context.MODE_PRIVATE);
                prefs.edit().putLong("cloudRequiredRevision",
                        Math.max(revision, prefs.getLong("cloudRequiredRevision", 0L))).apply();
            }
        }
    }

    static long markCloudDirtyRevision(Context context) {
        initialize(context);
        boolean shouldSchedule = false;
        synchronized (LOCK) {
            if (cloudSyncEnabled()) {
                markDirtyLocked();
                shouldSchedule = true;
            }
        }
        if (!shouldSchedule) return -1L;
        long revision = persistDirtyMarker(context);
        ProgressSyncJobService.schedule(context);
        return revision;
    }

    static void acknowledgeDirtyRevision(Context context, long acknowledgedRevision) {
        acknowledgeDirtyRevision(context, acknowledgedRevision, false);
    }

    private static void acknowledgeDirtyRevision(Context context, long acknowledgedRevision, boolean cloudSuccess) {
        if (acknowledgedRevision < 0L) return;
        SharedPreferences prefs = context.getSharedPreferences("r2_sync_identity", Context.MODE_PRIVATE);
        synchronized (MARKER_LOCK) {
            long required = prefs.getLong("cloudRequiredRevision", 0L);
            if (cloudSuccess && required > 0L && required <= acknowledgedRevision)
                prefs.edit().putLong("cloudRequiredRevision", 0L).apply();
            if (prefs.getLong("cloudRequiredRevision", 0L) > 0L) return;
            if (acknowledgedRevision != prefs.getLong("cloudDirtyRevision", 0L)
                    || !prefs.getBoolean("cloudDirty", false)) return;
            prefs.edit().putBoolean("cloudDirty", false).apply();
            if (prefs.getLong("cloudDirtyRevision", 0L) == acknowledgedRevision) return;
            // A synchronous preference listener can re-enter the marker writer.
            prefs.edit().putBoolean("cloudDirty", true).apply();
        }
        ProgressSyncJobService.schedule(context);
    }

    public static void onNetworkAvailable(Context context) {
        initialize(context);
        if (cloudSyncEnabled() && dirtyPrefs().getBoolean("cloudDirty", false)) fetchKnownPeers(context);
    }

    public static boolean needsPersistentSync(Context context) {
        initialize(context);
        return cloudSyncEnabled() && dirtyPrefs().getBoolean("cloudDirty", false)
                && !dirtyPrefs().getBoolean("cloudAuthRejected", false);
    }

    /** Treat completing final saves during the pause window as urgent. */
    public static void markPauseUrgent() {
        pauseUrgentUntilMs = SystemClock.elapsedRealtime() + 10_000L;
    }

    /** Queue the last committed snapshot at app pause, then treat a completing final save as urgent. */
    public static void onActivityPause() {
        markPauseUrgent();
        onCommittedSave(true);
    }

    private static void retainDirty(long generation) {
        synchronized (MARKER_LOCK) {
            if (generation == cloudGeneration && cloudSyncEnabled())
                dirtyPrefs().edit().putBoolean("cloudDirty", true).apply();
        }
    }

    private static void reconcile(long generation, long version) {
        long revision;
        synchronized (LOCK) {
            if (generation != cloudGeneration || version != captureVersion || completedVersion != version
                    || publishedRevision < 0 || capturePending || latest != null || retrySnapshot != null
                    || !READ_GATE.mayUpload() || !cloudSyncEnabled()) return;
            revision = publishedRevision;
        }
        acknowledgeDirtyRevision(appContext, revision, true);
    }

    public static void onCommittedSave(boolean immediate) {
        Context context = appContext;
        if (context == null) context = LanSyncManager.getAppContext();
        if (context == null) return;
        initialize(context);
        if (!FamilyIdentity.get(context).isCloudSyncEnabled()) return;
        long saveGeneration, saveVersion;
        synchronized (LOCK) {
            if (!cloudSyncEnabled()) return;
            markDirtyLocked();
            saveGeneration = cloudGeneration;
            saveVersion = captureVersion;
            captureImmediate |= immediate || SystemClock.elapsedRealtime() < pauseUrgentUntilMs;
            capturePending = true;
            if (!captureWorkerScheduled) {
                try {
                    CAPTURE_QUEUE.execute(new Runnable() {
                        @Override public void run() {
                            try {
                                while (true) {
                                    long generation;
                                    long version;
                                    boolean urgent;
                                    Context captureContext;
                                    synchronized (LOCK) {
                                        if (!capturePending) {
                                            captureWorkerScheduled = false;
                                            return;
                                        }
                                        generation = cloudGeneration;
                                        version = captureVersion;
                                        urgent = captureImmediate;
                                        captureImmediate = false;
                                        captureContext = appContext;
                                    }
                                    if (captureContext != null) {
                                        captureCommittedSnapshot(captureContext, urgent, generation, version);
                                    }
                                    synchronized (LOCK) {
                                        if (generation == cloudGeneration && captureVersion == version)
                                            capturePending = false;
                                    }
                                    reconcile(generation, version);
                                    synchronized (LOCK) {
                                        if (!capturePending) {
                                            captureWorkerScheduled = false;
                                            return;
                                        }
                                    }
                                }
                            } catch (Throwable t) {
                                synchronized (LOCK) {
                                    captureWorkerScheduled = false;
                                    capturePending = false;
                                }
                                if (t instanceof Error) throw (Error) t;
                                Log.w(TAG, "Capture worker failed: " + t.getClass().getSimpleName());
                            }
                        }
                    });
                    captureWorkerScheduled = true;
                } catch (RuntimeException e) {
                    capturePending = false;
                    Log.w(TAG, "Capture submission deferred: " + e.getClass().getSimpleName());
                }
            }
        }
        // Serialize marker writers, but never do preference I/O under LOCK.
        synchronized (MARKER_LOCK) {
            synchronized (LOCK) {
                if (saveGeneration != cloudGeneration) return;
            }
            long revision = persistDirtyMarker(context);
            if (revision >= 0L) context.getSharedPreferences("r2_sync_identity", Context.MODE_PRIVATE)
                    .edit().putLong("cloudRequiredRevision", revision).apply();
            synchronized (LOCK) {
                if (saveGeneration == cloudGeneration && saveVersion == captureVersion)
                    publishedRevision = revision;
            }
        }
        reconcile(saveGeneration, saveVersion);
        ProgressSyncJobService.schedule(context);
    }

    private static void captureCommittedSnapshot(Context context, boolean immediate, long expectedGeneration, long capturedVersion) {
        if (expectedGeneration != cloudGeneration || !cloudSyncEnabled()) return;
        SQLiteDatabase db = null; Cursor cursor = null;
        try {
            FamilyIdentity identity = FamilyIdentity.get(context); identity.ensure();
            String familyId = identity.familyId();
            String deviceId = identity.deviceId();
            if (expectedGeneration != cloudGeneration || !cloudSyncEnabled()) return;
            org.json.JSONArray records = new org.json.JSONArray();
            SyncVersionSqlStore.migrateLegacy(context);
            // CloudSnapshotMerger commits records and HLC metadata while holding this
            // same monitor. Read both under it, and close the cursor before release.
            synchronized (LanSyncManager.class) {
                db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
                db.beginTransaction();
                try {
                    cursor = db.rawQuery("SELECT id,name,episode,progressInMillis,durationInMillis,createdAt,modifiedAt,videoPageUrl,detailPageUrl,posterUrl FROM records ORDER BY modifiedAt DESC LIMIT 20", null);
                    while (cursor.moveToNext()) {
                        String id = boundedText(cursor.getString(0));
                        String name = boundedText(cursor.getString(1));
                        if (id.isEmpty() || name.isEmpty()) continue;
                        JSONObject row = new JSONObject();
                        row.put("id", id); row.put("name", name); row.put("episode", boundedText(cursor.getString(2)));
                        row.put("progressInMillis", cursor.getLong(3)); row.put("durationInMillis", cursor.getLong(4));
                        row.put("createdAt", cursor.getLong(5)); row.put("modifiedAt", cursor.getLong(6));
                        row.put("clockVersion", SyncVersionStore.toJson(SyncVersionSqlStore.get(db, name,
                                cursor.getString(8), cursor.getLong(6), deviceId)));
                        row.put("videoPageUrl", ProgressSnapshot.normalizeUrl(cursor.getString(7)));
                        row.put("detailPageUrl", ProgressSnapshot.normalizeUrl(cursor.getString(8)));
                        row.put("posterUrl", ProgressSnapshot.normalizeUrl(cursor.getString(9)));
                        records.put(row);
                    }
                    cursor.close(); cursor = null;
                    db.setTransactionSuccessful();
                } finally { db.endTransaction(); }
                db.close(); db = null;
            }
            if (expectedGeneration != cloudGeneration || !cloudSyncEnabled()) return;
            boolean pauseUrgent = SystemClock.elapsedRealtime() < pauseUrgentUntilMs;
            enqueueUploadForGeneration(context, new ProgressSnapshot(familyId, deviceId, FamilyClock.now(context), records),
                    immediate || pauseUrgent, expectedGeneration, capturedVersion);
        } catch (Exception e) { Log.w(TAG, "Committed snapshot unavailable: " + e.getClass().getSimpleName()); }
        finally { if (cursor != null) cursor.close(); if (db != null) db.close(); }
    }

    private static String boundedText(String value) {
        if (value == null) return "";
        if (value.length() <= 512) return value;
        int end = 512;
        if (Character.isHighSurrogate(value.charAt(end - 1))) end--;
        return value.substring(0, end);
    }

    /** Coalesces progress updates while preserving serial PUTs. Event saves bypass the window. */
    public static void enqueueUpload(Context context, ProgressSnapshot snapshot, boolean immediate) {
        enqueueUploadForGeneration(context, snapshot, immediate, -1L, -1L);
    }

    private static void enqueueUploadForGeneration(Context context, ProgressSnapshot snapshot, boolean immediate,
                                                   long expectedGeneration, long capturedVersion) {
        initialize(context);
        Context effectiveContext = appContext;
        if (effectiveContext != null) {
            FamilyIdentity identity = FamilyIdentity.get(effectiveContext);
            if (!identity.isCloudSyncEnabled()) return;
            if (snapshot == null || !identity.familyId().equals(snapshot.familyId)) return;
        } else if (snapshot == null) {
            return;
        }
        long directRevision = capturedVersion < 0 ? dirtyPrefs().getLong("cloudDirtyRevision", 0L) : -1L;
        synchronized (LOCK) {
            if (capturedVersion < 0 && !capturePending) publishedRevision = directRevision;
            if (expectedGeneration >= 0L && expectedGeneration != cloudGeneration) return;
            final long generation = cloudGeneration;
            latest = snapshot;
            latestVersion = capturedVersion >= 0L ? capturedVersion : captureVersion;
            latestImmediate |= immediate;
            if (draining) {
                if (shouldPreemptDrain(immediate, scheduledRetryBackoff)
                        && scheduledDrain != null && scheduledDrain.cancel(false)) {
                    scheduledDrain = null;
                    scheduleDrainLocked(0L, false);
                }
                return;
            }
            draining = true;
            final long myDrainGeneration = ++drainGeneration;
            drainRunnable = new Runnable() {
                @Override public void run() {
                    synchronized (LOCK) {
                        if (generation != cloudGeneration || myDrainGeneration != drainGeneration || !cloudSyncEnabled()) return;
                        scheduledDrain = null;
                        scheduledRetryBackoff = false;
                    }
                    long deferMs = 0;
                    try {
                        while (true) {
                            if (generation != cloudGeneration || !cloudSyncEnabled() || !READ_GATE.mayUpload()) break;
                            ProgressSnapshot current;
                            boolean urgent;
                            long sentVersion;
                            synchronized (LOCK) {
                                if (myDrainGeneration != drainGeneration) break;
                                boolean retrying = retrySnapshot != null;
                                current = retrying ? retrySnapshot : latest;
                                sentVersion = retrying ? retryVersion : latestVersion;
                                if (retrying) {
                                    retrySnapshot = null;
                                    retryVersion = 0L;
                                } else {
                                    latest = null;
                                    latestVersion = 0L;
                                }
                                urgent = latestImmediate;
                                if (!retrying || latest == null) latestImmediate = false;
                            }
                            if (current == null) break;
                            FamilyIdentity identity = FamilyIdentity.get(appContext);
                            String currentFamilyId = identity.familyId();
                            if (!currentFamilyId.equals(current.familyId)) {
                                Log.i(TAG, "Discarding stale-family queued cloud snapshot");
                                continue;
                            }
                            long wait = 30_000L - (SystemClock.elapsedRealtime() - lastUploadAt);
                            if (!urgent && wait > 0) {
                                boolean urgentArrived;
                                synchronized (LOCK) {
                                    if (myDrainGeneration != drainGeneration) break;
                                    urgentArrived = latestImmediate;
                                    if (urgentArrived) {
                                        if (latest != null) {
                                            current = latest;
                                            sentVersion = latestVersion;
                                            latest = null;
                                            latestVersion = 0L;
                                        }
                                        latestImmediate = false;
                                    } else if (retrySnapshot == null && latest == null) {
                                        latest = current;
                                        latestVersion = sentVersion;
                                    }
                                }
                                if (!urgentArrived) {
                                    deferMs = wait;
                                    break;
                                }
                                urgent = true;
                                currentFamilyId = identity.familyId();
                                if (!currentFamilyId.equals(current.familyId)) {
                                    Log.i(TAG, "Discarding stale-family queued cloud snapshot");
                                    continue;
                                }
                            }
                            if (generation != cloudGeneration || !cloudSyncEnabled()) break;
                            String secret = identity.familySecret();
                            if (generation != cloudGeneration || !cloudSyncEnabled()
                                    || !currentFamilyId.equals(identity.familyId())) {
                                break;
                            }
                            boolean registered = registerFamily(current.familyId, secret);
                            if (generation != cloudGeneration || !cloudSyncEnabled()
                                    || !currentFamilyId.equals(identity.familyId())) break;
                            if (!registered) {
                                boolean shouldRetry = false;
                                synchronized (LOCK) {
                                    if (generation != cloudGeneration || myDrainGeneration != drainGeneration || !cloudSyncEnabled()) break;
                                    if (!dirtyPrefs().getBoolean("cloudAuthRejected", false)) {
                                        retrySnapshot = current;
                                        retryVersion = sentVersion;
                                        shouldRetry = true;
                                    }
                                }
                                retainDirty(generation);
                                if (shouldRetry) deferMs = nextBackoff();
                                break;
                            }
                            if (generation != cloudGeneration || !cloudSyncEnabled() || !READ_GATE.mayUpload()) {
                                synchronized (LOCK) {
                                    if (generation == cloudGeneration && myDrainGeneration == drainGeneration && latest == null) {
                                        latest = current;
                                        latestVersion = sentVersion;
                                    }
                                }
                                break;
                            }
                            int status = putStatus(current, secret);
                            if (status == 204) {
                                if (generation != cloudGeneration || !cloudSyncEnabled()) break;
                                Log.i(TAG, "Cloud upload succeeded");
                                retryCount = 0;
                                lastUploadAt = SystemClock.elapsedRealtime();
                                synchronized (LOCK) {
                                    if (generation == cloudGeneration && myDrainGeneration == drainGeneration
                                            && cloudSyncEnabled()
                                            && sentVersion == captureVersion && latest == null && retrySnapshot == null && READ_GATE.mayUpload())
                                        completedVersion = sentVersion;
                                }
                                reconcile(generation, sentVersion);
                            } else if (isPermanentUploadRejection(status)) {
                                if (generation != cloudGeneration || !cloudSyncEnabled()) break;
                                Log.w(TAG, "Cloud upload permanently rejected HTTP " + status + "; dropping snapshot");
                                retryCount = 0;
                                long rejectedRevision = -1L;
                                synchronized (LOCK) {
                                    if (generation != cloudGeneration || myDrainGeneration != drainGeneration || !cloudSyncEnabled()) break;
                                    retrySnapshot = null;
                                    retryVersion = 0L;
                                    if (sentVersion == captureVersion && latest == null && READ_GATE.mayUpload())
                                        rejectedRevision = publishedRevision;
                                }
                                // Rejection may retire ordinary work, never a cloud-required watermark.
                                acknowledgeDirtyRevision(appContext, rejectedRevision);
                            } else {
                                synchronized (LOCK) {
                                    if (generation != cloudGeneration || myDrainGeneration != drainGeneration || !cloudSyncEnabled()) break;
                                    retrySnapshot = current;
                                    retryVersion = sentVersion;
                                }
                                retainDirty(generation);
                                deferMs = nextBackoff();
                                break;
                            }
                        }
                    } catch (Exception e) { Log.w(TAG, "Upload deferred: " + e.getClass().getSimpleName()); }
                    finally {
                        synchronized (LOCK) {
                            if (generation != cloudGeneration || myDrainGeneration != drainGeneration) {
                                // A disable/enable cycle or post-read reset owns the new queue state.
                            } else if (!cloudSyncEnabled()) {
                                latest = null;
                                latestVersion = 0L;
                                retrySnapshot = null;
                                retryVersion = 0L;
                                latestImmediate = false;
                                draining = false;
                                drainRunnable = null;
                                scheduledDrain = null;
                            } else if (!READ_GATE.mayUpload()) {
                                draining = false;
                                drainRunnable = null;
                            } else if (retrySnapshot != null) {
                                draining = true;
                                scheduleDrainLocked(deferMs > 0 ? deferMs : nextBackoff(), true);
                            } else if (latest != null) {
                                draining = true;
                                if (READ_GATE.mayUpload()) scheduleDrainLocked(pendingDrainDelay(deferMs, latestImmediate), false);
                                else { draining = false; drainRunnable = null; }
                            } else {
                                draining = false;
                                drainRunnable = null;
                                scheduledDrain = null;
                                scheduledRetryBackoff = false;
                            }
                        }
                    }
                }
            };
            scheduleDrainLocked(0L, false);
        }
    }

    /** Must be called with LOCK held; it preserves one active drain runnable and one serial PUT lane. */
    private static void scheduleDrainLocked(long delayMs, boolean retryBackoff) {
        if (drainRunnable == null) return;
        scheduledRetryBackoff = retryBackoff;
        if (delayMs > 0) scheduledDrain = UPLOAD_QUEUE.schedule(drainRunnable, delayMs, TimeUnit.MILLISECONDS);
        else {
            scheduledDrain = null;
            scheduledRetryBackoff = false;
            UPLOAD_QUEUE.execute(drainRunnable);
        }
    }

    static long pendingDrainDelay(long deferMs, boolean immediate) {
        return immediate ? 0L : deferMs;
    }

    static boolean shouldPreemptDrain(boolean immediate, boolean retryBackoff) {
        return immediate && !retryBackoff;
    }

    private static long nextBackoff() {
        long[] delays = {60_000L, 120_000L, 300_000L, 900_000L};
        return delays[Math.min(retryCount++, delays.length - 1)];
    }

    /** Fetches each known peer once per resume; callers merge returned snapshots locally. */
    public static void fetchKnownPeers(Context context) {
        fetchKnownPeers(context, "peer");
    }
    public static void fetchOnStartup(Context context) {
        // Re-scan the durable Room rows on every startup. This recovers local
        // progress even if the process died before apply()'s disk write completed.
        onCommittedSave(true);
        fetchKnownPeers(context, "startup");
    }
    public static void fetchOnResume(Context context) { fetchKnownPeers(context, "resume"); }
    public static void fetchOnHistory(Context context) { fetchKnownPeers(context, "history"); }

    static boolean isPermanentUploadRejection(int statusCode) {
        return statusCode >= 400 && statusCode < 500
                && statusCode != 401 && statusCode != 403 && statusCode != 404
                && statusCode != 408 && statusCode != 429;
    }

    private static final class PeerRetryRunnable implements Runnable {
        private final Set<String> peersToRetry;
        private final long requestGeneration;

        PeerRetryRunnable(Set<String> peersToRetry, long requestGeneration) {
            this.peersToRetry = peersToRetry;
            this.requestGeneration = requestGeneration;
        }

        @Override public void run() {
            Set<String> stillFailed = new LinkedHashSet<>();
            boolean aborted = false;
            try {
                if (requestGeneration != cloudGeneration || !cloudSyncEnabled()) { aborted = true; return; }
                synchronized (LOCK) { scheduledPeerRetry = null; }
                FamilyIdentity identity = FamilyIdentity.get(appContext);
                identity.ensure();
                String familyId = identity.familyId();
                String secret = identity.familySecret();
                if (requestGeneration != cloudGeneration || !cloudSyncEnabled()
                        || !familyId.equals(identity.familyId())) { aborted = true; return; }
                boolean registered = registerFamily(familyId, secret);
                Set<String> currentPeers = identity.peers();
                if (!registered) {
                    for (String peer : peersToRetry) if (currentPeers.contains(peer)) stillFailed.add(peer);
                } else {
                    for (String peer : peersToRetry) {
                        if (requestGeneration != cloudGeneration || !cloudSyncEnabled()) { aborted = true; return; }
                        if (!currentPeers.contains(peer)) continue;
                        try {
                            JSONObject response = get(familyId, peer, secret);
                            if (requestGeneration == cloudGeneration && cloudSyncEnabled()
                                    && familyId.equals(response.optString("familyId"))
                                    && peer.equals(response.optString("deviceId"))
                                    && ProgressSnapshot.valid(response)) {
                                LanSyncManager.mergeCloudSnapshot(response, peer);
                            } else {
                                stillFailed.add(peer);
                            }
                        } catch (Exception e) {
                            stillFailed.add(peer);
                            Log.w(TAG, "Deferred peer retry failed: " + e.getClass().getSimpleName());
                        }
                    }
                }
            } catch (RuntimeException e) {
                stillFailed.addAll(peersToRetry);
                Log.w(TAG, "Peer retry deferred: " + e.getClass().getSimpleName());
            } finally {
                synchronized (LOCK) {
                    if (requestGeneration != cloudGeneration || aborted || !cloudSyncEnabled()) {
                        // Stale generation or sync disabled.
                    } else if (stillFailed.isEmpty()) {
                        scheduledPeerRetry = null;
                        peerRetryCount = 0;
                    } else {
                        scheduleFailedPeerRetryLocked(stillFailed, requestGeneration);
                    }
                }
            }
        }
    }

    private static void scheduleFailedPeerRetryLocked(Set<String> failedPeers, long requestGeneration) {
        if (scheduledPeerRetry != null) scheduledPeerRetry.cancel(false);
        long[] delays = {60_000L, 120_000L, 300_000L, 900_000L};
        long retryDelay = delays[Math.min(peerRetryCount++, delays.length - 1)];
        scheduledPeerRetry = QUEUE.schedule(new PeerRetryRunnable(new LinkedHashSet<>(failedPeers), requestGeneration),
                retryDelay, TimeUnit.MILLISECONDS);
    }

    private static void fetchKnownPeers(Context context, String reason) {
        initialize(context);
        if (context != null && !FamilyIdentity.get(context).isCloudSyncEnabled()) return;
        Log.i(TAG, "Cloud read requested: " + reason);
        final long delay;
        final long requestGeneration;
        synchronized (LOCK) {
            if (readScheduled) return;
            READ_GATE.requestRead();
            readScheduled = true;
            requestGeneration = cloudGeneration;
            long throttle = lastReadFinishedAt == 0 ? 0 : Math.max(0, 2000L - (SystemClock.elapsedRealtime() - lastReadFinishedAt));
            delay = Math.max(throttle, "startup".equals(reason) ? 2000L : 0L);
            scheduledRead = QUEUE.schedule(new Runnable() {
                @Override public void run() {
                    final long gateGeneration = READ_GATE.beginRead();
                    boolean aborted = false;
                    boolean readPassCompleted = false;
                    Set<String> failedPeers = new LinkedHashSet<>();
                    try {
                        if (requestGeneration != cloudGeneration || !cloudSyncEnabled()) { aborted = true; return; }
                        synchronized (LOCK) { scheduledRead = null; }
                        final FamilyIdentity identity = FamilyIdentity.get(appContext); identity.ensure();
                        String familyId = identity.familyId();
                        String secret = identity.familySecret();
                        if (requestGeneration != cloudGeneration || !cloudSyncEnabled()
                                || !familyId.equals(identity.familyId())) { aborted = true; return; }
                        boolean registered = registerFamily(familyId, secret);
                        boolean changed = false;
                        int count = 0;
                        Set<String> peers = identity.peers();
                        if (registered) for (String peer : peers) {
                            if (requestGeneration != cloudGeneration || !cloudSyncEnabled()) { aborted = true; return; }
                            count++;
                            try {
                                JSONObject response = get(familyId, peer, secret);
                                if (requestGeneration == cloudGeneration && cloudSyncEnabled()
                                        && familyId.equals(response.optString("familyId"))
                                        && peer.equals(response.optString("deviceId"))
                                        && ProgressSnapshot.valid(response)) {
                                    changed |= LanSyncManager.mergeCloudSnapshot(response, peer);
                                } else { failedPeers.add(peer); }
                            }
                            catch (Exception e) { failedPeers.add(peer); Log.w(TAG, "Peer read failed: " + e.getClass().getSimpleName()); }
                        }
                        if (requestGeneration != cloudGeneration || !cloudSyncEnabled()) { aborted = true; return; }
                        readPassCompleted = registered;
                        Log.i(TAG, "Cloud read result peers=" + peers.size() + " attempted=" + count + " failed=" + failedPeers.size() + " merged=" + changed + " success=" + (registered && failedPeers.isEmpty()));
                    } catch (RuntimeException e) {
                        Log.w(TAG, "Cloud read deferred: " + e.getClass().getSimpleName());
                    } finally {
                        synchronized (LOCK) {
                            if (requestGeneration != cloudGeneration) {
                                // A newer disable/enable generation owns queue state.
                            } else if (aborted || !cloudSyncEnabled()) {
                                READ_GATE.completeRead(gateGeneration, true);
                                readScheduled = false;
                                scheduledRead = null;
                            } else {
                                READ_GATE.completeRead(gateGeneration, readPassCompleted);
                                lastReadFinishedAt = SystemClock.elapsedRealtime();
                                if (readPassCompleted && READ_GATE.mayUpload()) {
                                    readScheduled = false;
                                    scheduledRead = null;
                                    readRetryCount = 0;
                                    if (failedPeers.isEmpty()) {
                                        if (scheduledPeerRetry != null) scheduledPeerRetry.cancel(false);
                                        scheduledPeerRetry = null;
                                        peerRetryCount = 0;
                                    } else {
                                        scheduleFailedPeerRetryLocked(failedPeers, requestGeneration);
                                    }
                                    latest = null;
                                    latestVersion = 0L;
                                    retrySnapshot = null;
                                    retryVersion = 0L;
                                    drainGeneration++;
                                    if (scheduledDrain != null) scheduledDrain.cancel(false);
                                    scheduledDrain = null;
                                    draining = false;
                                    drainRunnable = null;
                                    if (dirtyPrefs().getBoolean("cloudDirty", false)) onCommittedSave(true);
                                } else {
                                    readScheduled = false;
                                    scheduledRead = null;
                                    long[] delays = {60_000L, 120_000L, 300_000L, 900_000L};
                                    long retryDelay = readPassCompleted || !READ_GATE.isCurrent(gateGeneration) ? 0L : delays[Math.min(readRetryCount++, delays.length - 1)];
                                    scheduledRead = QUEUE.schedule(this, retryDelay, TimeUnit.MILLISECONDS);
                                    readScheduled = true;
                                }
                            }
                        }
                    }
                }
            }, delay, TimeUnit.MILLISECONDS);
        }
    }

    static SharedPreferences dirtyPrefs() {
        return appContext.getSharedPreferences("r2_sync_identity", Context.MODE_PRIVATE);
    }

    public static boolean registerFamily(String familyId, String secret) {
        if (!cloudSyncEnabled()) return false;
        if (dirtyPrefs().getBoolean("cloudAuthRejected", false)) return false;
        String key = familyId + "\0" + secret;
        if (key.equals(registeredFamilyKey)) return true;
        try {
            JSONObject body = new JSONObject().put("familyId", familyId).put("familySecret", secret);
            int code = request("POST", "/v1/families", null, body.toString());
            if (code == 200 || code == 201) {
                registeredFamilyKey = key;
                return true;
            }
            if (code == 401 && System.currentTimeMillis() - dirtyPrefs().getLong("familyCreatedAt", 0) >= 60_000L) {
                dirtyPrefs().edit().putBoolean("cloudAuthRejected", true).apply();
            }
            Log.w(TAG, "Family registration HTTP " + code);
            return false;
        } catch (Exception e) {
            Log.w(TAG, "Family registration deferred: " + e.getClass().getSimpleName());
            return false;
        }
    }

    public static void registerFamilyForAuth(String familyId, String secret) throws Exception {
        JSONObject body = new JSONObject().put("familyId", familyId).put("familySecret", secret);
        String key = familyId + "\0" + secret;
        int code;
        try {
            code = request("POST", "/v1/families", null, body.toString());
            if (code == 200 || code == 201) {
                registeredFamilyKey = key;
                return;
            }
            if (code == 401 && System.currentTimeMillis() - dirtyPrefs().getLong("familyCreatedAt", 0) < 60_000L) {
                for (long delay : new long[]{1000, 2000, 5000, 10000}) {
                    SystemClock.sleep(delay);
                    code = request("POST", "/v1/families", null, body.toString());
                    if (code == 200 || code == 201) {
                        registeredFamilyKey = key;
                        return;
                    }
                }
            }
        } catch (Exception e) {
            throw new IllegalStateException("family_registration_network_" + networkErrorName(e));
        }
        if (code == 401) dirtyPrefs().edit().putBoolean("cloudAuthRejected", true).apply();
        throw new IllegalStateException("family_registration_http_" + code);
    }

    public static String createJoinCode() throws Exception {
        requireCloudSyncEnabled();
        FamilyIdentity identity = FamilyIdentity.get(appContext);
        if (!registerFamily(identity.familyId(), identity.familySecret())) throw new IllegalStateException("family_unavailable");
        requireCloudSyncEnabled();
        JSONObject result = postJson("/v1/families/" + enc(identity.familyId()) + "/join-code", identity.familySecret(), new JSONObject());
        requireCloudSyncEnabled();
        String code = result.optString("joinCode", "");
        if (code.isEmpty()) throw new IllegalStateException("join_code_unavailable");
        return code;
    }

    public static JSONObject redeemJoinCode(String code) throws Exception {
        requireCloudSyncEnabled();
        JSONObject result = postJson("/v1/families/join", null, new JSONObject().put("joinCode", code));
        requireCloudSyncEnabled();
        return result;
    }

    public static JSONObject mergeFamilies(String targetFamilyId, String targetSecret, String action,
                                             org.json.JSONArray sourceCodes, boolean confirmed) throws Exception {
        requireCloudSyncEnabled();
        JSONObject body = new JSONObject().put("action", action).put("sourceCodes", sourceCodes);
        if ("cleanup".equals(action)) body.put("confirmed", confirmed);
        JSONObject result = postJson("/v1/families/" + enc(targetFamilyId) + "/merge", targetSecret, body);
        requireCloudSyncEnabled();
        return result;
    }

    private static JSONObject postJson(String path, String secret, JSONObject body) throws Exception {
        requireCloudSyncEnabled();
        RequestResult result = requestDetailed("POST", path, secret, body.toString());
        if (result.code < 200 || result.code >= 300) {
            String error = safeWorkerErrorBody(result.errorBody);
            throw new IllegalStateException(new JSONObject(error).optString("error", "request_failed"));
        }
        return new JSONObject(result.errorBody);
    }

    public static JSONObject get(String familyId, String deviceId, String secret) throws Exception {
        requireCloudSyncEnabled();
        int code = 0; HttpURLConnection c = null;
        try {
            c = open("GET", "/v2/sync/" + enc(familyId) + "/" + enc(deviceId), secret);
            code = c.getResponseCode();
            if (code != 200) {
                if (code == 401 || code == 404) registeredFamilyKey = null;
                Log.w(TAG, "Cloud read HTTP " + code);
                throw new IllegalStateException("Cloud read failed");
            }
            JSONObject result = new JSONObject(read(c.getInputStream()));
            requireCloudSyncEnabled();
            return result;
        } finally { if (c != null) c.disconnect(); }
    }

    public static boolean put(ProgressSnapshot snapshot, String secret) {
        if (!cloudSyncEnabled()) return false;
        return putStatus(snapshot, secret) == 204;
    }

    private static int putStatus(ProgressSnapshot snapshot, String secret) {
        if (!cloudSyncEnabled()) return 0;
        try {
            JSONObject body = snapshot.toJson();
            if (!fitPayload(body)) {
                Log.w(TAG, "Snapshot upload HTTP 413 body={\"error\":\"payload_too_large\"}");
                return 413;
            }
            String payload = body.toString();
            RequestResult result = requestDetailed("PUT", "/v2/sync/" + enc(snapshot.familyId) + "/" + enc(snapshot.deviceId), secret, payload);
            if (result.code == 204) return 204;
            if (result.code == 401 || result.code == 404) registeredFamilyKey = null;
            Log.w(TAG, "Snapshot upload HTTP " + result.code + " body=" + safeWorkerErrorBody(result.errorBody));
            return result.code;
        } catch (Exception e) { Log.w(TAG, "Snapshot upload deferred: " + e.getClass().getSimpleName()); }
        return 0;
    }

    /** Remove only links, in least-useful-first order, if needed to fit the Worker body cap. */
    private static boolean fitPayload(JSONObject body) throws Exception {
        if (payloadBytes(body) <= MAX_BODY_BYTES) return true;
        org.json.JSONArray records = body.optJSONArray("records");
        if (records == null) return false;
        String[] fields = {"posterUrl", "detailPageUrl", "videoPageUrl"};
        for (String field : fields) {
            while (payloadBytes(body) > MAX_BODY_BYTES) {
                int longestIndex = -1;
                int longestLength = 0;
                for (int i = 0; i < records.length(); i++) {
                    JSONObject row = records.optJSONObject(i);
                    if (row == null) continue;
                    String value = row.optString(field, "");
                    if (value.length() > longestLength) {
                        longestLength = value.length();
                        longestIndex = i;
                    }
                }
                if (longestIndex < 0) break;
                records.getJSONObject(longestIndex).put(field, "");
            }
        }
        return payloadBytes(body) <= MAX_BODY_BYTES;
    }

    private static int payloadBytes(JSONObject body) throws Exception {
        return body.toString().getBytes("UTF-8").length;
    }

    private static int request(String method, String path, String secret, String body) throws Exception {
        return requestDetailed(method, path, secret, body).code;
    }

    private static final class RequestResult {
        final int code;
        final String errorBody;
        RequestResult(int code, String errorBody) { this.code = code; this.errorBody = errorBody; }
    }

    private static RequestResult requestDetailed(String method, String path, String secret, String body) throws Exception {
        HttpURLConnection c = null;
        long startedWall = System.currentTimeMillis();
        try {
            c = open(method, path, secret);
            if (body != null) {
                c.setDoOutput(true);
                byte[] bytes = body.getBytes("UTF-8");
                OutputStream out = c.getOutputStream(); out.write(bytes); out.close();
            }
            int code = c.getResponseCode();
            InputStream response = code >= 400 ? c.getErrorStream() : c.getInputStream();
            String responseBody = "";
            if (response != null) {
                try { responseBody = read(response); } finally { response.close(); }
            }
            long serverDate = c.getHeaderFieldDate("Date", -1L);
            if (serverDate > 0) {
                FamilyClock.observeServerTime(appContext, serverDate, startedWall, System.currentTimeMillis());
                LanSyncManager.syncLanClock();
            }
            return new RequestResult(code, responseBody);
        } finally { if (c != null) c.disconnect(); }
    }

    private static String safeWorkerErrorBody(String raw) {
        if (raw == null || raw.length() > 256) return "{\"error\":\"unavailable\"}";
        try {
            String code = new JSONObject(raw).optString("error", "");
            if (code.length() >= 1 && code.length() <= 48 && code.matches("[a-z0-9_]+")) {
                return "{\"error\":\"" + code + "\"}";
            }
            return "{\"error\":\"unknown\"}";
        } catch (Exception ignored) { return "{\"error\":\"unknown\"}"; }
    }

    private static HttpURLConnection open(String method, String path, String secret) throws Exception {
        URL url = new URL(BASE_URL + path);
        HttpURLConnection c = (HttpURLConnection) url.openConnection();
        configureTls(c);
        c.setRequestMethod(method); c.setConnectTimeout(4000); c.setReadTimeout(5000);
        c.setRequestProperty("Accept", "application/json");
        if (secret != null) c.setRequestProperty("Authorization", "Bearer " + secret);
        if (method.equals("POST") || method.equals("PUT")) c.setRequestProperty("Content-Type", "application/json; charset=utf-8");
        return c;
    }

    public static void configureTls(HttpURLConnection connection) {
        if (!isMiBox3Api22() || !(connection instanceof HttpsURLConnection)) return;
        try {
            SSLContext context = SSLContext.getInstance("TLSv1.2");
            TrustManager[] trust = "cleantv-r2-sync.jerry-shao.workers.dev".equals(connection.getURL().getHost())
                    ? new TrustManager[]{workerTrustManager()} : null;
            context.init(null, trust, null);
            ((HttpsURLConnection) connection).setSSLSocketFactory(context.getSocketFactory());
        } catch (Exception e) {
            Log.w(TAG, "TLS 1.2 setup unavailable", e);
        }
    }

    private static boolean isMiBox3Api22() {
        if (Build.VERSION.SDK_INT != Build.VERSION_CODES.LOLLIPOP_MR1
                || !("xiaomi".equalsIgnoreCase(Build.MANUFACTURER) || "xiaomi".equalsIgnoreCase(Build.BRAND))) return false;
        String identity = (Build.MODEL + " " + Build.DEVICE + " " + Build.PRODUCT).toLowerCase(Locale.US);
        return identity.contains("mibox3") || identity.contains("mi box 3")
                || identity.contains("mdz-16") || identity.contains("once");
    }

    private static X509TrustManager workerTrustManager() throws Exception {
        TrustManagerFactory platformFactory = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
        platformFactory.init((KeyStore) null);
        X509TrustManager platform = findTrustManager(platformFactory);

        int certificateId = appContext.getResources().getIdentifier("isrg_root_x1", "raw", appContext.getPackageName());
        if (certificateId == 0) throw new IllegalStateException("worker_trust_anchor_missing");
        InputStream input = appContext.getResources().openRawResource(certificateId);
        X509Certificate root;
        try { root = (X509Certificate) CertificateFactory.getInstance("X.509").generateCertificate(input); }
        finally { input.close(); }

        KeyStore extraRoots = KeyStore.getInstance(KeyStore.getDefaultType());
        extraRoots.load(null, null);
        extraRoots.setCertificateEntry("isrg-root-x1", root);
        TrustManagerFactory extraFactory = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
        extraFactory.init(extraRoots);
        X509TrustManager extra = findTrustManager(extraFactory);
        return new X509TrustManager() {
            @Override public void checkClientTrusted(X509Certificate[] chain, String authType) throws CertificateException {
                platform.checkClientTrusted(chain, authType);
            }
            @Override public void checkServerTrusted(X509Certificate[] chain, String authType) throws CertificateException {
                try { platform.checkServerTrusted(chain, authType); }
                catch (CertificateException untrustedByPlatform) { extra.checkServerTrusted(chain, authType); }
            }
            @Override public X509Certificate[] getAcceptedIssuers() { return platform.getAcceptedIssuers(); }
        };
    }

    private static X509TrustManager findTrustManager(TrustManagerFactory factory) throws Exception {
        for (TrustManager manager : factory.getTrustManagers()) {
            if (manager instanceof X509TrustManager) return (X509TrustManager) manager;
        }
        throw new IllegalStateException("x509_trust_manager_unavailable");
    }

    private static String networkErrorName(Throwable error) {
        Throwable root = error;
        while (root.getCause() != null && root.getCause() != root) root = root.getCause();
        return error.getClass().getSimpleName() + (root == error ? "" : "_" + root.getClass().getSimpleName());
    }

    private static String enc(String value) throws Exception { return URLEncoder.encode(value, "UTF-8"); }
    private static String read(InputStream in) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        try {
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) != -1) {
                if (out.size() + n > MAX_RESPONSE_BYTES) {
                    throw new java.io.IOException("response_too_large");
                }
                out.write(buf, 0, n);
            }
            return out.toString("UTF-8");
        } finally {
            in.close();
        }
    }
}
