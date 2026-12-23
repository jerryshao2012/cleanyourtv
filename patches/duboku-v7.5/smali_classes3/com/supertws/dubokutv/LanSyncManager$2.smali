.class Lcom/supertws/dubokutv/LanSyncManager$2;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/lang/Runnable;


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
.method constructor <init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;JLjava/lang/String;Lcom/supertws/dubokutv/FamilyIdentity;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)V
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 459
    move-object v0, p0

    move-object v1, p1

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    move-object v1, p2

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object v1, p3

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    move-object v1, p4

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    move-wide v1, p5

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object v1, p7

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object v1, p8

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    move-object v1, p9

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    move-object v1, p10

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    move-wide v1, p11

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    move-object/from16 v1, p13

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    move-object/from16 v1, p14

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    move-object/from16 v1, p15

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    move-object/from16 v1, p16

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    move-object/from16 v1, p17

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;

    move-wide/from16 v1, p18

    iput-wide v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 41

    .line 462
    move-object/from16 v1, p0

    const-class v2, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v2

    .line 463
    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0

    if-nez v0, :cond_0

    monitor-exit v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_9

    return-void

    .line 464
    :cond_0
    nop

    .line 466
    const/4 v3, 0x0

    :try_start_1
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    const-string v4, "record_database"

    const/4 v5, 0x0

    invoke-virtual {v0, v4, v5, v3}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_b
    .catchall {:try_start_1 .. :try_end_1} :catchall_7

    .line 467
    if-nez v4, :cond_2

    .line 580
    if-eqz v4, :cond_1

    .line 581
    :try_start_2
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_9

    goto :goto_0

    :catch_0
    move-exception v0

    :cond_1
    :goto_0
    :try_start_3
    monitor-exit v2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_9

    .line 467
    return-void

    .line 469
    :cond_2
    :try_start_4
    const-string v0, "SELECT id, episode, progressInMillis, modifiedAt, durationInMillis, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR (detailPageUrl != \'\' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v6, 0x2

    new-array v7, v6, [Ljava/lang/String;

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    aput-object v8, v7, v5

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    const/4 v12, 0x1

    aput-object v8, v7, v12

    invoke-virtual {v4, v0, v7}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v7
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_a
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    .line 471
    nop

    .line 472
    nop

    .line 473
    nop

    .line 474
    nop

    .line 475
    nop

    .line 476
    nop

    .line 477
    nop

    .line 478
    nop

    .line 479
    const/4 v0, 0x5

    const-wide/16 v13, 0x0

    if-eqz v7, :cond_4

    .line 481
    :try_start_5
    invoke-interface {v7}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    if-eqz v8, :cond_3

    .line 482
    invoke-interface {v7, v5}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 483
    invoke-interface {v7, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 484
    invoke-interface {v7, v6}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v10

    .line 485
    const/4 v6, 0x3

    invoke-interface {v7, v6}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v15

    .line 486
    const/4 v6, 0x4

    invoke-interface {v7, v6}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v17

    .line 487
    invoke-interface {v7, v0}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v6

    .line 488
    const/4 v5, 0x6

    invoke-interface {v7, v5}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v5

    .line 489
    const/4 v12, 0x7

    invoke-interface {v7, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v12
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_1

    .line 481
    :cond_3
    move-object v5, v3

    move-object v6, v5

    move-object v8, v6

    move-object v9, v8

    move-object v12, v9

    move-wide v10, v13

    move-wide v15, v10

    move-wide/from16 v17, v15

    .line 492
    :goto_1
    :try_start_6
    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    .line 493
    move-object v7, v12

    move-wide/from16 v25, v17

    move-object v12, v8

    move-wide/from16 v39, v15

    move-object v15, v9

    move-wide/from16 v16, v10

    move-wide/from16 v8, v39

    goto :goto_2

    .line 580
    :catchall_0
    move-exception v0

    move-object v3, v4

    goto/16 :goto_15

    .line 577
    :catch_1
    move-exception v0

    move-object v3, v4

    goto/16 :goto_16

    .line 492
    :catchall_1
    move-exception v0

    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    .line 493
    throw v0
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_1
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    .line 479
    :cond_4
    move-object v5, v3

    move-object v6, v5

    move-object v7, v6

    move-object v12, v7

    move-object v15, v12

    move-wide v8, v13

    move-wide/from16 v16, v8

    move-wide/from16 v25, v16

    .line 496
    :goto_2
    :try_start_7
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    invoke-static {v10}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v10
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_a
    .catchall {:try_start_7 .. :try_end_7} :catchall_6

    .line 497
    if-nez v10, :cond_5

    :try_start_8
    new-instance v10, Lcom/supertws/dubokutv/SyncVersion;
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_3
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    move-object/from16 v18, v4

    :try_start_9
    iget-wide v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-static {v13, v14, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v20

    const-wide/16 v22, 0x0

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object/from16 v19, v10

    move-object/from16 v24, v3

    invoke-direct/range {v19 .. v24}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_2
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    goto :goto_5

    .line 580
    :catchall_2
    move-exception v0

    goto :goto_3

    .line 577
    :catch_2
    move-exception v0

    goto :goto_4

    .line 580
    :catchall_3
    move-exception v0

    move-object/from16 v18, v4

    :goto_3
    move-object v4, v0

    move-object/from16 v3, v18

    goto/16 :goto_18

    .line 577
    :catch_3
    move-exception v0

    move-object/from16 v18, v4

    :goto_4
    move-object/from16 v3, v18

    goto/16 :goto_16

    .line 497
    :cond_5
    move-object/from16 v18, v4

    :goto_5
    move-object v3, v10

    .line 498
    :try_start_a
    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    invoke-virtual {v4}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v4

    .line 499
    iget-object v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v10, v10, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;
    :try_end_a
    .catch Ljava/lang/Exception; {:try_start_a .. :try_end_a} :catch_9
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 500
    if-eqz v5, :cond_7

    :try_start_b
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v19
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_2
    .catchall {:try_start_b .. :try_end_b} :catchall_2

    if-eqz v19, :cond_6

    goto :goto_6

    :cond_6
    move-object/from16 v21, v5

    goto :goto_7

    :cond_7
    :goto_6
    :try_start_c
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    move-object/from16 v21, v0

    .line 499
    :goto_7
    move-object/from16 v19, v10

    move-object/from16 v20, v11

    move-wide/from16 v22, v8

    move-object/from16 v24, v4

    invoke-static/range {v19 .. v24}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v0

    .line 503
    nop

    .line 504
    if-nez v12, :cond_8

    .line 505
    move-object/from16 v21, v4

    move-object/from16 v22, v5

    move-object/from16 v23, v6

    move-object/from16 v24, v7

    move-wide/from16 v37, v8

    const/4 v0, 0x1

    goto :goto_8

    .line 507
    :cond_8
    iget-wide v10, v3, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v13, v3, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    move-object/from16 v21, v4

    iget-object v4, v3, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-object/from16 v22, v5

    move-object/from16 v23, v6

    iget-wide v5, v0, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-object/from16 v24, v7

    move-wide/from16 v37, v8

    iget-wide v7, v0, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v0, v0, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v27, v10

    move-wide/from16 v29, v13

    move-object/from16 v31, v4

    move-wide/from16 v32, v5

    move-wide/from16 v34, v7

    move-object/from16 v36, v0

    invoke-static/range {v27 .. v36}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v0
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_9
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    .line 510
    if-lez v0, :cond_9

    const/4 v0, 0x1

    goto :goto_8

    :cond_9
    const/4 v0, 0x0

    .line 513
    :goto_8
    const-wide/16 v4, 0x3e8

    if-nez v0, :cond_b

    .line 514
    :try_start_d
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    const-string v6, "already_current"

    invoke-static {v0, v3, v6}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 515
    const-string v0, "LanSyncManager"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Ignored progress for: "

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " (remote: "

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " @"

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    div-long/2addr v6, v4

    invoke-virtual {v3, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, "s [mod="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-virtual {v3, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, "], local: "

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v6, " @"

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    div-long v4, v16, v4

    invoke-virtual {v3, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "s [mod="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    move-wide/from16 v13, v37

    invoke-virtual {v3, v13, v14}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "])"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 516
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v5, "already_current"

    invoke-static {v0, v3, v4, v5}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_2
    .catchall {:try_start_d .. :try_end_d} :catchall_2

    .line 580
    if-eqz v18, :cond_a

    .line 581
    :try_start_e
    invoke-virtual/range {v18 .. v18}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_e
    .catch Ljava/lang/Exception; {:try_start_e .. :try_end_e} :catch_4
    .catchall {:try_start_e .. :try_end_e} :catchall_9

    goto :goto_9

    :catch_4
    move-exception v0

    :cond_a
    :goto_9
    :try_start_f
    monitor-exit v2
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_9

    .line 517
    return-void

    .line 521
    :cond_b
    :try_start_10
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    move-object/from16 v6, v24

    invoke-static {v0, v6}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 522
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    move-object/from16 v7, v22

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    .line 523
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    move-object/from16 v7, v23

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    .line 525
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_10} :catch_9
    .catchall {:try_start_10 .. :try_end_10} :catchall_5

    if-eqz v6, :cond_c

    :try_start_11
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_c

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;

    goto :goto_a

    :cond_c
    move-object v6, v12

    .line 526
    :goto_a
    if-eqz v6, :cond_d

    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_2
    .catchall {:try_start_11 .. :try_end_11} :catchall_2

    if-eqz v7, :cond_e

    :cond_d
    :try_start_12
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    .line 528
    :cond_e
    new-instance v11, Landroid/content/ContentValues;

    invoke-direct {v11}, Landroid/content/ContentValues;-><init>()V

    .line 529
    const-string v7, "id"

    invoke-virtual {v11, v7, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 530
    const-string v6, "name"

    iget-object v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 531
    const-string v6, "episode"

    iget-object v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 532
    const-string v6, "progressInMillis"

    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    invoke-static {v7, v8}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 533
    const-string v6, "durationInMillis"

    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    const-wide/16 v9, 0x0

    cmp-long v22, v7, v9

    if-lez v22, :cond_f

    goto :goto_b

    :cond_f
    move-wide/from16 v7, v25

    :goto_b
    invoke-static {v7, v8}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 534
    const-string v6, "createdAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v7

    invoke-static {v7, v8}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 535
    iget-wide v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    iget-wide v8, v3, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v6, v7, v8, v9}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v6

    .line 536
    const-wide/16 v8, 0x0

    cmp-long v10, v6, v8

    if-lez v10, :cond_10

    :goto_c
    move-wide v9, v6

    goto :goto_d

    :cond_10
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v6}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v6

    goto :goto_c

    .line 537
    :goto_d
    const-string v6, "modifiedAt"

    invoke-static {v9, v10}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v11, v6, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 538
    const-string v6, "videoPageUrl"

    invoke-virtual {v11, v6, v14}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 539
    const-string v6, "detailPageUrl"

    invoke-virtual {v11, v6, v13}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 540
    const-string v6, "posterUrl"

    invoke-virtual {v11, v6, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 541
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0
    :try_end_12
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_12} :catch_9
    .catchall {:try_start_12 .. :try_end_12} :catchall_5

    if-nez v0, :cond_12

    .line 580
    if-eqz v18, :cond_11

    .line 581
    :try_start_13
    invoke-virtual/range {v18 .. v18}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_5
    .catchall {:try_start_13 .. :try_end_13} :catchall_9

    goto :goto_e

    :catch_5
    move-exception v0

    :cond_11
    :goto_e
    :try_start_14
    monitor-exit v2
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_9

    .line 541
    return-void

    .line 542
    :cond_12
    if-nez v12, :cond_13

    move-wide v4, v9

    move-object v0, v11

    const/4 v6, 0x0

    goto :goto_f

    :cond_13
    :try_start_15
    const-string v7, "records"

    const-string v0, "id = ?"

    filled-new-array {v12}, [Ljava/lang/String;

    move-result-object v22

    const/16 v23, 0x5

    move-object/from16 v6, v18

    move-object v8, v11

    move-wide v4, v9

    move-object v9, v0

    move-object/from16 v10, v22

    move-object v0, v11

    move/from16 v11, v23

    invoke-virtual/range {v6 .. v11}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v6

    .line 544
    :goto_f
    if-nez v6, :cond_15

    const-string v6, "records"
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_9
    .catchall {:try_start_15 .. :try_end_15} :catchall_5

    move-object/from16 v7, v18

    const/4 v8, 0x5

    const/4 v9, 0x0

    :try_start_16
    invoke-virtual {v7, v6, v9, v0, v8}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v10

    const-wide/16 v19, 0x0

    cmp-long v0, v10, v19

    if-ltz v0, :cond_14

    goto :goto_10

    .line 545
    :cond_14
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v3, "Record write failed"

    invoke-direct {v0, v3}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_16
    .catch Ljava/lang/Exception; {:try_start_16 .. :try_end_16} :catch_6
    .catchall {:try_start_16 .. :try_end_16} :catchall_4

    .line 577
    :catch_6
    move-exception v0

    goto/16 :goto_14

    .line 544
    :cond_15
    move-object/from16 v7, v18

    const/4 v9, 0x0

    .line 551
    :goto_10
    :try_start_17
    invoke-virtual {v7}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_17} :catch_7
    .catchall {:try_start_17 .. :try_end_17} :catchall_4

    .line 552
    nop

    .line 553
    move-object v7, v9

    goto :goto_11

    .line 580
    :catchall_4
    move-exception v0

    goto/16 :goto_13

    .line 553
    :catch_7
    move-exception v0

    .line 554
    :goto_11
    :try_start_18
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v4, v5}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;J)V

    .line 555
    sget-object v27, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object/from16 v28, v0

    move-object/from16 v29, v4

    move-wide/from16 v30, v5

    move-object/from16 v32, v14

    move-wide/from16 v33, v8

    invoke-virtual/range {v27 .. v34}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V

    .line 556
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object/from16 v5, v21

    invoke-static {v0, v4, v13, v3, v5}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    .line 557
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    const-string v4, "applied"

    invoke-static {v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 558
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$messageId:Ljava/lang/String;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v5, "applied"

    invoke-static {v0, v3, v4, v5}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 561
    nop

    .line 562
    if-eqz v12, :cond_17

    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    if-eqz v0, :cond_17

    invoke-virtual {v0, v15}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_17

    .line 563
    iget-wide v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    const-wide/16 v5, 0x0

    cmp-long v0, v3, v5

    if-lez v0, :cond_16

    move-wide/from16 v25, v3

    .line 564
    :cond_16
    cmp-long v0, v25, v5

    if-lez v0, :cond_17

    .line 565
    const-wide/16 v3, 0x64

    mul-long v16, v16, v3

    div-long v5, v16, v25

    long-to-int v0, v5

    .line 566
    iget-wide v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    mul-long v5, v5, v3

    div-long v5, v5, v25

    long-to-int v3, v5

    .line 567
    if-ne v0, v3, :cond_17

    .line 568
    const/4 v5, 0x0

    goto :goto_12

    .line 573
    :cond_17
    const/4 v5, 0x1

    :goto_12
    if-eqz v5, :cond_18

    .line 574
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 576
    :cond_18
    const-string v0, "LanSyncManager"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Synced newer remote progress for: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " @"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    const-wide/16 v10, 0x3e8

    div-long/2addr v8, v10

    invoke-virtual {v3, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "s from "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " (bumpUi="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ")"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v0, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_18
    .catch Ljava/lang/Exception; {:try_start_18 .. :try_end_18} :catch_6
    .catchall {:try_start_18 .. :try_end_18} :catchall_4

    .line 580
    if-eqz v7, :cond_19

    .line 581
    :try_start_19
    invoke-virtual {v7}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_19
    .catch Ljava/lang/Exception; {:try_start_19 .. :try_end_19} :catch_8
    .catchall {:try_start_19 .. :try_end_19} :catchall_9

    goto :goto_17

    :catch_8
    move-exception v0

    goto :goto_17

    .line 580
    :catchall_5
    move-exception v0

    move-object/from16 v7, v18

    goto :goto_13

    .line 577
    :catch_9
    move-exception v0

    move-object/from16 v7, v18

    goto :goto_14

    .line 580
    :catchall_6
    move-exception v0

    move-object v7, v4

    :goto_13
    move-object v4, v0

    move-object v3, v7

    goto :goto_18

    .line 577
    :catch_a
    move-exception v0

    move-object v7, v4

    :goto_14
    move-object v3, v7

    goto :goto_16

    .line 580
    :catchall_7
    move-exception v0

    move-object v9, v3

    :goto_15
    move-object v4, v0

    goto :goto_18

    .line 577
    :catch_b
    move-exception v0

    move-object v9, v3

    .line 578
    :goto_16
    :try_start_1a
    const-string v4, "LanSyncManager"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Error writing sync record: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v4, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_8

    .line 580
    if-eqz v3, :cond_19

    .line 581
    :try_start_1b
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1b
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_1b} :catch_8
    .catchall {:try_start_1b .. :try_end_1b} :catchall_9

    .line 584
    :cond_19
    :goto_17
    :try_start_1c
    monitor-exit v2
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_9

    .line 585
    return-void

    .line 580
    :catchall_8
    move-exception v0

    goto :goto_15

    :goto_18
    if-eqz v3, :cond_1a

    .line 581
    :try_start_1d
    invoke-virtual {v3}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_1d
    .catch Ljava/lang/Exception; {:try_start_1d .. :try_end_1d} :catch_c
    .catchall {:try_start_1d .. :try_end_1d} :catchall_9

    goto :goto_19

    :catch_c
    move-exception v0

    .line 583
    :cond_1a
    :goto_19
    :try_start_1e
    throw v4

    .line 584
    :catchall_9
    move-exception v0

    monitor-exit v2
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_9

    throw v0
.end method
