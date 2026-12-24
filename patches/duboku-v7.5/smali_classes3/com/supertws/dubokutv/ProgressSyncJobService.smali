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
    .locals 7

    .line 63
    nop

    .line 64
    nop

    .line 66
    const/4 v0, 0x1

    const/4 v1, 0x0

    :try_start_0
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    if-nez v2, :cond_3

    .line 78
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 79
    :try_start_1
    aget-boolean p3, p3, v1

    if-nez p3, :cond_2

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_2

    sget-wide p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    cmp-long v0, p3, p1

    if-nez v0, :cond_2

    .line 81
    :try_start_2
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 83
    :try_start_3
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_0

    goto :goto_0

    .line 84
    :cond_0
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :goto_0
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    goto :goto_2

    .line 83
    :catchall_0
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_1

    goto :goto_1

    .line 84
    :cond_1
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :goto_1
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    throw p1

    .line 90
    :cond_2
    :goto_2
    monitor-exit v2

    .line 66
    return-void

    .line 90
    :catchall_1
    move-exception p1

    monitor-exit v2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    throw p1

    .line 67
    :cond_3
    :try_start_4
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->onNetworkAvailable(Landroid/content/Context;)V

    .line 68
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    const-wide/32 v4, 0x75300

    add-long/2addr v2, v4

    .line 69
    :goto_3
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v4

    if-eqz v4, :cond_4

    .line 70
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v4

    if-eqz v4, :cond_4

    .line 71
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v4

    cmp-long v6, v4, v2

    if-gez v6, :cond_4

    const-wide/16 v4, 0x3e8

    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V

    goto :goto_3

    .line 72
    :cond_4
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v2
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    if-nez v2, :cond_8

    .line 78
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 79
    :try_start_5
    aget-boolean p3, p3, v1

    if-nez p3, :cond_7

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_7

    sget-wide p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    cmp-long v0, p3, p1

    if-nez v0, :cond_7

    .line 81
    :try_start_6
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 83
    :try_start_7
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_5

    goto :goto_4

    .line 84
    :cond_5
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :goto_4
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    goto :goto_6

    .line 83
    :catchall_2
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_6

    goto :goto_5

    .line 84
    :cond_6
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :goto_5
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    throw p1

    .line 90
    :cond_7
    :goto_6
    monitor-exit v2

    .line 72
    return-void

    .line 90
    :catchall_3
    move-exception p1

    monitor-exit v2
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    throw p1

    .line 73
    :cond_8
    :try_start_8
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v2
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 78
    sget-object v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v3

    .line 79
    :try_start_9
    aget-boolean p3, p3, v1

    if-nez p3, :cond_d

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_d

    sget-wide v4, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_5

    cmp-long p3, v4, p1

    if-nez p3, :cond_d

    .line 81
    :try_start_a
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    .line 83
    :try_start_b
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_a

    if-eqz v2, :cond_9

    goto :goto_7

    :cond_9
    const/4 v0, 0x0

    goto :goto_8

    .line 84
    :cond_a
    :goto_7
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :goto_8
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    move v1, v0

    goto :goto_9

    .line 83
    :catchall_4
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_b

    if-eqz v2, :cond_c

    .line 84
    :cond_b
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    :cond_c
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    throw p1

    .line 90
    :cond_d
    :goto_9
    monitor-exit v3

    .line 91
    goto :goto_b

    .line 90
    :catchall_5
    move-exception p1

    monitor-exit v3
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    throw p1

    .line 74
    :catchall_6
    move-exception v2

    .line 75
    nop

    .line 76
    :try_start_c
    const-string v3, "R2Sync"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Persistent sync job failed: "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v3, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_9

    .line 78
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 79
    :try_start_d
    aget-boolean p3, p3, v1

    if-nez p3, :cond_e

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_e

    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_8

    cmp-long p3, v3, p1

    if-nez p3, :cond_e

    .line 81
    :try_start_e
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_7

    .line 83
    :try_start_f
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 84
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    goto :goto_a

    .line 83
    :catchall_7
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 84
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    throw p1

    .line 90
    :cond_e
    const/4 v0, 0x0

    :goto_a
    monitor-exit v2
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    .line 91
    move v1, v0

    .line 92
    :goto_b
    if-eqz v1, :cond_f

    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    .line 93
    :cond_f
    return-void

    .line 90
    :catchall_8
    move-exception p1

    :try_start_10
    monitor-exit v2
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_8

    throw p1

    .line 78
    :catchall_9
    move-exception p4

    sget-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 79
    :try_start_11
    aget-boolean p3, p3, v1

    if-nez p3, :cond_10

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_10

    sget-wide v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_b

    cmp-long p3, v2, p1

    if-nez p3, :cond_10

    .line 81
    :try_start_12
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_a

    .line 83
    :try_start_13
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 84
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    goto :goto_c

    .line 83
    :catchall_a
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 84
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 85
    nop

    .line 87
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 88
    throw p1

    .line 90
    :cond_10
    :goto_c
    monitor-exit v0
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_b

    .line 91
    throw p4

    .line 90
    :catchall_b
    move-exception p1

    :try_start_14
    monitor-exit v0
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_b

    throw p1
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

    .line 93
    invoke-virtual {v9}, Ljava/lang/Thread;->start()V

    .line 94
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

    .line 98
    sget-object p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter p1

    .line 99
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_0

    aput-boolean v1, v0, v2

    .line 100
    :cond_0
    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    const-wide/16 v5, 0x1

    add-long/2addr v3, v5

    sput-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 101
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 102
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 103
    monitor-exit p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 104
    const-string p1, "R2Sync"

    const-string v0, "Persistent sync job stopped"

    invoke-static {p1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 105
    return v1

    .line 103
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method
