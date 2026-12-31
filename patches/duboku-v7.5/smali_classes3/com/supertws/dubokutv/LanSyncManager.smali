.class public Lcom/supertws/dubokutv/LanSyncManager;
.super Ljava/lang/Object;
.source "LanSyncManager.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;,
        Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;,
        Lcom/supertws/dubokutv/LanSyncManager$IncomingRejectedHandler;,
        Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;
    }
.end annotation


# static fields
.field private static final ACK_TIMEOUT_MS:J = 0xbb8L

.field private static final CLOCK_PROBE_INTERVAL_MS:J = 0x1b7740L

.field private static final DISCOVERY_NONCE_TTL_MS:J = 0x3a98L

.field private static final EP_PATTERN:Ljava/util/regex/Pattern;

.field private static final INCOMING_DEDUPE_TTL_MS:J = 0x493e0L

.field private static final MAX_DISCOVERY_NONCES:I = 0x20

.field private static final MAX_INCOMING_DEDUPE:I = 0x100

.field private static final MAX_INCOMING_QUEUE:I = 0x40

.field private static final MAX_RECEIVER_RETRIES:I = 0x6

.field private static final PORT:I = 0x2694

.field private static final RECEIVER_RETRY_BASE_MS:J = 0x3e8L

.field private static final RECEIVER_RETRY_MAX_MS:J = 0x7530L

.field private static final RECEIVER_RETRY_STEADY_MS:J = 0xea60L

.field private static final RESUME_AUTO_NEXT_THRESHOLD_MS:J = 0x186a0L

.field private static final RESUME_SYNC_HOLD_MS:J = 0xfa0L

.field private static final SYNC_RESPONSE_DEBOUNCE_MS:J = 0x7d0L

.field private static final TAG:Ljava/lang/String; = "LanSyncManager"

.field private static clockReady:Z

.field private static lastRevision:J

.field public static volatile sActiveActivity:Landroid/app/Activity;

.field public static volatile sActiveExoPlayer:Ljava/lang/Object;

.field public static volatile sActiveRefreshCallback:Ljava/lang/Object;

.field public static volatile sActiveVideoAddress:Ljava/lang/Object;

.field private static final sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field private static volatile sClockRefresh:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field

.field static volatile sCurrentDeviceId:Ljava/lang/String;

.field static final sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field static final sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

.field static final sIncomingExecutor:Ljava/util/concurrent/ThreadPoolExecutor;

.field static final sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field static final sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field private static volatile sInstance:Lcom/supertws/dubokutv/LanSyncManager;

.field private static volatile sLastClockProbeAt:J

.field private static sLastFinalFlushAt:J

.field private static sLastFinalFlushEpisode:Ljava/lang/String;

.field private static sLastFinalFlushName:Ljava/lang/String;

.field private static sLastFinalFlushPosition:J

.field private static volatile sLastIncomingSyncResponseAt:J

.field private static volatile sLastRequestSyncTime:J

.field private static volatile sLastResumeKey:Ljava/lang/String;

.field static volatile sLastSentEpisode:Ljava/lang/String;

.field static volatile sLastSentName:Ljava/lang/String;

.field static volatile sLastSentProgressMs:J

.field private static volatile sLatestAckedDirtyRevision:J

.field private static sNetworkCallback:Landroid/net/ConnectivityManager$NetworkCallback;

.field private static sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

.field private static sPendingHandoffName:Ljava/lang/String;

.field static final sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;>;"
        }
    .end annotation
.end field

.field static final sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ConcurrentHashMap<",
            "Ljava/lang/String;",
            "[J>;"
        }
    .end annotation
.end field

.field private static volatile sPendingResumeOffset:J

.field private static volatile sResumeStartedAtMs:J

.field private static volatile sResumeSyncHoldKey:Ljava/lang/String;

.field private static volatile sResumeSyncHoldUntilMs:J

.field public static sRoomDb:Ljava/lang/Object;

.field static final sSendDedupeLock:Ljava/lang/Object;

.field static final sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

.field public static final sSyncVersionFlow:Lkotlinx/coroutines/flow/r2;

.field private static final writes:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Lpa/c;",
            "Lcom/supertws/dubokutv/SyncVersion;",
            ">;"
        }
    .end annotation
.end field


# instance fields
.field final mContext:Landroid/content/Context;

.field mReceiverGeneration:J

.field mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field

.field mReceiverRetryCount:I

.field volatile mReceiverRunning:Z

.field volatile mReceiverSocket:Ljava/net/DatagramSocket;


# direct methods
.method static constructor <clinit>()V
    .locals 12

    .line 52
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v1, Landroid/os/Build;->SERIAL:Ljava/lang/String;

    if-eqz v1, :cond_0

    sget-object v1, Landroid/os/Build;->SERIAL:Ljava/lang/String;

    goto :goto_0

    :cond_0
    const-string v1, "tv"

    :goto_0
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 53
    const-string v0, "(\\d+)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->EP_PATTERN:Ljava/util/regex/Pattern;

    .line 55
    new-instance v0, Lcom/supertws/dubokutv/HandoffProgress;

    invoke-direct {v0}, Lcom/supertws/dubokutv/HandoffProgress;-><init>()V

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    .line 58
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sSendDedupeLock:Ljava/lang/Object;

    .line 59
    const/4 v0, 0x0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentName:Ljava/lang/String;

    .line 60
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentEpisode:Ljava/lang/String;

    .line 61
    const-wide/16 v1, -0x1

    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentProgressMs:J

    .line 62
    const-wide/16 v3, 0x0

    sput-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastRequestSyncTime:J

    .line 64
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    .line 65
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 66
    sput-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 67
    sput-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    .line 68
    sput-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 78
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadScheduledExecutor()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v3

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    .line 79
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    .line 80
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    .line 81
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    .line 108
    new-instance v3, Ljava/util/concurrent/ThreadPoolExecutor;

    const/4 v5, 0x1

    const/4 v6, 0x1

    const-wide/16 v7, 0x0

    sget-object v9, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    new-instance v10, Ljava/util/concurrent/LinkedBlockingQueue;

    const/16 v4, 0x40

    invoke-direct {v10, v4}, Ljava/util/concurrent/LinkedBlockingQueue;-><init>(I)V

    new-instance v11, Lcom/supertws/dubokutv/LanSyncManager$IncomingRejectedHandler;

    invoke-direct {v11}, Lcom/supertws/dubokutv/LanSyncManager$IncomingRejectedHandler;-><init>()V

    move-object v4, v3

    invoke-direct/range {v4 .. v11}, Ljava/util/concurrent/ThreadPoolExecutor;-><init>(IIJLjava/util/concurrent/TimeUnit;Ljava/util/concurrent/BlockingQueue;Ljava/util/concurrent/RejectedExecutionHandler;)V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingExecutor:Ljava/util/concurrent/ThreadPoolExecutor;

    .line 112
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    .line 113
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    .line 114
    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sLatestAckedDirtyRevision:J

    .line 115
    new-instance v3, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v3}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;

    .line 121
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    .line 122
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveActivity:Landroid/app/Activity;

    .line 123
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 124
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    .line 127
    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushPosition:J

    .line 1646
    new-instance v1, Ljava/util/WeakHashMap;

    invoke-direct {v1}, Ljava/util/WeakHashMap;-><init>()V

    .line 1647
    invoke-static {v1}, Ljava/util/Collections;->synchronizedMap(Ljava/util/Map;)Ljava/util/Map;

    move-result-object v1

    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->writes:Ljava/util/Map;

    .line 1711
    const/4 v1, 0x0

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v1}, Lkotlinx/coroutines/flow/j;->b(Ljava/lang/Object;)Lkotlinx/coroutines/flow/r2;

    move-result-object v1

    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sSyncVersionFlow:Lkotlinx/coroutines/flow/r2;

    .line 1713
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sRoomDb:Ljava/lang/Object;

    return-void
.end method

.method private constructor <init>(Landroid/content/Context;)V
    .locals 2

    .line 130
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 42
    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 44
    iput v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    .line 46
    const-wide/16 v0, 0x0

    iput-wide v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    .line 131
    iput-object p1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    .line 132
    return-void
.end method

.method static acceptRemote(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)V
    .locals 12

    .line 1632
    move-object v9, p0

    move-wide/from16 v10, p5

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    move-object v1, p0

    move-object v2, p1

    move-wide v3, p2

    move-object/from16 v5, p4

    move-wide/from16 v6, p5

    move-object/from16 v8, p7

    invoke-virtual/range {v0 .. v8}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 1633
    :cond_0
    sget-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J

    invoke-static {v0, v1, v10, v11}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J

    .line 1634
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1635
    instance-of v1, v0, Lqa/f0;

    if-eqz v1, :cond_1

    check-cast v0, Lqa/f0;

    iget-object v0, v0, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 1636
    sget-object v0, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    invoke-virtual {v0, p0, v10, v11}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->block(Ljava/lang/String;J)V

    .line 1637
    :cond_1
    return-void
.end method

