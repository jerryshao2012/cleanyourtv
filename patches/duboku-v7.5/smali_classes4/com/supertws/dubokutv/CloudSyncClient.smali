.class public final Lcom/supertws/dubokutv/CloudSyncClient;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;,
        Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;
    }
.end annotation


# static fields
.field public static final BASE_URL:Ljava/lang/String; = "https://cleantv-r2-sync.jerry-shao.workers.dev"

.field private static final CAPTURE_QUEUE:Ljava/util/concurrent/ExecutorService;

.field private static final LOCK:Ljava/lang/Object;

.field private static final MAX_BODY_BYTES:I = 0x10000

.field private static final QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

.field private static final READ_GATE:Lcom/supertws/dubokutv/CloudSyncGate;

.field private static final TAG:Ljava/lang/String; = "R2Sync"

.field private static final UPLOAD_QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

.field private static volatile appContext:Landroid/content/Context;

.field private static captureImmediate:Z

.field private static capturePending:Z

.field private static captureVersion:J

.field private static volatile cloudGeneration:J

.field private static drainGeneration:J

.field private static drainRunnable:Ljava/lang/Runnable;

.field private static volatile draining:Z

.field private static lastReadFinishedAt:J

.field private static volatile lastUploadAt:J

.field private static volatile latest:Lcom/supertws/dubokutv/ProgressSnapshot;

.field private static volatile latestImmediate:Z

.field private static volatile pauseUrgentUntilMs:J

.field private static peerRetryCount:I

.field private static readRetryCount:I

.field private static readScheduled:Z

.field private static volatile registeredFamilyKey:Ljava/lang/String;

.field private static volatile retryCount:I

.field private static volatile retrySnapshot:Lcom/supertws/dubokutv/ProgressSnapshot;

.field private static scheduledDrain:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field

.field private static scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field

.field private static scheduledRead:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field

.field private static scheduledRetryBackoff:Z


# direct methods
.method static constructor <clinit>()V
    .locals 9

    .line 44
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadScheduledExecutor()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    .line 45
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadScheduledExecutor()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->UPLOAD_QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    .line 46
    new-instance v0, Ljava/util/concurrent/ThreadPoolExecutor;

    const/4 v2, 0x1

    const/4 v3, 0x1

    const-wide/16 v4, 0x0

    sget-object v6, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    new-instance v7, Ljava/util/concurrent/LinkedBlockingQueue;

    const/16 v1, 0x8

    invoke-direct {v7, v1}, Ljava/util/concurrent/LinkedBlockingQueue;-><init>(I)V

    new-instance v8, Ljava/util/concurrent/ThreadPoolExecutor$DiscardPolicy;

    invoke-direct {v8}, Ljava/util/concurrent/ThreadPoolExecutor$DiscardPolicy;-><init>()V

    move-object v1, v0

    invoke-direct/range {v1 .. v8}, Ljava/util/concurrent/ThreadPoolExecutor;-><init>(IIJLjava/util/concurrent/TimeUnit;Ljava/util/concurrent/BlockingQueue;Ljava/util/concurrent/RejectedExecutionHandler;)V

    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->CAPTURE_QUEUE:Ljava/util/concurrent/ExecutorService;

    .line 50
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    .line 51
    new-instance v0, Lcom/supertws/dubokutv/CloudSyncGate;

    invoke-direct {v0}, Lcom/supertws/dubokutv/CloudSyncGate;-><init>()V

    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->READ_GATE:Lcom/supertws/dubokutv/CloudSyncGate;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 76
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000()Ljava/lang/Object;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    return-object v0
.end method

.method static synthetic access$100()J
    .locals 2

    .line 40
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    return-wide v0
.end method

.method static synthetic access$1000()Lcom/supertws/dubokutv/CloudSyncGate;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->READ_GATE:Lcom/supertws/dubokutv/CloudSyncGate;

    return-object v0
.end method

.method static synthetic access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->retrySnapshot:Lcom/supertws/dubokutv/ProgressSnapshot;

    return-object v0
.end method

.method static synthetic access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->retrySnapshot:Lcom/supertws/dubokutv/ProgressSnapshot;

    return-object p0
.end method

.method static synthetic access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->latest:Lcom/supertws/dubokutv/ProgressSnapshot;

    return-object v0
.end method

.method static synthetic access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->latest:Lcom/supertws/dubokutv/ProgressSnapshot;

    return-object p0
.end method

.method static synthetic access$1300()Z
    .locals 1

    .line 40
    sget-boolean v0, Lcom/supertws/dubokutv/CloudSyncClient;->latestImmediate:Z

    return v0
.end method

