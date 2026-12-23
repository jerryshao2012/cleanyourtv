.class Lcom/supertws/dubokutv/CloudSyncClient$3;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/CloudSyncClient;->fetchKnownPeers(Landroid/content/Context;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$requestGeneration:J


# direct methods
.method constructor <init>(J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 408
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 23

    .line 410
    move-object/from16 v1, p0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->beginRead()J

    move-result-wide v2

    .line 411
    nop

    .line 412
    nop

    .line 414
    const/4 v4, 0x3

    const/4 v8, 0x1

    const/4 v9, 0x0

    :try_start_0
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_c

    .line 415
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v11

    monitor-enter v11
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_5

    :try_start_1
    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    monitor-exit v11
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    .line 416
    :try_start_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v11

    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 417
    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v12

    .line 418
    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v13

    .line 419
    nop

    .line 420
    nop

    .line 421
    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v14

    .line 422
    if-eqz v13, :cond_6

    invoke-interface {v14}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v15

    const/4 v0, 0x0

    const/16 v16, 0x0

    const/16 v17, 0x0

    :goto_0
    invoke-interface {v15}, Ljava/util/Iterator;->hasNext()Z

    move-result v18

    if-eqz v18, :cond_5

    invoke-interface {v15}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v18

    move-object/from16 v5, v18

    check-cast v5, Ljava/lang/String;

    .line 423
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v19

    cmp-long v21, v9, v19

    if-nez v21, :cond_3

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v9
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    if-nez v9, :cond_1

    goto/16 :goto_3

    .line 424
    :cond_1
    add-int/lit8 v9, v0, 0x1

    .line 426
    :try_start_3
    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0, v5, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->get(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    .line 427
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v20

    cmp-long v22, v6, v20

    if-nez v22, :cond_2

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v6

    if-eqz v6, :cond_2

    .line 428
    invoke-virtual {v11}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v6

    const-string v7, "familyId"

    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_2

    const-string v6, "deviceId"

    .line 429
    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_2

    .line 430
    invoke-static {v0}, Lcom/supertws/dubokutv/ProgressSnapshot;->valid(Lorg/json/JSONObject;)Z

    move-result v6

    if-eqz v6, :cond_2

    .line 431
    invoke-static {v0, v5}, Lcom/supertws/dubokutv/LanSyncManager;->mergeCloudSnapshot(Lorg/json/JSONObject;Ljava/lang/String;)Z

    move-result v0
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_2
    .catchall {:try_start_3 .. :try_end_3} :catchall_5

    or-int v0, v17, v0

    move/from16 v17, v0

    goto :goto_1

    .line 432
    :cond_2
    add-int/lit8 v16, v16, 0x1

    .line 434
    :goto_1
    goto :goto_2

    :catch_0
    move-exception v0

    add-int/lit8 v16, v16, 0x1

    :try_start_4
    const-string v5, "R2Sync"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "Peer read failed: "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v5, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catch Ljava/lang/RuntimeException; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_5

    goto :goto_1

    .line 435
    :goto_2
    move v0, v9

    const/4 v9, 0x0

    goto/16 :goto_0

    .line 442
    :cond_3
    :goto_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_5
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v9

    cmp-long v0, v6, v9

    if-eqz v0, :cond_4

    goto :goto_4

    .line 445
    :cond_4
    nop

    .line 446
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 473
    :goto_4
    monitor-exit v5

    .line 423
    return-void

    .line 473
    :catchall_0
    move-exception v0

    monitor-exit v5
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    throw v0

    .line 422
    :cond_5
    move/from16 v5, v16

    move/from16 v7, v17

    goto :goto_5

    :cond_6
    const/4 v0, 0x0

    const/4 v5, 0x0

    const/4 v7, 0x0

    .line 436
    :goto_5
    :try_start_6
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v15

    cmp-long v9, v11, v15

    if-nez v9, :cond_10

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v9
    :try_end_6
    .catch Ljava/lang/RuntimeException; {:try_start_6 .. :try_end_6} :catch_2
    .catchall {:try_start_6 .. :try_end_6} :catchall_5

    if-nez v9, :cond_7

    goto/16 :goto_a

    .line 437
    :cond_7
    if-eqz v13, :cond_8

    if-nez v5, :cond_8

    const/4 v9, 0x1

    goto :goto_6

    :cond_8
    const/4 v9, 0x0

    .line 438
    :goto_6
    :try_start_7
    const-string v11, "R2Sync"

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "Cloud read result peers="

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-interface {v14}, Ljava/util/Set;->size()I

    move-result v13

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v12

    const-string v13, " attempted="

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v12, " failed="

    invoke-virtual {v0, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " merged="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " success="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v9}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v11, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_7
    .catch Ljava/lang/RuntimeException; {:try_start_7 .. :try_end_7} :catch_1
    .catchall {:try_start_7 .. :try_end_7} :catchall_7

    .line 442
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_8
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-eqz v0, :cond_9

    goto/16 :goto_9

    .line 445
    :cond_9
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_a

    .line 446
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto/16 :goto_9

    .line 450
    :cond_a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 451
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v11

    invoke-static {v11, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2302(J)J

    .line 452
    if-eqz v9, :cond_c

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_c

    .line 453
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 454
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 455
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2402(I)I

    .line 456
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 457
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 458
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$608()J

    .line 459
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    const/4 v2, 0x0

    invoke-interface {v0, v2}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 460
    :cond_b
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 461
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 462
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 463
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "cloudDirty"

    const/4 v3, 0x0

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_f

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_9

    .line 465
    :cond_c
    const/4 v7, 0x0

    invoke-static {v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 466
    const/4 v6, 0x0

    invoke-static {v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 467
    const/4 v6, 0x4

    new-array v0, v6, [J

    fill-array-data v0, :array_0

    .line 468
    if-nez v9, :cond_e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v6

    invoke-virtual {v6, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_d

    goto :goto_7

    :cond_d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2408()I

    move-result v2

    invoke-static {v2, v4}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v2, v0, v2

    goto :goto_8

    :cond_e
    :goto_7
    const-wide/16 v2, 0x0

    .line 469
    :goto_8
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sget-object v4, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v0, v1, v2, v3, v4}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 470
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 473
    :cond_f
    :goto_9
    monitor-exit v5

    goto/16 :goto_12

    :catchall_1
    move-exception v0

    monitor-exit v5
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    throw v0

    .line 439
    :catch_1
    move-exception v0

    goto :goto_e

    .line 442
    :cond_10
    :goto_a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_9
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_11

    goto :goto_b

    .line 445
    :cond_11
    nop

    .line 446
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 473
    :goto_b
    monitor-exit v5

    .line 436
    return-void

    .line 473
    :catchall_2
    move-exception v0

    monitor-exit v5
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    throw v0

    .line 415
    :catchall_3
    move-exception v0

    :try_start_a
    monitor-exit v11
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    :try_start_b
    throw v0
    :try_end_b
    .catch Ljava/lang/RuntimeException; {:try_start_b .. :try_end_b} :catch_2
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    .line 442
    :cond_12
    :goto_c
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_c
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_13

    goto :goto_d

    .line 445
    :cond_13
    nop

    .line 446
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 473
    :goto_d
    monitor-exit v5

    .line 414
    return-void

    .line 473
    :catchall_4
    move-exception v0

    monitor-exit v5
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    throw v0

    .line 442
    :catchall_5
    move-exception v0

    const/4 v9, 0x0

    goto/16 :goto_13

    .line 439
    :catch_2
    move-exception v0

    const/4 v9, 0x0

    .line 440
    :goto_e
    :try_start_d
    const-string v5, "R2Sync"

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "Cloud read deferred: "

    invoke-virtual {v7, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v5, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    .line 442
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_e
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-eqz v0, :cond_14

    goto/16 :goto_11

    .line 445
    :cond_14
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_15

    .line 446
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto/16 :goto_11

    .line 450
    :cond_15
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 451
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v11

    invoke-static {v11, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2302(J)J

    .line 452
    if-eqz v9, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_17

    .line 453
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 454
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 455
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2402(I)I

    .line 456
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 457
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 458
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$608()J

    .line 459
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_16

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    const/4 v2, 0x0

    invoke-interface {v0, v2}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 460
    :cond_16
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 461
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 462
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 463
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "cloudDirty"

    const/4 v3, 0x0

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_1a

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_11

    .line 465
    :cond_17
    const/4 v7, 0x0

    invoke-static {v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 466
    const/4 v6, 0x0

    invoke-static {v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 467
    const/4 v6, 0x4

    new-array v0, v6, [J

    fill-array-data v0, :array_1

    .line 468
    if-nez v9, :cond_19

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v6

    invoke-virtual {v6, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_18

    goto :goto_f

    :cond_18
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2408()I

    move-result v2

    invoke-static {v2, v4}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v2, v0, v2

    goto :goto_10

    :cond_19
    :goto_f
    const-wide/16 v2, 0x0

    .line 469
    :goto_10
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sget-object v4, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v0, v1, v2, v3, v4}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 470
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 473
    :cond_1a
    :goto_11
    monitor-exit v5

    .line 474
    :goto_12
    nop

    .line 475
    return-void

    .line 473
    :catchall_6
    move-exception v0

    monitor-exit v5
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    throw v0

    .line 442
    :catchall_7
    move-exception v0

    :goto_13
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 443
    :try_start_f
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v13

    cmp-long v7, v11, v13

    if-nez v7, :cond_20

    .line 445
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v7

    if-eqz v7, :cond_1f

    .line 450
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v7

    invoke-virtual {v7, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 451
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v11

    invoke-static {v11, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2302(J)J

    .line 452
    if-eqz v9, :cond_1c

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v7

    invoke-virtual {v7}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v7

    if-eqz v7, :cond_1c

    .line 453
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 454
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 455
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2402(I)I

    .line 456
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 457
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 458
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$608()J

    .line 459
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    if-eqz v2, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    const/4 v3, 0x0

    invoke-interface {v2, v3}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 460
    :cond_1b
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 461
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 462
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 463
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v2

    const-string v3, "cloudDirty"

    const/4 v4, 0x0

    invoke-interface {v2, v3, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-eqz v2, :cond_20

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_16

    .line 465
    :cond_1c
    const/4 v7, 0x0

    invoke-static {v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 466
    const/4 v6, 0x0

    invoke-static {v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 467
    const/4 v6, 0x4

    new-array v6, v6, [J

    fill-array-data v6, :array_2

    .line 468
    if-nez v9, :cond_1e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v7

    invoke-virtual {v7, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_1d

    goto :goto_14

    :cond_1d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2408()I

    move-result v2

    invoke-static {v2, v4}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v2, v6, v2

    goto :goto_15

    :cond_1e
    :goto_14
    const-wide/16 v2, 0x0

    .line 469
    :goto_15
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v4

    sget-object v6, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v4, v1, v2, v3, v6}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 470
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    goto :goto_16

    .line 446
    :cond_1f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v4

    invoke-virtual {v4, v2, v3, v8}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 447
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2202(Z)Z

    .line 448
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 473
    :cond_20
    :goto_16
    monitor-exit v5
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    .line 474
    throw v0

    .line 473
    :catchall_8
    move-exception v0

    :try_start_10
    monitor-exit v5
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_8

    throw v0

    :array_0
    .array-data 8
        0xea60
        0x1d4c0
        0x493e0
        0xdbba0
    .end array-data

    :array_1
    .array-data 8
        0xea60
        0x1d4c0
        0x493e0
        0xdbba0
    .end array-data

    :array_2
    .array-data 8
        0xea60
        0x1d4c0
        0x493e0
        0xdbba0
    .end array-data
.end method
