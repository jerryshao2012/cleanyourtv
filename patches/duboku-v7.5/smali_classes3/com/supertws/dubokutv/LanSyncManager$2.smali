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

.field final synthetic val$dedupeKey:Ljava/lang/String;

.field final synthetic val$detailPageUrl:Ljava/lang/String;

.field final synthetic val$durationInMillis:J

.field final synthetic val$episode:Ljava/lang/String;

.field final synthetic val$fromDevice:Ljava/lang/String;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

.field final synthetic val$name:Ljava/lang/String;

.field final synthetic val$posterUrl:Ljava/lang/String;

.field final synthetic val$progressInMillis:J

.field final synthetic val$queryDetailUrl:Ljava/lang/String;

.field final synthetic val$remoteModifiedAt:J

.field final synthetic val$senderIp:Ljava/lang/String;

.field final synthetic val$versionJson:Lorg/json/JSONObject;

.field final synthetic val$videoPageUrl:Ljava/lang/String;

.field final synthetic val$wireMessageId:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/supertws/dubokutv/LanSyncManager;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;JLjava/lang/String;Lcom/supertws/dubokutv/FamilyIdentity;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 25

    .line 594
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

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    move-object/from16 v1, p20

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    move-object/from16 v1, p21

    iput-object v1, v0, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    move-object v1, p2

    invoke-direct {p0, p2}, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;-><init>(Ljava/lang/String;)V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 44

    .line 597
    move-object/from16 v1, p0

    .line 598
    nop

    .line 599
    const-string v0, ""

    .line 600
    const-string v2, ""

    .line 601
    nop

    .line 602
    nop

    .line 603
    nop

    .line 605
    :try_start_a
    const-class v3, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v3
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_a .. :try_end_d} :catch_4ee
    .catchall {:try_start_a .. :try_end_d} :catchall_4ec

    .line 606
    :try_start_d
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4

    if-nez v4, :cond_2c

    monitor-exit v3
    :try_end_14
    .catchall {:try_start_d .. :try_end_14} :catchall_4e9

    .line 774
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_2b

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2b

    .line 775
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 606
    :cond_2b
    return-void

    .line 607
    :cond_2c
    nop

    .line 609
    const/4 v4, 0x0

    :try_start_2e
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    const-string v6, "record_database"

    const/4 v7, 0x0

    invoke-virtual {v5, v6, v7, v4}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v5
    :try_end_39
    .catchall {:try_start_2e .. :try_end_39} :catchall_4df

    .line 610
    if-nez v5, :cond_5b

    .line 750
    if-eqz v5, :cond_42

    .line 751
    :try_start_3d
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_40
    .catch Ljava/lang/Exception; {:try_start_3d .. :try_end_40} :catch_41
    .catchall {:try_start_3d .. :try_end_40} :catchall_4e9

    goto :goto_42

    :catch_41
    move-exception v0

    :cond_42
    :goto_42
    :try_start_42
    monitor-exit v3
    :try_end_43
    .catchall {:try_start_42 .. :try_end_43} :catchall_4e9

    .line 774
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_5a

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5a

    .line 775
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 610
    :cond_5a
    return-void

    .line 612
    :cond_5b
    :try_start_5b
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v6}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->migrateLegacy(Landroid/content/Context;)V

    .line 613
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V

    :before_tx_end
    .catchall {:try_start_5b .. :before_tx_end} :before_tx_failure
    :tx_start
    .line 615
    const-string v6, "SELECT id, episode, progressInMillis, modifiedAt, durationInMillis, videoPageUrl, detailPageUrl, posterUrl FROM records WHERE name = ? OR (detailPageUrl != \'\' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1"

    const/4 v14, 0x2

    new-array v8, v14, [Ljava/lang/String;

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    aput-object v9, v8, v7

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    const/4 v15, 0x1

    aput-object v9, v8, v15

    invoke-virtual {v5, v6, v8}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v6
    :try_end_77
    .catchall {:tx_start .. :try_end_77} :catchall_4da

    .line 617
    nop

    .line 618
    nop

    .line 619
    nop

    .line 620
    nop

    .line 621
    nop

    .line 622
    nop

    .line 623
    nop

    .line 624
    nop

    .line 625
    const-wide/16 v11, 0x0

    if-eqz v6, :cond_ce

    .line 627
    :try_start_83
    invoke-interface {v6}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    if-eqz v8, :cond_af

    .line 628
    invoke-interface {v6, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 629
    invoke-interface {v6, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 630
    invoke-interface {v6, v14}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 631
    const/4 v10, 0x3

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v18

    .line 632
    const/4 v10, 0x4

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v20

    .line 633
    const/4 v10, 0x5

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    .line 634
    const/4 v13, 0x6

    invoke-interface {v6, v13}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v13

    .line 635
    const/4 v4, 0x7

    invoke-interface {v6, v4}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v4
    :try_end_ae
    .catchall {:try_start_83 .. :try_end_ae} :catchall_c9

    goto :goto_ba

    .line 627
    :cond_af
    move-wide/from16 v16, v11

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    const/4 v4, 0x0

    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v13, 0x0

    .line 638
    :goto_ba
    :try_start_ba
    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 639
    move-object v6, v8

    move-object/from16 v42, v13

    move-object v13, v9

    move-object/from16 v9, v42

    goto :goto_d9

    .line 750
    :catchall_c4
    move-exception v0

    move-object v2, v0

    move-object v4, v5

    goto/16 :rollback

    .line 638
    :catchall_c9
    move-exception v0

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 639
    throw v0
    :try_end_ce
    .catchall {:try_start_ba .. :try_end_ce} :catchall_c4

    .line 625
    :cond_ce
    move-wide/from16 v16, v11

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v13, 0x0

    .line 642
    :goto_d9
    :try_start_d9
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    invoke-static {v8}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v8
    :try_end_df
    .catchall {:try_start_d9 .. :try_end_df} :catchall_4da

    .line 643
    if-nez v8, :cond_f4

    :try_start_e1
    new-instance v8, Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-static {v11, v12, v14, v15}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v24

    const-wide/16 v26, 0x0

    iget-object v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object/from16 v23, v8

    move-object/from16 v28, v14

    invoke-direct/range {v23 .. v28}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V
    :try_end_f4
    .catchall {:try_start_e1 .. :try_end_f4} :catchall_c4

    :cond_f4
    move-object v14, v8

    .line 644
    :try_start_f5
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    invoke-virtual {v8}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v15

    .line 645
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;
    :try_end_fd
    .catchall {:try_start_f5 .. :try_end_fd} :catchall_4da

    .line 646
    if-eqz v9, :cond_108

    :try_start_ff
    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v23
    :try_end_103
    .catchall {:try_start_ff .. :try_end_103} :catchall_c4

    if-eqz v23, :cond_106

    goto :goto_108

    :cond_106
    move-object v11, v9

    goto :goto_10a

    :cond_108
    :goto_108
    :try_start_108
    iget-object v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    .line 645
    :goto_10a
    move-object v12, v8

    move-object v8, v5

    move-object v7, v9

    move-object v9, v12

    move-object v12, v10

    move-object v10, v11

    move-object/from16 v26, v0

    move-object v0, v12

    const-wide/16 v23, 0x0

    move-wide/from16 v11, v18

    move-object/from16 v27, v2

    move-object v2, v13

    move-object v13, v15

    invoke-static/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->get(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v8

    .line 649
    nop

    .line 650
    if-nez v6, :cond_12c

    .line 651
    move-object/from16 v40, v5

    move-object/from16 v41, v6

    move-object/from16 v28, v14

    move-object/from16 v39, v15

    const/4 v5, 0x1

    goto :goto_155

    .line 653
    :cond_12c
    iget-wide v9, v14, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v11, v14, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v13, v14, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-object/from16 v28, v14

    move-object/from16 v39, v15

    iget-wide v14, v8, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J
    :try_end_138
    .catchall {:try_start_108 .. :try_end_138} :catchall_4da

    move-object/from16 v40, v5

    move-object/from16 v41, v6

    :try_start_13c
    iget-wide v5, v8, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v8, v8, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v29, v9

    move-wide/from16 v31, v11

    move-object/from16 v33, v13

    move-wide/from16 v34, v14

    move-wide/from16 v36, v5

    move-object/from16 v38, v8

    invoke-static/range {v29 .. v38}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v5
    :try_end_150
    .catchall {:try_start_13c .. :try_end_150} :catchall_4d6

    .line 656
    if-lez v5, :cond_154

    const/4 v5, 0x1

    goto :goto_155

    :cond_154
    const/4 v5, 0x0

    .line 659
    :goto_155
    const-wide/16 v14, 0x3e8

    if-nez v5, :cond_1d6

    .line 660
    :try_start_159
    const-string v0, "already_current"

    .line 661
    const-string v4, "LanSyncManager"

    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    div-long/2addr v7, v14

    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    div-long v11, v16, v14

    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "Ignored progress for: "

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-virtual {v13, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v13, " (remote: "

    invoke-virtual {v5, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " @"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "s [mod="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, "], local: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " @"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, "s [mod="

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    move-wide/from16 v11, v18

    invoke-virtual {v2, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, "])"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v4, v2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1c2
    .catchall {:try_start_159 .. :try_end_1c2} :catchall_1d0

    move-object v8, v0

    move-wide/from16 v11, v23

    move-object/from16 v20, v26

    move-object/from16 v2, v27

    move-object/from16 v14, v40

    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    goto/16 :goto_3ec

    .line 750
    :catchall_1d0
    move-exception v0

    move-object v2, v0

    move-object/from16 v4, v40

    goto/16 :rollback

    .line 664
    :cond_1d6
    :try_start_1d6
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    invoke-static {v5, v4}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 665
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    invoke-static {v5, v7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 666
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    invoke-static {v6, v0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 668
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;
    :try_end_1ea
    .catchall {:try_start_1d6 .. :try_end_1ea} :catchall_4d6

    if-eqz v6, :cond_1f1

    :try_start_1ec
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6
    :try_end_1f0
    .catchall {:try_start_1ec .. :try_end_1f0} :catchall_1d0

    goto :goto_1f3

    :cond_1f1
    :try_start_1f1
    const-string v6, ""

    .line 669
    :goto_1f3
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v7
    :try_end_1f7
    .catchall {:try_start_1f1 .. :try_end_1f7} :catchall_4d6

    const/16 v8, 0x200

    if-le v7, v8, :cond_1fd

    :try_start_1fb
    const-string v6, ""
    :try_end_1fd
    .catchall {:try_start_1fb .. :try_end_1fd} :catchall_1d0

    .line 670
    :cond_1fd
    const/4 v7, 0x0

    :goto_1fe
    :try_start_1fe
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v8
    :try_end_202
    .catchall {:try_start_1fe .. :try_end_202} :catchall_4d6

    if-ge v7, v8, :cond_216

    .line 671
    :try_start_204
    invoke-virtual {v6, v7}, Ljava/lang/String;->charAt(I)C

    move-result v8

    .line 672
    const/16 v9, 0x20

    if-lt v8, v9, :cond_214

    const/16 v9, 0x7f

    if-ne v8, v9, :cond_211

    goto :goto_214

    .line 670
    :cond_211
    add-int/lit8 v7, v7, 0x1

    goto :goto_1fe

    .line 672
    :cond_214
    :goto_214
    const-string v6, ""
    :try_end_216
    .catchall {:try_start_204 .. :try_end_216} :catchall_1d0

    .line 674
    :cond_216
    nop

    .line 675
    :try_start_217
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_25c

    move-object/from16 v7, v41

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_259

    .line 676
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9
    :try_end_22b
    .catchall {:try_start_217 .. :try_end_22b} :catchall_4d6

    move-object/from16 v14, v40

    :try_start_22d
    invoke-virtual {v14, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_231
    .catchall {:try_start_22d .. :try_end_231} :catchall_4d4

    .line 677
    if-eqz v8, :cond_260

    .line 679
    :try_start_233
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_24e

    .line 680
    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v10, 0x0

    invoke-interface {v8, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v9, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_24a

    const-string v6, ""
    :try_end_248
    .catchall {:try_start_233 .. :try_end_248} :catchall_254

    const/4 v9, 0x0

    goto :goto_24f

    .line 681
    :cond_24a
    if-eqz v7, :cond_24e

    const/4 v9, 0x1

    goto :goto_24f

    .line 684
    :cond_24e
    const/4 v9, 0x0

    :goto_24f
    :try_start_24f
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 685
    move v10, v9

    goto :goto_261

    .line 684
    :catchall_254
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 685
    throw v0

    .line 675
    :cond_259
    move-object/from16 v14, v40

    goto :goto_260

    :cond_25c
    move-object/from16 v14, v40

    move-object/from16 v7, v41

    .line 688
    :cond_260
    :goto_260
    const/4 v10, 0x0

    :goto_261
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v8

    if-nez v8, :cond_268

    goto :goto_274

    .line 689
    :cond_268
    if-eqz v7, :cond_272

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_272

    move-object v6, v7

    goto :goto_274

    :cond_272
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    .line 690
    :goto_274
    if-nez v7, :cond_2c7

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_2c7

    .line 691
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v14, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_288
    .catchall {:try_start_24f .. :try_end_288} :catchall_4d4

    .line 692
    if-eqz v8, :cond_2c7

    .line 694
    :try_start_28a
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_2be

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v11, 0x0

    invoke-interface {v8, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v9, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_2be

    .line 695
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v9

    invoke-virtual {v9}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v9

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v11, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v11, ":"

    invoke-virtual {v6, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6
    :try_end_2be
    .catchall {:try_start_28a .. :try_end_2be} :catchall_2c2

    .line 698
    :cond_2be
    :try_start_2be
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 699
    goto :goto_2c7

    .line 698
    :catchall_2c2
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 699
    throw v0

    .line 703
    :cond_2c7
    :goto_2c7
    new-instance v15, Landroid/content/ContentValues;

    invoke-direct {v15}, Landroid/content/ContentValues;-><init>()V

    .line 704
    const-string v8, "id"

    invoke-virtual {v15, v8, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 705
    const-string v8, "name"

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 706
    const-string v8, "episode"

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 707
    const-string v8, "progressInMillis"

    iget-wide v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    invoke-static {v11, v12}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 708
    const-string v8, "durationInMillis"

    iget-wide v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v9, v11, v23

    if-lez v9, :cond_2f3

    goto :goto_2f5

    :cond_2f3
    move-wide/from16 v11, v20

    :goto_2f5
    invoke-static {v11, v12}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 709
    const-string v8, "createdAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v11

    invoke-static {v11, v12}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 710
    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object/from16 v13, v28

    iget-wide v11, v13, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v8, v9, v11, v12}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v8

    .line 711
    cmp-long v11, v8, v23

    if-lez v11, :cond_31a

    :goto_317
    move-wide/from16 v18, v8

    goto :goto_323

    :cond_31a
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v8, v8, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v8}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v8

    goto :goto_317

    .line 712
    :goto_323
    const-string v8, "modifiedAt"

    invoke-static/range {v18 .. v19}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v15, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 713
    const-string v8, "videoPageUrl"

    invoke-virtual {v15, v8, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 714
    const-string v8, "detailPageUrl"

    invoke-virtual {v15, v8, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 715
    const-string v8, "posterUrl"

    invoke-virtual {v15, v8, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 716
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4
    :try_end_33f
    .catchall {:try_start_2be .. :try_end_33f} :catchall_4d4

    if-nez v4, :cond_361

    :early_end
    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :early_done
    .catchall {:early_end .. :early_done} :after_tx_failure

    .line 750
    if-eqz v14, :cond_348

    .line 751
    :try_start_343
    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_346
    .catch Ljava/lang/Exception; {:try_start_343 .. :try_end_346} :catch_347
    .catchall {:try_start_343 .. :try_end_346} :catchall_4e9

    goto :goto_348

    :catch_347
    move-exception v0

    :cond_348
    :goto_348
    :try_start_348
    monitor-exit v3
    :try_end_349
    .catchall {:try_start_348 .. :try_end_349} :catchall_4e9

    .line 774
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_360

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_360

    .line 775
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 716
    :cond_360
    return-void

    .line 717
    :cond_361
    if-eqz v10, :cond_376

    .line 718
    :try_start_363
    const-string v4, "DELETE FROM records WHERE id = ? AND name = ?"

    const/4 v8, 0x2

    new-array v9, v8, [Ljava/lang/Object;

    const/16 v25, 0x0

    aput-object v6, v9, v25

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/16 v26, 0x1

    aput-object v6, v9, v26

    invoke-virtual {v14, v4, v9}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;[Ljava/lang/Object;)V

    goto :goto_37a

    .line 717
    :cond_376
    const/16 v25, 0x0

    const/16 v26, 0x1

    .line 720
    :goto_37a
    if-nez v7, :cond_37f

    move-object v6, v13

    const/4 v10, 0x0

    goto :goto_390

    :cond_37f
    const-string v9, "records"

    const-string v11, "id = ?"

    filled-new-array {v7}, [Ljava/lang/String;

    move-result-object v12

    const/4 v4, 0x2

    move-object v8, v14

    move-object v10, v15

    move-object v6, v13

    move v13, v4

    invoke-virtual/range {v8 .. v13}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v10

    .line 722
    :goto_390
    if-nez v10, :cond_3a7

    const-string v4, "records"

    const/4 v8, 0x2

    const/4 v12, 0x0

    invoke-virtual {v14, v4, v12, v15, v8}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v8

    cmp-long v4, v8, v23

    if-ltz v4, :cond_39f

    goto :goto_3a8

    .line 723
    :cond_39f
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v2, "Record write failed"

    invoke-direct {v0, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 722
    :cond_3a7
    const/4 v12, 0x0

    .line 725
    :goto_3a8
    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object v8, v14

    move-object v10, v5

    move-object v11, v6

    move-object v4, v12

    move-wide/from16 v12, v18

    invoke-static/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 726
    const-string v8, "applied"

    .line 727
    nop

    .line 730
    nop

    .line 731
    if-eqz v7, :cond_3e6

    iget-object v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    if-eqz v7, :cond_3e6

    invoke-virtual {v7, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_3e6

    .line 732
    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v2, v9, v23

    if-lez v2, :cond_3cb

    move-wide/from16 v20, v9

    .line 733
    :cond_3cb
    cmp-long v2, v20, v23

    if-lez v2, :cond_3e6

    .line 734
    const-wide/16 v9, 0x64

    mul-long v16, v16, v9

    div-long v11, v16, v20

    long-to-int v2, v11

    .line 735
    iget-wide v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    mul-long v11, v11, v9

    div-long v11, v11, v20

    long-to-int v7, v11

    .line 736
    if-ne v2, v7, :cond_3e6

    .line 737
    move-object/from16 v20, v0

    move-object v2, v5

    move-wide/from16 v11, v18

    const/4 v7, 0x0

    goto :goto_3ec

    .line 742
    :cond_3e6
    move-object/from16 v20, v0

    move-object v2, v5

    move-wide/from16 v11, v18

    const/4 v7, 0x1

    :goto_3ec
    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V

    :tx_commit_end
    .catchall {:try_start_363 .. :tx_commit_end} :catchall_4d4
    :after_tx
    .line 743
    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 744
    const-string v0, "applied"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3fe

    .line 746
    invoke-virtual {v14}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_3fd
    .catchall {:after_tx .. :try_end_3fd} :after_tx_failure

    .line 747
    goto :goto_3ff

    .line 744
    :cond_3fe
    move-object v4, v14

    .line 750
    :goto_3ff
    if-eqz v4, :cond_406

    .line 751
    :try_start_401
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_404
    .catch Ljava/lang/Exception; {:try_start_401 .. :try_end_404} :catch_405
    .catchall {:try_start_401 .. :try_end_404} :catchall_4e9

    goto :goto_406

    :catch_405
    move-exception v0

    .line 754
    :cond_406
    :goto_406
    :try_start_406
    monitor-exit v3
    :try_end_407
    .catchall {:try_start_406 .. :try_end_407} :catchall_4e9

    .line 756
    :try_start_407
    const-string v0, "already_current"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_427

    .line 757
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "already_current"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 758
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_4c3

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "already_current"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto/16 :goto_4c3

    .line 759
    :cond_427
    const-string v0, "applied"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4c3

    .line 760
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v11, v12}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;J)V

    .line 761
    sget-object v15, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object/from16 v16, v0

    move-object/from16 v17, v3

    move-wide/from16 v18, v4

    move-wide/from16 v21, v8

    invoke-virtual/range {v15 .. v22}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V

    .line 762
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object/from16 v4, v39

    invoke-static {v0, v3, v2, v6, v4}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    .line 763
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "applied"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 764
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_46a

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "applied"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 765
    :cond_46a
    if-eqz v7, :cond_46f

    .line 766
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 768
    :cond_46f
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->applyLiveHandoffIfActive()V

    .line 769
    const-string v0, "LanSyncManager"

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    const-wide/16 v8, 0x3e8

    div-long/2addr v4, v8

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "Synced newer remote progress for: "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v8, " "

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " @"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "s from "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " (bumpUi="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ")"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4c3
    .catch Ljava/lang/Exception; {:try_start_407 .. :try_end_4c3} :catch_4ee
    .catchall {:try_start_407 .. :try_end_4c3} :catchall_4ec

    .line 774
    :cond_4c3
    :goto_4c3
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_522

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_522

    .line 775
    goto :goto_51b

    .line 750
    :catchall_4d4
    move-exception v0

    goto :goto_4dc

    :catchall_4d6
    move-exception v0

    move-object/from16 v14, v40

    goto :goto_4dc

    :catchall_4da
    move-exception v0

    move-object v14, v5

    :goto_4dc
    move-object v2, v0

    move-object v4, v14

    :rollback
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :rollback_done
    .catchall {:rollback .. :rollback_done} :catchall_4df
    goto :goto_4e1

    :before_tx_failure
    move-exception v2
    move-object v4, v5
    goto :goto_4e1

    :after_tx_failure
    move-exception v2
    move-object v4, v14
    goto :goto_4e1

    :catchall_4df
    move-exception v0

    move-object v2, v0

    :goto_4e1
    if-eqz v4, :cond_4e8

    .line 751
    :try_start_4e3
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_4e6
    .catch Ljava/lang/Exception; {:try_start_4e3 .. :try_end_4e6} :catch_4e7
    .catchall {:try_start_4e3 .. :try_end_4e6} :catchall_4e9

    goto :goto_4e8

    :catch_4e7
    move-exception v0

    .line 753
    :cond_4e8
    :goto_4e8
    :try_start_4e8
    throw v2

    .line 754
    :catchall_4e9
    move-exception v0

    monitor-exit v3
    :try_end_4eb
    .catchall {:try_start_4e8 .. :try_end_4eb} :catchall_4e9

    :try_start_4eb
    throw v0
    :try_end_4ec
    .catch Ljava/lang/Exception; {:try_start_4eb .. :try_end_4ec} :catch_4ee
    .catchall {:try_start_4eb .. :try_end_4ec} :catchall_4ec

    .line 774
    :catchall_4ec
    move-exception v0

    goto :goto_523

    .line 771
    :catch_4ee
    move-exception v0

    .line 772
    :try_start_4ef
    const-string v2, "LanSyncManager"

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Error writing sync record: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_50b
    .catchall {:try_start_4ef .. :try_end_50b} :catchall_4ec

    .line 774
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_522

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_522

    .line 775
    :goto_51b
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 778
    :cond_522
    return-void

    .line 774
    :goto_523
    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v2, :cond_53a

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v4, "pending"

    invoke-virtual {v2, v3, v4}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_53a

    .line 775
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 777
    :cond_53a
    throw v0
.end method
