.class Lcom/supertws/dubokutv/CloudSyncClient$2;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/CloudSyncClient;->enqueueUploadForGeneration(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;ZJJ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$generation:J

.field final synthetic val$myDrainGeneration:J


# direct methods
.method constructor <init>(JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 420
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    iput-wide p3, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 18

    .line 422
    move-object/from16 v1, p0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v2

    monitor-enter v2

    .line 423
    :try_start_0
    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_3b

    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_3b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_16

    .line 424
    :cond_0
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 425
    const/4 v4, 0x0

    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Z)Z

    .line 426
    monitor-exit v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_b

    .line 427
    nop

    .line 430
    :goto_0
    const/4 v2, 0x1

    const-wide/16 v5, 0x0

    :try_start_1
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v9

    cmp-long v0, v7, v9

    if-nez v0, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-eqz v0, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_1

    goto/16 :goto_d

    .line 434
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 435
    :try_start_2
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_2

    monitor-exit v7

    goto/16 :goto_d

    .line 436
    :cond_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_3

    const/4 v0, 0x1

    goto :goto_1

    :cond_3
    const/4 v0, 0x0

    .line 437
    :goto_1
    if-eqz v0, :cond_4

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    goto :goto_2

    :cond_4
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 438
    :goto_2
    if-eqz v0, :cond_5

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v9

    goto :goto_3

    :cond_5
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1700()J

    move-result-wide v9

    .line 439
    :goto_3
    if-eqz v0, :cond_6

    .line 440
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 441
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    goto :goto_4

    .line 443
    :cond_6
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 444
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 446
    :goto_4
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1800()Z

    move-result v11

    .line 447
    if-eqz v0, :cond_7

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_8

    :cond_7
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 448
    :cond_8
    monitor-exit v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    .line 449
    if-nez v8, :cond_9

    goto/16 :goto_d

    .line 450
    :cond_9
    :try_start_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 451
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v7

    .line 452
    iget-object v12, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-virtual {v7, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_a

    .line 453
    const-string v0, "R2Sync"

    const-string v7, "Discarding stale-family queued cloud snapshot"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 454
    goto/16 :goto_0

    .line 456
    :cond_a
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1900()J

    move-result-wide v14

    sub-long/2addr v12, v14

    const-wide/16 v14, 0x7530

    sub-long/2addr v14, v12

    .line 457
    if-nez v11, :cond_10

    cmp-long v11, v14, v5

    if-lez v11, :cond_10

    .line 459
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_8

    .line 460
    :try_start_4
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v16

    cmp-long v13, v11, v16

    if-eqz v13, :cond_b

    monitor-exit v7

    goto/16 :goto_d

    .line 461
    :cond_b
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1800()Z

    move-result v11

    .line 462
    if-eqz v11, :cond_d

    .line 463
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-eqz v12, :cond_c

    .line 464
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 465
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1700()J

    move-result-wide v9

    .line 466
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 467
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 469
    :cond_c
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    goto :goto_5

    .line 470
    :cond_d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-nez v12, :cond_e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-nez v12, :cond_e

    .line 471
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 472
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 474
    :cond_e
    :goto_5
    monitor-exit v7
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 475
    if-nez v11, :cond_f

    .line 476
    nop

    .line 477
    goto/16 :goto_e

    .line 479
    :cond_f
    nop

    .line 480
    :try_start_5
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v7

    .line 481
    iget-object v11, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-virtual {v7, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v11

    if-nez v11, :cond_10

    .line 482
    const-string v0, "R2Sync"

    const-string v7, "Discarding stale-family queued cloud snapshot"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0
    .catchall {:try_start_5 .. :try_end_5} :catchall_8

    .line 483
    goto/16 :goto_0

    .line 474
    :catchall_0
    move-exception v0

    :try_start_6
    monitor-exit v7
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    :try_start_7
    throw v0

    .line 486
    :cond_10
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v15, v11, v13

    if-nez v15, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v11

    if-nez v11, :cond_11

    goto/16 :goto_d

    .line 487
    :cond_11
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v11

    .line 488
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v14

    cmp-long v16, v12, v14

    if-nez v16, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v12

    if-eqz v12, :cond_25

    .line 489
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v7, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_12

    .line 490
    goto/16 :goto_d

    .line 492
    :cond_12
    iget-object v12, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-static {v12, v11}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v12

    .line 493
    iget-wide v13, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v15

    cmp-long v17, v13, v15

    if-nez v17, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v13

    if-eqz v13, :cond_25

    .line 494
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_13

    goto/16 :goto_d

    .line 495
    :cond_13
    if-nez v12, :cond_17

    .line 496
    nop

    .line 497
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_8

    .line 498
    :try_start_8
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_16

    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_16

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_14

    goto :goto_7

    .line 499
    :cond_14
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v11, "cloudAuthRejected"

    invoke-interface {v0, v11, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-nez v0, :cond_15

    .line 500
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 501
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 502
    const/4 v0, 0x1

    goto :goto_6

    .line 499
    :cond_15
    const/4 v0, 0x0

    .line 504
    :goto_6
    monitor-exit v7
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    .line 505
    :try_start_9
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(J)V

    .line 506
    if-eqz v0, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100()J

    move-result-wide v14
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_0
    .catchall {:try_start_9 .. :try_end_9} :catchall_8

    goto/16 :goto_e

    .line 498
    :cond_16
    :goto_7
    :try_start_a
    monitor-exit v7

    goto/16 :goto_d

    .line 504
    :catchall_1
    move-exception v0

    monitor-exit v7
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    :try_start_b
    throw v0

    .line 509
    :cond_17
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v14

    cmp-long v0, v12, v14

    if-nez v0, :cond_23

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-eqz v0, :cond_23

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_18

    goto/16 :goto_c

    .line 518
    :cond_18
    invoke-static {v8, v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2200(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I

    move-result v0

    .line 519
    const/16 v7, 0xcc

    if-ne v0, v7, :cond_1b

    .line 520
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v11

    cmp-long v0, v7, v11

    if-nez v0, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_19

    goto/16 :goto_d

    .line 521
    :cond_19
    const-string v0, "R2Sync"

    const-string v7, "Cloud upload succeeded"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 522
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2302(I)I

    .line 523
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(J)J

    .line 524
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_0
    .catchall {:try_start_b .. :try_end_b} :catchall_8

    .line 525
    :try_start_c
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_1a

    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_1a

    .line 526
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-eqz v0, :cond_1a

    .line 527
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_1a

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_1a

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_1a

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_1a

    .line 528
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2402(J)J

    .line 529
    :cond_1a
    monitor-exit v7
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_2

    .line 530
    :try_start_d
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {v7, v8, v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800(JJ)V
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_8

    goto/16 :goto_9

    .line 529
    :catchall_2
    move-exception v0

    :try_start_e
    monitor-exit v7
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_2

    :try_start_f
    throw v0

    .line 531
    :cond_1b
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->isPermanentUploadRejection(I)Z

    move-result v7

    if-eqz v7, :cond_20

    .line 532
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v11

    cmp-long v13, v7, v11

    if-nez v13, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v7

    if-nez v7, :cond_1c

    goto/16 :goto_d

    .line 533
    :cond_1c
    const-string v7, "R2Sync"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "Cloud upload permanently rejected HTTP "

    invoke-virtual {v8, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v8, "; dropping snapshot"

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v7, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 534
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2302(I)I

    .line 535
    nop

    .line 536
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_0
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    .line 537
    :try_start_10
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_1f

    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_1f

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_1d

    goto :goto_a

    .line 538
    :cond_1d
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 539
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 540
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_1e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_1e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 541
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2500()J

    move-result-wide v8

    goto :goto_8

    .line 542
    :cond_1e
    const-wide/16 v8, -0x1

    :goto_8
    monitor-exit v7
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_3

    .line 544
    :try_start_11
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0, v8, v9}, Lcom/supertws/dubokutv/CloudSyncClient;->acknowledgeDirtyRevision(Landroid/content/Context;J)V
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_0
    .catchall {:try_start_11 .. :try_end_11} :catchall_8

    .line 545
    nop

    .line 555
    :goto_9
    goto/16 :goto_0

    .line 537
    :cond_1f
    :goto_a
    :try_start_12
    monitor-exit v7

    goto :goto_d

    .line 542
    :catchall_3
    move-exception v0

    monitor-exit v7
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_3

    :try_start_13
    throw v0

    .line 546
    :cond_20
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_0
    .catchall {:try_start_13 .. :try_end_13} :catchall_8

    .line 547
    :try_start_14
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_22

    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_22

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_21

    goto :goto_b

    .line 548
    :cond_21
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 549
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 550
    monitor-exit v7
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_4

    .line 551
    :try_start_15
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(J)V

    .line 552
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100()J

    move-result-wide v14
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_0
    .catchall {:try_start_15 .. :try_end_15} :catchall_8

    .line 553
    goto :goto_e

    .line 547
    :cond_22
    :goto_b
    :try_start_16
    monitor-exit v7

    goto :goto_d

    .line 550
    :catchall_4
    move-exception v0

    monitor-exit v7
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_4

    :try_start_17
    throw v0

    .line 510
    :cond_23
    :goto_c
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_17} :catch_0
    .catchall {:try_start_17 .. :try_end_17} :catchall_8

    .line 511
    :try_start_18
    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_24

    iget-wide v11, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v13

    cmp-long v0, v11, v13

    if-nez v0, :cond_24

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_24

    .line 512
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 513
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 515
    :cond_24
    monitor-exit v7

    .line 516
    goto :goto_d

    .line 515
    :catchall_5
    move-exception v0

    monitor-exit v7
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_5

    :try_start_19
    throw v0
    :try_end_19
    .catch Ljava/lang/Exception; {:try_start_19 .. :try_end_19} :catch_0
    .catchall {:try_start_19 .. :try_end_19} :catchall_8

    .line 448
    :catchall_6
    move-exception v0

    :try_start_1a
    monitor-exit v7
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_6

    :try_start_1b
    throw v0
    :try_end_1b
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_1b} :catch_0
    .catchall {:try_start_1b .. :try_end_1b} :catchall_8

    .line 558
    :cond_25
    :goto_d
    move-wide v14, v5

    :goto_e
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 559
    :try_start_1c
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_2d

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_26

    goto/16 :goto_10

    .line 561
    :cond_26
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_27

    .line 562
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 563
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 564
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 565
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 566
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 567
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 568
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 569
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_10

    .line 570
    :cond_27
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_28

    .line 571
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 572
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_10

    .line 573
    :cond_28
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_2a

    .line 574
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 575
    cmp-long v0, v14, v5

    if-lez v0, :cond_29

    goto :goto_f

    :cond_29
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100()J

    move-result-wide v14

    :goto_f
    invoke-static {v14, v15, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_10

    .line 576
    :cond_2a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_2c

    .line 577
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 578
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_2b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1800()Z

    move-result v0

    invoke-static {v14, v15, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_10

    .line 579
    :cond_2b
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_10

    .line 581
    :cond_2c
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 582
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 583
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 584
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Z)Z

    .line 586
    :cond_2d
    :goto_10
    monitor-exit v7

    .line 587
    :goto_11
    goto/16 :goto_13

    .line 586
    :catchall_7
    move-exception v0

    monitor-exit v7
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_7

    throw v0

    .line 558
    :catchall_8
    move-exception v0

    goto/16 :goto_14

    .line 556
    :catch_0
    move-exception v0

    :try_start_1d
    const-string v7, "R2Sync"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "Upload deferred: "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v7, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_8

    .line 558
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 559
    :try_start_1e
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_34

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_2e

    goto/16 :goto_12

    .line 561
    :cond_2e
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_2f

    .line 562
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 563
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 564
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 565
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 566
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 567
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 568
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 569
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_12

    .line 570
    :cond_2f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_30

    .line 571
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 572
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_12

    .line 573
    :cond_30
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_31

    .line 574
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 575
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_12

    .line 576
    :cond_31
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_33

    .line 577
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 578
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_32

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1800()Z

    move-result v0

    invoke-static {v5, v6, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_12

    .line 579
    :cond_32
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_12

    .line 581
    :cond_33
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 582
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 583
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 584
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Z)Z

    .line 586
    :cond_34
    :goto_12
    monitor-exit v7

    goto/16 :goto_11

    .line 588
    :goto_13
    return-void

    .line 586
    :catchall_9
    move-exception v0

    monitor-exit v7
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_9

    throw v0

    .line 558
    :goto_14
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 559
    :try_start_1f
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_3a

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$900()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_3a

    .line 561
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v8

    if-eqz v8, :cond_39

    .line 570
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v8

    invoke-virtual {v8}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v8

    if-eqz v8, :cond_38

    .line 573
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-nez v8, :cond_37

    .line 576
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-eqz v8, :cond_36

    .line 577
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 578
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v2

    invoke-virtual {v2}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v2

    if-eqz v2, :cond_35

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1800()Z

    move-result v2

    invoke-static {v5, v6, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_15

    .line 579
    :cond_35
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_15

    .line 581
    :cond_36
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 582
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 583
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 584
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Z)Z

    goto :goto_15

    .line 574
    :cond_37
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 575
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800(JZ)V

    goto :goto_15

    .line 571
    :cond_38
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 572
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_15

    .line 562
    :cond_39
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 563
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 564
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 565
    invoke-static {v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 566
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 567
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Z)Z

    .line 568
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2702(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 569
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 586
    :cond_3a
    :goto_15
    monitor-exit v7
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_a

    .line 587
    throw v0

    .line 586
    :catchall_a
    move-exception v0

    :try_start_20
    monitor-exit v7
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_a

    throw v0

    .line 423
    :cond_3b
    :goto_16
    :try_start_21
    monitor-exit v2

    return-void

    .line 426
    :catchall_b
    move-exception v0

    monitor-exit v2
    :try_end_21
    .catchall {:try_start_21 .. :try_end_21} :catchall_b

    throw v0
.end method
