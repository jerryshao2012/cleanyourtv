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

    .line 963
    iput-boolean p1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    iput-object p2, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$recordObj:Ljava/lang/Object;

    iput-object p3, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    iput-wide p4, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$dirtyRevision:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic lambda$run$0(Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 1

    .line 1014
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

    .line 1015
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
    .locals 13

    .line 967
    const/4 v0, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_1

    iget-boolean v1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v1, :cond_0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    :cond_0
    return-void

    .line 968
    :cond_1
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$recordObj:Ljava/lang/Object;

    check-cast v1, Lpa/c;

    .line 969
    iget-object v2, v1, Lpa/c;->b:Ljava/lang/String;

    .line 970
    iget-object v3, v1, Lpa/c;->c:Ljava/lang/String;

    .line 971
    iget-wide v4, v1, Lpa/c;->d:J

    .line 972
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v6

    invoke-virtual {v6}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v6

    .line 974
    sget-object v7, Lcom/supertws/dubokutv/LanSyncManager;->sSendDedupeLock:Ljava/lang/Object;

    monitor-enter v7
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 975
    :try_start_1
    iget-object v8, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    if-eqz v8, :cond_2

    sget-object v8, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v9, v1, Lpa/c;->b:Ljava/lang/String;

    iget-object v10, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    invoke-virtual {v8, v9, v10}, Lcom/supertws/dubokutv/HandoffProgress;->owns(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z

    move-result v8

    if-nez v8, :cond_2

    monitor-exit v7

    return-void

    .line 977
    :cond_2
    iget-boolean v8, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v8, :cond_3

    if-eqz v2, :cond_3

    sget-object v8, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentName:Ljava/lang/String;

    invoke-virtual {v2, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_3

    if-eqz v3, :cond_3

    sget-object v8, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentEpisode:Ljava/lang/String;

    .line 978
    invoke-virtual {v3, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_3

    sget-wide v8, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentProgressMs:J

    sub-long v8, v4, v8

    .line 979
    invoke-static {v8, v9}, Ljava/lang/Math;->abs(J)J

    move-result-wide v8

    const-wide/16 v10, 0x7d0

    cmp-long v12, v8, v10

    if-gez v12, :cond_3

    .line 980
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 981
    monitor-exit v7

    return-void

    .line 984
    :cond_3
    new-instance v8, Lorg/json/JSONObject;

    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V

    .line 985
    const-string v9, "from"

    sget-object v10, Lcom/supertws/dubokutv/LanSyncManager;->sCurrentDeviceId:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 986
    const-string v9, "id"

    iget-object v10, v1, Lpa/c;->a:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 987
    const-string v9, "name"

    iget-object v10, v1, Lpa/c;->b:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 988
    const-string v9, "episode"

    iget-object v10, v1, Lpa/c;->c:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 989
    const-string v9, "progressInMillis"

    iget-wide v10, v1, Lpa/c;->d:J

    invoke-virtual {v8, v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 990
    const-string v9, "durationInMillis"

    iget-wide v10, v1, Lpa/c;->e:J

    invoke-virtual {v8, v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 991
    const-string v9, "modifiedAt"

    iget-wide v10, v1, Lpa/c;->g:J

    invoke-virtual {v8, v9, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 992
    iget-object v9, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$committedVersion:Lcom/supertws/dubokutv/SyncVersion;

    if-nez v9, :cond_4

    .line 993
    invoke-static {v1}, Lcom/supertws/dubokutv/LanSyncManager;->access$200(Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v9

    goto :goto_0

    .line 994
    :cond_4
    nop

    .line 995
    :goto_0
    if-nez v9, :cond_5

    monitor-exit v7

    return-void

    .line 996
    :cond_5
    const-string v10, "clockVersion"

    invoke-static {v9}, Lcom/supertws/dubokutv/SyncVersionStore;->toJson(Lcom/supertws/dubokutv/SyncVersion;)Lorg/json/JSONObject;

    move-result-object v9

    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 997
    const-string v9, "messageId"

    invoke-virtual {v8, v9, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 998
    const-string v9, "videoPageUrl"

    iget-object v10, v1, Lpa/c;->h:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 999
    const-string v9, "detailPageUrl"

    iget-object v10, v1, Lpa/c;->i:Ljava/lang/String;

    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1000
    const-string v9, "posterUrl"

    iget-object v1, v1, Lpa/c;->j:Ljava/lang/String;

    invoke-virtual {v8, v9, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1002
    nop

    .line 1003
    iget-boolean v1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v1, :cond_6

    .line 1004
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v9, Lcom/supertws/dubokutv/LanSyncManager$5$1;

    invoke-direct {v9, p0, v6}, Lcom/supertws/dubokutv/LanSyncManager$5$1;-><init>(Lcom/supertws/dubokutv/LanSyncManager$5;Ljava/lang/String;)V

    sget-object v10, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v11, 0xbb8

    invoke-interface {v1, v9, v11, v12, v10}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v1

    .line 1012
    sget-object v9, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v9, v6, v1}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 1013
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    const/4 v9, 0x1

    new-array v9, v9, [J

    iget-wide v10, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$dirtyRevision:J

    aput-wide v10, v9, v0

    invoke-virtual {v1, v6, v9}, Ljava/util/concurrent/ConcurrentHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 1014
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v9, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda0;

    invoke-direct {v9, v6, v8}, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda0;-><init>(Ljava/lang/String;Lorg/json/JSONObject;)V

    sget-object v10, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v11, 0xfa

    invoke-interface {v1, v9, v11, v12, v10}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    .line 1015
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sSyncQueue:Ljava/util/concurrent/ScheduledExecutorService;

    new-instance v9, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda1;

    invoke-direct {v9, v6, v8}, Lcom/supertws/dubokutv/LanSyncManager$5$$ExternalSyntheticLambda1;-><init>(Ljava/lang/String;Lorg/json/JSONObject;)V

    sget-object v10, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v11, 0x1f4

    invoke-interface {v1, v9, v11, v12, v10}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    .line 1017
    :cond_6
    invoke-virtual {v8}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v8, 0x0

    invoke-static {v1, v8}, Lcom/supertws/dubokutv/LanSyncManager;->access$300(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_9

    .line 1018
    sget-object v1, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v1, v6}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/concurrent/ScheduledFuture;

    .line 1019
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sPendingProgressRevision:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v2, v6}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 1020
    if-eqz v1, :cond_7

    invoke-interface {v1, v0}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 1021
    :cond_7
    iget-boolean v1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v1, :cond_8

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1022
    :cond_8
    monitor-exit v7

    return-void

    .line 1024
    :cond_9
    sput-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentName:Ljava/lang/String;

    .line 1025
    sput-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentEpisode:Ljava/lang/String;

    .line 1026
    sput-wide v4, Lcom/supertws/dubokutv/LanSyncManager;->sLastSentProgressMs:J

    .line 1027
    monitor-exit v7
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1028
    :try_start_2
    const-string v1, "LanSyncManager"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "Broadcasted progress update: "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v6, " "

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " @"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-wide/16 v6, 0x3e8

    div-long/2addr v4, v6

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "s"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 1032
    goto :goto_1

    .line 1027
    :catchall_0
    move-exception v1

    :try_start_3
    monitor-exit v7
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw v1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 1029
    :catch_0
    move-exception v1

    .line 1030
    const-string v2, "LanSyncManager"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Failed to broadcast progress: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 1031
    iget-boolean v1, p0, Lcom/supertws/dubokutv/LanSyncManager$5;->val$critical:Z

    if-nez v1, :cond_a

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    .line 1033
    :cond_a
    :goto_1
    return-void
.end method
