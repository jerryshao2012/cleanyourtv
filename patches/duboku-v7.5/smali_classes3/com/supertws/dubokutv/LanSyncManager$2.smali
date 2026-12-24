.class Lcom/supertws/dubokutv/LanSyncManager$2;
.super Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;
.source "LanSyncManager.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/LanSyncManager;->handleIncomingJson(Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/supertws/dubokutv/LanSyncManager;

.field final synthetic val$detailPageUrl:Ljava/lang/String;

.field final synthetic val$durationInMillis:J

.field final synthetic val$episode:Ljava/lang/String;

.field final synthetic val$fromDevice:Ljava/lang/String;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

.field final synthetic val$messageId:Ljava/lang/String;

.field final synthetic val$name:Ljava/lang/String;

.field final synthetic val$posterUrl:Ljava/lang/String;

.field final synthetic val$progressInMillis:J

.field final synthetic val$queryDetailUrl:Ljava/lang/String;

.field final synthetic val$remoteModifiedAt:J

.field final synthetic val$senderIp:Ljava/lang/String;

.field final synthetic val$versionJson:Lorg/json/JSONObject;

.field final synthetic val$videoPageUrl:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;JLjava/lang/String;Lcom/supertws/dubokutv/FamilyIdentity;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;)V
    .locals 3

    .line 484
    move-object v0, p0

    move-object v1, p1

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    move-object v1, p3

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object v1, p4

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    move-object v1, p5

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    move-wide v1, p6

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object v1, p8

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object v1, p9

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    move-object v1, p10

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    move-wide v1, p11

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    move-object/from16 v1, p13

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    move-object/from16 v1, p14

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    move-object/from16 v1, p15

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    move-object/from16 v1, p16

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;

    move-wide/from16 v1, p17

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    move-object/from16 v1, p19

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    move-object/from16 v1, p20

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    move-object v1, p2

    invoke-direct {p0, p2}, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;-><init>(Ljava/lang/String;)V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 38

    .line 487
    move-object/from16 v1, p0

    .line 488
    nop

    .line 489
    const-string v0, ""

    .line 490
    const-string v2, ""

    .line 491
    nop

    .line 492
    nop

    .line 493
    nop

    .line 495
    :try_start_0
    const-class v3, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_5
    .catchall {:try_start_0 .. :try_end_0} :catchall_a

    .line 496
    :try_start_1
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4

    if-nez v4, :cond_1

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 624
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 496
    :cond_0
    return-void

    .line 497
    :cond_1
    nop

    .line 499
    const/4 v4, 0x0

    :try_start_2
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    const-string v6, "record_database"

    const/4 v7, 0x0

    invoke-virtual {v5, v6, v7, v4}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v5
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_7

    .line 500
    if-nez v5, :cond_4

    .line 601
    if-eqz v5, :cond_2

    .line 602
    :try_start_3
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_8

    goto :goto_0

    :catch_0
    move-exception v0

    :cond_2
    :goto_0
    :try_start_4
    monitor-exit v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_8

    .line 624
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_3

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 500
    :cond_3
    return-void

    .line 502
    :cond_4
    :try_start_5
    const-string v6, "SELECT id, episode, progressInMillis, modifiedAt, durationInMillis, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR (detailPageUrl != \'\' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v8, 0x2

    new-array v9, v8, [Ljava/lang/String;

    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    aput-object v10, v9, v7

    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    const/4 v14, 0x1

    aput-object v10, v9, v14

    invoke-virtual {v5, v6, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v6
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_6

    .line 504
    nop

    .line 505
    nop

    .line 506
    nop

    .line 507
    nop

    .line 508
    nop

    .line 509
    nop

    .line 510
    nop

    .line 511
    nop

    .line 512
    const/4 v15, 0x5

    const-wide/16 v12, 0x0

    if-eqz v6, :cond_6

    .line 514
    :try_start_6
    invoke-interface {v6}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_5

    .line 515
    invoke-interface {v6, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 516
    invoke-interface {v6, v14}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    .line 517
    invoke-interface {v6, v8}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 518
    const/4 v8, 0x3

    invoke-interface {v6, v8}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v18

    .line 519
    const/4 v8, 0x4

    invoke-interface {v6, v8}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v20

    .line 520
    invoke-interface {v6, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 521
    const/4 v11, 0x6

    invoke-interface {v6, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v11

    .line 522
    const/4 v7, 0x7

    invoke-interface {v6, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v7
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    goto :goto_1

    .line 514
    :cond_5
    move-object v7, v4

    move-object v8, v7

    move-object v9, v8

    move-object v10, v9

    move-object v11, v10

    move-wide/from16 v16, v12

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    .line 525
    :goto_1
    :try_start_7
    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 526
    move-object v6, v9

    move-object v9, v11

    move-object v11, v10

    goto :goto_2

    .line 601
    :catchall_0
    move-exception v0

    move-object v2, v0

    move-object/from16 v22, v3

    move-object v4, v5

    goto/16 :goto_13

    .line 525
    :catchall_1
    move-exception v0

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 526
    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    .line 512
    :cond_6
    move-object v6, v4

    move-object v7, v6

    move-object v8, v7

    move-object v9, v8

    move-object v11, v9

    move-wide/from16 v16, v12

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    .line 529
    :goto_2
    :try_start_8
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    invoke-static {v10}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v10
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 530
    if-nez v10, :cond_7

    :try_start_9
    new-instance v10, Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-static {v12, v13, v14, v15}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v23

    const-wide/16 v25, 0x0

    iget-object v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object/from16 v22, v10

    move-object/from16 v27, v14

    invoke-direct/range {v22 .. v27}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_0

    :cond_7
    move-object v14, v10

    .line 531
    :try_start_a
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    invoke-virtual {v10}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v15

    .line 532
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v10, v10, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_6

    .line 533
    if-eqz v9, :cond_9

    :try_start_b
    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v22
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_0

    if-eqz v22, :cond_8

    goto :goto_3

    :cond_8
    move-object/from16 v24, v9

    goto :goto_4

    :cond_9
    :goto_3
    :try_start_c
    iget-object v12, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    move-object/from16 v24, v12

    .line 532
    :goto_4
    move-object/from16 v22, v10

    move-object/from16 v23, v4

    move-wide/from16 v25, v18

    move-object/from16 v27, v15

    invoke-static/range {v22 .. v27}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v4

    .line 536
    nop

    .line 537
    if-nez v6, :cond_a

    .line 538
    move-object/from16 v23, v0

    move-object v10, v2

    move-object/from16 v22, v3

    move-object/from16 v24, v5

    move-object/from16 v25, v6

    move-object/from16 v26, v14

    move-object/from16 v27, v15

    const/4 v0, 0x1

    goto :goto_5

    .line 540
    :cond_a
    iget-wide v12, v14, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    move-object v10, v2

    move-object/from16 v22, v3

    :try_start_d
    iget-wide v2, v14, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    move-object/from16 v23, v0

    iget-object v0, v14, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    move-object/from16 v24, v5

    move-object/from16 v25, v6

    :try_start_e
    iget-wide v5, v4, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-object/from16 v26, v14

    move-object/from16 v27, v15

    iget-wide v14, v4, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v4, v4, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v28, v12

    move-wide/from16 v30, v2

    move-object/from16 v32, v0

    move-wide/from16 v33, v5

    move-wide/from16 v35, v14

    move-object/from16 v37, v4

    invoke-static/range {v28 .. v37}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v0
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_4

    .line 543
    if-lez v0, :cond_b

    const/4 v0, 0x1

    goto :goto_5

    :cond_b
    const/4 v0, 0x0

    .line 546
    :goto_5
    const-wide/16 v2, 0x3e8

    if-nez v0, :cond_c

    .line 547
    :try_start_f
    const-string v0, "already_current"

    .line 548
    const-string v4, "LanSyncManager"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Ignored progress for: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " (remote: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " @"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    div-long/2addr v6, v2

    invoke-virtual {v5, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "s [mod="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-virtual {v5, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "], local: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " @"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    div-long v6, v16, v2

    invoke-virtual {v5, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "s [mod="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    move-wide/from16 v12, v18

    invoke-virtual {v5, v12, v13}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "])"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_2

    move-object v2, v0

    move-object v11, v10

    move-object/from16 v8, v23

    move-object/from16 v5, v24

    const/4 v12, 0x0

    const/4 v13, 0x0

    const-wide/16 v14, 0x0

    goto/16 :goto_e

    .line 601
    :catchall_2
    move-exception v0

    move-object v2, v0

    move-object/from16 v4, v24

    goto/16 :goto_13

    .line 551
    :cond_c
    :try_start_10
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    invoke-static {v0, v7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 552
    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    invoke-static {v4, v9}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 553
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    invoke-static {v5, v8}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 555
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_4

    if-eqz v6, :cond_d

    :try_start_11
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_d

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;

    goto :goto_6

    :cond_d
    move-object/from16 v6, v25

    .line 556
    :goto_6
    if-eqz v6, :cond_e

    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_2

    if-eqz v7, :cond_f

    :cond_e
    :try_start_12
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    .line 558
    :cond_f
    new-instance v7, Landroid/content/ContentValues;

    invoke-direct {v7}, Landroid/content/ContentValues;-><init>()V

    .line 559
    const-string v8, "id"

    invoke-virtual {v7, v8, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 560
    const-string v6, "name"

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v7, v6, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 561
    const-string v6, "episode"

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v7, v6, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 562
    const-string v6, "progressInMillis"

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v7, v6, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 563
    const-string v6, "durationInMillis"

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    const-wide/16 v12, 0x0

    cmp-long v10, v8, v12

    if-lez v10, :cond_10

    goto :goto_7

    :cond_10
    move-wide/from16 v8, v20

    :goto_7
    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v7, v6, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 564
    const-string v6, "createdAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v8

    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v7, v6, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 565
    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object/from16 v6, v26

    iget-wide v12, v6, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v8, v9, v12, v13}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v8

    .line 566
    const-wide/16 v12, 0x0

    cmp-long v10, v8, v12

    if-lez v10, :cond_11

    :goto_8
    move-wide v14, v8

    goto :goto_9

    :cond_11
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v8, v8, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v8}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v8

    goto :goto_8

    .line 567
    :goto_9
    const-string v8, "modifiedAt"

    invoke-static {v14, v15}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v7, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 568
    const-string v8, "videoPageUrl"

    invoke-virtual {v7, v8, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 569
    const-string v8, "detailPageUrl"

    invoke-virtual {v7, v8, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 570
    const-string v8, "posterUrl"

    invoke-virtual {v7, v8, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 571
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_4

    if-nez v0, :cond_14

    .line 601
    if-eqz v24, :cond_12

    .line 602
    :try_start_13
    invoke-virtual/range {v24 .. v24}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_1
    .catchall {:try_start_13 .. :try_end_13} :catchall_9

    goto :goto_a

    :catch_1
    move-exception v0

    :cond_12
    :goto_a
    :try_start_14
    monitor-exit v22
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_9

    .line 624
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_13

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 571
    :cond_13
    return-void

    .line 572
    :cond_14
    if-nez v25, :cond_15

    move-object v2, v11

    move-wide/from16 v28, v12

    const/4 v0, 0x0

    goto :goto_b

    :cond_15
    :try_start_15
    const-string v9, "records"

    const-string v0, "id = ?"

    filled-new-array/range {v25 .. v25}, [Ljava/lang/String;

    move-result-object v18

    const/16 v19, 0x5

    move-object/from16 v8, v24

    move-object v10, v7

    move-object v2, v11

    move-object v11, v0

    move-wide/from16 v28, v12

    move-object/from16 v12, v18

    move/from16 v13, v19

    invoke-virtual/range {v8 .. v13}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v0

    .line 574
    :goto_b
    if-nez v0, :cond_17

    const-string v0, "records"
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_4

    move-object/from16 v3, v24

    const/4 v8, 0x5

    const/4 v9, 0x0

    :try_start_16
    invoke-virtual {v3, v0, v9, v7, v8}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v7

    cmp-long v0, v7, v28

    if-ltz v0, :cond_16

    goto :goto_c

    .line 575
    :cond_16
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v2, "Record write failed"

    invoke-direct {v0, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_3

    .line 574
    :cond_17
    move-object/from16 v3, v24

    const/4 v9, 0x0

    .line 581
    :goto_c
    :try_start_17
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_17} :catch_2
    .catchall {:try_start_17 .. :try_end_17} :catchall_3

    .line 582
    nop

    .line 583
    move-object v3, v9

    goto :goto_d

    .line 601
    :catchall_3
    move-exception v0

    goto/16 :goto_12

    .line 583
    :catch_2
    move-exception v0

    .line 584
    :goto_d
    :try_start_18
    const-string v0, "applied"

    .line 585
    nop

    .line 588
    nop

    .line 589
    if-eqz v25, :cond_19

    iget-object v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    if-eqz v7, :cond_19

    invoke-virtual {v7, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_19

    .line 590
    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v2, v7, v28

    if-lez v2, :cond_18

    move-wide/from16 v20, v7

    .line 591
    :cond_18
    cmp-long v2, v20, v28

    if-lez v2, :cond_19

    .line 592
    const-wide/16 v7, 0x64

    mul-long v16, v16, v7

    div-long v9, v16, v20

    long-to-int v2, v9

    .line 593
    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    mul-long v9, v9, v7

    div-long v9, v9, v20
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_3

    long-to-int v7, v9

    .line 594
    if-ne v2, v7, :cond_19

    .line 595
    move-object v2, v0

    move-object v11, v4

    move-object v8, v5

    move-object v12, v6

    const/4 v13, 0x0

    move-object v5, v3

    goto :goto_e

    .line 601
    :cond_19
    move-object v2, v0

    move-object v11, v4

    move-object v8, v5

    move-object v12, v6

    const/4 v13, 0x1

    move-object v5, v3

    :goto_e
    if-eqz v5, :cond_1a

    .line 602
    :try_start_19
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_19
    .catch Ljava/lang/Exception; {:try_start_19 .. :try_end_19} :catch_3
    .catchall {:try_start_19 .. :try_end_19} :catchall_9

    goto :goto_f

    :catch_3
    move-exception v0

    .line 605
    :cond_1a
    :goto_f
    :try_start_1a
    monitor-exit v22
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_9

    .line 607
    :try_start_1b
    const-string v0, "already_current"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1b

    .line 608
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    const-string v3, "already_current"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 609
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "already_current"

    invoke-static {v0, v2, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto/16 :goto_10

    .line 610
    :cond_1b
    const-string v0, "applied"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1d

    .line 611
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v14, v15}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;J)V

    .line 612
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-virtual/range {v3 .. v10}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V

    .line 613
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object/from16 v3, v27

    invoke-static {v0, v2, v11, v12, v3}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    .line 614
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    const-string v3, "applied"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 615
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "applied"

    invoke-static {v0, v2, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 616
    if-eqz v13, :cond_1c

    .line 617
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 619
    :cond_1c
    const-string v0, "LanSyncManager"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Synced newer remote progress for: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " @"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    const-wide/16 v5, 0x3e8

    div-long/2addr v3, v5

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "s from "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " (bumpUi="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v13}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ")"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1b
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_1b} :catch_5
    .catchall {:try_start_1b .. :try_end_1b} :catchall_a

    .line 624
    :cond_1d
    :goto_10
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_1f

    goto :goto_16

    .line 601
    :catchall_4
    move-exception v0

    move-object/from16 v3, v24

    goto :goto_12

    :catchall_5
    move-exception v0

    goto :goto_11

    :catchall_6
    move-exception v0

    move-object/from16 v22, v3

    :goto_11
    move-object v3, v5

    :goto_12
    move-object v2, v0

    move-object v4, v3

    goto :goto_13

    :catchall_7
    move-exception v0

    move-object/from16 v22, v3

    move-object v9, v4

    move-object v2, v0

    :goto_13
    if-eqz v4, :cond_1e

    .line 602
    :try_start_1c
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1c
    .catch Ljava/lang/Exception; {:try_start_1c .. :try_end_1c} :catch_4
    .catchall {:try_start_1c .. :try_end_1c} :catchall_9

    goto :goto_14

    :catch_4
    move-exception v0

    .line 604
    :cond_1e
    :goto_14
    :try_start_1d
    throw v2

    .line 605
    :catchall_8
    move-exception v0

    move-object/from16 v22, v3

    :goto_15
    monitor-exit v22
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_9

    :try_start_1e
    throw v0
    :try_end_1e
    .catch Ljava/lang/Exception; {:try_start_1e .. :try_end_1e} :catch_5
    .catchall {:try_start_1e .. :try_end_1e} :catchall_a

    :catchall_9
    move-exception v0

    goto :goto_15

    .line 624
    :catchall_a
    move-exception v0

    goto :goto_17

    .line 621
    :catch_5
    move-exception v0

    .line 622
    :try_start_1f
    const-string v2, "LanSyncManager"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Error writing sync record: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_a

    .line 624
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_1f

    :goto_16
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 626
    :cond_1f
    return-void

    .line 624
    :goto_17
    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v2, :cond_20

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v4, "pending"

    invoke-virtual {v2, v3, v4}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    .line 625
    :cond_20
    throw v0
.end method
