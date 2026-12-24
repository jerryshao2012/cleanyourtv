package com.supertws.dubokutv;

import android.content.ComponentName;
import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.Context;
import android.os.SystemClock;
import android.util.Log;

/** Persisted network-constrained cloud retry; dirty state remains the source of truth. */
public final class ProgressSyncJobService extends JobService {
    private static final int JOB_ID = 0x5359;
    private static final Object LOCK = new Object();
    private static volatile boolean running;
    private static volatile boolean reschedule;
    private static long activeGeneration;
    private boolean[] currentRunStopped;

    static void schedule(Context context) {
        if (context == null) return;
        long genBefore;
        synchronized (LOCK) {
            if (running) {
                reschedule = true;
                return;
            }
            genBefore = activeGeneration;
        }
        try {
            JobScheduler scheduler = (JobScheduler) context.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (scheduler == null) return;
            JobInfo request = new JobInfo.Builder(JOB_ID, new ComponentName(context, ProgressSyncJobService.class))
                    .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                    .setPersisted(true)
                    .setMinimumLatency(30_000L)
                    .setBackoffCriteria(30_000L, JobInfo.BACKOFF_POLICY_EXPONENTIAL)
                    .build();
            synchronized (LOCK) {
                if (running) {
                    reschedule = true;
                    return;
                }
                genBefore = activeGeneration;
            }
            if (scheduler.schedule(request) != JobScheduler.RESULT_SUCCESS) Log.w("R2Sync", "Persistent sync job was not scheduled");
            synchronized (LOCK) {
                if (running && activeGeneration != genBefore) {
                    reschedule = true;
                }
            }
        } catch (RuntimeException e) {
            Log.w("R2Sync", "Persistent sync job unavailable: " + e.getClass().getSimpleName());
        }
    }

    private static boolean isRunActive(long generation, boolean[] runStopped) {
        synchronized (LOCK) {
            return !runStopped[0] && running && activeGeneration == generation;
        }
    }

    @Override public boolean onStartJob(final JobParameters params) {
        final boolean[] runStopped = new boolean[1];
        final long generation;
        synchronized (LOCK) {
            if (currentRunStopped != null) currentRunStopped[0] = true;
            currentRunStopped = runStopped;
            generation = ++activeGeneration;
            running = true;
            reschedule = false;
        }
        Log.i("R2Sync", "Persistent sync job started");
        final Context context = getApplicationContext();
        new Thread(() -> {
            boolean retry = false;
            boolean shouldReschedule = false;
            try {
                if (!isRunActive(generation, runStopped)) return;
                CloudSyncClient.onNetworkAvailable(context);
                long deadline = SystemClock.elapsedRealtime() + 8 * 60_000L;
                while (isRunActive(generation, runStopped)
                        && CloudSyncClient.needsPersistentSync(context)
                        && SystemClock.elapsedRealtime() < deadline) SystemClock.sleep(1000L);
                if (!isRunActive(generation, runStopped)) return;
                retry = CloudSyncClient.needsPersistentSync(context);
            } catch (Throwable t) {
                retry = true;
                Log.w("R2Sync", "Persistent sync job failed: " + t.getClass().getSimpleName());
            } finally {
                synchronized (LOCK) {
                    if (!runStopped[0] && running && activeGeneration == generation) {
                        try {
                            jobFinished(params, false);
                        } catch (Throwable t) {
                            Log.w("R2Sync", "Persistent sync job finish failed: " + t.getClass().getSimpleName());
                        } finally {
                            if (reschedule || retry) {
                                reschedule = false;
                                shouldReschedule = true;
                            }
                            running = false;
                        }
                    }
                }
                if (shouldReschedule) schedule(context);
            }
        }, "R2Sync-PersistentJob").start();
        return true;
    }

    @Override public boolean onStopJob(JobParameters params) {
        boolean needsReschedule;
        synchronized (LOCK) {
            if (currentRunStopped != null) currentRunStopped[0] = true;
            activeGeneration++;
            running = false;
            needsReschedule = reschedule;
            reschedule = false;
        }
        if (!needsReschedule) {
            Context context = getApplicationContext();
            needsReschedule = context != null && CloudSyncClient.needsPersistentSync(context);
        }
        Log.i("R2Sync", "Persistent sync job stopped");
        return needsReschedule;
    }
}