.method static synthetic access$1302(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->latestImmediate:Z

    return p0
.end method

.method static synthetic access$1400()Landroid/content/Context;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    return-object v0
.end method

.method static synthetic access$1500()J
    .locals 2

    .line 40
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->lastUploadAt:J

    return-wide v0
.end method

.method static synthetic access$1502(J)J
    .locals 0

    .line 40
    sput-wide p0, Lcom/supertws/dubokutv/CloudSyncClient;->lastUploadAt:J

    return-wide p0
.end method

.method static synthetic access$1600()J
    .locals 2

    .line 40
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->nextBackoff()J

    move-result-wide v0

    return-wide v0
.end method

.method static synthetic access$1700(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I
    .locals 0

    .line 40
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/CloudSyncClient;->putStatus(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I

    move-result p0

    return p0
.end method

.method static synthetic access$1802(I)I
    .locals 0

    .line 40
    sput p0, Lcom/supertws/dubokutv/CloudSyncClient;->retryCount:I

    return p0
.end method

.method static synthetic access$1902(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->draining:Z

    return p0
.end method

.method static synthetic access$200()J
    .locals 2

    .line 40
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->captureVersion:J

    return-wide v0
.end method

.method static synthetic access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->drainRunnable:Ljava/lang/Runnable;

    return-object p0
.end method

.method static synthetic access$2100(JZ)V
    .locals 0

    .line 40
    invoke-static {p0, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient;->scheduleDrainLocked(JZ)V

    return-void
.end method

.method static synthetic access$2200()Ljava/util/concurrent/ScheduledFuture;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    return-object v0
.end method

.method static synthetic access$2202(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    return-object p0
.end method

.method static synthetic access$2302(I)I
    .locals 0

    .line 40
    sput p0, Lcom/supertws/dubokutv/CloudSyncClient;->peerRetryCount:I

    return p0
.end method

.method static synthetic access$2400(Ljava/util/Set;J)V
    .locals 0

    .line 40
    invoke-static {p0, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient;->scheduleFailedPeerRetryLocked(Ljava/util/Set;J)V

    return-void
.end method

.method static synthetic access$2502(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRead:Ljava/util/concurrent/ScheduledFuture;

    return-object p0
.end method

.method static synthetic access$2602(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->readScheduled:Z

    return p0
.end method

.method static synthetic access$2702(J)J
    .locals 0

    .line 40
    sput-wide p0, Lcom/supertws/dubokutv/CloudSyncClient;->lastReadFinishedAt:J

    return-wide p0
.end method

.method static synthetic access$2802(I)I
    .locals 0

    .line 40
    sput p0, Lcom/supertws/dubokutv/CloudSyncClient;->readRetryCount:I

    return p0
.end method

.method static synthetic access$2808()I
    .locals 2

    .line 40
    sget v0, Lcom/supertws/dubokutv/CloudSyncClient;->readRetryCount:I

    add-int/lit8 v1, v0, 0x1

    sput v1, Lcom/supertws/dubokutv/CloudSyncClient;->readRetryCount:I

    return v0
.end method

.method static synthetic access$2900()Ljava/util/concurrent/ScheduledExecutorService;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    return-object v0
.end method

.method static synthetic access$300()Z
    .locals 1

    .line 40
    sget-boolean v0, Lcom/supertws/dubokutv/CloudSyncClient;->captureImmediate:Z

    return v0
.end method

.method static synthetic access$302(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->captureImmediate:Z

    return p0
.end method

.method static synthetic access$400(Landroid/content/Context;ZJ)V
    .locals 0

    .line 40
    invoke-static {p0, p1, p2, p3}, Lcom/supertws/dubokutv/CloudSyncClient;->captureCommittedSnapshot(Landroid/content/Context;ZJ)V

    return-void
.end method

.method static synthetic access$500()Z
    .locals 1

    .line 40
    sget-boolean v0, Lcom/supertws/dubokutv/CloudSyncClient;->capturePending:Z

    return v0
.end method

.method static synthetic access$502(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->capturePending:Z

    return p0
.end method

.method static synthetic access$600()J
    .locals 2

    .line 40
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    return-wide v0
.end method

.method static synthetic access$608()J
    .locals 4

    .line 40
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    const-wide/16 v2, 0x1

    add-long/2addr v2, v0

    sput-wide v2, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    return-wide v0
.end method

.method static synthetic access$700()Z
    .locals 1

    .line 40
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v0

    return v0
.end method

.method static synthetic access$800()Ljava/util/concurrent/ScheduledFuture;
    .locals 1

    .line 40
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    return-object v0
.end method

.method static synthetic access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;
    .locals 0

    .line 40
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    return-object p0
.end method

.method static synthetic access$902(Z)Z
    .locals 0

    .line 40
    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRetryBackoff:Z

    return p0
.end method

.method private static boundedText(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 233
    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 234
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x200

    if-gt v0, v1, :cond_1

    return-object p0

    .line 235
    :cond_1
    nop

    .line 236
    const/16 v0, 0x1ff

    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-static {v2}, Ljava/lang/Character;->isHighSurrogate(C)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v1, 0x1ff

    .line 237
    :cond_2
    const/4 v0, 0x0

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static cancelPendingCloudSync()V
    .locals 5

    .line 83
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 84
    :try_start_0
    sget-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    sput-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    .line 85
    sget-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    add-long/2addr v1, v3

    sput-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    .line 86
    const/4 v1, 0x0

    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;

    .line 87
    sget-object v2, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    const/4 v3, 0x0

    if-eqz v2, :cond_0

    invoke-interface {v2, v3}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 88
    :cond_0
    sget-object v2, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRead:Ljava/util/concurrent/ScheduledFuture;

    if-eqz v2, :cond_1

    invoke-interface {v2, v3}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 89
    :cond_1
    sget-object v2, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    if-eqz v2, :cond_2

    invoke-interface {v2, v3}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 90
    :cond_2
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    .line 91
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRead:Ljava/util/concurrent/ScheduledFuture;

    .line 92
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    .line 93
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->readScheduled:Z

    .line 94
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->latest:Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 95
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->retrySnapshot:Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 96
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->latestImmediate:Z

    .line 97
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->draining:Z

    .line 98
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->drainRunnable:Ljava/lang/Runnable;

    .line 99
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRetryBackoff:Z

    .line 100
    sput v3, Lcom/supertws/dubokutv/CloudSyncClient;->retryCount:I

    .line 101
    sput v3, Lcom/supertws/dubokutv/CloudSyncClient;->readRetryCount:I

    .line 102
    sput v3, Lcom/supertws/dubokutv/CloudSyncClient;->peerRetryCount:I

    .line 103
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->capturePending:Z

    .line 104
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->captureImmediate:Z

    .line 105
    const-wide/16 v1, 0x0

    sput-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->captureVersion:J

    .line 106
    sget-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->READ_GATE:Lcom/supertws/dubokutv/CloudSyncGate;

    invoke-virtual {v1}, Lcom/supertws/dubokutv/CloudSyncGate;->requestRead()V

    .line 107
    invoke-virtual {v1}, Lcom/supertws/dubokutv/CloudSyncGate;->beginRead()J

    move-result-wide v2

    const/4 v4, 0x1

    invoke-virtual {v1, v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 108
    monitor-exit v0

    .line 109
    return-void

    .line 108
    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v1
.end method

.method private static captureCommittedSnapshot(Landroid/content/Context;ZJ)V
    .locals 18

    .line 199
    move-object/from16 v0, p0

    move-wide/from16 v7, p2

    sget-wide v1, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    cmp-long v3, v7, v1

    if-nez v3, :cond_12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_0

    goto/16 :goto_b

    .line 200
    :cond_0
    nop

    .line 202
    const/4 v1, 0x0

    :try_start_0
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v2

    invoke-virtual {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 203
    invoke-virtual {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v10

    .line 204
    invoke-virtual {v2}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v11

    .line 205
    sget-wide v2, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    cmp-long v4, v7, v2

    if-nez v4, :cond_d

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v2

    if-nez v2, :cond_1

    goto/16 :goto_7

    .line 206
    :cond_1
    const-string v2, "record_database"

    const/4 v15, 0x0

    invoke-virtual {v0, v2, v15, v1}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v14
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_4
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 207
    :try_start_1
    const-string v2, "SELECT id,name,episode,progressInMillis,durationInMillis,createdAt,modifiedAt,videoPageUrl,detailPageUrl,posterUrl FROM records ORDER BY modifiedAt DESC LIMIT 20"

    invoke-virtual {v14, v2, v1}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v12
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_3
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    .line 208
    :try_start_2
    new-instance v13, Lorg/json/JSONArray;

    invoke-direct {v13}, Lorg/json/JSONArray;-><init>()V

    .line 209
    :goto_0
    invoke-interface {v12}, Landroid/database/Cursor;->moveToNext()Z

    move-result v1
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    const/4 v2, 0x1

    if-eqz v1, :cond_4

    .line 210
    :try_start_3
    invoke-interface {v12, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->boundedText(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 211
    invoke-interface {v12, v2}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->boundedText(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 212
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_3

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_2

    goto :goto_0

    .line 213
    :cond_2
    new-instance v9, Lorg/json/JSONObject;

    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V

    .line 214
    const-string v3, "id"

    invoke-virtual {v9, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "name"

    invoke-virtual {v9, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "episode"

    const/4 v3, 0x2

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->boundedText(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v9, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 215
    const-string v1, "progressInMillis"

    const/4 v3, 0x3

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v3

    invoke-virtual {v9, v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    const-string v1, "durationInMillis"

    const/4 v3, 0x4

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v3

    invoke-virtual {v9, v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 216
    const-string v1, "createdAt"

    const/4 v3, 0x5

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v3

    invoke-virtual {v9, v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    const-string v1, "modifiedAt"

    const/4 v3, 0x6

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v4

    invoke-virtual {v9, v1, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 217
    const-string v6, "clockVersion"

    .line 218
    const/16 v4, 0x8

    invoke-interface {v12, v4}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v5

    invoke-interface {v12, v3}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 217
    move-object/from16 v1, p0

    move-object v3, v5

    const/16 v15, 0x8

    move-wide/from16 v4, v16

    move-object v15, v6

    move-object v6, v11

    invoke-static/range {v1 .. v6}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v1

    invoke-static {v1}, Lcom/supertws/dubokutv/SyncVersionStore;->toJson(Lcom/supertws/dubokutv/SyncVersion;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v9, v15, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 219
    const-string v1, "videoPageUrl"

    const/4 v2, 0x7

    invoke-interface {v12, v2}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/ProgressSnapshot;->normalizeUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 220
    const-string v1, "detailPageUrl"

    const/16 v2, 0x8

    invoke-interface {v12, v2}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/ProgressSnapshot;->normalizeUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 221
    const-string v1, "posterUrl"

    const/16 v2, 0x9

    invoke-interface {v12, v2}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/ProgressSnapshot;->normalizeUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 222
    invoke-virtual {v13, v9}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 223
    const/4 v15, 0x0

    goto/16 :goto_0

    .line 212
    :cond_3
    const/4 v15, 0x0

    goto/16 :goto_0

    .line 229
    :catchall_0
    move-exception v0

    move-object v1, v12

    goto/16 :goto_a

    .line 228
    :catch_0
    move-exception v0

    move-object v1, v12

    goto/16 :goto_8

    .line 224
    :cond_4
    :try_start_4
    sget-wide v3, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    cmp-long v1, v7, v3

    if-nez v1, :cond_a

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_5

    move-object v6, v12

    move-object v4, v14

    goto :goto_4

    .line 225
    :cond_5
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    sget-wide v5, Lcom/supertws/dubokutv/CloudSyncClient;->pauseUrgentUntilMs:J

    cmp-long v1, v3, v5

    if-gez v1, :cond_6

    const/4 v1, 0x1

    goto :goto_1

    :cond_6
    const/4 v1, 0x0

    .line 226
    :goto_1
    new-instance v3, Lcom/supertws/dubokutv/ProgressSnapshot;

    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v4
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    move-object v9, v3

    move-object v6, v12

    move-object v15, v13

    move-wide v12, v4

    move-object v4, v14

    move-object v14, v15

    :try_start_5
    invoke-direct/range {v9 .. v14}, Lcom/supertws/dubokutv/ProgressSnapshot;-><init>(Ljava/lang/String;Ljava/lang/String;JLorg/json/JSONArray;)V

    if-nez p1, :cond_8

    if-eqz v1, :cond_7

    goto :goto_2

    :cond_7
    const/4 v15, 0x0

    goto :goto_3

    :cond_8
    :goto_2
    const/4 v15, 0x1

    :goto_3
    invoke-static {v0, v3, v15, v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->enqueueUploadForGeneration(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;ZJ)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_1
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    .line 229
    if-eqz v6, :cond_9

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    :cond_9
    if-eqz v4, :cond_f

    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    goto/16 :goto_9

    :catchall_1
    move-exception v0

    move-object v14, v4

    goto :goto_5

    .line 228
    :catch_1
    move-exception v0

    move-object v14, v4

    goto :goto_6

    .line 224
    :cond_a
    move-object v6, v12

    move-object v4, v14

    .line 229
    :goto_4
    if-eqz v6, :cond_b

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    :cond_b
    if-eqz v4, :cond_c

    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 224
    :cond_c
    return-void

    .line 229
    :catchall_2
    move-exception v0

    move-object v6, v12

    move-object v4, v14

    :goto_5
    move-object v1, v6

    goto :goto_a

    .line 228
    :catch_2
    move-exception v0

    move-object v6, v12

    move-object v4, v14

    :goto_6
    move-object v1, v6

    goto :goto_8

    .line 229
    :catchall_3
    move-exception v0

    move-object v4, v14

    goto :goto_a

    .line 228
    :catch_3
    move-exception v0

    move-object v4, v14

    goto :goto_8

    .line 229
    :cond_d
    :goto_7
    nop

    .line 205
    return-void

    .line 229
    :catchall_4
    move-exception v0

    move-object v14, v1

    goto :goto_a

    .line 228
    :catch_4
    move-exception v0

    move-object v14, v1

    :goto_8
    :try_start_6
    const-string v2, "R2Sync"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Committed snapshot unavailable: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_5

    .line 229
    if-eqz v1, :cond_e

    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    :cond_e
    if-eqz v14, :cond_f

    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 230
    :cond_f
    :goto_9
    return-void

    .line 229
    :catchall_5
    move-exception v0

    :goto_a
    if-eqz v1, :cond_10

    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    :cond_10
    if-eqz v14, :cond_11

    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    :cond_11
    throw v0

    .line 199
    :cond_12
    :goto_b
    return-void
.end method

.method private static cloudSyncEnabled()Z
    .locals 1

    .line 112
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    .line 113
    if-eqz v0, :cond_0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method public static configureTls(Ljava/net/HttpURLConnection;)V
    .locals 5

    .line 855
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->isMiBox3Api22()Z

    move-result v0

    if-eqz v0, :cond_2

    instance-of v0, p0, Ljavax/net/ssl/HttpsURLConnection;

    if-nez v0, :cond_0

    goto :goto_2

    .line 857
    :cond_0
    :try_start_0
    const-string v0, "TLSv1.2"

    invoke-static {v0}, Ljavax/net/ssl/SSLContext;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/SSLContext;

    move-result-object v0

    .line 858
    const-string v1, "cleantv-r2-sync.jerry-shao.workers.dev"

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getURL()Ljava/net/URL;

    move-result-object v2

    invoke-virtual {v2}, Ljava/net/URL;->getHost()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_1

    .line 859
    const/4 v1, 0x1

    new-array v1, v1, [Ljavax/net/ssl/TrustManager;

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->workerTrustManager()Ljavax/net/ssl/X509TrustManager;

    move-result-object v3

    const/4 v4, 0x0

    aput-object v3, v1, v4

    goto :goto_0

    :cond_1
    move-object v1, v2

    .line 860
    :goto_0
    invoke-virtual {v0, v2, v1, v2}, Ljavax/net/ssl/SSLContext;->init([Ljavax/net/ssl/KeyManager;[Ljavax/net/ssl/TrustManager;Ljava/security/SecureRandom;)V

    .line 861
    check-cast p0, Ljavax/net/ssl/HttpsURLConnection;

    invoke-virtual {v0}, Ljavax/net/ssl/SSLContext;->getSocketFactory()Ljavax/net/ssl/SSLSocketFactory;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljavax/net/ssl/HttpsURLConnection;->setSSLSocketFactory(Ljavax/net/ssl/SSLSocketFactory;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 864
    goto :goto_1

    .line 862
    :catch_0
    move-exception p0

    .line 863
    const-string v0, "R2Sync"

    const-string v1, "TLS 1.2 setup unavailable"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 865
    :goto_1
    return-void

    .line 855
    :cond_2
    :goto_2
    return-void
.end method

.method public static createJoinCode()Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 682
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 683
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 684
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 685
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 686
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "/v1/families/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/join-code"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v0

    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    invoke-static {v1, v0, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->postJson(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    .line 687
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 688
    const-string v1, "joinCode"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 689
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_0

    .line 690
    return-object v0

    .line 689
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "join_code_unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 684
    :cond_1
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "family_unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static dirtyPrefs()Landroid/content/SharedPreferences;
    .locals 3

    .line 628
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    const-string v1, "r2_sync_identity"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    return-object v0
.end method

.method private static enc(Ljava/lang/String;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 918
    const-string v0, "UTF-8"

    invoke-static {p0, v0}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static enqueueUpload(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;Z)V
    .locals 2

    .line 242
    const-wide/16 v0, -0x1

    invoke-static {p0, p1, p2, v0, v1}, Lcom/supertws/dubokutv/CloudSyncClient;->enqueueUploadForGeneration(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;ZJ)V

    .line 243
    return-void
.end method

.method private static enqueueUploadForGeneration(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;ZJ)V
    .locals 5

    .line 246
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 247
    sget-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    .line 248
    if-eqz p0, :cond_2

    .line 249
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p0

    .line 250
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 251
    :cond_0
    if-eqz p1, :cond_1

    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object p0

    iget-object v0, p1, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_3

    :cond_1
    return-void

    .line 252
    :cond_2
    if-nez p1, :cond_3

    .line 253
    return-void

    .line 252
    :cond_3
    nop

    .line 255
    sget-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    monitor-enter p0

    .line 256
    const-wide/16 v0, 0x0

    cmp-long v2, p3, v0

    if-ltz v2, :cond_4

    :try_start_0
    sget-wide v2, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    cmp-long v4, p3, v2

    if-eqz v4, :cond_4

    monitor-exit p0

    return-void

    .line 257
    :cond_4
    sget-wide p3, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    .line 258
    sput-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->latest:Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 259
    sget-boolean p1, Lcom/supertws/dubokutv/CloudSyncClient;->latestImmediate:Z

    or-int/2addr p1, p2

    sput-boolean p1, Lcom/supertws/dubokutv/CloudSyncClient;->latestImmediate:Z

    .line 260
    sget-boolean p1, Lcom/supertws/dubokutv/CloudSyncClient;->draining:Z

    const/4 v2, 0x0

    if-eqz p1, :cond_6

    .line 261
    sget-boolean p1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRetryBackoff:Z

    invoke-static {p2, p1}, Lcom/supertws/dubokutv/CloudSyncClient;->shouldPreemptDrain(ZZ)Z

    move-result p1

    if-eqz p1, :cond_5

    sget-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    if-eqz p1, :cond_5

    .line 262
    invoke-interface {p1, v2}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    move-result p1

    if-eqz p1, :cond_5

    .line 263
    const/4 p1, 0x0

    sput-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    .line 264
    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->scheduleDrainLocked(JZ)V

    .line 266
    :cond_5
    monitor-exit p0

    return-void

    .line 268
    :cond_6
    const/4 p1, 0x1

    sput-boolean p1, Lcom/supertws/dubokutv/CloudSyncClient;->draining:Z

    .line 269
    sget-wide p1, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr p1, v3

    sput-wide p1, Lcom/supertws/dubokutv/CloudSyncClient;->drainGeneration:J

    .line 270
    new-instance v3, Lcom/supertws/dubokutv/CloudSyncClient$2;

    invoke-direct {v3, p3, p4, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient$2;-><init>(JJ)V

    sput-object v3, Lcom/supertws/dubokutv/CloudSyncClient;->drainRunnable:Ljava/lang/Runnable;

    .line 417
    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->scheduleDrainLocked(JZ)V

    .line 418
    monitor-exit p0

    .line 419
    return-void

    .line 418
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p1
.end method

.method public static fetchKnownPeers(Landroid/content/Context;)V
    .locals 1

    .line 448
    const-string v0, "peer"

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V

    .line 449
    return-void
.end method

.method private static fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V
    .locals 10

    .line 532
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 533
    if-eqz p0, :cond_0

    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p0

    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result p0

    if-nez p0, :cond_0

    return-void

    .line 534
    :cond_0
    const-string p0, "R2Sync"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Cloud read requested: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {p0, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 537
    sget-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    monitor-enter p0

    .line 538
    :try_start_0
    sget-boolean v0, Lcom/supertws/dubokutv/CloudSyncClient;->readScheduled:Z

    if-eqz v0, :cond_1

    monitor-exit p0

    return-void

    .line 539
    :cond_1
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->READ_GATE:Lcom/supertws/dubokutv/CloudSyncGate;

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->requestRead()V

    .line 540
    const/4 v0, 0x1

    sput-boolean v0, Lcom/supertws/dubokutv/CloudSyncClient;->readScheduled:Z

    .line 541
    sget-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    .line 542
    sget-wide v2, Lcom/supertws/dubokutv/CloudSyncClient;->lastReadFinishedAt:J

    const-wide/16 v4, 0x7d0

    const-wide/16 v6, 0x0

    cmp-long v8, v2, v6

    if-nez v8, :cond_2

    move-wide v2, v6

    goto :goto_0

    :cond_2
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    sget-wide v8, Lcom/supertws/dubokutv/CloudSyncClient;->lastReadFinishedAt:J

    sub-long/2addr v2, v8

    sub-long v2, v4, v2

    invoke-static {v6, v7, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    .line 543
    :goto_0
    const-string v8, "startup"

    invoke-virtual {v8, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    goto :goto_1

    :cond_3
    move-wide v4, v6

    :goto_1
    invoke-static {v2, v3, v4, v5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    .line 544
    sget-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v4, Lcom/supertws/dubokutv/CloudSyncClient$3;

    invoke-direct {v4, v0, v1}, Lcom/supertws/dubokutv/CloudSyncClient$3;-><init>(J)V

    sget-object v0, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {p1, v4, v2, v3, v0}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object p1

    sput-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRead:Ljava/util/concurrent/ScheduledFuture;

    .line 624
    monitor-exit p0

    .line 625
    return-void

    .line 624
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p1
.end method

.method public static fetchOnHistory(Landroid/content/Context;)V
    .locals 1

    .line 452
    const-string v0, "history"

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method public static fetchOnResume(Landroid/content/Context;)V
    .locals 1

    .line 451
    const-string v0, "resume"

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method public static fetchOnStartup(Landroid/content/Context;)V
    .locals 1

    .line 450
    const-string v0, "startup"

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method private static findTrustManager(Ljavax/net/ssl/TrustManagerFactory;)Ljavax/net/ssl/X509TrustManager;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 906
    invoke-virtual {p0}, Ljavax/net/ssl/TrustManagerFactory;->getTrustManagers()[Ljavax/net/ssl/TrustManager;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_1

    aget-object v2, p0, v1

    .line 907
    instance-of v3, v2, Ljavax/net/ssl/X509TrustManager;

    if-eqz v3, :cond_0

    check-cast v2, Ljavax/net/ssl/X509TrustManager;

    return-object v2

    .line 906
    :cond_0
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 909
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "x509_trust_manager_unavailable"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static fitPayload(Lorg/json/JSONObject;)Z
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 762
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->payloadBytes(Lorg/json/JSONObject;)I

    move-result v0

    const/4 v1, 0x1

    const/high16 v2, 0x10000

    if-gt v0, v2, :cond_0

    return v1

    .line 763
    :cond_0
    const-string v0, "records"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    .line 764
    const/4 v3, 0x0

    if-nez v0, :cond_1

    return v3

    .line 765
    :cond_1
    const-string v4, "detailPageUrl"

    const-string v5, "videoPageUrl"

    const-string v6, "posterUrl"

    filled-new-array {v6, v4, v5}, [Ljava/lang/String;

    move-result-object v4

    .line 766
    const/4 v5, 0x0

    :goto_0
    const/4 v6, 0x3

    if-ge v5, v6, :cond_7

    aget-object v6, v4, v5

    .line 767
    :goto_1
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->payloadBytes(Lorg/json/JSONObject;)I

    move-result v7

    if-le v7, v2, :cond_6

    .line 768
    nop

    .line 769
    nop

    .line 770
    const/4 v7, -0x1

    const/4 v8, 0x0

    const/4 v9, 0x0

    :goto_2
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v10

    const-string v11, ""

    if-ge v8, v10, :cond_4

    .line 771
    invoke-virtual {v0, v8}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v10

    .line 772
    if-nez v10, :cond_2

    goto :goto_3

    .line 773
    :cond_2
    invoke-virtual {v10, v6, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 774
    invoke-virtual {v10}, Ljava/lang/String;->length()I

    move-result v11

    if-le v11, v9, :cond_3

    .line 775
    invoke-virtual {v10}, Ljava/lang/String;->length()I

    move-result v9

    .line 776
    move v7, v8

    .line 770
    :cond_3
    :goto_3
    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    .line 779
    :cond_4
    if-gez v7, :cond_5

    goto :goto_4

    .line 780
    :cond_5
    invoke-virtual {v0, v7}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v7

    invoke-virtual {v7, v6, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 781
    goto :goto_1

    .line 766
    :cond_6
    :goto_4
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 783
    :cond_7
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->payloadBytes(Lorg/json/JSONObject;)I

    move-result p0

    if-gt p0, v2, :cond_8

    goto :goto_5

    :cond_8
    const/4 v1, 0x0

    :goto_5
    return v1
.end method

.method public static get(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 721
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 722
    nop

    .line 724
    const/4 v0, 0x0

    :try_start_0
    const-string v1, "GET"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "/v2/sync/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v2, "/"

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-static {p1}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0, p2}, Lcom/supertws/dubokutv/CloudSyncClient;->open(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 725
    :try_start_1
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p1

    .line 726
    const/16 p2, 0xc8

    if-eq p1, p2, :cond_2

    .line 727
    const/16 p2, 0x191

    if-eq p1, p2, :cond_0

    const/16 p2, 0x194

    if-ne p1, p2, :cond_1

    :cond_0
    sput-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;

    .line 728
    :cond_1
    const-string p2, "R2Sync"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Cloud read HTTP "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 729
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "Cloud read failed"

    invoke-direct {p1, p2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 731
    :cond_2
    new-instance p1, Lorg/json/JSONObject;

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p2

    invoke-static {p2}, Lcom/supertws/dubokutv/CloudSyncClient;->read(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 732
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 733
    nop

    .line 734
    if-eqz p0, :cond_3

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 733
    :cond_3
    return-object p1

    .line 734
    :catchall_0
    move-exception p1

    move-object v0, p0

    goto :goto_0

    :catchall_1
    move-exception p1

    :goto_0
    if-eqz v0, :cond_4

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_4
    throw p1
.end method

.method public static initialize(Landroid/content/Context;)V
    .locals 0

    .line 79
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    .line 80
    :cond_0
    return-void
.end method

.method private static isMiBox3Api22()Z
    .locals 4

    .line 868
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x16

    const/4 v2, 0x0

    if-ne v0, v1, :cond_3

    sget-object v0, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    .line 869
    const-string v1, "xiaomi"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    sget-object v0, Landroid/os/Build;->BRAND:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 870
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v3, Landroid/os/Build;->DEVICE:Ljava/lang/String;

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v1, Landroid/os/Build;->PRODUCT:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    .line 871
    const-string v1, "mibox3"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, "mi box 3"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_1

    .line 872
    const-string v1, "mdz-16"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, "once"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_2

    :cond_1
    const/4 v2, 0x1

    .line 871
    :cond_2
    return v2

    .line 869
    :cond_3
    :goto_0
    return v2
.end method

.method static isPermanentUploadRejection(I)Z
    .locals 1

    .line 455
    const/16 v0, 0x190

    if-lt p0, v0, :cond_0

    const/16 v0, 0x1f4

    if-ge p0, v0, :cond_0

    const/16 v0, 0x191

    if-eq p0, v0, :cond_0

    const/16 v0, 0x193

    if-eq p0, v0, :cond_0

    const/16 v0, 0x194

    if-eq p0, v0, :cond_0

    const/16 v0, 0x198

    if-eq p0, v0, :cond_0

    const/16 v0, 0x1ad

    if-eq p0, v0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method public static declared-synchronized markCloudDirty(Landroid/content/Context;)V
    .locals 8

    const-class v0, Lcom/supertws/dubokutv/CloudSyncClient;

    monitor-enter v0

    .line 126
    :try_start_0
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 127
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v1

    if-eqz v1, :cond_0

    .line 128
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v1

    .line 129
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    const-string v3, "cloudDirtyRevision"

    const-string v4, "cloudDirtyRevision"

    const-wide/16 v5, 0x0

    invoke-interface {v1, v4, v5, v6}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v4

    const-wide/16 v6, 0x1

    add-long/2addr v4, v6

    invoke-interface {v2, v3, v4, v5}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v2, "cloudDirty"

    .line 130
    const/4 v3, 0x1

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 131
    invoke-static {p0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 133
    :cond_0
    monitor-exit v0

    return-void

    .line 125
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method public static markPauseUrgent()V
    .locals 4

    .line 148
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    const-wide/16 v2, 0x2710

    add-long/2addr v0, v2

    sput-wide v0, Lcom/supertws/dubokutv/CloudSyncClient;->pauseUrgentUntilMs:J

    .line 149
    return-void
.end method

.method public static mergeFamilies(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONArray;Z)Lorg/json/JSONObject;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 702
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 703
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "action"

    invoke-virtual {v0, v1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "sourceCodes"

    invoke-virtual {v0, v1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p3

    .line 704
    const-string v0, "cleanup"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_0

    const-string p2, "confirmed"

    invoke-virtual {p3, p2, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 705
    :cond_0
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p4, "/v1/families/"

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p2, "/merge"

    invoke-virtual {p0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0, p1, p3}, Lcom/supertws/dubokutv/CloudSyncClient;->postJson(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p0

    .line 706
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 707
    return-object p0
.end method

.method public static needsPersistentSync(Landroid/content/Context;)Z
    .locals 2

    .line 141
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 142
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result p0

    const/4 v0, 0x0

    if-eqz p0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v1, "cloudDirty"

    invoke-interface {p0, v1, v0}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p0

    if-eqz p0, :cond_0

    .line 143
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v1, "cloudAuthRejected"

    invoke-interface {p0, v1, v0}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p0

    if-nez p0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    nop

    .line 142
    :goto_0
    return v0
.end method

.method private static networkErrorName(Ljava/lang/Throwable;)Ljava/lang/String;
    .locals 3

    .line 913
    move-object v0, p0

    .line 914
    :goto_0
    invoke-virtual {v0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object v1

    if-eqz v1, :cond_0

    invoke-virtual {v0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object v1

    if-eq v1, v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object v0

    goto :goto_0

    .line 915
    :cond_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    if-ne v0, p0, :cond_1

    const-string p0, ""

    goto :goto_1

    :cond_1
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "_"

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :goto_1
    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static nextBackoff()J
    .locals 3

    .line 442
    const/4 v0, 0x4

    new-array v0, v0, [J

    fill-array-data v0, :array_0

    .line 443
    sget v1, Lcom/supertws/dubokutv/CloudSyncClient;->retryCount:I

    add-int/lit8 v2, v1, 0x1

    sput v2, Lcom/supertws/dubokutv/CloudSyncClient;->retryCount:I

    const/4 v2, 0x3

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    aget-wide v1, v0, v1

    return-wide v1

    :array_0
    .array-data 8
        0xea60
        0x1d4c0
        0x493e0
        0xdbba0
    .end array-data
.end method

.method public static onActivityPause()V
    .locals 1

    .line 153
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->markPauseUrgent()V

    .line 154
    const/4 v0, 0x1

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 155
    return-void
.end method

.method public static onCommittedSave()V
    .locals 1

    .line 122
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 123
    return-void
.end method

.method public static onCommittedSave(Z)V
    .locals 10

    .line 158
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    .line 159
    if-nez v0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 160
    :cond_0
    if-nez v0, :cond_1

    return-void

    .line 161
    :cond_1
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 162
    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v1

    invoke-virtual {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->isCloudSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_2

    return-void

    .line 163
    :cond_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v2, "cloudDirty"

    const/4 v3, 0x1

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 164
    invoke-static {v0}, Lcom/supertws/dubokutv/ProgressSyncJobService;->schedule(Landroid/content/Context;)V

    .line 165
    invoke-virtual {v0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    .line 167
    sget-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 168
    :try_start_0
    sget-wide v4, Lcom/supertws/dubokutv/CloudSyncClient;->cloudGeneration:J

    .line 169
    sget-wide v6, Lcom/supertws/dubokutv/CloudSyncClient;->captureVersion:J

    const-wide/16 v8, 0x1

    add-long/2addr v6, v8

    sput-wide v6, Lcom/supertws/dubokutv/CloudSyncClient;->captureVersion:J

    .line 170
    sget-boolean v2, Lcom/supertws/dubokutv/CloudSyncClient;->captureImmediate:Z

    if-nez p0, :cond_4

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    sget-wide v8, Lcom/supertws/dubokutv/CloudSyncClient;->pauseUrgentUntilMs:J

    cmp-long p0, v6, v8

    if-gez p0, :cond_3

    goto :goto_0

    :cond_3
    const/4 p0, 0x0

    goto :goto_1

    :cond_4
    :goto_0
    const/4 p0, 0x1

    :goto_1
    or-int/2addr p0, v2

    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->captureImmediate:Z

    .line 171
    sget-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->capturePending:Z

    if-eqz p0, :cond_5

    monitor-exit v1

    return-void

    .line 172
    :cond_5
    sput-boolean v3, Lcom/supertws/dubokutv/CloudSyncClient;->capturePending:Z

    .line 173
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 174
    sget-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->CAPTURE_QUEUE:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lcom/supertws/dubokutv/CloudSyncClient$1;

    invoke-direct {v1, v4, v5, v0}, Lcom/supertws/dubokutv/CloudSyncClient$1;-><init>(JLandroid/content/Context;)V

    invoke-interface {p0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 196
    return-void

    .line 173
    :catchall_0
    move-exception p0

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method public static onNetworkAvailable(Landroid/content/Context;)V
    .locals 3

    .line 136
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 137
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "cloudDirty"

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;)V

    .line 138
    :cond_0
    return-void
.end method

.method private static open(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 844
    new-instance v0, Ljava/net/URL;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "https://cleantv-r2-sync.jerry-shao.workers.dev"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 845
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    check-cast p1, Ljava/net/HttpURLConnection;

    .line 846
    invoke-static {p1}, Lcom/supertws/dubokutv/CloudSyncClient;->configureTls(Ljava/net/HttpURLConnection;)V

    .line 847
    invoke-virtual {p1, p0}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 v0, 0xfa0

    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v0, 0x1388

    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 848
    const-string v0, "Accept"

    const-string v1, "application/json"

    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 849
    if-eqz p2, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Bearer "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v0, "Authorization"

    invoke-virtual {p1, v0, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 850
    :cond_0
    const-string p2, "POST"

    invoke-virtual {p0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_1

    const-string p2, "PUT"

    invoke-virtual {p0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_2

    :cond_1
    const-string p0, "Content-Type"

    const-string p2, "application/json; charset=utf-8"

    invoke-virtual {p1, p0, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 851
    :cond_2
    return-object p1
.end method

.method private static payloadBytes(Lorg/json/JSONObject;)I
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 787
    invoke-virtual {p0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    const-string v0, "UTF-8"

    invoke-virtual {p0, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p0

    array-length p0, p0

    return p0
.end method

.method static pendingDrainDelay(JZ)J
    .locals 0

    .line 434
    if-eqz p2, :cond_0

    const-wide/16 p0, 0x0

    :cond_0
    return-wide p0
.end method

.method private static postJson(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 711
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 712
    const-string v0, "POST"

    invoke-virtual {p2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p0, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient;->requestDetailed(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;

    move-result-object p0

    .line 713
    iget p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    const/16 p2, 0xc8

    if-lt p1, p2, :cond_0

    iget p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    const/16 p2, 0x12c

    if-ge p1, p2, :cond_0

    .line 717
    new-instance p1, Lorg/json/JSONObject;

    iget-object p0, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->errorBody:Ljava/lang/String;

    invoke-direct {p1, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    return-object p1

    .line 714
    :cond_0
    iget-object p0, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->errorBody:Ljava/lang/String;

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->safeWorkerErrorBody(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 715
    new-instance p1, Ljava/lang/IllegalStateException;

    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p0, "error"

    const-string v0, "request_failed"

    invoke-virtual {p2, p0, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method public static put(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)Z
    .locals 2

    .line 738
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    .line 739
    :cond_0
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/CloudSyncClient;->putStatus(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I

    move-result p0

    const/16 p1, 0xcc

    if-ne p0, p1, :cond_1

    const/4 v1, 0x1

    :cond_1
    return v1
.end method

.method private static putStatus(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I
    .locals 6

    .line 743
    const-string v0, "R2Sync"

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_0

    return v2

    .line 745
    :cond_0
    :try_start_0
    invoke-virtual {p0}, Lcom/supertws/dubokutv/ProgressSnapshot;->toJson()Lorg/json/JSONObject;

    move-result-object v1

    .line 746
    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->fitPayload(Lorg/json/JSONObject;)Z

    move-result v3

    if-nez v3, :cond_1

    .line 747
    const-string p0, "Snapshot upload HTTP 413 body={\"error\":\"payload_too_large\"}"

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 748
    const/16 p0, 0x19d

    return p0

    .line 750
    :cond_1
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    .line 751
    const-string v3, "PUT"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "/v2/sync/"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget-object v5, p0, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-static {v5}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "/"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget-object p0, p0, Lcom/supertws/dubokutv/ProgressSnapshot;->deviceId:Ljava/lang/String;

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->enc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v4, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v3, p0, p1, v1}, Lcom/supertws/dubokutv/CloudSyncClient;->requestDetailed(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;

    move-result-object p0

    .line 752
    iget p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    const/16 v1, 0xcc

    if-ne p1, v1, :cond_2

    return v1

    .line 753
    :cond_2
    iget p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    const/16 v1, 0x191

    if-eq p1, v1, :cond_3

    iget p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    const/16 v1, 0x194

    if-ne p1, v1, :cond_4

    :cond_3
    const/4 p1, 0x0

    sput-object p1, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;

    .line 754
    :cond_4
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Snapshot upload HTTP "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " body="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->errorBody:Ljava/lang/String;

    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->safeWorkerErrorBody(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 755
    iget p0, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return p0

    .line 756
    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Snapshot upload deferred: "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 757
    return v2
.end method

.method private static read(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 920
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x1000

    new-array v1, v1, [B

    .line 921
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_0

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 922
    :cond_0
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    const-string p0, "UTF-8"

    invoke-virtual {v0, p0}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static redeemJoinCode(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 694
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 695
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "joinCode"

    invoke-virtual {v0, v1, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v0, "/v1/families/join"

    const/4 v1, 0x0

    invoke-static {v0, v1, p0}, Lcom/supertws/dubokutv/CloudSyncClient;->postJson(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p0

    .line 696
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->requireCloudSyncEnabled()V

    .line 697
    return-object p0
.end method

.method public static registerFamily(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 10

    .line 632
    const-string v0, "R2Sync"

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_0

    return v2

    .line 633
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v1

    const-string v3, "cloudAuthRejected"

    invoke-interface {v1, v3, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    if-eqz v1, :cond_1

    return v2

    .line 634
    :cond_1
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v4, "\u0000"

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 635
    sget-object v4, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;

    invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    const/4 v5, 0x1

    if-eqz v4, :cond_2

    return v5

    .line 637
    :cond_2
    :try_start_0
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "familyId"

    invoke-virtual {v4, v6, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v4, "familySecret"

    invoke-virtual {p0, v4, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    .line 638
    const-string p1, "POST"

    const-string v4, "/v1/families"

    invoke-virtual {p0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v6, 0x0

    invoke-static {p1, v4, v6, p0}, Lcom/supertws/dubokutv/CloudSyncClient;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p0

    .line 639
    const/16 p1, 0xc8

    if-eq p0, p1, :cond_5

    const/16 p1, 0xc9

    if-ne p0, p1, :cond_3

    goto :goto_0

    .line 643
    :cond_3
    const/16 p1, 0x191

    if-ne p0, p1, :cond_4

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v6

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object p1

    const-string v1, "familyCreatedAt"

    const-wide/16 v8, 0x0

    invoke-interface {p1, v1, v8, v9}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v8

    sub-long/2addr v6, v8

    const-wide/32 v8, 0xea60

    cmp-long p1, v6, v8

    if-ltz p1, :cond_4

    .line 644
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1, v3, v5}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 646
    :cond_4
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Family registration HTTP "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 647
    return v2

    .line 640
    :cond_5
    :goto_0
    sput-object v1, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 641
    return v5

    .line 648
    :catch_0
    move-exception p0

    .line 649
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Family registration deferred: "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 650
    return v2
.end method

.method public static registerFamilyForAuth(Ljava/lang/String;Ljava/lang/String;)V
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 655
    const-string v0, "/v1/families"

    const-string v1, "POST"

    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "familyId"

    invoke-virtual {v2, v3, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "familySecret"

    invoke-virtual {v2, v3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 656
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v3, "\u0000"

    invoke-virtual {p0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 659
    :try_start_0
    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v3, 0x0

    invoke-static {v1, v0, v3, p1}, Lcom/supertws/dubokutv/CloudSyncClient;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    .line 660
    const/16 v4, 0xc8

    if-eq p1, v4, :cond_5

    const/16 v5, 0xc9

    if-ne p1, v5, :cond_0

    goto :goto_2

    .line 664
    :cond_0
    const/16 v6, 0x191

    if-ne p1, v6, :cond_3

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v7

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v9

    const-string v10, "familyCreatedAt"

    const-wide/16 v11, 0x0

    invoke-interface {v9, v10, v11, v12}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v9

    sub-long/2addr v7, v9

    const-wide/32 v9, 0xea60

    cmp-long v11, v7, v9

    if-gez v11, :cond_3

    .line 665
    const/4 v7, 0x4

    new-array v8, v7, [J

    fill-array-data v8, :array_0

    const/4 v9, 0x0

    :goto_0
    if-ge v9, v7, :cond_3

    aget-wide v10, v8, v9

    .line 666
    invoke-static {v10, v11}, Landroid/os/SystemClock;->sleep(J)V

    .line 667
    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, v0, v3, p1}, Lcom/supertws/dubokutv/CloudSyncClient;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    .line 668
    if-eq p1, v4, :cond_2

    if-ne p1, v5, :cond_1

    goto :goto_1

    .line 665
    :cond_1
    add-int/lit8 v9, v9, 0x1

    goto :goto_0

    .line 669
    :cond_2
    :goto_1
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 670
    return-void

    .line 676
    :cond_3
    nop

    .line 677
    if-ne p1, v6, :cond_4

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object p0

    invoke-interface {p0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    const-string v0, "cloudAuthRejected"

    const/4 v1, 0x1

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    invoke-interface {p0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 678
    :cond_4
    new-instance p0, Ljava/lang/IllegalStateException;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "family_registration_http_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 661
    :cond_5
    :goto_2
    :try_start_1
    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->registeredFamilyKey:Ljava/lang/String;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 662
    return-void

    .line 674
    :catch_0
    move-exception p0

    .line 675
    new-instance p1, Ljava/lang/IllegalStateException;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "family_registration_network_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->networkErrorName(Ljava/lang/Throwable;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    :array_0
    .array-data 8
        0x3e8
        0x7d0
        0x1388
        0x2710
    .end array-data
.end method

.method private static request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 791
    invoke-static {p0, p1, p2, p3}, Lcom/supertws/dubokutv/CloudSyncClient;->requestDetailed(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;

    move-result-object p0

    iget p0, p0, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;->code:I

    return p0
.end method

.method private static requestDetailed(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 801
    nop

    .line 802
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    .line 804
    :try_start_0
    invoke-static {p0, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient;->open(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 805
    if-eqz p3, :cond_0

    .line 806
    const/4 p1, 0x1

    :try_start_1
    invoke-virtual {p0, p1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 807
    const-string p1, "UTF-8"

    invoke-virtual {p3, p1}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p1

    .line 808
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/io/OutputStream;->write([B)V

    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V

    .line 810
    :cond_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p1

    .line 811
    const/16 p2, 0x190

    if-lt p1, p2, :cond_1

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p2

    goto :goto_0

    :cond_1
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p2

    .line 812
    :goto_0
    const-string p3, ""
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 813
    if-eqz p2, :cond_2

    .line 814
    :try_start_2
    invoke-static {p2}, Lcom/supertws/dubokutv/CloudSyncClient;->read(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p3
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :try_start_3
    invoke-virtual {p2}, Ljava/io/InputStream;->close()V

    goto :goto_1

    :catchall_0
    move-exception p1

    invoke-virtual {p2}, Ljava/io/InputStream;->close()V

    throw p1

    .line 816
    :cond_2
    :goto_1
    const-string p2, "Date"

    const-wide/16 v0, -0x1

    invoke-virtual {p0, p2, v0, v1}, Ljava/net/HttpURLConnection;->getHeaderFieldDate(Ljava/lang/String;J)J

    move-result-wide v1

    .line 817
    const-wide/16 v5, 0x0

    cmp-long p2, v1, v5

    if-lez p2, :cond_3

    .line 818
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    invoke-static/range {v0 .. v6}, Lcom/supertws/dubokutv/FamilyClock;->observeServerTime(Landroid/content/Context;JJJ)V

    .line 819
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->syncLanClock()V

    .line 821
    :cond_3
    new-instance p2, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;

    invoke-direct {p2, p1, p3}, Lcom/supertws/dubokutv/CloudSyncClient$RequestResult;-><init>(ILjava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 822
    if-eqz p0, :cond_4

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 821
    :cond_4
    return-object p2

    .line 822
    :catchall_1
    move-exception p1

    goto :goto_2

    :catchall_2
    move-exception p1

    const/4 p0, 0x0

    :goto_2
    if-eqz p0, :cond_5

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_5
    throw p1
.end method

.method private static requireCloudSyncEnabled()V
    .locals 2

    .line 117
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->cloudSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 118
    return-void

    .line 117
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "cloud_sync_disabled"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static safeWorkerErrorBody(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 826
    const-string v0, "{\"error\":\"unknown\"}"

    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x80

    if-le v1, v2, :cond_0

    goto/16 :goto_3

    .line 828
    :cond_0
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p0, "error"

    const-string v2, ""

    invoke-virtual {v1, p0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 829
    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I

    move-result v1

    sparse-switch v1, :sswitch_data_0

    :cond_1
    goto/16 :goto_0

    :sswitch_0
    const-string v1, "invalid_request"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x0

    goto/16 :goto_1

    :sswitch_1
    const-string v1, "invalid_join_code"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xa

    goto/16 :goto_1

    :sswitch_2
    const-string v1, "payload_too_large"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x3

    goto/16 :goto_1

    :sswitch_3
    const-string v1, "invalid_snapshot"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x2

    goto/16 :goto_1

    :sswitch_4
    const-string v1, "family_read_failed"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x12

    goto/16 :goto_1

    :sswitch_5
    const-string v1, "not_found"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x9

    goto/16 :goto_1

    :sswitch_6
    const-string v1, "source_snapshot_unavailable"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xd

    goto/16 :goto_1

    :sswitch_7
    const-string v1, "family_conflict"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x6

    goto/16 :goto_1

    :sswitch_8
    const-string v1, "internal_error"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x8

    goto/16 :goto_1

    :sswitch_9
    const-string v1, "merge_copy_required"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xf

    goto/16 :goto_1

    :sswitch_a
    const-string v1, "unauthorized"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x4

    goto :goto_1

    :sswitch_b
    const-string v1, "invalid_path"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x5

    goto :goto_1

    :sswitch_c
    const-string v1, "invalid_json"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x1

    goto :goto_1

    :sswitch_d
    const-string v1, "invalid_family_order"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xb

    goto :goto_1

    :sswitch_e
    const-string v1, "merge_cleanup_failed"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x11

    goto :goto_1

    :sswitch_f
    const-string v1, "merge_copy_failed"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x10

    goto :goto_1

    :sswitch_10
    const-string v1, "join_code_unavailable"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0x13

    goto :goto_1

    :sswitch_11
    const-string v1, "rate_limited"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v1, 0x7

    goto :goto_1

    :sswitch_12
    const-string v1, "source_changed_recopy_required"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xe

    goto :goto_1

    :sswitch_13
    const-string v1, "duplicate_source"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/16 v1, 0xc

    goto :goto_1

    :goto_0
    const/4 v1, -0x1

    :goto_1
    packed-switch v1, :pswitch_data_0

    .line 838
    goto :goto_2

    .line 837
    :pswitch_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "{\"error\":\""

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v1, "\"}"

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 838
    :goto_2
    return-object v0

    .line 840
    :catch_0
    move-exception p0

    return-object v0

    .line 826
    :cond_2
    :goto_3
    const-string p0, "{\"error\":\"unavailable\"}"

    return-object p0

    nop

    :sswitch_data_0
    .sparse-switch
        -0x7e739a31 -> :sswitch_13
        -0x6b3f85d9 -> :sswitch_12
        -0x60e696c5 -> :sswitch_11
        -0x5fc1588d -> :sswitch_10
        -0x3e20d40 -> :sswitch_f
        0x6920d1f -> :sswitch_e
        0x1901cbfb -> :sswitch_d
        0x1f685630 -> :sswitch_c
        0x1f6acd6d -> :sswitch_b
        0x250258f4 -> :sswitch_a
        0x2cbaf562 -> :sswitch_9
        0x2e6e3a06 -> :sswitch_8
        0x4220924d -> :sswitch_7
        0x5e14e7f9 -> :sswitch_6
        0x604afb16 -> :sswitch_5
        0x6ebe26ab -> :sswitch_4
        0x70cb5b0c -> :sswitch_3
        0x7c47531f -> :sswitch_2
        0x7cc5579a -> :sswitch_1
        0x7e34a447 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
    .end packed-switch
.end method

.method private static scheduleDrainLocked(JZ)V
    .locals 3

    .line 423
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->drainRunnable:Ljava/lang/Runnable;

    if-nez v0, :cond_0

    return-void

    .line 424
    :cond_0
    sput-boolean p2, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRetryBackoff:Z

    .line 425
    const-wide/16 v1, 0x0

    cmp-long p2, p0, v1

    if-lez p2, :cond_1

    sget-object p2, Lcom/supertws/dubokutv/CloudSyncClient;->UPLOAD_QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    sget-object v1, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {p2, v0, p0, p1, v1}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object p0

    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    goto :goto_0

    .line 427
    :cond_1
    const/4 p0, 0x0

    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledDrain:Ljava/util/concurrent/ScheduledFuture;

    .line 428
    const/4 p0, 0x0

    sput-boolean p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledRetryBackoff:Z

    .line 429
    sget-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->UPLOAD_QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    invoke-interface {p0, v0}, Ljava/util/concurrent/ScheduledExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 431
    :goto_0
    return-void
.end method

.method private static scheduleFailedPeerRetryLocked(Ljava/util/Set;J)V
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;J)V"
        }
    .end annotation

    .line 524
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    if-eqz v0, :cond_0

    const/4 v1, 0x0

    invoke-interface {v0, v1}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 525
    :cond_0
    const/4 v0, 0x4

    new-array v0, v0, [J

    fill-array-data v0, :array_0

    .line 526
    sget v1, Lcom/supertws/dubokutv/CloudSyncClient;->peerRetryCount:I

    add-int/lit8 v2, v1, 0x1

    sput v2, Lcom/supertws/dubokutv/CloudSyncClient;->peerRetryCount:I

    const/4 v2, 0x3

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    aget-wide v1, v0, v1

    .line 527
    sget-object v0, Lcom/supertws/dubokutv/CloudSyncClient;->QUEUE:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v3, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;

    new-instance v4, Ljava/util/LinkedHashSet;

    invoke-direct {v4, p0}, Ljava/util/LinkedHashSet;-><init>(Ljava/util/Collection;)V

    invoke-direct {v3, v4, p1, p2}, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;-><init>(Ljava/util/Set;J)V

    sget-object p0, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v0, v3, v1, v2, p0}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object p0

    sput-object p0, Lcom/supertws/dubokutv/CloudSyncClient;->scheduledPeerRetry:Ljava/util/concurrent/ScheduledFuture;

    .line 529
    return-void

    :array_0
    .array-data 8
        0xea60
        0x1d4c0
        0x493e0
        0xdbba0
    .end array-data
.end method

.method static shouldPreemptDrain(ZZ)Z
    .locals 0

    .line 438
    if-eqz p0, :cond_0

    if-nez p1, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static workerTrustManager()Ljavax/net/ssl/X509TrustManager;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 876
    invoke-static {}, Ljavax/net/ssl/TrustManagerFactory;->getDefaultAlgorithm()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljavax/net/ssl/TrustManagerFactory;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/TrustManagerFactory;

    move-result-object v0

    .line 877
    const/4 v1, 0x0

    move-object v2, v1

    check-cast v2, Ljava/security/KeyStore;

    invoke-virtual {v0, v1}, Ljavax/net/ssl/TrustManagerFactory;->init(Ljava/security/KeyStore;)V

    .line 878
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->findTrustManager(Ljavax/net/ssl/TrustManagerFactory;)Ljavax/net/ssl/X509TrustManager;

    move-result-object v0

    .line 880
    sget-object v2, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    invoke-virtual {v2}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v2

    sget-object v3, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    invoke-virtual {v3}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    const-string v4, "isrg_root_x1"

    const-string v5, "raw"

    invoke-virtual {v2, v4, v5, v3}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v2

    .line 881
    if-eqz v2, :cond_0

    .line 882
    sget-object v3, Lcom/supertws/dubokutv/CloudSyncClient;->appContext:Landroid/content/Context;

    invoke-virtual {v3}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v3

    invoke-virtual {v3, v2}, Landroid/content/res/Resources;->openRawResource(I)Ljava/io/InputStream;

    move-result-object v2

    .line 884
    :try_start_0
    const-string v3, "X.509"

    invoke-static {v3}, Ljava/security/cert/CertificateFactory;->getInstance(Ljava/lang/String;)Ljava/security/cert/CertificateFactory;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/security/cert/CertificateFactory;->generateCertificate(Ljava/io/InputStream;)Ljava/security/cert/Certificate;

    move-result-object v3

    check-cast v3, Ljava/security/cert/X509Certificate;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 885
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    .line 887
    invoke-static {}, Ljava/security/KeyStore;->getDefaultType()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Ljava/security/KeyStore;->getInstance(Ljava/lang/String;)Ljava/security/KeyStore;

    move-result-object v2

    .line 888
    invoke-virtual {v2, v1, v1}, Ljava/security/KeyStore;->load(Ljava/io/InputStream;[C)V

    .line 889
    const-string v1, "isrg-root-x1"

    invoke-virtual {v2, v1, v3}, Ljava/security/KeyStore;->setCertificateEntry(Ljava/lang/String;Ljava/security/cert/Certificate;)V

    .line 890
    invoke-static {}, Ljavax/net/ssl/TrustManagerFactory;->getDefaultAlgorithm()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ljavax/net/ssl/TrustManagerFactory;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/TrustManagerFactory;

    move-result-object v1

    .line 891
    invoke-virtual {v1, v2}, Ljavax/net/ssl/TrustManagerFactory;->init(Ljava/security/KeyStore;)V

    .line 892
    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->findTrustManager(Ljavax/net/ssl/TrustManagerFactory;)Ljavax/net/ssl/X509TrustManager;

    move-result-object v1

    .line 893
    new-instance v2, Lcom/supertws/dubokutv/CloudSyncClient$4;

    invoke-direct {v2, v0, v1}, Lcom/supertws/dubokutv/CloudSyncClient$4;-><init>(Ljavax/net/ssl/X509TrustManager;Ljavax/net/ssl/X509TrustManager;)V

    return-object v2

    .line 885
    :catchall_0
    move-exception v0

    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    throw v0

    .line 881
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "worker_trust_anchor_missing"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method
