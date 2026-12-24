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

    .line 59
    sget-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 60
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

    .line 61
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0
.end method

.method static schedule(Landroid/content/Context;)V
    .locals 7

    .line 22
    if-nez p0, :cond_0

    return-void

    .line 24
    :cond_0
    sget-object v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 25
    :try_start_0
    sget-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    const/4 v2, 0x1

    if-eqz v1, :cond_1

    .line 26
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 27
    monitor-exit v0

    return-void

    .line 29
    :cond_1
    nop

    .line 30
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 32
    :try_start_1
    const-string v1, "jobscheduler"

    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/app/job/JobScheduler;

    .line 33
    if-nez v1, :cond_2

    return-void

    .line 34
    :cond_2
    new-instance v3, Landroid/app/job/JobInfo$Builder;

    new-instance v4, Landroid/content/ComponentName;

    const-class v5, Lcom/supertws/dubokutv/ProgressSyncJobService;

    invoke-direct {v4, p0, v5}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/16 p0, 0x5359

    invoke-direct {v3, p0, v4}, Landroid/app/job/JobInfo$Builder;-><init>(ILandroid/content/ComponentName;)V

    .line 35
    invoke-virtual {v3, v2}, Landroid/app/job/JobInfo$Builder;->setRequiredNetworkType(I)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 36
    invoke-virtual {p0, v2}, Landroid/app/job/JobInfo$Builder;->setPersisted(Z)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 37
    const-wide/16 v3, 0x7530

    invoke-virtual {p0, v3, v4}, Landroid/app/job/JobInfo$Builder;->setMinimumLatency(J)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 38
    invoke-virtual {p0, v3, v4, v2}, Landroid/app/job/JobInfo$Builder;->setBackoffCriteria(JI)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 39
    invoke-virtual {p0}, Landroid/app/job/JobInfo$Builder;->build()Landroid/app/job/JobInfo;

    move-result-object p0

    .line 40
    monitor-enter v0
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_0

    .line 41
    :try_start_2
    sget-boolean v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz v3, :cond_3

    .line 42
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 43
    monitor-exit v0

    return-void

    .line 45
    :cond_3
    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 46
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 47
    :try_start_3
    invoke-virtual {v1, p0}, Landroid/app/job/JobScheduler;->schedule(Landroid/app/job/JobInfo;)I

    move-result p0

    if-eq p0, v2, :cond_4

    const-string p0, "R2Sync"

    const-string v1, "Persistent sync job was not scheduled"

    invoke-static {p0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 48
    :cond_4
    monitor-enter v0
    :try_end_3
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_0

    .line 49
    :try_start_4
    sget-boolean p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p0, :cond_5

    sget-wide v5, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    cmp-long p0, v5, v3

    if-eqz p0, :cond_5

    .line 50
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 52
    :cond_5
    monitor-exit v0

    .line 55
    goto :goto_0

    .line 52
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    :try_start_5
    throw p0
    :try_end_5
    .catch Ljava/lang/RuntimeException; {:try_start_5 .. :try_end_5} :catch_0

    .line 46
    :catchall_1
    move-exception p0

    :try_start_6
    monitor-exit v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    :try_start_7
    throw p0
    :try_end_7
    .catch Ljava/lang/RuntimeException; {:try_start_7 .. :try_end_7} :catch_0

    .line 53
    :catch_0
    move-exception p0

    .line 54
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

    .line 56
    :goto_0
    return-void

    .line 30
    :catchall_2
    move-exception p0

    :try_start_8
    monitor-exit v0
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    throw p0
.end method


# virtual methods
.method synthetic lambda$onStartJob$0$com-supertws-dubokutv-ProgressSyncJobService(J[ZLandroid/content/Context;Landroid/app/job/JobParameters;)V
    .locals 7

    .line 77
    nop

    .line 78
    nop

    .line 80
    const/4 v0, 0x1

    const/4 v1, 0x0

    :try_start_0
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_9

    if-nez v2, :cond_5

    .line 92
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 93
    :try_start_1
    aget-boolean p3, p3, v1

    if-nez p3, :cond_3

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_3

    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    cmp-long p3, v3, p1

    if-nez p3, :cond_3

    .line 95
    :try_start_2
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 99
    :try_start_3
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_0

    const/4 v0, 0x0

    goto :goto_0

    .line 100
    :cond_0
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_0
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 104
    move v1, v0

    goto :goto_2

    .line 96
    :catchall_0
    move-exception p1

    .line 97
    :try_start_4
    const-string p2, "R2Sync"

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "Persistent sync job finish failed: "

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    .line 99
    :try_start_5
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_1

    const/4 v0, 0x0

    goto :goto_0

    .line 100
    :cond_1
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    goto :goto_0

    .line 99
    :catchall_1
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_2

    goto :goto_1

    .line 100
    :cond_2
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_1
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 104
    throw p1

    .line 106
    :cond_3
    :goto_2
    monitor-exit v2
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 107
    if-eqz v1, :cond_4

    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    .line 80
    :cond_4
    return-void

    .line 106
    :catchall_2
    move-exception p1

    :try_start_6
    monitor-exit v2
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    throw p1

    .line 81
    :cond_5
    :try_start_7
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->onNetworkAvailable(Landroid/content/Context;)V

    .line 82
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    const-wide/32 v4, 0x75300

    add-long/2addr v2, v4

    .line 83
    :goto_3
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v4

    if-eqz v4, :cond_6

    .line 84
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v4

    if-eqz v4, :cond_6

    .line 85
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v4

    cmp-long v6, v4, v2

    if-gez v6, :cond_6

    const-wide/16 v4, 0x3e8

    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V

    goto :goto_3

    .line 86
    :cond_6
    invoke-static {p1, p2, p3}, Lcom/supertws/dubokutv/ProgressSyncJobService;->isRunActive(J[Z)Z

    move-result v2
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_9

    if-nez v2, :cond_c

    .line 92
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 93
    :try_start_8
    aget-boolean p3, p3, v1

    if-nez p3, :cond_a

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_a

    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_5

    cmp-long p3, v3, p1

    if-nez p3, :cond_a

    .line 95
    :try_start_9
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 99
    :try_start_a
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_7

    const/4 v0, 0x0

    goto :goto_4

    .line 100
    :cond_7
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_4
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 104
    move v1, v0

    goto :goto_6

    .line 96
    :catchall_3
    move-exception p1

    .line 97
    :try_start_b
    const-string p2, "R2Sync"

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "Persistent sync job finish failed: "

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    .line 99
    :try_start_c
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_8

    const/4 v0, 0x0

    goto :goto_4

    .line 100
    :cond_8
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    goto :goto_4

    .line 99
    :catchall_4
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_9

    goto :goto_5

    .line 100
    :cond_9
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_5
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 104
    throw p1

    .line 106
    :cond_a
    :goto_6
    monitor-exit v2
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    .line 107
    if-eqz v1, :cond_b

    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    .line 86
    :cond_b
    return-void

    .line 106
    :catchall_5
    move-exception p1

    :try_start_d
    monitor-exit v2
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    throw p1

    .line 87
    :cond_c
    :try_start_e
    invoke-static {p4}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result v2
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_9

    .line 92
    sget-object v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v3

    .line 93
    :try_start_f
    aget-boolean p3, p3, v1

    if-nez p3, :cond_13

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_13

    sget-wide v4, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    cmp-long p3, v4, p1

    if-nez p3, :cond_13

    .line 95
    :try_start_10
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_6

    .line 99
    :try_start_11
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_e

    if-eqz v2, :cond_d

    goto :goto_7

    :cond_d
    const/4 v0, 0x0

    goto :goto_8

    .line 100
    :cond_e
    :goto_7
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_8
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_8

    .line 104
    move v1, v0

    goto :goto_a

    .line 96
    :catchall_6
    move-exception p1

    .line 97
    :try_start_12
    const-string p2, "R2Sync"

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "Persistent sync job finish failed: "

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_7

    .line 99
    :try_start_13
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p1, :cond_10

    if-eqz v2, :cond_f

    goto :goto_9

    :cond_f
    const/4 v0, 0x0

    goto :goto_8

    .line 100
    :cond_10
    :goto_9
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    goto :goto_8

    .line 99
    :catchall_7
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    if-nez p2, :cond_11

    if-eqz v2, :cond_12

    .line 100
    :cond_11
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :cond_12
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 104
    throw p1

    .line 106
    :cond_13
    :goto_a
    monitor-exit v3
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_8

    .line 107
    if-eqz v1, :cond_15

    :goto_b
    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    goto/16 :goto_e

    .line 106
    :catchall_8
    move-exception p1

    :try_start_14
    monitor-exit v3
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_8

    throw p1

    .line 88
    :catchall_9
    move-exception v2

    .line 89
    nop

    .line 90
    :try_start_15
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
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_d

    .line 92
    sget-object v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v2

    .line 93
    :try_start_16
    aget-boolean p3, p3, v1

    if-nez p3, :cond_14

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_14

    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_c

    cmp-long p3, v3, p1

    if-nez p3, :cond_14

    .line 95
    :try_start_17
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_a

    .line 99
    :try_start_18
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_c
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_c

    .line 104
    goto :goto_d

    .line 96
    :catchall_a
    move-exception p1

    .line 97
    :try_start_19
    const-string p2, "R2Sync"

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "Persistent sync job finish failed: "

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_b

    .line 99
    :try_start_1a
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    goto :goto_c

    .line 99
    :catchall_b
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 104
    throw p1

    .line 106
    :cond_14
    const/4 v0, 0x0

    :goto_d
    monitor-exit v2

    .line 107
    if-eqz v0, :cond_15

    goto :goto_b

    .line 109
    :cond_15
    :goto_e
    return-void

    .line 106
    :catchall_c
    move-exception p1

    monitor-exit v2
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_c

    throw p1

    .line 92
    :catchall_d
    move-exception v2

    sget-object v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v3

    .line 93
    :try_start_1b
    aget-boolean p3, p3, v1

    if-nez p3, :cond_16

    sget-boolean p3, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    if-eqz p3, :cond_16

    sget-wide v4, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J
    :try_end_1b
    .catchall {:try_start_1b .. :try_end_1b} :catchall_10

    cmp-long p3, v4, p1

    if-nez p3, :cond_16

    .line 95
    :try_start_1c
    invoke-virtual {p0, p5, v1}, Lcom/supertws/dubokutv/ProgressSyncJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_e

    .line 99
    :try_start_1d
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    :goto_f
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_10

    .line 104
    goto :goto_10

    .line 96
    :catchall_e
    move-exception p1

    .line 97
    :try_start_1e
    const-string p2, "R2Sync"

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "Persistent sync job finish failed: "

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_f

    .line 99
    :try_start_1f
    sget-boolean p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    goto :goto_f

    .line 99
    :catchall_f
    move-exception p1

    sget-boolean p2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 100
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 101
    nop

    .line 103
    sput-boolean v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 104
    throw p1

    .line 106
    :cond_16
    const/4 v0, 0x0

    :goto_10
    monitor-exit v3
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_10

    .line 107
    if-eqz v0, :cond_17

    invoke-static {p4}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    .line 108
    :cond_17
    throw v2

    .line 106
    :catchall_10
    move-exception p1

    :try_start_20
    monitor-exit v3
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_10

    throw p1
.end method

.method public onStartJob(Landroid/app/job/JobParameters;)Z
    .locals 11

    .line 65
    const/4 v0, 0x1

    new-array v5, v0, [Z

    .line 67
    sget-object v1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 68
    :try_start_0
    iget-object v2, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    const/4 v3, 0x0

    if-eqz v2, :cond_0

    aput-boolean v0, v2, v3

    .line 69
    :cond_0
    iput-object v5, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    .line 70
    sget-wide v6, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    const-wide/16 v8, 0x1

    add-long/2addr v6, v8

    sput-wide v6, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 71
    sput-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 72
    sput-boolean v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 73
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 74
    const-string v1, "R2Sync"

    const-string v2, "Persistent sync job started"

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 75
    invoke-virtual {p0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->getApplicationContext()Landroid/content/Context;

    move-result-object v8

    .line 76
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

    .line 109
    invoke-virtual {v9}, Ljava/lang/Thread;->start()V

    .line 110
    return v0

    .line 73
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

    .line 115
    sget-object p1, Lcom/supertws/dubokutv/ProgressSyncJobService;->LOCK:Ljava/lang/Object;

    monitor-enter p1

    .line 116
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/ProgressSyncJobService;->currentRunStopped:[Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_0

    aput-boolean v1, v0, v2

    .line 117
    :cond_0
    sget-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    const-wide/16 v5, 0x1

    add-long/2addr v3, v5

    sput-wide v3, Lcom/supertws/dubokutv/ProgressSyncJobService;->activeGeneration:J

    .line 118
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->running:Z

    .line 119
    sget-boolean v0, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 120
    sput-boolean v2, Lcom/supertws/dubokutv/ProgressSyncJobService;->reschedule:Z

    .line 121
    monitor-exit p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 122
    if-nez v0, :cond_2

    .line 123
    invoke-virtual {p0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    .line 124
    if-eqz p1, :cond_1

    invoke-static {p1}, Lcom/supertws/dubokutv/CloudSyncClient;->needsPersistentSync(Landroid/content/Context;)Z

    move-result p1

    if-eqz p1, :cond_1

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    :goto_0
    move v0, v1

    .line 126
    :cond_2
    const-string p1, "R2Sync"

    const-string v1, "Persistent sync job stopped"

    invoke-static {p1, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 127
    return v0

    .line 121
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method