.method static synthetic access$000(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 37
    invoke-direct {p0, p1, p2}, Lcom/supertws/dubokutv/LanSyncManager;->handleIncomingJson(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$100(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 37
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$200(Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;
    .locals 0

    .line 37
    invoke-static {p0}, Lcom/supertws/dubokutv/LanSyncManager;->owner(Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$300(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 0

    .line 37
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacketResult(Ljava/lang/String;Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private static declared-synchronized allocateRevision(J)J
    .locals 5

    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 1609
    :try_start_0
    sget-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    invoke-static {p0, p1, v1, v2}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p0

    sput-wide p0, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit v0

    return-wide p0

    .line 1609
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method static announceFamilyAndSyncNow(Landroid/content/Context;)V
    .locals 2

    .line 389
    if-eqz p0, :cond_1

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_2

    .line 391
    :cond_0
    :try_start_0
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p0

    .line 392
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 393
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 394
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->registerDiscoveryNonce()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lcom/supertws/dubokutv/FamilyIdentity;->discover(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p0

    invoke-virtual {p0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v0, 0x0

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 397
    goto :goto_0

    .line 395
    :catch_0
    move-exception p0

    .line 396
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Family announce deferred: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string v0, "LanSyncManager"

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 398
    :goto_0
    const-wide/16 v0, 0x1f4

    :try_start_1
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_1

    :catch_1
    move-exception p0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    .line 399
    :goto_1
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncFromLan()V

    .line 400
    return-void

    .line 389
    :cond_1
    :goto_2
    return-void
.end method

.method private static applyHandoff(Ljava/lang/Object;Z)Z
    .locals 6

    .line 1253
    const/4 v0, 0x0

    if-eqz p0, :cond_b

    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    if-nez v1, :cond_0

    goto/16 :goto_4

    .line 1254
    :cond_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    check-cast v1, Lqa/f0;

    .line 1255
    sget-object v2, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v3

    invoke-virtual {v2, v3}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->initialize(Landroid/content/Context;)V

    .line 1256
    if-eqz p1, :cond_1

    sget-object p1, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    iget-object v2, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p1, v2}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->onUserPlay(Ljava/lang/String;)V

    .line 1257
    :cond_1
    check-cast p0, Landroidx/media3/exoplayer/h0;

    .line 1258
    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v2, v1, Lqa/f0;->b:Ljava/lang/String;

    iget-object v3, v1, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {p0}, Landroidx/media3/exoplayer/h0;->M()J

    move-result-wide v4

    invoke-virtual {p1, v2, v3, v4, v5}, Lcom/supertws/dubokutv/HandoffProgress;->select(Ljava/lang/String;Ljava/lang/String;J)Lcom/supertws/dubokutv/HandoffProgress$Record;

    move-result-object v2

    .line 1259
    if-nez v2, :cond_2

    return v0

    .line 1260
    :cond_2
    iget-object v3, v2, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    iget-object v4, v1, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_4

    .line 1261
    iget-object v3, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p1, v3, v2, v0}, Lcom/supertws/dubokutv/HandoffProgress;->claim(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;Z)Z

    move-result v3

    if-nez v3, :cond_3

    return v0

    .line 1262
    :cond_3
    iget-wide v3, v2, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    const/4 v5, 0x5

    invoke-virtual {p0, v5, v3, v4}, Landroidx/compose/foundation/layout/s0;->s(IJ)V

    .line 1263
    iget-object p0, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p1, p0, v2}, Lcom/supertws/dubokutv/HandoffProgress;->applied(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)V

    .line 1264
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string p1, "\u5df2\u540c\u6b65\u5230 "

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    iget-wide v1, v2, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    const-wide/16 v3, 0x3e8

    div-long/2addr v1, v3

    invoke-virtual {p0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, "\u79d2"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/LanSyncManager;->showToast(Ljava/lang/String;)V

    .line 1265
    return v0

    .line 1267
    :cond_4
    nop

    .line 1268
    iget-object p0, v1, Lqa/f0;->n:Ljava/util/List;

    .line 1269
    const/4 p1, 0x0

    if-eqz p0, :cond_6

    .line 1270
    invoke-interface {p0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_6

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    .line 1271
    check-cast v3, Lqa/s;

    .line 1272
    iget-object v4, v2, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    iget-object v5, v3, Lqa/s;->b:Ljava/lang/String;

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_5

    iget-object p0, v3, Lqa/s;->a:Ljava/lang/String;

    goto :goto_1

    .line 1273
    :cond_5
    goto :goto_0

    .line 1275
    :cond_6
    move-object p0, p1

    :goto_1
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    if-eqz v3, :cond_9

    if-eqz p0, :cond_9

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_7

    goto :goto_2

    .line 1276
    :cond_7
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v4, v1, Lqa/f0;->b:Ljava/lang/String;

    const/4 v5, 0x1

    invoke-virtual {v3, v4, v2, v5}, Lcom/supertws/dubokutv/HandoffProgress;->claim(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;Z)Z

    move-result v3

    if-nez v3, :cond_8

    return v0

    .line 1277
    :cond_8
    sput-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1278
    iget-object v1, v1, Lqa/f0;->b:Ljava/lang/String;

    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 1280
    :try_start_1
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    check-cast v1, Lrb/k;

    invoke-interface {v1, p0}, Lrb/k;->invoke(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1285
    nop

    .line 1286
    return v5

    .line 1281
    :catchall_0
    move-exception p0

    .line 1282
    :try_start_2
    sput-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1283
    sput-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;

    .line 1284
    throw p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 1275
    :cond_9
    :goto_2
    return v0

    .line 1287
    :catchall_1
    move-exception p0

    .line 1288
    instance-of p1, p0, Ljava/lang/LinkageError;

    const-string v1, "LanSyncManager"

    if-eqz p1, :cond_a

    const-string p1, "LinkageError in checkSyncOnPlay"

    invoke-static {v1, p1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_3

    .line 1289
    :cond_a
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "checkSyncOnPlay error: "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1290
    :goto_3
    return v0

    .line 1253
    :cond_b
    :goto_4
    return v0
.end method

.method public static applyLiveHandoffIfActive()V
    .locals 2

    .line 1215
    :try_start_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    if-eqz v0, :cond_1

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    if-nez v0, :cond_0

    goto :goto_0

    .line 1216
    :cond_0
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda1;

    invoke-direct {v1}, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda1;-><init>()V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 1215
    :cond_1
    :goto_0
    return-void

    .line 1217
    :catchall_0
    move-exception v0

    :goto_1
    nop

    .line 1218
    return-void
.end method

.method static applyLiveHandoffOnMain()V
    .locals 14

    .line 1222
    const-string v0, "LanSyncManager"

    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    .line 1223
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1224
    if-eqz v1, :cond_5

    if-nez v2, :cond_0

    goto/16 :goto_0

    .line 1225
    :cond_0
    check-cast v2, Lqa/f0;

    .line 1226
    move-object v3, v1

    check-cast v3, Landroidx/media3/exoplayer/h0;

    .line 1227
    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v5, v2, Lqa/f0;->b:Ljava/lang/String;

    iget-object v6, v2, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v3}, Landroidx/media3/exoplayer/h0;->M()J

    move-result-wide v7

    invoke-virtual {v4, v5, v6, v7, v8}, Lcom/supertws/dubokutv/HandoffProgress;->select(Ljava/lang/String;Ljava/lang/String;J)Lcom/supertws/dubokutv/HandoffProgress$Record;

    move-result-object v5

    .line 1228
    if-nez v5, :cond_1

    return-void

    .line 1229
    :cond_1
    iget-object v6, v5, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    iget-object v7, v2, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    const/4 v7, 0x0

    if-eqz v6, :cond_4

    sget-object v6, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    if-eqz v6, :cond_4

    .line 1230
    invoke-virtual {v3}, Landroidx/media3/exoplayer/h0;->R()J

    move-result-wide v8

    .line 1231
    const-wide/16 v10, 0x0

    cmp-long v3, v8, v10

    if-gtz v3, :cond_2

    iget-object v3, v2, Lqa/f0;->b:Ljava/lang/String;

    iget-object v6, v2, Lqa/f0;->c:Ljava/lang/String;

    invoke-static {v3, v6}, Lcom/supertws/dubokutv/LanSyncManager;->querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide v8

    :cond_2
    move-wide v10, v8

    .line 1232
    iget-wide v8, v5, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    const/4 v12, 0x1

    iget-object v13, v2, Lqa/f0;->k:Ljava/lang/String;

    invoke-static/range {v8 .. v13}, Lcom/supertws/dubokutv/LanSyncManager;->shouldAutoNextOnResume(JJZLjava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_4

    .line 1233
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Auto-next on live handoff: "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v3, v2, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v3, v2, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " -> next="

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v3, v2, Lqa/f0;->k:Ljava/lang/String;

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1234
    iget-object v1, v2, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v4, v1, v5, v7}, Lcom/supertws/dubokutv/HandoffProgress;->claim(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;Z)Z

    move-result v1

    if-nez v1, :cond_3

    return-void

    .line 1235
    :cond_3
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    check-cast v1, Lrb/k;

    iget-object v3, v2, Lqa/f0;->k:Ljava/lang/String;

    invoke-interface {v1, v3}, Lrb/k;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 1236
    iget-object v1, v2, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v4, v1, v5}, Lcom/supertws/dubokutv/HandoffProgress;->applied(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)V

    .line 1237
    return-void

    .line 1240
    :cond_4
    invoke-static {v1, v7}, Lcom/supertws/dubokutv/LanSyncManager;->applyHandoff(Ljava/lang/Object;Z)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1244
    goto :goto_1

    .line 1224
    :cond_5
    :goto_0
    return-void

    .line 1241
    :catchall_0
    move-exception v1

    .line 1242
    instance-of v2, v1, Ljava/lang/LinkageError;

    if-eqz v2, :cond_6

    const-string v2, "LinkageError in applyLiveHandoffOnMain"

    invoke-static {v0, v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_1

    .line 1243
    :cond_6
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "applyLiveHandoffOnMain error: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1245
    :goto_1
    return-void
.end method

.method public static applyPendingHandoff(Ljava/lang/Object;)V
    .locals 7

    .line 1296
    :try_start_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1297
    if-eqz v0, :cond_4

    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    if-nez v1, :cond_0

    goto :goto_1

    .line 1298
    :cond_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    check-cast v1, Lqa/f0;

    .line 1299
    iget-object v2, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    iget-object v3, v1, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;

    iget-object v3, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1

    goto :goto_0

    .line 1300
    :cond_1
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v3, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v2, v3, v0}, Lcom/supertws/dubokutv/HandoffProgress;->claimPending(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z

    move-result v3

    const/4 v4, 0x0

    if-nez v3, :cond_2

    .line 1301
    sput-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1302
    sput-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;

    .line 1303
    return-void

    .line 1305
    :cond_2
    check-cast p0, Landroidx/compose/foundation/layout/s0;

    iget-wide v5, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    const/4 v3, 0x5

    invoke-virtual {p0, v3, v5, v6}, Landroidx/compose/foundation/layout/s0;->s(IJ)V

    .line 1306
    iget-object p0, v1, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v2, p0, v0}, Lcom/supertws/dubokutv/HandoffProgress;->applied(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)V

    .line 1307
    iget-wide v1, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 1308
    sput-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1309
    sput-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;

    .line 1310
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u5df2\u540c\u6b65\u5230 "

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    iget-object v1, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v1, " "

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    iget-wide v0, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J

    const-wide/16 v2, 0x3e8

    div-long/2addr v0, v2

    invoke-virtual {p0, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, "\u79d2"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/LanSyncManager;->showToast(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1314
    goto :goto_2

    .line 1299
    :cond_3
    :goto_0
    return-void

    .line 1297
    :cond_4
    :goto_1
    return-void

    .line 1311
    :catchall_0
    move-exception p0

    .line 1312
    instance-of v0, p0, Ljava/lang/LinkageError;

    const-string v1, "LanSyncManager"

    if-eqz v0, :cond_5

    const-string v0, "LinkageError in applyPendingHandoff"

    invoke-static {v1, v0, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_2

    .line 1313
    :cond_5
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "applyPendingHandoff error: "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1315
    :goto_2
    return-void
.end method

.method public static broadcastProgress(Ljava/lang/Object;)V
    .locals 2

    .line 951
    const/4 v0, 0x0

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Lcom/supertws/dubokutv/LanSyncManager;->publishPlaybackProgress(Ljava/lang/Object;ZLcom/supertws/dubokutv/SyncVersion;)V

    .line 952
    return-void
.end method

.method public static bumpSyncVersion()V
    .locals 8

    .line 1716
    const-string v0, "b"

    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sRoomDb:Ljava/lang/Object;

    const/4 v2, 0x1

    const-string v3, "LanSyncManager"

    if-eqz v1, :cond_2

    .line 1719
    :try_start_0
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    const-string v4, "g"

    const/4 v5, 0x0

    new-array v6, v5, [Ljava/lang/Class;

    invoke-virtual {v1, v4, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    .line 1720
    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sRoomDb:Ljava/lang/Object;

    new-array v6, v5, [Ljava/lang/Object;

    invoke-virtual {v1, v4, v6}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    .line 1721
    if-eqz v1, :cond_1

    .line 1722
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    new-array v6, v5, [Ljava/lang/Class;

    invoke-virtual {v4, v0, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v4

    .line 1723
    new-array v6, v5, [Ljava/lang/Object;

    invoke-virtual {v4, v1, v6}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 1724
    const-string v4, "Triggered Room invalidationTracker.refreshVersionsSync()"

    invoke-static {v3, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 1729
    :try_start_1
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v4

    .line 1730
    invoke-virtual {v4, v2}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 1731
    invoke-virtual {v4, v1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    .line 1732
    if-eqz v1, :cond_0

    .line 1733
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    const-string v6, "i"

    invoke-virtual {v4, v6}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v4

    .line 1734
    invoke-virtual {v4, v2}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 1735
    invoke-virtual {v4, v1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    .line 1736
    if-eqz v1, :cond_0

    .line 1737
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    new-array v6, v2, [Ljava/lang/Class;

    const-class v7, Ljava/util/Set;

    aput-object v7, v6, v5

    invoke-virtual {v4, v0, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 1738
    new-array v4, v2, [Ljava/lang/Object;

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    invoke-static {v6}, Ljava/util/Collections;->singleton(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v6

    aput-object v6, v4, v5

    invoke-virtual {v0, v1, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 1739
    const-string v0, "Triggered ObservedTableVersions.b for table 0 (records)"

    invoke-static {v3, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1744
    :cond_0
    goto :goto_0

    .line 1742
    :catchall_0
    move-exception v0

    .line 1743
    :try_start_2
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Failed to update ObservedTableVersions: "

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 1748
    :cond_1
    :goto_0
    goto :goto_1

    .line 1746
    :catchall_1
    move-exception v0

    .line 1747
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Failed to refresh Room tracker: "

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1750
    :cond_2
    :goto_1
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sSyncVersionFlow:Lkotlinx/coroutines/flow/r2;

    if-eqz v0, :cond_3

    .line 1752
    :try_start_3
    invoke-virtual {v0}, Lkotlinx/coroutines/flow/r2;->getValue()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    add-int/2addr v1, v2

    .line 1753
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-virtual {v0, v2}, Lkotlinx/coroutines/flow/r2;->j(Ljava/lang/Object;)V

    .line 1754
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "bumpSyncVersion to "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v3, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 1757
    goto :goto_2

    .line 1755
    :catchall_2
    move-exception v0

    .line 1756
    instance-of v1, v0, Ljava/lang/LinkageError;

    if-eqz v1, :cond_3

    const-string v1, "LinkageError in bumpSyncVersion"

    invoke-static {v3, v1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1759
    :cond_3
    :goto_2
    return-void
.end method

.method public static checkSyncOnPlay(Ljava/lang/Object;)Z
    .locals 1

    .line 1248
    const/4 v0, 0x1

    invoke-static {p0, v0}, Lcom/supertws/dubokutv/LanSyncManager;->applyHandoff(Ljava/lang/Object;Z)Z

    move-result p0

    return p0
.end method

.method private static claimIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 17

    .line 324
    move-object/from16 v0, p2

    const/4 v1, 0x1

    if-eqz p1, :cond_e

    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    goto/16 :goto_5

    .line 325
    :cond_0
    invoke-static/range {p0 .. p1}, Lcom/supertws/dubokutv/LanSyncManager;->incomingProgressKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 326
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    .line 327
    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v5}, Ljava/util/concurrent/ConcurrentHashMap;->size()I

    move-result v6

    const/16 v7, 0x100

    const-string v8, "pending"

    if-lt v6, v7, :cond_b

    .line 328
    invoke-virtual {v5}, Ljava/util/concurrent/ConcurrentHashMap;->entrySet()Ljava/util/Set;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_0
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_4

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/util/Map$Entry;

    .line 329
    invoke-interface {v6}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_1

    goto :goto_0

    .line 330
    :cond_1
    invoke-interface {v6}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/lang/String;

    .line 331
    sget-object v10, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v10, v9}, Ljava/util/concurrent/ConcurrentHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Ljava/lang/Long;

    .line 332
    if-eqz v11, :cond_2

    invoke-virtual {v11}, Ljava/lang/Long;->longValue()J

    move-result-wide v12

    sub-long v12, v3, v12

    const-wide/32 v14, 0x493e0

    cmp-long v16, v12, v14

    if-gez v16, :cond_2

    invoke-virtual {v11}, Ljava/lang/Long;->longValue()J

    move-result-wide v11

    cmp-long v13, v3, v11

    if-gez v13, :cond_3

    .line 333
    :cond_2
    sget-object v11, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-interface {v6}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v11, v9, v6}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_3

    invoke-virtual {v10, v9}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 335
    :cond_3
    goto :goto_0

    .line 336
    :cond_4
    :goto_1
    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v5}, Ljava/util/concurrent/ConcurrentHashMap;->size()I

    move-result v6

    if-lt v6, v7, :cond_b

    .line 337
    nop

    .line 338
    nop

    .line 339
    nop

    .line 340
    invoke-virtual {v5}, Ljava/util/concurrent/ConcurrentHashMap;->entrySet()Ljava/util/Set;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v5

    const/4 v6, 0x0

    const-wide v9, 0x7fffffffffffffffL

    move-wide v10, v9

    move-object v9, v6

    :goto_2
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v12

    if-eqz v12, :cond_9

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v12

    check-cast v12, Ljava/util/Map$Entry;

    .line 341
    invoke-interface {v12}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v13

    invoke-virtual {v8, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_5

    goto :goto_2

    .line 342
    :cond_5
    sget-object v13, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-interface {v12}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v14

    invoke-virtual {v13, v14}, Ljava/util/concurrent/ConcurrentHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Ljava/lang/Long;

    .line 343
    if-eqz v13, :cond_6

    invoke-virtual {v13}, Ljava/lang/Long;->longValue()J

    move-result-wide v13

    goto :goto_3

    :cond_6
    const-wide/16 v13, 0x0

    .line 344
    :goto_3
    if-eqz v6, :cond_7

    cmp-long v15, v13, v10

    if-gez v15, :cond_8

    .line 345
    :cond_7
    invoke-interface {v12}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    .line 346
    invoke-interface {v12}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/lang/String;

    .line 347
    move-wide v10, v13

    .line 349
    :cond_8
    goto :goto_2

    .line 350
    :cond_9
    if-nez v6, :cond_a

    goto :goto_4

    .line 351
    :cond_a
    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v5, v6, v9}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_b

    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v5, v6}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 353
    goto :goto_1

    .line 355
    :cond_b
    :goto_4
    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v5, v2, v8}, Ljava/util/concurrent/ConcurrentHashMap;->putIfAbsent(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    .line 356
    if-nez v5, :cond_c

    .line 357
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v3

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 358
    return v1

    .line 360
    :cond_c
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 361
    invoke-virtual {v8, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_d

    if-eqz v0, :cond_d

    .line 362
    move-object/from16 v1, p0

    move-object/from16 v2, p3

    invoke-static {v1, v0, v2, v5}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 364
    :cond_d
    const/4 v0, 0x0

    return v0

    .line 324
    :cond_e
    :goto_5
    return v1
.end method

.method static completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 368
    if-eqz p1, :cond_0

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    .line 369
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->incomingProgressKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 370
    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    const-string v0, "pending"

    invoke-virtual {p1, p0, v0, p2}, Ljava/util/concurrent/ConcurrentHashMap;->replace(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 371
    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p2

    invoke-virtual {p1, p0, p2}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 374
    :cond_0
    return-void
.end method

.method static currentLanEnabled(Landroid/content/Context;)Z
    .locals 0

    .line 1438
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p0

    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result p0

    return p0
.end method

.method private static currentResumeHoldKey()Ljava/lang/String;
    .locals 3

    .line 1092
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    .line 1093
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_0

    return-object v0

    .line 1094
    :cond_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoff:Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 1095
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingHandoffName:Ljava/lang/String;

    .line 1096
    if-eqz v0, :cond_1

    if-eqz v1, :cond_1

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_1

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    invoke-virtual {v2, v1, v0}, Lcom/supertws/dubokutv/HandoffProgress;->isCurrent(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 1097
    iget-object v0, v0, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->resumeHoldKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 1099
    :cond_1
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1100
    if-eqz v0, :cond_2

    .line 1102
    :try_start_0
    check-cast v0, Lqa/f0;

    .line 1103
    iget-object v1, v0, Lqa/f0;->b:Ljava/lang/String;

    iget-object v0, v0, Lqa/f0;->c:Ljava/lang/String;

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->resumeHoldKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v0

    .line 1104
    :catchall_0
    move-exception v0

    .line 1106
    :cond_2
    const/4 v0, 0x0

    return-object v0
.end method

.method private static declared-synchronized ensureClockTable()V
    .locals 2

    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 1601
    :try_start_0
    sget-boolean v1, Lcom/supertws/dubokutv/LanSyncManager;->clockReady:Z

    if-nez v1, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    if-eqz v1, :cond_0

    .line 1602
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    invoke-static {v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->migrateLegacy(Landroid/content/Context;)V

    .line 1603
    const/4 v1, 0x1

    sput-boolean v1, Lcom/supertws/dubokutv/LanSyncManager;->clockReady:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1605
    :cond_0
    monitor-exit v0

    return-void

    .line 1600
    :catchall_0
    move-exception v1

    monitor-exit v0

    throw v1
.end method

.method private static declared-synchronized flushActivePlayback()Z
    .locals 40

    const-class v1, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v1

    .line 1483
    :try_start_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    .line 1484
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1485
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_d

    .line 1486
    const/4 v4, 0x0

    if-eqz v0, :cond_1b

    if-eqz v2, :cond_1b

    if-nez v3, :cond_0

    goto/16 :goto_8

    .line 1487
    :cond_0
    nop

    .line 1488
    nop

    .line 1490
    const/4 v5, 0x0

    :try_start_1
    check-cast v2, Lqa/f0;

    .line 1491
    check-cast v0, Landroidx/media3/exoplayer/h0;

    .line 1492
    invoke-virtual {v0}, Landroidx/media3/exoplayer/h0;->T()I

    move-result v6

    .line 1493
    invoke-static {v6}, Lcom/supertws/dubokutv/PlaybackEvent;->canFlushFinalPosition(I)Z

    move-result v7
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_b

    if-nez v7, :cond_1

    .line 1494
    :try_start_2
    const-string v0, "LanSyncManager"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Final playback flush skipped: player state="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1495
    nop

    .line 1556
    nop

    .line 1557
    nop

    .line 1495
    monitor-exit v1

    return v4

    .line 1551
    :catchall_0
    move-exception v0

    move-object/from16 v22, v5

    goto/16 :goto_6

    .line 1497
    :cond_1
    :try_start_3
    invoke-virtual {v0}, Landroidx/media3/exoplayer/h0;->M()J

    move-result-wide v6

    const-wide v8, 0x7fffffffffffffffL

    invoke-static {v6, v7, v8, v9}, Lcom/supertws/dubokutv/PlaybackEvent;->finalPosition(JJ)J

    move-result-wide v6

    .line 1499
    nop

    .line 1500
    const-wide/16 v22, 0x0

    cmp-long v0, v6, v22

    if-ltz v0, :cond_15

    iget-object v0, v2, Lqa/f0;->b:Ljava/lang/String;

    if-eqz v0, :cond_15

    iget-object v0, v2, Lqa/f0;->c:Ljava/lang/String;

    if-nez v0, :cond_2

    goto/16 :goto_4

    .line 1501
    :cond_2
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v20

    .line 1502
    sget-object v10, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushName:Ljava/lang/String;

    sget-object v11, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushEpisode:Ljava/lang/String;

    sget-wide v12, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushPosition:J

    sget-wide v14, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushAt:J

    iget-object v0, v2, Lqa/f0;->b:Ljava/lang/String;

    iget-object v8, v2, Lqa/f0;->c:Ljava/lang/String;

    move-object/from16 v16, v0

    move-object/from16 v17, v8

    move-wide/from16 v18, v6

    invoke-static/range {v10 .. v21}, Lcom/supertws/dubokutv/PlaybackEvent;->isDuplicateFinalFlush(Ljava/lang/String;Ljava/lang/String;JJLjava/lang/String;Ljava/lang/String;JJ)Z

    move-result v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_b

    const/4 v8, 0x1

    if-eqz v0, :cond_3

    .line 1504
    :try_start_4
    const-string v0, "LanSyncManager"

    const-string v2, "Skipped duplicate final playback flush"

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 1505
    nop

    .line 1556
    nop

    .line 1557
    nop

    .line 1505
    monitor-exit v1

    return v8

    .line 1507
    :cond_3
    :try_start_5
    sget-object v9, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    .line 1508
    invoke-virtual {v9, v3}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->initialize(Landroid/content/Context;)V

    .line 1509
    iget-object v0, v2, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v9, v0}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->blocksFlush(Ljava/lang/String;)Z

    move-result v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_b

    if-eqz v0, :cond_4

    .line 1556
    nop

    .line 1557
    nop

    .line 1509
    monitor-exit v1

    return v4

    .line 1512
    :cond_4
    :try_start_6
    invoke-static {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v20

    .line 1513
    const-class v21, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v21
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_b

    .line 1514
    :try_start_7
    const-string v0, "record_database"

    invoke-virtual {v3, v0, v4, v5}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v15
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_8

    .line 1515
    :try_start_8
    const-string v0, "SELECT id,name,episode,progressInMillis,durationInMillis,createdAt,modifiedAt,videoPageUrl,detailPageUrl,posterUrl FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v10, 0x2

    new-array v11, v10, [Ljava/lang/String;

    iget-object v12, v2, Lqa/f0;->b:Ljava/lang/String;

    aput-object v12, v11, v4

    iget-object v2, v2, Lqa/f0;->c:Ljava/lang/String;

    aput-object v2, v11, v8

    invoke-virtual {v15, v0, v11}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v2
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_7

    .line 1517
    :try_start_9
    invoke-interface {v2}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_6

    if-nez v0, :cond_7

    :try_start_a
    monitor-exit v21
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    .line 1556
    if-eqz v2, :cond_5

    :try_start_b
    invoke-interface {v2}, Landroid/database/Cursor;->close()V

    .line 1557
    :cond_5
    if-eqz v15, :cond_6

    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_d

    .line 1517
    :cond_6
    monitor-exit v1

    return v4

    .line 1538
    :catchall_1
    move-exception v0

    move-object/from16 v22, v2

    move-object v5, v15

    goto/16 :goto_3

    .line 1518
    :cond_7
    :try_start_c
    invoke-interface {v2, v4}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v26

    invoke-interface {v2, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v28

    .line 1519
    const/4 v11, 0x4

    invoke-interface {v2, v11}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v13

    const/4 v12, 0x5

    invoke-interface {v2, v12}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v33

    const/4 v12, 0x6

    invoke-interface {v2, v12}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 1520
    const/4 v12, 0x7

    invoke-interface {v2, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v37

    const/16 v12, 0x8

    invoke-interface {v2, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v38

    const/16 v12, 0x9

    invoke-interface {v2, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v39

    .line 1521
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 1522
    cmp-long v2, v13, v22

    if-lez v2, :cond_13

    const-wide v18, 0x7fffffffffffffffL

    cmp-long v2, v16, v18

    if-nez v2, :cond_8

    move-object v5, v15

    goto/16 :goto_1

    .line 1523
    :cond_8
    :try_start_d
    invoke-static {v6, v7, v13, v14}, Lcom/supertws/dubokutv/PlaybackEvent;->finalPosition(JJ)J

    move-result-wide v29

    .line 1524
    invoke-static {v3}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v2

    const-wide/16 v18, 0x1

    move-wide/from16 v23, v6

    add-long v5, v16, v18

    invoke-static {v2, v3, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    invoke-static {v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->allocateRevision(J)J

    move-result-wide v35

    .line 1525
    new-instance v2, Landroid/content/ContentValues;

    invoke-direct {v2}, Landroid/content/ContentValues;-><init>()V

    .line 1526
    const-string v3, "progressInMillis"

    invoke-static/range {v29 .. v30}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v5

    invoke-virtual {v2, v3, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    const-string v3, "modifiedAt"

    invoke-static/range {v35 .. v36}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v5

    invoke-virtual {v2, v3, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 1527
    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    .line 1529
    :try_start_e
    invoke-virtual {v9, v0}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->blocksFlush(Ljava/lang/String;)Z

    move-result v3
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_4

    if-eqz v3, :cond_a

    .line 1536
    :try_start_f
    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    monitor-exit v21
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    .line 1556
    nop

    .line 1557
    if-eqz v15, :cond_9

    :try_start_10
    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_d

    .line 1529
    :cond_9
    monitor-exit v1

    return v4

    .line 1530
    :cond_a
    :try_start_11
    const-string v3, "records"

    const-string v5, "id = ? AND name = ? AND episode = ? AND modifiedAt = ?"

    new-array v6, v11, [Ljava/lang/String;

    aput-object v26, v6, v4

    aput-object v0, v6, v8

    aput-object v28, v6, v10

    .line 1531
    invoke-static/range {v16 .. v17}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v7

    const/4 v10, 0x3

    aput-object v7, v6, v10

    .line 1530
    invoke-virtual {v15, v3, v2, v5, v6}, Landroid/database/sqlite/SQLiteDatabase;->update(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result v2
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_4

    if-eq v2, v8, :cond_c

    .line 1531
    nop

    .line 1536
    :try_start_12
    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    monitor-exit v21
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_7

    .line 1556
    nop

    .line 1557
    if-eqz v15, :cond_b

    :try_start_13
    invoke-virtual {v15}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_d

    .line 1531
    :cond_b
    monitor-exit v1

    return v4

    .line 1532
    :cond_c
    move-object v10, v15

    move-object v11, v0

    move-object/from16 v12, v38

    move-wide v2, v13

    move-wide/from16 v13, v16

    move-object v5, v15

    move-object/from16 v15, v20

    :try_start_14
    invoke-static/range {v10 .. v15}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->get(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v6

    .line 1533
    iget-wide v12, v6, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v14, v6, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    const-wide/16 v18, 0x0

    move-wide/from16 v10, v35

    move-wide/from16 v16, v35

    invoke-static/range {v10 .. v20}, Lcom/supertws/dubokutv/SyncVersion;->next(JJJJJLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v6

    .line 1534
    move-object v10, v5

    move-object v11, v0

    move-object/from16 v12, v38

    move-object v13, v6

    move-wide/from16 v14, v35

    invoke-static/range {v10 .. v15}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 1535
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_3

    .line 1536
    :try_start_15
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 1537
    new-instance v7, Lpa/c;

    move-object/from16 v25, v7

    move-object/from16 v27, v0

    move-wide/from16 v31, v2

    invoke-direct/range {v25 .. v39}, Lpa/c;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JJJJLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 1538
    monitor-exit v21
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_5

    .line 1539
    if-eqz v5, :cond_d

    :try_start_16
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    const/4 v5, 0x0

    .line 1540
    :cond_d
    iget-object v10, v7, Lpa/c;->b:Ljava/lang/String;

    iget-object v11, v7, Lpa/c;->c:Ljava/lang/String;

    iget-wide v12, v7, Lpa/c;->d:J

    iget-wide v14, v7, Lpa/c;->g:J

    invoke-virtual/range {v9 .. v15}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->committedIfCurrent(Ljava/lang/String;Ljava/lang/String;JJ)Z

    move-result v0
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_2

    if-nez v0, :cond_f

    .line 1556
    nop

    .line 1557
    if-eqz v5, :cond_e

    :try_start_17
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_d

    .line 1540
    :cond_e
    monitor-exit v1

    return v4

    .line 1541
    :cond_f
    :try_start_18
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v2, v7, Lpa/c;->b:Ljava/lang/String;

    invoke-virtual {v0, v2, v6}, Lcom/supertws/dubokutv/HandoffProgress;->advance(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z

    move-result v0
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_2

    if-nez v0, :cond_11

    .line 1556
    nop

    .line 1557
    if-eqz v5, :cond_10

    :try_start_19
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_d

    .line 1541
    :cond_10
    monitor-exit v1

    return v4

    .line 1542
    :cond_11
    :try_start_1a
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 1543
    invoke-static {v7, v8, v6}, Lcom/supertws/dubokutv/LanSyncManager;->publishPlaybackProgress(Ljava/lang/Object;ZLcom/supertws/dubokutv/SyncVersion;)V

    .line 1544
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1545
    iget-object v0, v7, Lpa/c;->b:Ljava/lang/String;

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushName:Ljava/lang/String;

    .line 1546
    iget-object v0, v7, Lpa/c;->c:Ljava/lang/String;

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushEpisode:Ljava/lang/String;

    .line 1547
    sput-wide v23, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushPosition:J

    .line 1548
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    sput-wide v2, Lcom/supertws/dubokutv/LanSyncManager;->sLastFinalFlushAt:J

    .line 1549
    const-string v0, "LanSyncManager"

    const-string v2, "Flushed final playback position before pause"

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_2

    .line 1550
    nop

    .line 1556
    nop

    .line 1557
    if-eqz v5, :cond_12

    :try_start_1b
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1b
    .catchall {:try_start_1b .. :try_end_1b} :catchall_d

    .line 1550
    :cond_12
    monitor-exit v1

    return v8

    .line 1551
    :catchall_2
    move-exception v0

    goto :goto_5

    .line 1536
    :catchall_3
    move-exception v0

    goto :goto_0

    :catchall_4
    move-exception v0

    move-object v5, v15

    :goto_0
    :try_start_1c
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    throw v0

    .line 1522
    :cond_13
    move-object v5, v15

    :goto_1
    monitor-exit v21
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_5

    .line 1556
    nop

    .line 1557
    if-eqz v5, :cond_14

    :try_start_1d
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_d

    .line 1522
    :cond_14
    monitor-exit v1

    return v4

    .line 1538
    :catchall_5
    move-exception v0

    goto :goto_2

    :catchall_6
    move-exception v0

    move-object v5, v15

    move-object/from16 v22, v2

    goto :goto_3

    :catchall_7
    move-exception v0

    move-object v5, v15

    goto :goto_2

    :catchall_8
    move-exception v0

    const/4 v5, 0x0

    :goto_2
    const/16 v22, 0x0

    :goto_3
    :try_start_1e
    monitor-exit v21
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_a

    :try_start_1f
    throw v0
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_9

    .line 1551
    :catchall_9
    move-exception v0

    goto :goto_6

    .line 1538
    :catchall_a
    move-exception v0

    goto :goto_3

    .line 1556
    :cond_15
    :goto_4
    nop

    .line 1557
    nop

    .line 1500
    monitor-exit v1

    return v4

    .line 1551
    :catchall_b
    move-exception v0

    const/4 v5, 0x0

    :goto_5
    const/16 v22, 0x0

    .line 1552
    :goto_6
    :try_start_20
    instance-of v2, v0, Ljava/lang/LinkageError;

    if-eqz v2, :cond_16

    const-string v2, "LanSyncManager"

    const-string v3, "LinkageError in flushActivePlayback"

    invoke-static {v2, v3, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_7

    .line 1553
    :cond_16
    const-string v2, "LanSyncManager"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Final playback flush deferred: "

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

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
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_c

    .line 1554
    :goto_7
    nop

    .line 1556
    if-eqz v22, :cond_17

    :try_start_21
    invoke-interface/range {v22 .. v22}, Landroid/database/Cursor;->close()V

    .line 1557
    :cond_17
    if-eqz v5, :cond_18

    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_21
    .catchall {:try_start_21 .. :try_end_21} :catchall_d

    .line 1554
    :cond_18
    monitor-exit v1

    return v4

    .line 1556
    :catchall_c
    move-exception v0

    if-eqz v22, :cond_19

    :try_start_22
    invoke-interface/range {v22 .. v22}, Landroid/database/Cursor;->close()V

    .line 1557
    :cond_19
    if-eqz v5, :cond_1a

    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 1558
    :cond_1a
    throw v0
    :try_end_22
    .catchall {:try_start_22 .. :try_end_22} :catchall_d

    .line 1486
    :cond_1b
    :goto_8
    monitor-exit v1

    return v4

    .line 1482
    :catchall_d
    move-exception v0

    monitor-exit v1

    throw v0
.end method

.method public static formatButtonText(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 1694
    const-string v0, "\u96c6"

    const-string v1, "\u7b2c"

    :try_start_0
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->resolveLatestRecord(Ljava/lang/Object;Ljava/lang/Object;)Lpa/c;

    move-result-object p0

    .line 1695
    if-eqz p0, :cond_2

    iget-object p1, p0, Lpa/c;->c:Ljava/lang/String;

    if-eqz p1, :cond_2

    iget-object p1, p0, Lpa/c;->c:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_2

    .line 1696
    nop

    .line 1697
    iget-wide v2, p0, Lpa/c;->e:J

    const-wide/16 v4, 0x0

    cmp-long p1, v2, v4

    if-lez p1, :cond_0

    .line 1698
    iget-wide v2, p0, Lpa/c;->d:J

    long-to-double v2, v2

    const-wide/high16 v4, 0x4059000000000000L    # 100.0

    mul-double v2, v2, v4

    iget-wide v4, p0, Lpa/c;->e:J

    long-to-double v4, v4

    div-double/2addr v2, v4

    invoke-static {v2, v3}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int p1, v2

    goto :goto_0

    .line 1697
    :cond_0
    const/4 p1, 0x0

    .line 1700
    :goto_0
    iget-object p0, p0, Lpa/c;->c:Ljava/lang/String;

    .line 1701
    invoke-virtual {p0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_1

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_1

    .line 1702
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 1704
    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u7ee7\u7eed\u64ad\u653e "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, " "

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, "%"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    .line 1706
    :catchall_0
    move-exception p0

    :cond_2
    nop

    .line 1707
    return-object p2
.end method

.method public static getAppContext()Landroid/content/Context;
    .locals 1

    .line 150
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return-object v0
.end method

.method public static getInstance(Landroid/content/Context;)Lcom/supertws/dubokutv/LanSyncManager;
    .locals 2

    .line 135
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    if-nez v0, :cond_1

    .line 136
    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 137
    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    if-nez v1, :cond_0

    if-eqz p0, :cond_0

    .line 138
    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    invoke-direct {v1, p0}, Lcom/supertws/dubokutv/LanSyncManager;-><init>(Landroid/content/Context;)V

    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    .line 139
    sget-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object p0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object p0

    .line 140
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 141
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v1

    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 142
    invoke-virtual {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result p0

    if-eqz p0, :cond_0

    sget-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {p0}, Lcom/supertws/dubokutv/LanSyncManager;->startReceiver()V

    .line 144
    :cond_0
    monitor-exit v0

    goto :goto_0

    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0

    .line 146
    :cond_1
    :goto_0
    sget-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    return-object p0
.end method

.method private handleIncomingJson(Ljava/lang/String;Ljava/lang/String;)V
    .locals 34

    .line 418
    move-object/from16 v15, p0

    move-object/from16 v0, p2

    const-string v1, ":"

    const-string v14, "LanSyncManager"

    const-string v2, ""

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v3

    if-nez v3, :cond_0

    return-void

    .line 420
    :cond_0
    :try_start_0
    new-instance v3, Lorg/json/JSONObject;

    move-object/from16 v4, p1

    invoke-direct {v3, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 421
    const-string v4, "from"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    .line 422
    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v4, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1

    .line 423
    return-void

    .line 426
    :cond_1
    const-string v4, "action"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 427
    iget-object v5, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v5}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v12

    .line 428
    const-string v5, "FAMILY_DISCOVER"

    invoke-virtual {v5, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_6

    const/4 v13, 0x1

    const-string v6, "nonce"

    const/4 v10, 0x0

    if-eqz v5, :cond_d

    .line 429
    :try_start_1
    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 430
    invoke-static {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_c

    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_2

    goto/16 :goto_9

    .line 434
    :cond_2
    const-string v4, "familyId"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 435
    const-string v4, "proof"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 436
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    .line 437
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v5

    const-string v6, "DISCOVER"

    move-object v8, v11

    move-object v9, v1

    const/4 v3, 0x0

    move-object v10, v2

    invoke-static/range {v5 .. v10}, Lcom/supertws/dubokutv/FamilyIdentity;->verifyDiscoveryProof(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_4

    const/4 v10, 0x1

    goto :goto_0

    .line 436
    :cond_3
    const/4 v3, 0x0

    .line 437
    :cond_4
    const/4 v10, 0x0

    .line 438
    :goto_0
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->isFamilyLinked()Z

    move-result v2
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_6

    const-string v4, "Could not send authenticated family offer"

    if-eqz v2, :cond_8

    .line 439
    if-nez v10, :cond_5

    .line 440
    :try_start_2
    const-string v0, "Rejected unauthenticated FAMILY_DISCOVER for linked family"

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 441
    return-void

    .line 443
    :cond_5
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_6

    goto :goto_1

    :cond_6
    const/4 v13, 0x0

    .line 444
    :goto_1
    invoke-virtual {v12, v11}, Lcom/supertws/dubokutv/FamilyIdentity;->addPeer(Ljava/lang/String;)V

    .line 445
    if-eqz v13, :cond_7

    iget-object v2, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_6

    .line 446
    :cond_7
    :try_start_3
    invoke-virtual {v12, v1}, Lcom/supertws/dubokutv/FamilyIdentity;->authenticatedOffer(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0

    .line 447
    :goto_2
    goto :goto_3

    :catch_0
    move-exception v0

    :try_start_4
    invoke-static {v14, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_2

    .line 448
    :goto_3
    return-void

    .line 450
    :cond_8
    if-eqz v10, :cond_b

    .line 451
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_9

    goto :goto_4

    :cond_9
    const/4 v13, 0x0

    .line 452
    :goto_4
    invoke-virtual {v12, v11}, Lcom/supertws/dubokutv/FamilyIdentity;->addPeer(Ljava/lang/String;)V

    .line 453
    if-eqz v13, :cond_a

    iget-object v2, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;)V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_6

    .line 454
    :cond_a
    :try_start_5
    invoke-virtual {v12, v1}, Lcom/supertws/dubokutv/FamilyIdentity;->authenticatedOffer(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_1

    .line 455
    :goto_5
    goto :goto_6

    :catch_1
    move-exception v0

    :try_start_6
    invoke-static {v14, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_6

    goto :goto_5

    .line 456
    :goto_6
    return-void

    .line 458
    :cond_b
    :try_start_7
    invoke-virtual {v12, v1}, Lcom/supertws/dubokutv/FamilyIdentity;->offer(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_2

    .line 459
    :goto_7
    goto :goto_8

    :catch_2
    move-exception v0

    :try_start_8
    const-string v0, "Could not send family offer"

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_7

    .line 460
    :goto_8
    return-void

    .line 431
    :cond_c
    :goto_9
    const-string v0, "Rejected invalid FAMILY_DISCOVER"

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 432
    return-void

    .line 462
    :cond_d
    const/4 v5, 0x0

    const-string v7, "FAMILY_OFFER"

    invoke-virtual {v7, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_14

    .line 463
    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 464
    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_e

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v1}, Ljava/util/concurrent/ConcurrentHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    move-object v8, v2

    check-cast v8, Ljava/lang/Long;

    goto :goto_a

    :cond_e
    const/4 v8, 0x0

    .line 465
    :goto_a
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v4

    .line 466
    if-eqz v8, :cond_12

    invoke-virtual {v8}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    sub-long v6, v4, v6

    const-wide/16 v9, 0x3a98

    cmp-long v2, v6, v9

    if-gtz v2, :cond_12

    invoke-virtual {v8}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    cmp-long v2, v4, v6

    if-gez v2, :cond_f

    goto :goto_d

    .line 471
    :cond_f
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v1

    .line 472
    invoke-virtual {v12, v3}, Lcom/supertws/dubokutv/FamilyIdentity;->adopt(Lorg/json/JSONObject;)Z

    move-result v2

    if-eqz v2, :cond_11

    .line 473
    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_6

    if-nez v1, :cond_10

    .line 474
    :try_start_9
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->registerDiscoveryNonce()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v12, v1, v13}, Lcom/supertws/dubokutv/FamilyIdentity;->discover(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_3

    .line 475
    :goto_b
    goto :goto_c

    :catch_3
    move-exception v0

    :try_start_a
    const-string v0, "Could not confirm adopted family"

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_b

    .line 477
    :cond_10
    :goto_c
    iget-object v0, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;)V

    .line 478
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncFromLan()V

    .line 480
    :cond_11
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->syncLanClock()V

    .line 481
    return-void

    .line 467
    :cond_12
    :goto_d
    if-eqz v8, :cond_13

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v0, v1, v8}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 468
    :cond_13
    const-string v0, "Rejected unsolicited or expired FAMILY_OFFER"

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 469
    return-void

    .line 483
    :cond_14
    const-string v7, "TIME_PROBE"

    invoke-virtual {v7, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7
    :try_end_a
    .catch Ljava/lang/Exception; {:try_start_a .. :try_end_a} :catch_6

    const-string v13, "t1"

    const-string v8, "to"

    const-wide/16 v9, -0x1

    if-eqz v7, :cond_18

    .line 484
    :try_start_b
    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 485
    invoke-virtual {v3, v8, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 486
    invoke-virtual {v3, v13, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v5

    .line 487
    invoke-static {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_17

    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_17

    .line 488
    invoke-static {v4}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_17

    const-string v2, "*"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_15

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_17

    :cond_15
    const-wide/16 v1, 0x0

    cmp-long v3, v5, v1

    if-gez v3, :cond_16

    goto :goto_e

    .line 489
    :cond_16
    new-instance v8, Ljava/lang/Thread;

    new-instance v9, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda0;

    move-object v1, v9

    move-object/from16 v2, p0

    move-object v3, v11

    move-object/from16 v7, p2

    invoke-direct/range {v1 .. v7}, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda0;-><init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)V

    const-string v0, "LanSync-TimeReply"

    invoke-direct {v8, v9, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 498
    invoke-virtual {v8}, Ljava/lang/Thread;->start()V

    .line 499
    return-void

    .line 488
    :cond_17
    :goto_e
    return-void

    .line 501
    :cond_18
    const-string v7, "TIME_REPLY"

    invoke-virtual {v7, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_1b

    .line 502
    invoke-virtual {v3, v8, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 503
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v1}, Ljava/util/concurrent/ConcurrentHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Long;

    .line 504
    invoke-static {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1a

    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1a

    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 505
    invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1a

    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1a

    if-eqz v2, :cond_1a

    .line 506
    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v0

    const-wide/16 v6, -0x2

    invoke-virtual {v3, v13, v6, v7}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v6

    cmp-long v4, v0, v6

    if-eqz v4, :cond_19

    goto/16 :goto_f

    .line 507
    :cond_19
    const-string v0, "t2"

    invoke-virtual {v3, v0, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v0

    const-string v4, "t3"

    invoke-virtual {v3, v4, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v6

    .line 508
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v24

    .line 509
    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v16

    move-wide/from16 v18, v0

    move-wide/from16 v20, v6

    move-wide/from16 v22, v24

    invoke-static/range {v16 .. v23}, Lcom/supertws/dubokutv/SyncClockMath;->offsetMillis(JJJJ)J

    move-result-wide v8

    .line 510
    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v16

    move-wide/from16 v18, v0

    move-wide/from16 v20, v6

    move-wide/from16 v22, v24

    invoke-static/range {v16 .. v23}, Lcom/supertws/dubokutv/SyncClockMath;->roundTripMillis(JJJJ)J

    move-result-wide v12

    .line 511
    iget-object v4, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v18

    const-string v2, "uncertaintyMs"

    .line 512
    move-wide/from16 p1, v6

    const-wide/32 v5, 0x5265c00

    invoke-virtual {v3, v2, v5, v6}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v26

    const-string v2, "trusted"

    const/4 v5, 0x0

    invoke-virtual {v3, v2, v5}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v28

    .line 511
    move-object/from16 v16, v4

    move-object/from16 v17, v11

    move-wide/from16 v20, v0

    move-wide/from16 v22, p1

    invoke-static/range {v16 .. v28}, Lcom/supertws/dubokutv/FamilyClock;->observeLanTime(Landroid/content/Context;Ljava/lang/String;JJJJJZ)V

    .line 513
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "LAN clock reply from "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " sampleOffsetMs="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " rttMs="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v12, v13}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " familyUncertaintyMs="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    .line 514
    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyClock;->uncertainty(Landroid/content/Context;)J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 513
    invoke-static {v14, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 515
    return-void

    .line 506
    :cond_1a
    :goto_f
    return-void

    .line 517
    :cond_1b
    const-string v5, "PROGRESS_ACK"

    invoke-virtual {v5, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_6

    const-string v6, "messageId"

    if-eqz v5, :cond_1f

    .line 518
    :try_start_c
    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 519
    const-string v1, "status"

    invoke-virtual {v3, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 520
    invoke-static {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1e

    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1e

    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 521
    invoke-virtual {v3, v8, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1e

    .line 522
    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1e

    const-string v2, "applied"

    .line 523
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1c

    const-string v2, "already_current"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1e

    .line 524
    :cond_1c
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v1, v0}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/concurrent/ScheduledFuture;

    .line 525
    if-eqz v2, :cond_1e

    .line 526
    const/4 v3, 0x0

    invoke-interface {v2, v3}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 527
    const-string v2, "Progress ACK received"

    invoke-static {v14, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 528
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v0}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [J

    .line 529
    if-eqz v0, :cond_1e

    .line 530
    const/4 v2, 0x0

    aget-wide v3, v0, v2

    sget-wide v5, Lcom/supertws/dubokutv/LanSyncManager;->sLatestAckedDirtyRevision:J

    cmp-long v7, v3, v5

    if-lez v7, :cond_1d

    aget-wide v2, v0, v2

    sput-wide v2, Lcom/supertws/dubokutv/LanSyncManager;->sLatestAckedDirtyRevision:J

    .line 531
    :cond_1d
    invoke-virtual {v1}, Ljava/util/concurrent/ConcurrentHashMap;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 532
    sget-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sLatestAckedDirtyRevision:J

    .line 533
    sput-wide v9, Lcom/supertws/dubokutv/LanSyncManager;->sLatestAckedDirtyRevision:J

    .line 534
    iget-object v2, v15, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v2, v0, v1}, Lcom/supertws/dubokutv/CloudSyncClient;->acknowledgeDirtyRevision(Landroid/content/Context;J)V

    .line 539
    :cond_1e
    return-void

    .line 541
    :cond_1f
    invoke-static {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_29

    invoke-virtual {v12}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v5

    invoke-interface {v5, v11}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_20

    move-object/from16 v33, v14

    goto/16 :goto_13

    .line 545
    :cond_20
    const-string v5, "REQUEST_SYNC"

    invoke-virtual {v5, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_22

    .line 546
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    .line 547
    sget-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastIncomingSyncResponseAt:J

    const-wide/16 v5, 0x0

    cmp-long v7, v3, v5

    if-eqz v7, :cond_21

    sget-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastIncomingSyncResponseAt:J

    sub-long v3, v1, v3

    const-wide/16 v5, 0x7d0

    cmp-long v7, v3, v5

    if-gez v7, :cond_21

    .line 548
    const-string v0, "Skipped duplicate REQUEST_SYNC response"

    invoke-static {v14, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 549
    return-void

    .line 551
    :cond_21
    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sLastIncomingSyncResponseAt:J

    .line 552
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Received REQUEST_SYNC from "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " ("

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "), responding with all local records..."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v14, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 553
    invoke-direct {v15, v0}, Lcom/supertws/dubokutv/LanSyncManager;->respondAllRecords(Ljava/lang/String;)V

    .line 554
    return-void

    .line 557
    :cond_22
    const-string v4, "name"

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 558
    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_23

    return-void

    .line 560
    :cond_23
    const-string v5, "id"

    invoke-virtual {v3, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    .line 561
    const-string v5, "episode"

    invoke-virtual {v3, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 562
    const-string v5, "progressInMillis"

    move-object/from16 v26, v11

    move-object/from16 v25, v12

    invoke-virtual {v3, v5, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v11

    .line 563
    const-string v5, "durationInMillis"

    invoke-virtual {v3, v5, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v27

    .line 564
    const-string v5, "modifiedAt"

    invoke-virtual {v3, v5, v9, v10}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v8

    .line 565
    invoke-virtual {v3, v6, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 566
    invoke-static {v5}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_24

    move-object v10, v5

    goto :goto_10

    :cond_24
    const/4 v10, 0x0

    .line 567
    :goto_10
    if-eqz v10, :cond_25

    move-object v6, v10

    goto :goto_11

    .line 568
    :cond_25
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "snapshot:"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    move-object v6, v1

    .line 569
    :goto_11
    const-string v1, "clockVersion"

    invoke-virtual {v3, v1}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v29

    .line 570
    const-string v1, "videoPageUrl"

    invoke-virtual {v3, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v30

    .line 571
    const-string v1, "detailPageUrl"

    invoke-virtual {v3, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v31

    .line 572
    const-string v1, "posterUrl"

    invoke-virtual {v3, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v32

    .line 574
    move-object/from16 v16, v4

    move-wide/from16 v17, v11

    move-wide/from16 v19, v27

    move-wide/from16 v21, v8

    move-object/from16 v23, v31

    move-object/from16 v24, v30

    invoke-static/range {v16 .. v24}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isValidProgressFields(Ljava/lang/String;JJJLjava/lang/String;Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_26

    .line 576
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Rejected invalid LAN sync packet for: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v14, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 577
    return-void

    .line 579
    :cond_26
    invoke-static/range {v31 .. v31}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isHttpUrl(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_27

    invoke-virtual/range {v31 .. v31}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    move-object v5, v1

    goto :goto_12

    :cond_27
    move-object v5, v2

    .line 581
    :goto_12
    move-object/from16 v3, v26

    invoke-static {v3, v6, v10, v0}, Lcom/supertws/dubokutv/LanSyncManager;->claimIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_28

    return-void

    .line 583
    :cond_28
    invoke-static {v3, v6}, Lcom/supertws/dubokutv/LanSyncManager;->incomingProgressKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v16

    .line 584
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingExecutor:Ljava/util/concurrent/ThreadPoolExecutor;

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$2;
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_6

    move-object/from16 p1, v1

    move-object v0, v2

    move-object/from16 v2, p0

    move-object/from16 v17, v3

    move-object/from16 v3, v16

    move-object/from16 v20, v6

    move-object/from16 v6, v29

    move-object/from16 v16, v7

    move-wide v7, v8

    move-object/from16 v9, v17

    move-object/from16 v21, v10

    move-object/from16 v10, v25

    move-wide/from16 v17, v11

    move-object/from16 v11, v16

    move-object/from16 v19, v13

    move-wide/from16 v12, v17

    move-object/from16 v33, v14

    move-object/from16 v14, v32

    move-object/from16 v15, v31

    move-object/from16 v16, v30

    move-object/from16 v17, v19

    move-wide/from16 v18, v27

    move-object/from16 v22, p2

    :try_start_d
    invoke-direct/range {v1 .. v22}, Lcom/supertws/dubokutv/LanSyncManager$2;-><init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;JLjava/lang/String;Lcom/supertws/dubokutv/FamilyIdentity;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    move-object/from16 v1, p1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/ThreadPoolExecutor;->execute(Ljava/lang/Runnable;)V

    .line 775
    goto :goto_15

    .line 541
    :cond_29
    move-object/from16 v33, v14

    .line 542
    :goto_13
    const-string v0, "Rejected LAN sync packet from unknown device"
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_5

    move-object/from16 v1, v33

    :try_start_e
    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_e
    .catch Ljava/lang/Exception; {:try_start_e .. :try_end_e} :catch_4

    .line 543
    return-void

    .line 773
    :catch_4
    move-exception v0

    goto :goto_14

    :catch_5
    move-exception v0

    move-object/from16 v1, v33

    goto :goto_14

    :catch_6
    move-exception v0

    move-object v1, v14

    .line 774
    :goto_14
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Failed to parse incoming UDP json: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 776
    :goto_15
    return-void
.end method

.method private static incomingProgressKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 293
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, ":"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static isLanSyncEnabled()Z
    .locals 1

    .line 275
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 276
    if-eqz v0, :cond_0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method static isResumeHoldMatch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 2

    .line 1086
    const/4 v0, 0x0

    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    .line 1087
    :cond_0
    invoke-static {p1, p2}, Lcom/supertws/dubokutv/LanSyncManager;->resumeHoldKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 1088
    if-eqz p1, :cond_1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v0, 0x1

    :cond_1
    return v0

    .line 1086
    :cond_2
    :goto_0
    return v0
.end method

.method static synthetic lambda$syncLanClock$1(Ljava/lang/String;)Ljava/lang/Long;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 870
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v0, p0}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/Long;

    return-object p0
.end method

.method static synthetic lambda$syncLanClock$2()V
    .locals 8

    .line 867
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 868
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    .line 869
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v4

    invoke-virtual {v3, v0, v4}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 870
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v4, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda4;

    invoke-direct {v4, v0}, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda4;-><init>(Ljava/lang/String;)V

    const-wide/16 v5, 0x1388

    sget-object v7, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v3, v4, v5, v6, v7}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/util/concurrent/Callable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    .line 872
    :try_start_0
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "action"

    const-string v5, "TIME_PROBE"

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v4, "from"

    sget-object v5, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v4, "to"

    const-string v5, "*"

    .line 873
    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v4, "nonce"

    invoke-virtual {v3, v4, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v4, "t1"

    invoke-virtual {v3, v4, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    .line 874
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-static {v1, v2}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 875
    goto :goto_0

    :catch_0
    move-exception v1

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sClockProbes:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v0}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "LAN clock probe deferred: "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "LanSyncManager"

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 876
    :goto_0
    return-void
.end method

.method public static maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z
    .locals 21

    .line 1174
    move-object/from16 v0, p2

    const-string v1, " "

    const-string v2, "LanSyncManager"

    const/4 v3, 0x0

    :try_start_0
    sget-wide v10, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 1175
    const-wide/16 v12, 0x0

    cmp-long v14, v10, v12

    if-gtz v14, :cond_0

    return v3

    .line 1176
    :cond_0
    if-eqz p0, :cond_e

    if-nez p1, :cond_1

    goto/16 :goto_4

    .line 1177
    :cond_1
    move-object/from16 v15, p1

    check-cast v15, Lqa/f0;

    .line 1178
    move-object/from16 v9, p0

    check-cast v9, Landroidx/media3/exoplayer/h0;

    .line 1179
    invoke-virtual {v9}, Landroidx/media3/exoplayer/h0;->R()J

    move-result-wide v4

    .line 1180
    cmp-long v6, v4, v12

    if-gtz v6, :cond_2

    iget-object v4, v15, Lqa/f0;->b:Ljava/lang/String;

    iget-object v5, v15, Lqa/f0;->c:Ljava/lang/String;

    invoke-static {v4, v5}, Lcom/supertws/dubokutv/LanSyncManager;->querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide v4

    :cond_2
    move-wide/from16 v16, v4

    .line 1181
    cmp-long v4, v16, v12

    if-gtz v4, :cond_3

    return v3

    .line 1182
    :cond_3
    sput-wide v12, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 1183
    instance-of v4, v0, Ljava/lang/Enum;

    const/16 v18, 0x1

    if-eqz v4, :cond_4

    const-string v4, "AutoNext"

    check-cast v0, Ljava/lang/Enum;

    invoke-virtual {v0}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v8, 0x1

    goto :goto_0

    :cond_4
    const/4 v8, 0x0

    .line 1184
    :goto_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "maybeAutoNextOnResume: "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v15, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v15, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " ("

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-wide/16 v19, 0x3e8

    div-long v4, v10, v19

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, "s/"

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    div-long v4, v16, v19

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, "s, autoNext="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, ", hasNext="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v15, Lqa/f0;->k:Ljava/lang/String;

    if-eqz v4, :cond_5

    iget-object v4, v15, Lqa/f0;->k:Ljava/lang/String;

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_5

    const/4 v4, 0x1

    goto :goto_1

    :cond_5
    const/4 v4, 0x0

    :goto_1
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, ")"

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1185
    if-eqz p3, :cond_6

    iget-object v0, v15, Lqa/f0;->k:Ljava/lang/String;

    move-wide v4, v10

    move-wide/from16 v6, v16

    move-object/from16 p0, v9

    move-object v9, v0

    invoke-static/range {v4 .. v9}, Lcom/supertws/dubokutv/LanSyncManager;->shouldAutoNextOnResume(JJZLjava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_7

    .line 1186
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Auto-next on resume: "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v15, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v15, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " -> next="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v15, Lqa/f0;->k:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1187
    const-string v0, "\u81ea\u52a8\u64ad\u653e\u4e0b\u4e00\u96c6"

    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->showToast(Ljava/lang/String;)V

    .line 1188
    move-object/from16 v0, p3

    check-cast v0, Lrb/k;

    iget-object v1, v15, Lqa/f0;->k:Ljava/lang/String;

    invoke-interface {v0, v1}, Lrb/k;->invoke(Ljava/lang/Object;)Ljava/lang/Object;

    .line 1189
    return v18

    .line 1185
    :cond_6
    move-object/from16 p0, v9

    .line 1191
    :cond_7
    sub-long v4, v16, v10

    const-wide/32 v6, 0x186a0

    cmp-long v0, v4, v6

    if-lez v0, :cond_9

    const-wide/16 v4, 0x64

    mul-long v4, v4, v10

    const-wide/16 v6, 0x63

    mul-long v6, v6, v16

    cmp-long v0, v4, v6

    if-ltz v0, :cond_8

    goto :goto_2

    :cond_8
    const/4 v0, 0x0

    goto :goto_3

    :cond_9
    :goto_2
    const/4 v0, 0x1

    .line 1193
    :goto_3
    const-wide/16 v4, 0x3a98

    sub-long v4, v16, v4

    invoke-static {v12, v13, v4, v5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    .line 1194
    invoke-virtual/range {p0 .. p0}, Landroidx/media3/exoplayer/h0;->T()I

    move-result v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1195
    const/4 v7, 0x4

    const-string v8, "s"

    const-string v9, " @"

    const/4 v12, 0x5

    if-eqz v0, :cond_b

    cmp-long v0, v10, v4

    if-lez v0, :cond_b

    .line 1196
    move-object/from16 v0, p0

    :try_start_1
    invoke-virtual {v0, v12, v4, v5}, Landroidx/compose/foundation/layout/s0;->s(IJ)V

    .line 1197
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "Near-end resume rewind: "

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v10, v15, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v15, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    div-long v4, v4, v19

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1198
    if-ne v6, v7, :cond_a

    const/4 v3, 0x1

    :cond_a
    return v3

    .line 1195
    :cond_b
    move-object/from16 v0, p0

    .line 1200
    if-lez v14, :cond_d

    invoke-virtual {v0}, Landroidx/media3/exoplayer/h0;->M()J

    move-result-wide v4

    const-wide/16 v13, 0xbb8

    add-long/2addr v4, v13

    cmp-long v13, v4, v10

    if-gez v13, :cond_d

    .line 1201
    invoke-virtual {v0, v12, v10, v11}, Landroidx/compose/foundation/layout/s0;->s(IJ)V

    .line 1202
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Seek on resume fallback: "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v15, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v15, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    div-long v10, v10, v19

    invoke-virtual {v0, v10, v11}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1203
    if-ne v6, v7, :cond_c

    const/4 v3, 0x1

    :cond_c
    return v3

    .line 1205
    :cond_d
    return v3

    .line 1176
    :cond_e
    :goto_4
    return v3

    .line 1206
    :catchall_0
    move-exception v0

    .line 1207
    instance-of v1, v0, Ljava/lang/LinkageError;

    if-eqz v1, :cond_f

    const-string v1, "LinkageError in maybeAutoNextOnResume"

    invoke-static {v2, v1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_5

    .line 1208
    :cond_f
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "maybeAutoNextOnResume error: "

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1209
    :goto_5
    return v3
.end method

.method public static mergeCloudSnapshot(Lorg/json/JSONObject;Ljava/lang/String;)Z
    .locals 0

    .line 1684
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->merge(Lorg/json/JSONObject;)Z

    move-result p0

    return p0
.end method

.method public static declared-synchronized nextPlaybackRevision()J
    .locals 9

    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 1615
    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    .line 1616
    const-string v2, "record_database"

    const/4 v3, 0x0

    const/4 v4, 0x0

    invoke-virtual {v1, v2, v4, v3}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 1618
    :try_start_1
    const-string v5, "SELECT MAX(modifiedAt) FROM records"

    invoke-virtual {v2, v5, v3}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 1620
    :try_start_2
    invoke-interface {v3}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v5

    if-eqz v5, :cond_0

    sget-wide v5, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J

    invoke-interface {v3, v4}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v7

    invoke-static {v5, v6, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    sput-wide v4, Lcom/supertws/dubokutv/LanSyncManager;->lastRevision:J
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1621
    :cond_0
    :try_start_3
    invoke-interface {v3}, Landroid/database/Cursor;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 1622
    :try_start_4
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 1623
    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v1

    invoke-static {v1, v2}, Lcom/supertws/dubokutv/LanSyncManager;->allocateRevision(J)J

    move-result-wide v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    monitor-exit v0

    return-wide v1

    .line 1621
    :catchall_0
    move-exception v1

    :try_start_5
    invoke-interface {v3}, Landroid/database/Cursor;->close()V

    throw v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    .line 1622
    :catchall_1
    move-exception v1

    :try_start_6
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    throw v1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 1614
    :catchall_2
    move-exception v1

    monitor-exit v0

    throw v1
.end method

.method public static onActivityPause(Landroid/app/Activity;)V
    .locals 2

    .line 1474
    const/4 p0, 0x0

    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    .line 1475
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    .line 1476
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 1477
    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 1478
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->markPauseUrgent()V

    .line 1479
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->flushActivePlayback()Z

    move-result p0

    if-nez p0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->onActivityPause()V

    .line 1480
    :cond_0
    return-void
.end method

.method public static onActivityResume(Landroid/app/Activity;)V
    .locals 4

    .line 1460
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveActivity:Landroid/app/Activity;

    .line 1461
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    if-eqz v0, :cond_1

    .line 1462
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->currentResumeHoldKey()Ljava/lang/String;

    move-result-object v0

    .line 1463
    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 1464
    if-eqz v0, :cond_0

    .line 1465
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    const-wide/16 v2, 0xfa0

    add-long/2addr v0, v2

    goto :goto_0

    .line 1466
    :cond_0
    const-wide/16 v0, 0x0

    :goto_0
    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 1468
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncDebounced()V

    .line 1469
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->syncLanClock()V

    .line 1470
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchOnResume(Landroid/content/Context;)V

    .line 1471
    return-void
.end method

.method public static onAppCreate(Landroid/content/Context;)V
    .locals 2

    .line 1412
    invoke-static {p0}, Lcom/supertws/dubokutv/LanSyncManager;->getInstance(Landroid/content/Context;)Lcom/supertws/dubokutv/LanSyncManager;

    move-result-object p0

    .line 1413
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 1414
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 1415
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 1416
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->initialize(Landroid/content/Context;)V

    .line 1417
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->registerCloudRecovery(Landroid/content/Context;)V

    .line 1418
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchOnStartup(Landroid/content/Context;)V

    .line 1419
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->syncLanClock()V

    .line 1420
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$7;

    invoke-direct {v1, p0}, Lcom/supertws/dubokutv/LanSyncManager$7;-><init>(Lcom/supertws/dubokutv/LanSyncManager;)V

    const-string p0, "LanSync-Family"

    invoke-direct {v0, v1, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 1433
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 1434
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncFromLan()V

    .line 1435
    return-void
.end method

.method public static onHistoryOpened()V
    .locals 1

    .line 1562
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncDebounced()V

    .line 1563
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 1564
    if-eqz v0, :cond_0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->fetchOnHistory(Landroid/content/Context;)V

    .line 1565
    :cond_0
    return-void
.end method

.method public static onLanSyncSettingChanged(Z)V
    .locals 2

    .line 403
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sInstance:Lcom/supertws/dubokutv/LanSyncManager;

    .line 404
    if-nez v0, :cond_0

    return-void

    .line 405
    :cond_0
    if-eqz p0, :cond_1

    .line 406
    invoke-virtual {v0}, Lcom/supertws/dubokutv/LanSyncManager;->startReceiver()V

    .line 407
    new-instance p0, Ljava/lang/Thread;

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-direct {v1, v0}, Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;-><init>(Landroid/content/Context;)V

    const-string v0, "LanSync-Announce"

    invoke-direct {p0, v1, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    invoke-virtual {p0}, Ljava/lang/Thread;->start()V

    .line 408
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->syncLanClock()V

    goto :goto_0

    .line 410
    :cond_1
    invoke-virtual {v0}, Lcom/supertws/dubokutv/LanSyncManager;->stopReceiver()V

    .line 411
    sget-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sClockRefresh:Ljava/util/concurrent/ScheduledFuture;

    .line 412
    if-eqz p0, :cond_2

    const/4 v0, 0x0

    invoke-interface {p0, v0}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 413
    :cond_2
    const/4 p0, 0x0

    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sClockRefresh:Ljava/util/concurrent/ScheduledFuture;

    .line 415
    :goto_0
    return-void
.end method

.method public static onPlaybackSaveCommitted(Ljava/lang/Object;)V
    .locals 14

    .line 1665
    move-object v0, p0

    check-cast v0, Lpa/c;

    .line 1666
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->writes:Ljava/util/Map;

    invoke-interface {v1, v0}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/supertws/dubokutv/SyncVersion;

    .line 1667
    if-nez v1, :cond_0

    return-void

    .line 1669
    :cond_0
    const-class v2, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v2

    .line 1670
    :try_start_0
    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->owner(Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v3

    .line 1671
    if-eqz v3, :cond_7

    iget-wide v4, v3, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v6, v3, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v8, v3, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    iget-wide v9, v1, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v11, v1, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v13, v1, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    invoke-static/range {v4 .. v13}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_2

    .line 1673
    :cond_1
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v4, v0, Lpa/c;->b:Ljava/lang/String;

    invoke-virtual {v3, v4, v1}, Lcom/supertws/dubokutv/HandoffProgress;->advance(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z

    move-result v3

    if-nez v3, :cond_2

    monitor-exit v2

    return-void

    .line 1674
    :cond_2
    sget-object v3, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    iget-object v4, v0, Lpa/c;->b:Ljava/lang/String;

    iget-object v5, v0, Lpa/c;->c:Ljava/lang/String;

    invoke-virtual {v3, v4, v5}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->isNewPlaybackEvent(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v3

    const/4 v4, 0x1

    if-nez v3, :cond_4

    iget-wide v5, v0, Lpa/c;->d:J

    iget-wide v7, v0, Lpa/c;->e:J

    .line 1675
    invoke-static {v5, v6, v7, v8}, Lcom/supertws/dubokutv/PlaybackEvent;->nearEnd(JJ)Z

    move-result v3

    if-eqz v3, :cond_3

    goto :goto_0

    :cond_3
    const/4 v3, 0x0

    goto :goto_1

    :cond_4
    :goto_0
    const/4 v3, 0x1

    .line 1676
    :goto_1
    sget-object v5, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    iget-object v6, v0, Lpa/c;->b:Ljava/lang/String;

    iget-object v7, v0, Lpa/c;->c:Ljava/lang/String;

    iget-wide v8, v0, Lpa/c;->d:J

    iget-wide v10, v0, Lpa/c;->g:J

    invoke-virtual/range {v5 .. v11}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->committedIfCurrent(Ljava/lang/String;Ljava/lang/String;JJ)Z

    move-result v0

    if-nez v0, :cond_5

    monitor-exit v2

    return-void

    .line 1677
    :cond_5
    monitor-exit v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1678
    invoke-static {p0, v3, v1}, Lcom/supertws/dubokutv/LanSyncManager;->publishPlaybackProgress(Ljava/lang/Object;ZLcom/supertws/dubokutv/SyncVersion;)V

    .line 1679
    if-eqz v3, :cond_6

    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1680
    :cond_6
    return-void

    .line 1672
    :cond_7
    :goto_2
    :try_start_1
    monitor-exit v2

    return-void

    .line 1677
    :catchall_0
    move-exception p0

    monitor-exit v2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method public static onRecordSaved()V
    .locals 0

    .line 1689
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave()V

    .line 1690
    return-void
.end method

.method static onRemoteProgress(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)V
    .locals 1

    .line 1640
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    invoke-virtual {v0, p0, p1}, Lcom/supertws/dubokutv/HandoffProgress;->owns(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z

    move-result p0

    if-nez p0, :cond_0

    return-void

    .line 1642
    :cond_0
    sget-object p0, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    invoke-virtual {p0}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->persistBlock()V

    .line 1643
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->applyLiveHandoffIfActive()V

    .line 1644
    return-void
.end method

.method private static owner(Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;
    .locals 14

    .line 1654
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "record_database"

    const/4 v2, 0x0

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v2, v3}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v0

    .line 1656
    :try_start_0
    const-string v1, "SELECT utcMillis,logicalCounter,deviceId FROM records JOIN cloud_sync_versions ON rowName=name AND rowDetail=detailPageUrl AND recordModifiedAt=modifiedAt WHERE id=? AND name=? AND episode=? AND modifiedAt=? AND progressInMillis=? AND detailPageUrl=?"

    const/4 v4, 0x6

    new-array v4, v4, [Ljava/lang/String;

    iget-object v5, p0, Lpa/c;->a:Ljava/lang/String;

    aput-object v5, v4, v2

    iget-object v5, p0, Lpa/c;->b:Ljava/lang/String;

    const/4 v6, 0x1

    aput-object v5, v4, v6

    iget-object v5, p0, Lpa/c;->c:Ljava/lang/String;

    const/4 v7, 0x2

    aput-object v5, v4, v7

    iget-wide v8, p0, Lpa/c;->g:J

    .line 1657
    invoke-static {v8, v9}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v5

    const/4 v8, 0x3

    aput-object v5, v4, v8

    iget-wide v8, p0, Lpa/c;->d:J

    invoke-static {v8, v9}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v5

    const/4 v8, 0x4

    aput-object v5, v4, v8

    iget-object p0, p0, Lpa/c;->i:Ljava/lang/String;

    const/4 v5, 0x5

    aput-object p0, v4, v5

    .line 1656
    invoke-virtual {v0, v1, v4}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 1659
    :try_start_1
    invoke-interface {p0}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v1

    if-eqz v1, :cond_0

    new-instance v3, Lcom/supertws/dubokutv/SyncVersion;

    invoke-interface {p0, v2}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v9

    invoke-interface {p0, v6}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v11

    invoke-interface {p0, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v13

    move-object v8, v3

    invoke-direct/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1660
    :cond_0
    :try_start_2
    invoke-interface {p0}, Landroid/database/Cursor;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 1661
    invoke-virtual {v0}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 1659
    return-object v3

    .line 1660
    :catchall_0
    move-exception v1

    :try_start_3
    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    throw v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 1661
    :catchall_1
    move-exception p0

    invoke-virtual {v0}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    throw p0
.end method

.method public static parseEpisodeNum(Ljava/lang/String;)I
    .locals 2

    .line 154
    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    .line 155
    :cond_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->EP_PATTERN:Ljava/util/regex/Pattern;

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 156
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-eqz v1, :cond_1

    .line 158
    const/4 v1, 0x1

    :try_start_0
    invoke-virtual {p0, v1}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return p0

    .line 159
    :catch_0
    move-exception p0

    .line 161
    :cond_1
    return v0
.end method

.method static prepareRemote(Landroid/content/Context;)V
    .locals 1

    .line 1627
    sget-object v0, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    invoke-virtual {v0, p0}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->initialize(Landroid/content/Context;)V

    .line 1628
    return-void
.end method

.method private static publishPlaybackProgress(Ljava/lang/Object;ZLcom/supertws/dubokutv/SyncVersion;)V
    .locals 8

    .line 956
    if-nez p0, :cond_0

    return-void

    .line 957
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 958
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->markCloudDirtyRevision(Landroid/content/Context;)J

    move-result-wide v5

    .line 959
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_2

    .line 960
    if-nez p1, :cond_1

    const/4 p0, 0x0

    invoke-static {p0, p0, p0}, Lcom/supertws/dubokutv/SyncDecision;->requiresCloudUpload(ZZZ)Z

    move-result p1

    if-eqz p1, :cond_1

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 961
    :cond_1
    return-void

    .line 963
    :cond_2
    new-instance v0, Ljava/lang/Thread;

    new-instance v7, Lcom/supertws/dubokutv/LanSyncManager$5;

    move-object v1, v7

    move v2, p1

    move-object v3, p0

    move-object v4, p2

    invoke-direct/range {v1 .. v6}, Lcom/supertws/dubokutv/LanSyncManager$5;-><init>(ZLjava/lang/Object;Lcom/supertws/dubokutv/SyncVersion;J)V

    invoke-direct {v0, v7}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 1034
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 1035
    return-void
.end method

.method private static querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J
    .locals 7

    .line 1146
    const-wide/16 v0, 0x0

    if-eqz p0, :cond_b

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    goto/16 :goto_8

    .line 1147
    :cond_0
    nop

    .line 1148
    nop

    .line 1150
    const/4 v2, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v3

    .line 1151
    if-nez v3, :cond_1

    .line 1159
    nop

    .line 1160
    nop

    .line 1151
    return-wide v0

    .line 1152
    :cond_1
    const-string v4, "record_database"

    const/4 v5, 0x0

    invoke-virtual {v3, v4, v5, v2}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 1153
    if-nez v3, :cond_3

    .line 1159
    nop

    .line 1160
    if-eqz v3, :cond_2

    :try_start_1
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p0

    .line 1153
    :cond_2
    :goto_0
    return-wide v0

    .line 1154
    :cond_3
    :try_start_2
    const-string v4, "SELECT durationInMillis FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v6, 0x2

    new-array v6, v6, [Ljava/lang/String;

    aput-object p0, v6, v5

    .line 1155
    if-eqz p1, :cond_4

    goto :goto_1

    :cond_4
    const-string p1, ""

    :goto_1
    const/4 p0, 0x1

    aput-object p1, v6, p0

    .line 1154
    invoke-virtual {v3, v4, v6}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v2

    .line 1156
    if-eqz v2, :cond_7

    invoke-interface {v2}, Landroid/database/Cursor;->moveToFirst()Z

    move-result p0

    if-eqz p0, :cond_7

    invoke-interface {v2, v5}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    .line 1159
    if-eqz v2, :cond_5

    :try_start_3
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    .line 1160
    :cond_5
    :goto_2
    if-eqz v3, :cond_6

    :try_start_4
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    goto :goto_3

    :catchall_2
    move-exception v0

    .line 1156
    :cond_6
    :goto_3
    return-wide p0

    .line 1159
    :cond_7
    if-eqz v2, :cond_8

    :try_start_5
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p0

    .line 1160
    :cond_8
    :goto_4
    if-eqz v3, :cond_a

    :try_start_6
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    goto :goto_7

    :catchall_4
    move-exception p0

    goto :goto_7

    .line 1157
    :catchall_5
    move-exception p0

    goto :goto_5

    :catchall_6
    move-exception p0

    move-object v3, v2

    .line 1159
    :goto_5
    if-eqz v2, :cond_9

    :try_start_7
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_7

    goto :goto_6

    :catchall_7
    move-exception p0

    .line 1160
    :cond_9
    :goto_6
    if-eqz v3, :cond_a

    :try_start_8
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_4

    .line 1162
    :cond_a
    :goto_7
    return-wide v0

    .line 1146
    :cond_b
    :goto_8
    return-wide v0
.end method

.method private static querySavedProgress(Ljava/lang/String;Ljava/lang/String;)J
    .locals 7

    .line 1126
    const-wide/16 v0, 0x0

    if-eqz p0, :cond_b

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    goto/16 :goto_8

    .line 1127
    :cond_0
    nop

    .line 1128
    nop

    .line 1130
    const/4 v2, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v3

    .line 1131
    if-nez v3, :cond_1

    .line 1139
    nop

    .line 1140
    nop

    .line 1131
    return-wide v0

    .line 1132
    :cond_1
    const-string v4, "record_database"

    const/4 v5, 0x0

    invoke-virtual {v3, v4, v5, v2}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 1133
    if-nez v3, :cond_3

    .line 1139
    nop

    .line 1140
    if-eqz v3, :cond_2

    :try_start_1
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p0

    .line 1133
    :cond_2
    :goto_0
    return-wide v0

    .line 1134
    :cond_3
    :try_start_2
    const-string v4, "SELECT progressInMillis FROM records WHERE name = ? AND episode = ? ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v6, 0x2

    new-array v6, v6, [Ljava/lang/String;

    aput-object p0, v6, v5

    .line 1135
    if-eqz p1, :cond_4

    goto :goto_1

    :cond_4
    const-string p1, ""

    :goto_1
    const/4 p0, 0x1

    aput-object p1, v6, p0

    .line 1134
    invoke-virtual {v3, v4, v6}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v2

    .line 1136
    if-eqz v2, :cond_7

    invoke-interface {v2}, Landroid/database/Cursor;->moveToFirst()Z

    move-result p0

    if-eqz p0, :cond_7

    invoke-interface {v2, v5}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    .line 1139
    if-eqz v2, :cond_5

    :try_start_3
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    .line 1140
    :cond_5
    :goto_2
    if-eqz v3, :cond_6

    :try_start_4
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    goto :goto_3

    :catchall_2
    move-exception v0

    .line 1136
    :cond_6
    :goto_3
    return-wide p0

    .line 1139
    :cond_7
    if-eqz v2, :cond_8

    :try_start_5
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p0

    .line 1140
    :cond_8
    :goto_4
    if-eqz v3, :cond_a

    :try_start_6
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    goto :goto_7

    :catchall_4
    move-exception p0

    goto :goto_7

    .line 1137
    :catchall_5
    move-exception p0

    goto :goto_5

    :catchall_6
    move-exception p0

    move-object v3, v2

    .line 1139
    :goto_5
    if-eqz v2, :cond_9

    :try_start_7
    invoke-interface {v2}, Landroid/database/Cursor;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_7

    goto :goto_6

    :catchall_7
    move-exception p0

    .line 1140
    :cond_9
    :goto_6
    if-eqz v3, :cond_a

    :try_start_8
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_4

    .line 1142
    :cond_a
    :goto_7
    return-wide v0

    .line 1126
    :cond_b
    :goto_8
    return-wide v0
.end method

.method static receiverRetryDelayMs(I)J
    .locals 4

    .line 184
    const-wide/16 v0, 0x3e8

    if-gez p0, :cond_0

    return-wide v0

    .line 185
    :cond_0
    const/4 v2, 0x6

    if-lt p0, v2, :cond_1

    const-wide/32 v0, 0xea60

    return-wide v0

    .line 186
    :cond_1
    const/16 v2, 0xa

    invoke-static {p0, v2}, Ljava/lang/Math;->min(II)I

    move-result p0

    shl-long/2addr v0, p0

    .line 187
    const-wide/16 v2, 0x7530

    invoke-static {v0, v1, v2, v3}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v0

    return-wide v0
.end method

.method public static recordResumeStartOffset(Ljava/lang/Object;J)V
    .locals 4

    .line 1111
    const-string v0, "LanSyncManager"

    if-nez p0, :cond_0

    return-void

    .line 1112
    :cond_0
    :try_start_0
    check-cast p0, Lqa/f0;

    .line 1113
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v2, p0, Lqa/f0;->b:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v3, ""

    if-eqz v2, :cond_1

    :try_start_1
    iget-object v2, p0, Lqa/f0;->b:Ljava/lang/String;

    goto :goto_0

    :cond_1
    move-object v2, v3

    :goto_0
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "\u0000"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p0, Lqa/f0;->c:Ljava/lang/String;

    if-eqz v2, :cond_2

    iget-object v3, p0, Lqa/f0;->c:Ljava/lang/String;

    :cond_2
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 1114
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3

    return-void

    .line 1115
    :cond_3
    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    .line 1116
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    .line 1117
    const-wide/16 v1, 0x0

    cmp-long v3, p1, v1

    if-lez v3, :cond_4

    :goto_1
    goto :goto_2

    :cond_4
    iget-object p1, p0, Lqa/f0;->b:Ljava/lang/String;

    iget-object p2, p0, Lqa/f0;->c:Ljava/lang/String;

    invoke-static {p1, p2}, Lcom/supertws/dubokutv/LanSyncManager;->querySavedProgress(Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide p1

    goto :goto_1

    .line 1118
    :goto_2
    cmp-long v3, p1, v1

    if-lez v3, :cond_5

    move-wide v1, p1

    :cond_5
    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 1119
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "recordResumeStartOffset: "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p0, p0, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " offset="

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    sget-wide p1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    const-wide/16 v1, 0x3e8

    div-long/2addr p1, v1

    invoke-virtual {p0, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, "s"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1122
    goto :goto_3

    .line 1120
    :catchall_0
    move-exception p0

    .line 1121
    instance-of p1, p0, Ljava/lang/LinkageError;

    if-eqz p1, :cond_6

    const-string p1, "LinkageError in recordResumeStartOffset"

    invoke-static {v0, p1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1123
    :cond_6
    :goto_3
    return-void
.end method

.method public static registerActivePlayer(Ljava/lang/Object;Landroid/app/Activity;Ljava/lang/Object;Ljava/lang/Object;)V
    .locals 1

    .line 1038
    const-string v0, "LanSyncManager"

    if-eqz p0, :cond_0

    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    .line 1039
    :cond_0
    if-eqz p1, :cond_1

    sput-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveActivity:Landroid/app/Activity;

    .line 1040
    :cond_1
    if-eqz p2, :cond_2

    sput-object p2, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1041
    :cond_2
    if-eqz p3, :cond_3

    sput-object p3, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    .line 1043
    :cond_3
    if-eqz p2, :cond_5

    .line 1044
    :try_start_0
    check-cast p2, Lqa/f0;

    .line 1045
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string p1, "registerActivePlayer: drama="

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    iget-object p1, p2, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, ", ep="

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    iget-object p1, p2, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, ", callback="

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    if-eqz p1, :cond_4

    const/4 p1, 0x1

    goto :goto_0

    :cond_4
    const/4 p1, 0x0

    :goto_0
    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 1047
    :catchall_0
    move-exception p0

    .line 1048
    instance-of p1, p0, Ljava/lang/LinkageError;

    if-eqz p1, :cond_6

    const-string p1, "LinkageError in registerActivePlayer"

    invoke-static {v0, p1, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_2

    .line 1049
    :cond_5
    :goto_1
    nop

    .line 1050
    :cond_6
    :goto_2
    return-void
.end method

.method public static registerActiveVideo(Ljava/lang/Object;Ljava/lang/Object;)V
    .locals 2

    .line 1066
    if-eqz p0, :cond_0

    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1067
    :cond_0
    if-eqz p1, :cond_1

    sput-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    .line 1069
    :cond_1
    if-eqz p0, :cond_4

    .line 1070
    :try_start_0
    check-cast p0, Lqa/f0;

    .line 1071
    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    if-eqz p1, :cond_2

    sget-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    iget-object v0, p0, Lqa/f0;->b:Ljava/lang/String;

    iget-object v1, p0, Lqa/f0;->c:Ljava/lang/String;

    invoke-static {p1, v0, v1}, Lcom/supertws/dubokutv/LanSyncManager;->isResumeHoldMatch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_2

    .line 1072
    const/4 p1, 0x0

    sput-object p1, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 1073
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 1075
    :cond_2
    const-string p1, "LanSyncManager"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "registerActiveVideo: drama="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lqa/f0;->b:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ", ep="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object p0, p0, Lqa/f0;->c:Ljava/lang/String;

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, ", callback="

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    if-eqz v0, :cond_3

    const/4 v0, 0x1

    goto :goto_0

    :cond_3
    const/4 v0, 0x0

    :goto_0
    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p1, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 1077
    :catchall_0
    move-exception p0

    :cond_4
    :goto_1
    nop

    .line 1078
    return-void
.end method

.method private static declared-synchronized registerCloudRecovery(Landroid/content/Context;)V
    .locals 4

    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 1442
    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sNetworkCallback:Landroid/net/ConnectivityManager$NetworkCallback;

    if-nez v1, :cond_1

    .line 1443
    const-string v1, "connectivity"

    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/net/ConnectivityManager;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 1444
    if-nez v1, :cond_0

    monitor-exit v0

    return-void

    .line 1445
    :cond_0
    :try_start_1
    new-instance v2, Lcom/supertws/dubokutv/LanSyncManager$8;

    invoke-direct {v2, p0}, Lcom/supertws/dubokutv/LanSyncManager$8;-><init>(Landroid/content/Context;)V

    sput-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sNetworkCallback:Landroid/net/ConnectivityManager$NetworkCallback;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1452
    :try_start_2
    new-instance p0, Landroid/net/NetworkRequest$Builder;

    invoke-direct {p0}, Landroid/net/NetworkRequest$Builder;-><init>()V

    const/16 v2, 0xc

    invoke-virtual {p0, v2}, Landroid/net/NetworkRequest$Builder;->addCapability(I)Landroid/net/NetworkRequest$Builder;

    move-result-object p0

    invoke-virtual {p0}, Landroid/net/NetworkRequest$Builder;->build()Landroid/net/NetworkRequest;

    move-result-object p0

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sNetworkCallback:Landroid/net/ConnectivityManager$NetworkCallback;

    invoke-virtual {v1, p0, v2}, Landroid/net/ConnectivityManager;->registerNetworkCallback(Landroid/net/NetworkRequest;Landroid/net/ConnectivityManager$NetworkCallback;)V
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1456
    goto :goto_0

    .line 1453
    :catch_0
    move-exception p0

    .line 1454
    const/4 v1, 0x0

    :try_start_3
    sput-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sNetworkCallback:Landroid/net/ConnectivityManager$NetworkCallback;

    .line 1455
    const-string v1, "LanSyncManager"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Cloud recovery monitor unavailable: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 1457
    :goto_0
    monitor-exit v0

    return-void

    .line 1442
    :cond_1
    monitor-exit v0

    return-void

    .line 1441
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method static registerDiscoveryNonce()Ljava/lang/String;
    .locals 13

    .line 297
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    .line 298
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2}, Ljava/util/concurrent/ConcurrentHashMap;->size()I

    move-result v3

    const/16 v4, 0x20

    if-lt v3, v4, :cond_7

    .line 299
    invoke-virtual {v2}, Ljava/util/concurrent/ConcurrentHashMap;->entrySet()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_2

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/util/Map$Entry;

    .line 300
    invoke-interface {v3}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Long;

    .line 301
    if-eqz v5, :cond_0

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    sub-long v6, v0, v6

    const-wide/16 v8, 0x3a98

    cmp-long v10, v6, v8

    if-gtz v10, :cond_0

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    cmp-long v8, v0, v6

    if-gez v8, :cond_1

    .line 302
    :cond_0
    sget-object v6, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-interface {v3}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v6, v3, v5}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 304
    :cond_1
    goto :goto_0

    .line 305
    :cond_2
    :goto_1
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2}, Ljava/util/concurrent/ConcurrentHashMap;->size()I

    move-result v3

    if-lt v3, v4, :cond_7

    .line 306
    nop

    .line 307
    nop

    .line 308
    invoke-virtual {v2}, Ljava/util/concurrent/ConcurrentHashMap;->entrySet()Ljava/util/Set;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v2

    const/4 v3, 0x0

    move-object v5, v3

    :goto_2
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_5

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/util/Map$Entry;

    .line 309
    invoke-interface {v6}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/lang/Long;

    .line 310
    if-eqz v3, :cond_3

    if-eqz v7, :cond_4

    if-eqz v5, :cond_3

    invoke-virtual {v7}, Ljava/lang/Long;->longValue()J

    move-result-wide v8

    invoke-virtual {v5}, Ljava/lang/Long;->longValue()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-gez v12, :cond_4

    .line 311
    :cond_3
    invoke-interface {v6}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 312
    move-object v5, v7

    .line 314
    :cond_4
    goto :goto_2

    .line 315
    :cond_5
    if-eqz v3, :cond_7

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v3, v5}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_6

    goto :goto_3

    .line 316
    :cond_6
    goto :goto_1

    .line 318
    :cond_7
    :goto_3
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v2

    .line 319
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sDiscoveryNonces:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-static {v0, v1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    invoke-virtual {v3, v2, v0}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 320
    return-object v2
.end method

.method static rememberWrite(Lpa/c;Lcom/supertws/dubokutv/SyncVersion;)V
    .locals 1

    .line 1650
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->writes:Ljava/util/Map;

    invoke-interface {v0, p0, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 1651
    return-void
.end method

.method public static requestSyncDebounced()V
    .locals 7

    .line 848
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 849
    sget-wide v2, Lcom/supertws/dubokutv/LanSyncManager;->sLastRequestSyncTime:J

    sub-long v2, v0, v2

    const-wide/16 v4, 0xbb8

    cmp-long v6, v2, v4

    if-gez v6, :cond_0

    .line 850
    return-void

    .line 852
    :cond_0
    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastRequestSyncTime:J

    .line 853
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->requestSyncFromLan()V

    .line 854
    return-void
.end method

.method public static requestSyncFromLan()V
    .locals 2

    .line 829
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 830
    :cond_0
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$4;

    invoke-direct {v1}, Lcom/supertws/dubokutv/LanSyncManager$4;-><init>()V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 844
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 845
    return-void
.end method

.method public static resolveLatestRecord(Ljava/lang/Object;Ljava/lang/Object;)Lpa/c;
    .locals 23

    .line 1318
    const-string v1, "LanSyncManager"

    move-object/from16 v2, p0

    check-cast v2, Lpa/c;

    .line 1320
    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_e

    .line 1321
    if-nez v3, :cond_0

    return-object v2

    .line 1323
    :cond_0
    nop

    .line 1324
    nop

    .line 1326
    const/4 v4, 0x0

    if-eqz p1, :cond_1

    .line 1328
    :try_start_1
    move-object/from16 v0, p1

    check-cast v0, Lqa/p;

    .line 1329
    iget-object v5, v0, Lqa/p;->f:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 1330
    :try_start_2
    iget-object v0, v0, Lqa/p;->b:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1331
    goto :goto_1

    :catchall_0
    move-exception v0

    goto :goto_0

    :catchall_1
    move-exception v0

    move-object v5, v4

    :goto_0
    move-object v0, v4

    goto :goto_1

    .line 1326
    :cond_1
    move-object v0, v4

    move-object v5, v0

    .line 1333
    :goto_1
    if-eqz v2, :cond_5

    .line 1334
    if-eqz v5, :cond_2

    :try_start_3
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-eqz v6, :cond_3

    :cond_2
    iget-object v5, v2, Lpa/c;->b:Ljava/lang/String;

    .line 1335
    :cond_3
    if-eqz v0, :cond_4

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-eqz v6, :cond_5

    :cond_4
    iget-object v0, v2, Lpa/c;->i:Ljava/lang/String;

    .line 1338
    :cond_5
    if-eqz v5, :cond_6

    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-eqz v6, :cond_7

    :cond_6
    if-eqz v0, :cond_19

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v6
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_e

    if-eqz v6, :cond_7

    move-object/from16 p0, v2

    goto/16 :goto_12

    .line 1342
    :cond_7
    nop

    .line 1343
    nop

    .line 1345
    :try_start_4
    const-string v6, "record_database"

    const/4 v7, 0x0

    invoke-virtual {v3, v6, v7, v4}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_a

    .line 1346
    if-nez v3, :cond_9

    .line 1386
    nop

    .line 1387
    if-eqz v3, :cond_8

    :try_start_5
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    goto :goto_2

    :catchall_2
    move-exception v0

    .line 1346
    :cond_8
    :goto_2
    return-object v2

    .line 1348
    :cond_9
    if-eqz v5, :cond_a

    :try_start_6
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_a

    if-eqz v0, :cond_a

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_a

    .line 1349
    const-string v6, "SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR detailPageUrl = ? ORDER BY modifiedAt DESC LIMIT 1"

    filled-new-array {v5, v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v6, v0}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v0

    move-object v4, v0

    goto :goto_4

    .line 1386
    :catchall_3
    move-exception v0

    move-object/from16 p0, v2

    :goto_3
    move-object v2, v0

    goto/16 :goto_f

    .line 1351
    :cond_a
    if-eqz v5, :cond_b

    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_b

    .line 1352
    const-string v0, "SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? ORDER BY modifiedAt DESC LIMIT 1"

    filled-new-array {v5}, [Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v0, v5}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    move-object v4, v0

    goto :goto_4

    .line 1355
    :cond_b
    :try_start_7
    const-string v5, "SELECT id, name, episode, progressInMillis, durationInMillis, createdAt, modifiedAt, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE detailPageUrl = ? ORDER BY modifiedAt DESC LIMIT 1"

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v5, v0}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v0

    move-object v4, v0

    .line 1359
    :goto_4
    if-eqz v4, :cond_14

    invoke-interface {v4}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v0

    if-eqz v0, :cond_14

    .line 1360
    invoke-interface {v4, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v0

    .line 1361
    const/4 v5, 0x1

    invoke-interface {v4, v5}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v5

    .line 1362
    const/4 v6, 0x2

    invoke-interface {v4, v6}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v6

    .line 1363
    const/4 v7, 0x3

    invoke-interface {v4, v7}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v12

    .line 1364
    const/4 v7, 0x4

    invoke-interface {v4, v7}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v14

    .line 1365
    const/4 v7, 0x5

    invoke-interface {v4, v7}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 1366
    const/4 v7, 0x6

    invoke-interface {v4, v7}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v18

    .line 1367
    const/4 v7, 0x7

    invoke-interface {v4, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v7

    .line 1368
    const/16 v8, 0x8

    invoke-interface {v4, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 1369
    const/16 v9, 0x9

    invoke-interface {v4, v9}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 1371
    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "resolveLatestRecord for "

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    const-string v11, ": resolved episode="

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    const-string v11, ", progress="

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_9

    const-wide/16 v20, 0x3e8

    move-object/from16 p0, v2

    move-object/from16 p1, v3

    :try_start_8
    div-long v2, v12, v20

    invoke-virtual {v10, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "s"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 1372
    new-instance v2, Lpa/c;
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 1373
    const-string v3, ""

    if-eqz v0, :cond_c

    goto :goto_5

    :cond_c
    move-object v0, v3

    .line 1374
    :goto_5
    if-eqz v5, :cond_d

    move-object v10, v5

    goto :goto_6

    :cond_d
    move-object v10, v3

    .line 1375
    :goto_6
    if-eqz v6, :cond_e

    move-object v11, v6

    goto :goto_7

    :cond_e
    move-object v11, v3

    .line 1380
    :goto_7
    if-eqz v7, :cond_f

    move-object/from16 v20, v7

    goto :goto_8

    :cond_f
    move-object/from16 v20, v3

    .line 1381
    :goto_8
    if-eqz v8, :cond_10

    move-object/from16 v21, v8

    goto :goto_9

    :cond_10
    move-object/from16 v21, v3

    .line 1382
    :goto_9
    if-eqz v9, :cond_11

    move-object/from16 v22, v9

    goto :goto_a

    :cond_11
    move-object/from16 v22, v3

    :goto_a
    move-object v8, v2

    move-object v9, v0

    :try_start_9
    invoke-direct/range {v8 .. v22}, Lpa/c;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JJJJLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_6

    .line 1386
    if-eqz v4, :cond_12

    :try_start_a
    invoke-interface {v4}, Landroid/database/Cursor;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    goto :goto_b

    :catchall_4
    move-exception v0

    .line 1387
    :cond_12
    :goto_b
    if-eqz p1, :cond_13

    :try_start_b
    invoke-virtual/range {p1 .. p1}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    goto :goto_c

    :catchall_5
    move-exception v0

    .line 1372
    :cond_13
    :goto_c
    return-object v2

    .line 1386
    :catchall_6
    move-exception v0

    move-object/from16 v3, p1

    goto/16 :goto_3

    .line 1359
    :cond_14
    move-object/from16 p0, v2

    move-object/from16 p1, v3

    .line 1386
    if-eqz v4, :cond_15

    :try_start_c
    invoke-interface {v4}, Landroid/database/Cursor;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_7

    goto :goto_d

    :catchall_7
    move-exception v0

    .line 1387
    :cond_15
    :goto_d
    if-eqz p1, :cond_16

    :try_start_d
    invoke-virtual/range {p1 .. p1}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_8

    goto :goto_e

    :catchall_8
    move-exception v0

    .line 1391
    :cond_16
    :goto_e
    goto :goto_14

    .line 1386
    :catchall_9
    move-exception v0

    move-object/from16 p0, v2

    move-object/from16 p1, v3

    goto/16 :goto_3

    :catchall_a
    move-exception v0

    move-object/from16 p0, v2

    move-object v2, v0

    move-object v3, v4

    :goto_f
    if-eqz v4, :cond_17

    :try_start_e
    invoke-interface {v4}, Landroid/database/Cursor;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_b

    goto :goto_10

    :catchall_b
    move-exception v0

    .line 1387
    :cond_17
    :goto_10
    if-eqz v3, :cond_18

    :try_start_f
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_c

    goto :goto_11

    :catchall_c
    move-exception v0

    .line 1388
    :cond_18
    :goto_11
    :try_start_10
    throw v2
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_d

    .line 1389
    :catchall_d
    move-exception v0

    goto :goto_13

    .line 1338
    :cond_19
    move-object/from16 p0, v2

    .line 1339
    :goto_12
    return-object p0

    .line 1389
    :catchall_e
    move-exception v0

    move-object/from16 p0, v2

    .line 1390
    :goto_13
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "resolveLatestRecord error: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1392
    :goto_14
    return-object p0
.end method

.method private respondAllRecords(Ljava/lang/String;)V
    .locals 2

    .line 779
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 780
    :cond_0
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$3;

    invoke-direct {v1, p0, p1}, Lcom/supertws/dubokutv/LanSyncManager$3;-><init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 825
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 826
    return-void
.end method

.method static resumeHoldKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 1081
    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_1

    .line 1082
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, "\u0000"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    if-eqz p1, :cond_1

    goto :goto_0

    :cond_1
    const-string p1, ""

    :goto_0
    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 1081
    :cond_2
    :goto_1
    const/4 p0, 0x0

    return-object p0
.end method

.method static sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 4

    .line 281
    const-string v0, "LanSyncManager"

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    .line 282
    if-eqz v1, :cond_1

    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 283
    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v1

    invoke-virtual {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1, p0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_1

    .line 285
    :cond_0
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "action"

    const-string v3, "PROGRESS_ACK"

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "from"

    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "to"

    .line 286
    invoke-virtual {v1, v2, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v1, "messageId"

    invoke-virtual {p0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "status"

    invoke-virtual {p0, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    .line 287
    invoke-virtual {p0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0, p2}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V

    .line 288
    const-string p0, "Progress ACK sent"

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 289
    goto :goto_0

    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "Progress ACK deferred: "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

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

    .line 290
    :goto_0
    return-void

    .line 283
    :cond_1
    :goto_1
    return-void
.end method

.method private static sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 880
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacketResult(Ljava/lang/String;Ljava/lang/String;)Z

    .line 881
    return-void
.end method

.method private static sendUdpPacketResult(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 14

    .line 884
    const-string v0, "LanSyncManager"

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_0

    return v2

    .line 885
    :cond_0
    nop

    .line 886
    nop

    .line 888
    const/4 v1, 0x0

    :try_start_0
    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    .line 889
    new-instance v3, Ljava/net/DatagramSocket;

    invoke-direct {v3}, Ljava/net/DatagramSocket;-><init>()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_8
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 890
    const/4 v1, 0x1

    :try_start_1
    invoke-virtual {v3, v1}, Ljava/net/DatagramSocket;->setBroadcast(Z)V

    .line 892
    const/16 v4, 0x2695

    const/16 v5, 0x2694

    const/4 v6, 0x2

    if-eqz p1, :cond_2

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_2

    .line 893
    invoke-static {p1}, Ljava/net/InetAddress;->getByName(Ljava/lang/String;)Ljava/net/InetAddress;

    move-result-object p1

    .line 894
    filled-new-array {v5, v4}, [I

    move-result-object v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_7
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    const/4 v5, 0x0

    :goto_0
    if-ge v2, v6, :cond_1

    :try_start_2
    aget v7, v4, v2
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 896
    :try_start_3
    new-instance v8, Ljava/net/DatagramPacket;

    array-length v9, p0

    invoke-direct {v8, p0, v9, p1, v7}, Ljava/net/DatagramPacket;-><init>([BILjava/net/InetAddress;I)V

    invoke-virtual {v3, v8}, Ljava/net/DatagramSocket;->send(Ljava/net/DatagramPacket;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 897
    nop

    .line 900
    const/4 v5, 0x1

    goto :goto_1

    .line 898
    :catch_0
    move-exception v7

    .line 899
    :try_start_4
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "sendUdpPacket unicast error: "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v7}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-static {v0, v7}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_1
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 894
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 940
    :catch_1
    move-exception p0

    move-object v1, v3

    move v2, v5

    goto/16 :goto_b

    .line 902
    :cond_1
    goto/16 :goto_a

    .line 905
    :cond_2
    :try_start_5
    const-string p1, "255.255.255.255"

    invoke-static {p1}, Ljava/net/InetAddress;->getByName(Ljava/lang/String;)Ljava/net/InetAddress;

    move-result-object p1

    .line 906
    filled-new-array {v5, v4}, [I

    move-result-object v7
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_4
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    const/4 v8, 0x0

    const/4 v9, 0x0

    :goto_2
    if-ge v8, v6, :cond_3

    :try_start_6
    aget v10, v7, v8
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_3
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 908
    :try_start_7
    new-instance v11, Ljava/net/DatagramPacket;

    array-length v12, p0

    invoke-direct {v11, p0, v12, p1, v10}, Ljava/net/DatagramPacket;-><init>([BILjava/net/InetAddress;I)V

    invoke-virtual {v3, v11}, Ljava/net/DatagramSocket;->send(Ljava/net/DatagramPacket;)V
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_2
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    .line 909
    nop

    .line 912
    const/4 v9, 0x1

    goto :goto_3

    .line 910
    :catch_2
    move-exception v10

    .line 911
    :try_start_8
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v12, "sendUdpPacket global broadcast error: "

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v10}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v11, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-static {v0, v10}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_3
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    .line 906
    :goto_3
    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    .line 914
    :catch_3
    move-exception p1

    goto :goto_4

    .line 916
    :cond_3
    goto :goto_5

    .line 914
    :catch_4
    move-exception p1

    const/4 v9, 0x0

    .line 915
    :goto_4
    :try_start_9
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "sendUdpPacket global address error: "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v7, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_6
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    .line 920
    :goto_5
    :try_start_a
    invoke-static {}, Ljava/net/NetworkInterface;->getNetworkInterfaces()Ljava/util/Enumeration;

    move-result-object p1

    .line 921
    :cond_4
    :goto_6
    if-eqz p1, :cond_8

    invoke-interface {p1}, Ljava/util/Enumeration;->hasMoreElements()Z

    move-result v0
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    if-eqz v0, :cond_8

    .line 923
    :try_start_b
    invoke-interface {p1}, Ljava/util/Enumeration;->nextElement()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/net/NetworkInterface;

    .line 924
    invoke-virtual {v0}, Ljava/net/NetworkInterface;->isLoopback()Z

    move-result v7

    if-nez v7, :cond_4

    invoke-virtual {v0}, Ljava/net/NetworkInterface;->isUp()Z

    move-result v7

    if-nez v7, :cond_5

    goto :goto_6

    .line 925
    :cond_5
    invoke-virtual {v0}, Ljava/net/NetworkInterface;->getInterfaceAddresses()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_7
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v7

    if-eqz v7, :cond_7

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/net/InterfaceAddress;

    .line 926
    invoke-virtual {v7}, Ljava/net/InterfaceAddress;->getBroadcast()Ljava/net/InetAddress;

    move-result-object v7

    .line 927
    if-eqz v7, :cond_6

    .line 928
    filled-new-array {v5, v4}, [I

    move-result-object v8

    const/4 v10, 0x0

    :goto_8
    if-ge v10, v6, :cond_6

    aget v11, v8, v10
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_0

    .line 930
    :try_start_c
    new-instance v12, Ljava/net/DatagramPacket;

    array-length v13, p0

    invoke-direct {v12, p0, v13, v7, v11}, Ljava/net/DatagramPacket;-><init>([BILjava/net/InetAddress;I)V

    invoke-virtual {v3, v12}, Ljava/net/DatagramSocket;->send(Ljava/net/DatagramPacket;)V
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_5
    .catchall {:try_start_c .. :try_end_c} :catchall_0

    .line 931
    nop

    .line 932
    const/4 v9, 0x1

    goto :goto_9

    :catch_5
    move-exception v11

    .line 928
    :goto_9
    add-int/lit8 v10, v10, 0x1

    goto :goto_8

    .line 935
    :cond_6
    goto :goto_7

    .line 936
    :catchall_0
    move-exception v0

    :cond_7
    goto :goto_6

    .line 938
    :cond_8
    move v5, v9

    goto :goto_a

    :catchall_1
    move-exception p0

    move v5, v9

    .line 943
    :goto_a
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result p0

    if-nez p0, :cond_a

    .line 944
    invoke-virtual {v3}, Ljava/net/DatagramSocket;->close()V

    goto :goto_c

    .line 940
    :catch_6
    move-exception p0

    move-object v1, v3

    move v2, v9

    goto :goto_b

    .line 943
    :catchall_2
    move-exception p0

    move-object v1, v3

    goto :goto_d

    .line 940
    :catch_7
    move-exception p0

    move-object v1, v3

    goto :goto_b

    .line 943
    :catchall_3
    move-exception p0

    goto :goto_d

    .line 940
    :catch_8
    move-exception p0

    .line 941
    :goto_b
    :try_start_d
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "sendUdpPacket error: "

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_3

    .line 943
    if-eqz v1, :cond_9

    invoke-virtual {v1}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result p0

    if-nez p0, :cond_9

    .line 944
    invoke-virtual {v1}, Ljava/net/DatagramSocket;->close()V

    .line 947
    :cond_9
    move v5, v2

    :cond_a
    :goto_c
    return v5

    .line 943
    :goto_d
    if-eqz v1, :cond_b

    invoke-virtual {v1}, Ljava/net/DatagramSocket;->isClosed()Z

    move-result p1

    if-nez p1, :cond_b

    .line 944
    invoke-virtual {v1}, Ljava/net/DatagramSocket;->close()V

    .line 946
    :cond_b
    throw p0
.end method

.method static shouldAutoNextOnResume(JJZLjava/lang/String;)Z
    .locals 4

    .line 1166
    const/4 v0, 0x0

    if-eqz p4, :cond_5

    const-wide/16 v1, 0x0

    cmp-long p4, p0, v1

    if-lez p4, :cond_5

    cmp-long p4, p2, v1

    if-gtz p4, :cond_0

    goto :goto_1

    .line 1167
    :cond_0
    if-eqz p5, :cond_4

    invoke-virtual {p5}, Ljava/lang/String;->isEmpty()Z

    move-result p4

    if-eqz p4, :cond_1

    goto :goto_0

    .line 1168
    :cond_1
    sub-long p4, p2, p0

    const-wide/32 v1, 0x186a0

    cmp-long v3, p4, v1

    if-lez v3, :cond_2

    const-wide/16 p4, 0x64

    mul-long p0, p0, p4

    const-wide/16 p4, 0x63

    mul-long p2, p2, p4

    cmp-long p4, p0, p2

    if-ltz p4, :cond_3

    :cond_2
    const/4 v0, 0x1

    :cond_3
    return v0

    .line 1167
    :cond_4
    :goto_0
    return v0

    .line 1166
    :cond_5
    :goto_1
    return v0
.end method

.method private static showToast(Ljava/lang/String;)V
    .locals 2

    .line 1397
    :try_start_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveActivity:Landroid/app/Activity;

    if-nez v0, :cond_0

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 1398
    :cond_0
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v1, Lcom/supertws/dubokutv/LanSyncManager$6;

    invoke-direct {v1, p0}, Lcom/supertws/dubokutv/LanSyncManager$6;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 1408
    :catchall_0
    move-exception p0

    :cond_1
    :goto_0
    nop

    .line 1409
    return-void
.end method

.method public static skipUnchangedPlaybackSave(Ljava/lang/Object;)Z
    .locals 14

    .line 1568
    check-cast p0, Lpa/c;

    .line 1569
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    sget-wide v2, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    const/4 v4, 0x1

    const-wide/16 v5, 0x0

    cmp-long v7, v0, v2

    if-gez v7, :cond_1

    .line 1570
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    iget-object v1, p0, Lpa/c;->b:Ljava/lang/String;

    iget-object v2, p0, Lpa/c;->c:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/LanSyncManager;->isResumeHoldMatch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    return v4

    .line 1571
    :cond_0
    const/4 v0, 0x0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 1572
    sput-wide v5, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 1574
    :cond_1
    iget-wide v0, p0, Lpa/c;->d:J

    const-wide/16 v2, 0x3a98

    const-string v7, "LanSyncManager"

    cmp-long v8, v0, v2

    if-gez v8, :cond_4

    sget-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    cmp-long v2, v0, v5

    if-lez v2, :cond_4

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    iget-object v1, p0, Lpa/c;->b:Ljava/lang/String;

    iget-object v2, p0, Lpa/c;->c:Ljava/lang/String;

    .line 1575
    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/LanSyncManager;->isResumeHoldMatch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    .line 1576
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    sget-wide v2, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    sub-long/2addr v0, v2

    .line 1577
    cmp-long v2, v0, v5

    if-ltz v2, :cond_4

    const-wide/16 v2, 0x2710

    cmp-long v8, v0, v2

    if-gez v8, :cond_4

    .line 1578
    iget-object v0, p0, Lpa/c;->b:Ljava/lang/String;

    iget-object v1, p0, Lpa/c;->c:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/supertws/dubokutv/LanSyncManager;->querySavedProgress(Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide v0

    .line 1579
    iget-wide v2, p0, Lpa/c;->e:J

    cmp-long v8, v2, v5

    if-lez v8, :cond_2

    iget-wide v2, p0, Lpa/c;->e:J

    goto :goto_0

    :cond_2
    iget-object v2, p0, Lpa/c;->b:Ljava/lang/String;

    iget-object v3, p0, Lpa/c;->c:Ljava/lang/String;

    invoke-static {v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide v2

    .line 1580
    :goto_0
    cmp-long v8, v2, v5

    if-lez v8, :cond_4

    iget-wide v5, p0, Lpa/c;->d:J

    cmp-long v8, v0, v5

    if-lez v8, :cond_4

    sub-long v5, v2, v0

    const-wide/32 v8, 0x186a0

    cmp-long v10, v5, v8

    if-lez v10, :cond_3

    const-wide/16 v5, 0x64

    mul-long v5, v5, v0

    const-wide/16 v8, 0x63

    mul-long v8, v8, v2

    cmp-long v10, v5, v8

    if-ltz v10, :cond_4

    .line 1582
    :cond_3
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Skipped early <15s overwrite of near-end record: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, p0, Lpa/c;->b:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, p0, Lpa/c;->c:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " (rec="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-wide v8, p0, Lpa/c;->d:J

    const-wide/16 v10, 0x3e8

    div-long/2addr v8, v10

    invoke-virtual {v5, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v5, "s, saved="

    invoke-virtual {p0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    div-long/2addr v0, v10

    invoke-virtual {p0, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, "s/"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    div-long/2addr v2, v10

    invoke-virtual {p0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, "s)"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v7, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1584
    return v4

    .line 1588
    :cond_4
    sget-object v0, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->initialize(Landroid/content/Context;)V

    .line 1589
    nop

    .line 1590
    const/4 v0, 0x0

    :try_start_0
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    if-eqz v1, :cond_5

    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    check-cast v1, Landroidx/compose/foundation/layout/s0;

    invoke-virtual {v1}, Landroidx/compose/foundation/layout/s0;->m()Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v1, :cond_5

    const/4 v1, 0x1

    goto :goto_1

    :cond_5
    const/4 v1, 0x0

    .line 1593
    :goto_1
    move v13, v1

    goto :goto_2

    .line 1591
    :catchall_0
    move-exception v1

    .line 1592
    instance-of v2, v1, Ljava/lang/LinkageError;

    if-eqz v2, :cond_6

    const-string v2, "LinkageError in skipUnchangedPlaybackSave"

    invoke-static {v7, v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 1594
    :cond_6
    const/4 v13, 0x0

    :goto_2
    sget-object v8, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    iget-object v9, p0, Lpa/c;->b:Ljava/lang/String;

    iget-object v10, p0, Lpa/c;->c:Ljava/lang/String;

    iget-wide v11, p0, Lpa/c;->d:J

    invoke-virtual/range {v8 .. v13}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->shouldSkip(Ljava/lang/String;Ljava/lang/String;JZ)Z

    move-result p0

    if-eqz p0, :cond_7

    return v4

    .line 1595
    :cond_7
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->ensureClockTable()V

    .line 1596
    return v0
.end method

.method public static declared-synchronized syncLanClock()V
    .locals 9

    const-class v0, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 857
    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v1, :cond_0

    monitor-exit v0

    return-void

    .line 858
    :cond_0
    :try_start_1
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    .line 859
    sget-wide v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastClockProbeAt:J

    sub-long v3, v1, v3

    .line 860
    const-wide/16 v5, 0x7530

    cmp-long v7, v3, v5

    if-gez v7, :cond_1

    sub-long/2addr v5, v3

    goto :goto_0

    :cond_1
    const-wide/32 v5, 0x1b7740

    .line 861
    :goto_0
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sClockRefresh:Ljava/util/concurrent/ScheduledFuture;

    .line 862
    if-eqz v3, :cond_2

    const/4 v4, 0x0

    invoke-interface {v3, v4}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 863
    :cond_2
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v4, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda2;

    invoke-direct {v4}, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda2;-><init>()V

    sget-object v8, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v3, v4, v5, v6, v8}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v3

    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sClockRefresh:Ljava/util/concurrent/ScheduledFuture;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 864
    if-gez v7, :cond_3

    monitor-exit v0

    return-void

    .line 865
    :cond_3
    :try_start_2
    sput-wide v1, Lcom/supertws/dubokutv/LanSyncManager;->sLastClockProbeAt:J

    .line 866
    new-instance v1, Ljava/lang/Thread;

    new-instance v2, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda3;

    invoke-direct {v2}, Lcom/supertws/dubokutv/LanSyncManager$$ExternalSyntheticLambda3;-><init>()V

    const-string v3, "LanSync-TimeProbe"

    invoke-direct {v1, v2, v3}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 876
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 877
    monitor-exit v0

    return-void

    .line 856
    :catchall_0
    move-exception v1

    monitor-exit v0

    throw v1
.end method

.method public static unregisterActivePlayer(Ljava/lang/Object;)V
    .locals 2

    .line 1053
    if-eqz p0, :cond_0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    if-ne p0, v0, :cond_1

    .line 1054
    :cond_0
    const/4 p0, 0x0

    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveExoPlayer:Ljava/lang/Object;

    .line 1055
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveVideoAddress:Ljava/lang/Object;

    .line 1056
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sActiveRefreshCallback:Ljava/lang/Object;

    .line 1057
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sLastResumeKey:Ljava/lang/String;

    .line 1058
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingResumeOffset:J

    .line 1059
    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeStartedAtMs:J

    .line 1060
    sput-object p0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldKey:Ljava/lang/String;

    .line 1061
    sput-wide v0, Lcom/supertws/dubokutv/LanSyncManager;->sResumeSyncHoldUntilMs:J

    .line 1063
    :cond_1
    return-void
.end method


# virtual methods
.method synthetic lambda$handleIncomingJson$0$com-supertws-dubokutv-LanSyncManager(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)V
    .locals 7

    .line 491
    :try_start_0
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->hashCode()I

    move-result v0

    rem-int/lit16 v0, v0, 0xb4

    invoke-static {v0}, Ljava/lang/Math;->abs(I)I

    move-result v0

    int-to-long v0, v0

    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    .line 492
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v0

    iget-object v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v2}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v2

    .line 493
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "action"

    const-string v6, "TIME_REPLY"

    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v4

    const-string v5, "from"

    sget-object v6, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v4

    const-string v5, "to"

    .line 494
    invoke-virtual {v4, v5, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v4, "nonce"

    invoke-virtual {p1, v4, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "t1"

    invoke-virtual {p1, p2, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "t2"

    invoke-virtual {p1, p2, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "t3"

    invoke-virtual {p1, p2, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "uncertaintyMs"

    iget-object p3, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    .line 495
    invoke-static {p3}, Lcom/supertws/dubokutv/FamilyClock;->uncertainty(Landroid/content/Context;)J

    move-result-wide p3

    invoke-virtual {p1, p2, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "trusted"

    iget-object p3, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {p3}, Lcom/supertws/dubokutv/FamilyClock;->isTrusted(Landroid/content/Context;)Z

    move-result p3

    invoke-virtual {p1, p2, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    .line 496
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1, p5}, Lcom/supertws/dubokutv/LanSyncManager;->sendUdpPacket(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 497
    goto :goto_0

    :catch_0
    move-exception p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "LAN clock reply deferred: "

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "LanSyncManager"

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 498
    :goto_0
    return-void
.end method

.method scheduleReceiverRestartLocked()V
    .locals 6

    .line 191
    iget v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->receiverRetryDelayMs(I)J

    move-result-wide v0

    .line 192
    iget v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    const v3, 0x7fffffff

    if-ge v2, v3, :cond_0

    add-int/lit8 v2, v2, 0x1

    iput v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    .line 193
    :cond_0
    iget-wide v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    .line 194
    iget-object v4, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    if-eqz v4, :cond_1

    const/4 v5, 0x0

    invoke-interface {v4, v5}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 195
    :cond_1
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Scheduling LAN receiver restart in "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "ms (attempt "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget v5, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, ")"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "LanSyncManager"

    invoke-static {v5, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 196
    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v5, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;

    invoke-direct {v5, p0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;-><init>(Lcom/supertws/dubokutv/LanSyncManager;J)V

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v4, v5, v0, v1, v2}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    iput-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    .line 197
    return-void
.end method

.method public declared-synchronized startReceiver()V
    .locals 5

    monitor-enter p0

    .line 200
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 201
    iget-boolean v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    if-nez v1, :cond_2

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->isLanSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    .line 202
    :cond_0
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    if-eqz v1, :cond_1

    .line 203
    const/4 v2, 0x0

    invoke-interface {v1, v2}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 204
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    .line 206
    :cond_1
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 207
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    .line 208
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 209
    iget-wide v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    .line 210
    new-instance v3, Ljava/lang/Thread;

    new-instance v4, Lcom/supertws/dubokutv/LanSyncManager$1;

    invoke-direct {v4, p0, v1, v2}, Lcom/supertws/dubokutv/LanSyncManager$1;-><init>(Lcom/supertws/dubokutv/LanSyncManager;J)V

    invoke-direct {v3, v4}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 256
    invoke-virtual {v3, v0}, Ljava/lang/Thread;->setDaemon(Z)V

    .line 257
    const-string v0, "LanSync-Receiver"

    invoke-virtual {v3, v0}, Ljava/lang/Thread;->setName(Ljava/lang/String;)V

    .line 258
    invoke-virtual {v3}, Ljava/lang/Thread;->start()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 259
    monitor-exit p0

    return-void

    .line 201
    :cond_2
    :goto_0
    monitor-exit p0

    return-void

    .line 199
    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method public declared-synchronized stopReceiver()V
    .locals 5

    monitor-enter p0

    .line 262
    const/4 v0, 0x0

    :try_start_0
    iput-boolean v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    .line 263
    iget-wide v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    .line 264
    iput v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRetryCount:I

    .line 265
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    const/4 v2, 0x0

    if-eqz v1, :cond_0

    .line 266
    invoke-interface {v1, v0}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 267
    iput-object v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    .line 269
    :cond_0
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 270
    iput-object v2, p0, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverSocket:Ljava/net/DatagramSocket;

    .line 271
    if-eqz v0, :cond_1

    invoke-virtual {v0}, Ljava/net/DatagramSocket;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 272
    :cond_1
    monitor-exit p0

    return-void

    .line 261
    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method
