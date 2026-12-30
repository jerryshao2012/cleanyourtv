.class Lcom/supertws/dubokutv/LanSyncManager$5;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/LanSyncManager;->publishPlaybackProgress(Ljava/lang/Object;ZLcom/supertws/dubokutv/SyncVersion;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

.field final synthetic val$critical:Z

.field final synthetic val$dirtyRevision:J

.field final synthetic val$recordObj:Ljava/lang/Object;


# direct methods
.method constructor <init>(ZLjava/lang/Object;Lcom/supertws/dubokutv/SyncVersion;J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 961
    iput-boolean p1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    iput-object p2, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$recordObj:Ljava/lang/Object;

    iput-object p3, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    iput-wide p4, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$dirtyRevision:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic lambda$run$0(Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 1

    .line 1010
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v0, p0}, Ljava/util/concurrent/ConcurrentHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 p1, 0x0

    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->access$100(Ljava/lang/String;Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method static synthetic lambda$run$1(Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 1

    .line 1011
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v0, p0}, Ljava/util/concurrent/ConcurrentHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 p1, 0x0

    invoke-static {p0, p1}, Lcom/supertws/dubokutv/LanSyncManager;->access$100(Ljava/lang/String;Ljava/lang/String;)V

    :cond_0
    return-void
.end method


# virtual methods
.method public run()V
    .locals 17

    .line 965
    move-object/from16 v1, p0

    const/4 v2, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_1

    iget-boolean v0, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v0, :cond_0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    :cond_0
    return-void

    .line 966
    :cond_1
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$recordObj:Ljava/lang/Object;

    check-cast v0, Lpa/c;

    .line 967
    iget-object v3, v0, Lpa/c;->b:Ljava/lang/String;

    .line 968
    iget-object v4, v0, Lpa/c;->c:Ljava/lang/String;

    .line 969
    iget-wide v5, v0, Lpa/c;->d:J

    .line 970
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v7

    invoke-virtual {v7}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v7

    .line 972
    sget-object v8, Lcom/supertws/dubokutv/LanSyncManager;->sSendDedupeLock:Ljava/lang/Object;

    monitor-enter v8
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 974
    :try_start_1
    iget-boolean v9, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v9, :cond_2

    if-eqz v3, :cond_2

    sget-object v9, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentName:Ljava/lang/String;

    invoke-virtual {v3, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_2

    if-eqz v4, :cond_2

    sget-object v9, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentEpisode:Ljava/lang/String;

    .line 975
    invoke-virtual {v4, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_2

    sget-wide v9, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentProgressMs:J

    sub-long v9, v5, v9

    .line 976
    invoke-static {v9, v10}, Ljava/lang/Math;->abs(J)J

    move-result-wide v9

    const-wide/16 v11, 0x7d0

    cmp-long v13, v9, v11

    if-gez v13, :cond_2

    .line 977
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 978
    monitor-exit v8

    return-void

    .line 981
    :cond_2
    new-instance v9, Lorg/json/JSONObject;

    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V

    .line 982
    const-string v10, "from"

    sget-object v11, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 983
    const-string v10, "id"

    iget-object v11, v0, Lpa/c;->a:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 984
    const-string v10, "name"

    iget-object v11, v0, Lpa/c;->b:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 985
    const-string v10, "episode"

    iget-object v11, v0, Lpa/c;->c:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 986
    const-string v10, "progressInMillis"

    iget-wide v11, v0, Lpa/c;->d:J

    invoke-virtual {v9, v10, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 987
    const-string v10, "durationInMillis"

    iget-wide v11, v0, Lpa/c;->e:J

    invoke-virtual {v9, v10, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 988
    const-string v10, "modifiedAt"

    iget-wide v11, v0, Lpa/c;->g:J

    invoke-virtual {v9, v10, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 989
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    if-nez v10, :cond_3

    .line 990
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v11

    iget-object v12, v0, Lpa/c;->b:Ljava/lang/String;

    iget-object v13, v0, Lpa/c;->i:Ljava/lang/String;

    iget-wide v14, v0, Lpa/c;->g:J

    sget-object v16, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-static/range {v11 .. v16}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v10

    goto :goto_0

    .line 991
    :cond_3
    nop

    .line 992
    :goto_0
    const-string v11, "clockVersion"

    invoke-static {v10}, Lcom/supertws/dubokutv/SyncVersionStore;->toJson(Lcom/supertws/dubokutv/SyncVersion;)Lorg/json/JSONObject;

    move-result-object v10

    invoke-virtual {v9, v11, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 993
    const-string v10, "messageId"

    invoke-virtual {v9, v10, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 994
    const-string v10, "videoPageUrl"

    iget-object v11, v0, Lpa/c;->h:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 995
    const-string v10, "detailPageUrl"

    iget-object v11, v0, Lpa/c;->i:Ljava/lang/String;

    invoke-virtual {v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 996
    const-string v10, "posterUrl"

    iget-object v0, v0, Lpa/c;->j:Ljava/lang/String;

    invoke-virtual {v9, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 998
    nop

    .line 999
    iget-boolean v0, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v0, :cond_4

    .line 1000
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v10, Lcom/supertws/dubokutv/LanSyncManager$5$1;

    invoke-direct {v10, v1, v7}, Lcom/supertws/dubokutv/LanSyncManager$5$1;-><init>(Lcom/supertws/dubokutv/LanSyncManager$5;Ljava/lang/String;)V

    sget-object v11, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v12, 0xbb8

    invoke-interface {v0, v10, v12, v13, v11}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    .line 1008
    sget-object v10, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v10, v7, v0}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 1009
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    const/4 v10, 0x1

    new-array v10, v10, [J

    iget-wide v11, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$dirtyRevision:J

    aput-wide v11, v10, v2

    invoke-virtual {v0, v7, v10}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 1010
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v10, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda0;

    invoke-direct {v10, v7, v9}, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda0;-><init>(Ljava/lang/String;Lorg/json/JSONObject;)V

    sget-object v11, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v12, 0xfa

    invoke-interface {v0, v10, v12, v13, v11}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    .line 1011
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v10, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda1;

    invoke-direct {v10, v7, v9}, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda1;-><init>(Ljava/lang/String;Lorg/json/JSONObject;)V

    sget-object v11, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v12, 0x1f4

    invoke-interface {v0, v10, v12, v13, v11}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    .line 1013
    :cond_4
    invoke-virtual {v9}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v9, 0x0

    invoke-static {v0, v9}, Lcom/supertws/dubokutv/LanSyncManager;->access$200(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_7

    .line 1014
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v0, v7}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/concurrent/ScheduledFuture;

    .line 1015
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v3, v7}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 1016
    if-eqz v0, :cond_5

    invoke-interface {v0, v2}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 1017
    :cond_5
    iget-boolean v0, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v0, :cond_6

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1018
    :cond_6
    monitor-exit v8

    return-void

    .line 1020
    :cond_7
    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentName:Ljava/lang/String;

    .line 1021
    sput-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentEpisode:Ljava/lang/String;

    .line 1022
    sput-wide v5, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentProgressMs:J

    .line 1023
    monitor-exit v8
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1024
    :try_start_2
    const-string v0, "LanSyncManager"

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "Broadcasted progress update: "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v7, " "

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " @"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-wide/16 v7, 0x3e8

    div-long/2addr v5, v7

    invoke-virtual {v3, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "s"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 1028
    goto :goto_1

    .line 1023
    :catchall_0
    move-exception v0

    :try_start_3
    monitor-exit v8
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw v0
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 1025
    :catch_0
    move-exception v0

    .line 1026
    const-string v3, "LanSyncManager"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Failed to broadcast progress: "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1027
    iget-boolean v0, v1, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v0, :cond_8

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1029
    :cond_8
    :goto_1
    return-void
.end method
