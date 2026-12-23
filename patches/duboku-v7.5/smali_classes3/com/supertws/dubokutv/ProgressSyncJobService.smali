.class public final Lcom/supertws/dubokutv/ProgressSyncJobService;
.super Landroid/app/job/JobService;
.source "ProgressSyncJobService.java"


# static fields
.field private static final JOB_ID:I = 0x5359

.field private static final LOCK:Ljava/lang/Object;

.field private static activeGeneration:J

.field private static volatile reschedule:Z

.field private static volatile running:Z


# instance fields
.field private currentRunStopped:[Z


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 15
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Landroid/app/job/JobService;-><init>()V

    return-void
.end method

.method private static isRunActive(J[Z)Z
    .locals 4

    .line 45
    sget-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 46
    const/4 v1, 0x0

    :try_start_0
    aget-boolean p2, p2, v1

    if-nez p2, :cond_0

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p2, :cond_0

    sget-wide v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p2, v2, p0

    if-nez p2, :cond_0

    const/4 v1, 0x1

    :cond_0
    monitor-exit v0

    return v1

    .line 47
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0
.end method

.method static schedule(Landroid/content/Context;)V
    .locals 5

    .line 22
    if-nez p0, :cond_0

    return-void

    .line 23
    :cond_0
    sget-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 24
    :try_start_0
    sget-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    const/4 v2, 0x1

    if-eqz v1, :cond_1

    .line 25
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 26
    monitor-exit v0

    return-void

    .line 28
    :cond_1
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 30
    :try_start_1
    const-string v0, "jobscheduler"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/job/JobScheduler;

    .line 31
    if-nez v0, :cond_2

    return-void

    .line 32
    :cond_2
    new-instance v1, Landroid/app/job/JobInfo$Builder;

    new-instance v3, Landroid/content/ComponentName;

    const-class v4, Lcom/supertws/dubokutv/ProgressSyncJobService;

    invoke-direct {v3, p0, v4}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/16 p0, 0x5359

    invoke-direct {v1, p0, v3}, Landroid/app/job/JobInfo$Builder;-><init>(ILandroid/content/ComponentName;)V

    .line 33
    invoke-virtual {v1, v2}, Landroid/app/job/JobInfo$Builder;->setRequiredNetworkType(I)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 34
    invoke-virtual {p0, v2}, Landroid/app/job/JobInfo$Builder;->setPersisted(Z)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 35
    const-wide/16 v3, 0x7530

    invoke-virtual {p0, v3, v4}, Landroid/app/job/JobInfo$Builder;->setMinimumLatency(J)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 36
    invoke-virtual {p0, v3, v4, v2}, Landroid/app/job/JobInfo$Builder;->setBackoffCriteria(JI)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 37
    invoke-virtual {p0}, Landroid/app/job/JobInfo$Builder;->build()Landroid/app/job/JobInfo;

    move-result-object p0

    .line 38
    invoke-virtual {v0, p0}, Landroid/app/job/JobScheduler;->schedule(Landroid/app/job/JobInfo;)I

    move-result p0

    if-eq p0, v2, :cond_3

    const-string p0, "R2Sync"

    const-string v0, "Persistent sync job was not scheduled"

    invoke-static {p0, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_0

    .line 41
    :cond_3
    goto :goto_0

    .line 39
    :catch_0
    move-exception p0

    .line 40
    const-string v0, "R2Sync"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Persistent sync job unavailable: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 42
    :goto_0
    return-void

    .line 28
    :catchall_0
    move-exception p0

    :try_start_2
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p0
.end method


# virtual methods
.method synthetic lambda$onStartJob$0$com-supertws-dubokutv-ProgressSyncJobService(J[ZLandroid/content/Context;Landroid/app/job/JobParameters;)V
    .locals 6

    .line 63
    nop

    .line 65
    const/4 v0, 0x0

    :try_start_0
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_5

    if-nez v1, :cond_1

    .line 88
    nop

    .line 89
    sget-object v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 90
    :try_start_1
    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_0

    sget-wide p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p5, p3, p1

    if-nez p5, :cond_0

    .line 91
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 93
    :cond_0
    monitor-exit v1

    .line 65
    return-void

    .line 93
    :catchall_0
    move-exception p1

    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1

    .line 66
    :cond_1
    :try_start_2
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->onNetworkAvailable(Landroid/content/Context;)V

    .line 67
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    const-wide/32 v3, 0x75300

    add-long/2addr v1, v3

    .line 68
    :goto_0
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v3

    if-eqz v3, :cond_2

    .line 69
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v3

    if-eqz v3, :cond_2

    .line 70
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    cmp-long v5, v3, v1

    if-gez v5, :cond_2

    const-wide/16 v3, 0x3e8

    invoke-static {v3, v4}, Landroid/os/SystemClock;->sleep(J)V

    goto :goto_0

    .line 71
    :cond_2
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    if-nez v1, :cond_4

    .line 88
    nop

    .line 89
    sget-object v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 90
    :try_start_3
    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_3

    sget-wide p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p5, p3, p1

    if-nez p5, :cond_3

    .line 91
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 93
    :cond_3
    monitor-exit v1

    .line 71
    return-void

    .line 93
    :catchall_1
    move-exception p1

    monitor-exit v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    throw p1

    .line 72
    :cond_4
    :try_start_4
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v1

    .line 73
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v2
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_5

    if-nez v2, :cond_6

    .line 88
    nop

    .line 89
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 90
    :try_start_5
    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_5

    sget-wide p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p5, p3, p1

    if-nez p5, :cond_5

    .line 91
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 93
    :cond_5
    monitor-exit v2

    .line 73
    return-void

    .line 93
    :catchall_2
    move-exception p1

    monitor-exit v2
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    throw p1

    .line 74
    :cond_6
    :try_start_6
    invoke-virtual {p0, p5, v0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V

    .line 75
    nop

    .line 76
    sget-object p5, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter p5
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_5

    .line 77
    :try_start_7
    aget-boolean p3, p3, v0

    const/4 v2, 0x1

    if-nez p3, :cond_9

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_9

    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p3, v3, p1

    if-nez p3, :cond_9

    .line 78
    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p3, :cond_8

    if-eqz v1, :cond_7

    goto :goto_1

    :cond_7
    const/4 p3, 0x0

    goto :goto_2

    .line 79
    :cond_8
    :goto_1
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 80
    const/4 p3, 0x1

    .line 82
    :goto_2
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    goto :goto_3

    .line 84
    :cond_9
    const/4 p3, 0x0

    :goto_3
    monitor-exit p5
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 85
    nop

    .line 86
    if-eqz p3, :cond_a

    :try_start_8
    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    goto :goto_4

    .line 88
    :catchall_3
    move-exception p3

    goto :goto_5

    :cond_a
    :goto_4
    nop

    .line 96
    return-void

    .line 84
    :catchall_4
    move-exception p3

    :try_start_9
    monitor-exit p5
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    :try_start_a
    throw p3
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 88
    :catchall_5
    move-exception p3

    const/4 v2, 0x0

    :goto_5
    if-nez v2, :cond_c

    .line 89
    sget-object p4, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter p4

    .line 90
    :try_start_b
    sget-boolean p5, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p5, :cond_b

    sget-wide v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p5, v1, p1

    if-nez p5, :cond_b

    .line 91
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 93
    :cond_b
    monitor-exit p4

    goto :goto_6

    :catchall_6
    move-exception p1

    monitor-exit p4
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_6

    throw p1

    .line 95
    :cond_c
    :goto_6
    throw p3
.end method

.method public onStartJob(Landroid/app/job/JobParameters;)Z
    .locals 11

    .line 51
    const/4 v0, 0x1

    new-array v5, v0, [Z

    .line 53
    sget-object v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 54
    :try_start_0
    iget-object v2, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    const/4 v3, 0x0

    if-eqz v2, :cond_0

    aput-boolean v0, v2, v3

    .line 55
    :cond_0
    iput-object v5, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    .line 56
    sget-wide v6, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    const-wide/16 v8, 0x1

    add-long/2addr v6, v8

    sput-wide v6, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 57
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 58
    sput-boolean v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 59
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 60
    const-string v1, "R2Sync"

    const-string v2, "Persistent sync job started"

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 61
    invoke-virtual {p0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->getApplicationContext()Landroid/content/Context;

    move-result-object v8

    .line 62
    new-instance v9, Ljava/lang/Thread;

    new-instance v10, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;

    move-object v1, v10

    move-object v2, p0

    move-wide v3, v6

    move-object v6, v8

    move-object v7, p1

    invoke-direct/range {v1 .. v7}, Lcom/supertws/dubokutv/ProgressSyncJobService$$ExternalSyntheticLambda0;-><init>(Lcom/supertws/dubokutv/ProgressSyncJobService;J[ZLandroid/content/Context;Landroid/app/job/JobParameters;)V

    const-string p1, "R2Sync-PersistentJob"

    invoke-direct {v9, v10, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 96
    invoke-virtual {v9}, Ljava/lang/Thread;->start()V

    .line 97
    return v0

    .line 59
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method public onStopJob(Landroid/app/job/JobParameters;)Z
    .locals 7

    .line 101
    sget-object p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter p1

    .line 102
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_0

    aput-boolean v1, v0, v2

    .line 103
    :cond_0
    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    const-wide/16 v5, 0x1

    add-long/2addr v3, v5

    sput-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 104
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 105
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 106
    monitor-exit p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 107
    const-string p1, "R2Sync"

    const-string v0, "Persistent sync job stopped"

    invoke-static {p1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 108
    return v1

    .line 106
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method
