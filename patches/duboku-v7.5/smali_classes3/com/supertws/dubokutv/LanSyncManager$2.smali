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
    .locals 3

    .line 584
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
    .locals 44

    .line 587
    move-object/from16 v1, p0

    .line 588
    nop

    .line 589
    const-string v0, ""

    .line 590
    const-string v2, ""

    .line 591
    nop

    .line 592
    nop

    .line 593
    nop

    .line 595
    :try_start_0
    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v3, v3, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v3}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->migrateLegacy(Landroid/content/Context;)V

    .line 596
    sget-object v3, Lcom/supertws/dubokutv/PlaybackSaveGuard;->INSTANCE:Lcom/supertws/dubokutv/PlaybackSaveGuard;

    iget-object v4, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v4, v4, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-virtual {v3, v4}, Lcom/supertws/dubokutv/PlaybackSaveGuard;->initialize(Landroid/content/Context;)V

    .line 597
    const-class v3, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_4
    .catchall {:try_start_0 .. :try_end_0} :catchall_c

    .line 598
    :try_start_1
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4

    if-nez v4, :cond_1

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_b

    .line 767
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 768
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 598
    :cond_0
    return-void

    .line 599
    :cond_1
    nop

    .line 601
    const/4 v4, 0x0

    :try_start_2
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    const-string v6, "record_database"

    const/4 v7, 0x0

    invoke-virtual {v5, v6, v7, v4}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v5
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_a

    .line 602
    if-nez v5, :cond_4

    .line 744
    if-eqz v5, :cond_2

    .line 745
    :try_start_3
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_b

    goto :goto_0

    :catch_0
    move-exception v0

    :cond_2
    :goto_0
    :try_start_4
    monitor-exit v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_b

    .line 767
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_3

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 768
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 602
    :cond_3
    return-void

    .line 603
    :cond_4
    :try_start_5
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_9

    .line 606
    :try_start_6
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
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_7

    .line 608
    nop

    .line 609
    nop

    .line 610
    nop

    .line 611
    nop

    .line 612
    nop

    .line 613
    nop

    .line 614
    nop

    .line 615
    nop

    .line 616
    const-wide/16 v11, 0x0

    if-eqz v6, :cond_6

    .line 618
    :try_start_7
    invoke-interface {v6}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    if-eqz v8, :cond_5

    .line 619
    invoke-interface {v6, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 620
    invoke-interface {v6, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 621
    invoke-interface {v6, v14}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 622
    const/4 v10, 0x3

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v18

    .line 623
    const/4 v10, 0x4

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v20

    .line 624
    const/4 v10, 0x5

    invoke-interface {v6, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    .line 625
    const/4 v13, 0x6

    invoke-interface {v6, v13}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v13

    .line 626
    const/4 v4, 0x7

    invoke-interface {v6, v4}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v4
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    goto :goto_1

    .line 618
    :cond_5
    move-wide/from16 v16, v11

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    const/4 v4, 0x0

    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v13, 0x0

    .line 629
    :goto_1
    :try_start_8
    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 630
    move-object v6, v8

    move-object/from16 v42, v13

    move-object v13, v9

    move-object/from16 v9, v42

    goto :goto_2

    .line 629
    :catchall_0
    move-exception v0

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 630
    throw v0

    .line 616
    :cond_6
    move-wide/from16 v16, v11

    move-wide/from16 v18, v16

    move-wide/from16 v20, v18

    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v13, 0x0

    .line 633
    :goto_2
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    invoke-static {v8}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v8

    .line 634
    if-nez v8, :cond_7

    new-instance v8, Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-static {v11, v12, v14, v15}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v24

    const-wide/16 v26, 0x0

    iget-object v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object/from16 v23, v8

    move-object/from16 v28, v14

    invoke-direct/range {v23 .. v28}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    :cond_7
    move-object v14, v8

    .line 635
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    invoke-virtual {v8}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v15

    .line 636
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    .line 637
    if-eqz v9, :cond_9

    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v23

    if-eqz v23, :cond_8

    goto :goto_3

    :cond_8
    move-object v11, v9

    goto :goto_4

    :cond_9
    :goto_3
    iget-object v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    .line 636
    :goto_4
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

    .line 640
    nop

    .line 641
    if-nez v6, :cond_a

    .line 642
    move-object/from16 v40, v5

    move-object/from16 v41, v6

    move-object/from16 v28, v14

    move-object/from16 v39, v15

    const/4 v5, 0x1

    goto :goto_5

    .line 644
    :cond_a
    iget-wide v9, v14, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v11, v14, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v13, v14, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-object/from16 v28, v14

    move-object/from16 v39, v15

    iget-wide v14, v8, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_7

    move-object/from16 v40, v5

    move-object/from16 v41, v6

    :try_start_9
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

    .line 647
    if-lez v5, :cond_b

    const/4 v5, 0x1

    goto :goto_5

    :cond_b
    const/4 v5, 0x0

    .line 650
    :goto_5
    const-wide/16 v14, 0x3e8

    if-nez v5, :cond_c

    .line 651
    const-string v0, "already_current"

    .line 652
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

    div-long/2addr v6, v14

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

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " @"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    div-long v5, v16, v14

    invoke-virtual {v2, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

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

    move-object v8, v0

    move-object/from16 v2, v27

    move-object/from16 v4, v40

    const/4 v7, 0x0

    const/4 v14, 0x0

    const/4 v15, 0x0

    move-wide/from16 v42, v23

    move-object/from16 v24, v26

    move-wide/from16 v25, v42

    goto/16 :goto_15

    .line 655
    :cond_c
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    invoke-static {v5, v4}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 656
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    invoke-static {v5, v7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 657
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    invoke-static {v6, v0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 659
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;

    if-eqz v6, :cond_d

    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    goto :goto_6

    :cond_d
    const-string v6, ""

    .line 660
    :goto_6
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v7

    const/16 v8, 0x200

    if-le v7, v8, :cond_e

    const-string v6, ""

    .line 661
    :cond_e
    const/4 v7, 0x0

    :goto_7
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v8

    if-ge v7, v8, :cond_11

    .line 662
    invoke-virtual {v6, v7}, Ljava/lang/String;->charAt(I)C

    move-result v8

    .line 663
    const/16 v9, 0x20

    if-lt v8, v9, :cond_10

    const/16 v9, 0x7f

    if-ne v8, v9, :cond_f

    goto :goto_8

    .line 661
    :cond_f
    add-int/lit8 v7, v7, 0x1

    goto :goto_7

    .line 663
    :cond_10
    :goto_8
    const-string v6, ""

    .line 665
    :cond_11
    nop

    .line 666
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_15

    move-object/from16 v7, v41

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_14

    .line 667
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_6

    move-object/from16 v13, v40

    :try_start_a
    invoke-virtual {v13, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 668
    if-eqz v8, :cond_16

    .line 670
    :try_start_b
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_13

    .line 671
    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v10, 0x0

    invoke-interface {v8, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v9, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_12

    const-string v6, ""
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_1

    const/4 v9, 0x0

    goto :goto_9

    .line 672
    :cond_12
    if-eqz v7, :cond_13

    const/4 v9, 0x1

    goto :goto_9

    .line 675
    :cond_13
    const/4 v9, 0x0

    :goto_9
    :try_start_c
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 676
    move v10, v9

    goto :goto_b

    .line 675
    :catchall_1
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 676
    throw v0

    .line 666
    :cond_14
    move-object/from16 v13, v40

    goto :goto_a

    :cond_15
    move-object/from16 v13, v40

    move-object/from16 v7, v41

    .line 679
    :cond_16
    :goto_a
    const/4 v10, 0x0

    :goto_b
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v8

    if-nez v8, :cond_17

    goto :goto_c

    .line 680
    :cond_17
    if-eqz v7, :cond_18

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_18

    move-object v6, v7

    goto :goto_c

    :cond_18
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    .line 681
    :goto_c
    if-nez v7, :cond_1a

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_1a

    .line 682
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v13, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    .line 683
    if-eqz v8, :cond_1a

    .line 685
    :try_start_d
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_19

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v11, 0x0

    invoke-interface {v8, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v9, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_19

    .line 686
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v9, ":"

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v9

    invoke-virtual {v9}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_2

    .line 689
    :cond_19
    :try_start_e
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 690
    goto :goto_d

    .line 689
    :catchall_2
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 690
    throw v0

    .line 694
    :cond_1a
    :goto_d
    new-instance v12, Landroid/content/ContentValues;

    invoke-direct {v12}, Landroid/content/ContentValues;-><init>()V

    .line 695
    const-string v8, "id"

    invoke-virtual {v12, v8, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 696
    const-string v8, "name"

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 697
    const-string v8, "episode"

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 698
    const-string v8, "progressInMillis"

    iget-wide v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    invoke-static {v14, v15}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 699
    const-string v8, "durationInMillis"

    iget-wide v14, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v9, v14, v23

    if-lez v9, :cond_1b

    goto :goto_e

    :cond_1b
    move-wide/from16 v14, v20

    :goto_e
    invoke-static {v14, v15}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 700
    const-string v8, "createdAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v14

    invoke-static {v14, v15}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 701
    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object v11, v6

    move-object/from16 v41, v7

    move-object/from16 v14, v28

    iget-wide v6, v14, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v8, v9, v6, v7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v6

    .line 702
    cmp-long v8, v6, v23

    if-lez v8, :cond_1c

    :goto_f
    goto :goto_10

    :cond_1c
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v6, v6, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v6}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v6

    goto :goto_f

    .line 703
    :goto_10
    const-string v8, "modifiedAt"

    invoke-static {v6, v7}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v12, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 704
    const-string v8, "videoPageUrl"

    invoke-virtual {v12, v8, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 705
    const-string v8, "detailPageUrl"

    invoke-virtual {v12, v8, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 706
    const-string v8, "posterUrl"

    invoke-virtual {v12, v8, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 707
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_5

    if-nez v4, :cond_1f

    .line 735
    :try_start_f
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_3

    .line 744
    if-eqz v13, :cond_1d

    .line 745
    :try_start_10
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_10} :catch_1
    .catchall {:try_start_10 .. :try_end_10} :catchall_b

    goto :goto_11

    :catch_1
    move-exception v0

    :cond_1d
    :goto_11
    :try_start_11
    monitor-exit v3
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_b

    .line 767
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_1e

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 768
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 707
    :cond_1e
    return-void

    .line 744
    :catchall_3
    move-exception v0

    move-object v2, v0

    move-object v4, v13

    goto/16 :goto_1a

    .line 708
    :cond_1f
    if-eqz v10, :cond_20

    .line 709
    :try_start_12
    const-string v4, "DELETE FROM records WHERE id = ? AND name = ?"

    const/4 v8, 0x2

    new-array v9, v8, [Ljava/lang/Object;

    const/4 v15, 0x0

    aput-object v11, v9, v15

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/16 v25, 0x1

    aput-object v8, v9, v25

    invoke-virtual {v13, v4, v9}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;[Ljava/lang/Object;)V

    goto :goto_12

    .line 708
    :cond_20
    const/4 v15, 0x0

    const/16 v25, 0x1

    .line 711
    :goto_12
    if-nez v41, :cond_21

    move-object v15, v12

    move-object v4, v13

    const/4 v10, 0x0

    goto :goto_13

    :cond_21
    const-string v9, "records"

    const-string v11, "id = ?"

    filled-new-array/range {v41 .. v41}, [Ljava/lang/String;

    move-result-object v4
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_5

    const/16 v26, 0x2

    move-object v8, v13

    move-object v10, v12

    move-object v15, v12

    move-object v12, v4

    move-object v4, v13

    move/from16 v13, v26

    :try_start_13
    invoke-virtual/range {v8 .. v13}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v10

    .line 713
    :goto_13
    if-nez v10, :cond_23

    const-string v8, "records"

    const/4 v9, 0x2

    const/4 v12, 0x0

    invoke-virtual {v4, v8, v12, v15, v9}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v8

    cmp-long v10, v8, v23

    if-ltz v10, :cond_22

    goto :goto_14

    .line 714
    :cond_22
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v2, "Record write failed"

    invoke-direct {v0, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 713
    :cond_23
    const/4 v12, 0x0

    .line 716
    :goto_14
    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object v8, v4

    move-object v10, v5

    move-object v11, v14

    move-object v15, v12

    move-wide v12, v6

    invoke-static/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 717
    const-string v8, "applied"

    .line 718
    nop

    .line 721
    nop

    .line 722
    if-eqz v41, :cond_25

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    if-eqz v9, :cond_25

    invoke-virtual {v9, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_25

    .line 723
    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v2, v9, v23

    if-lez v2, :cond_24

    move-wide/from16 v20, v9

    .line 724
    :cond_24
    cmp-long v2, v20, v23

    if-lez v2, :cond_25

    .line 725
    const-wide/16 v9, 0x64

    mul-long v16, v16, v9

    div-long v11, v16, v20

    long-to-int v2, v11

    .line 726
    iget-wide v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    mul-long v11, v11, v9

    div-long v11, v11, v20

    long-to-int v9, v11

    .line 727
    if-ne v2, v9, :cond_25

    .line 728
    move-object/from16 v24, v0

    move-object v2, v5

    move-wide/from16 v25, v6

    const/4 v7, 0x0

    goto :goto_15

    .line 733
    :cond_25
    move-object/from16 v24, v0

    move-object v2, v5

    move-wide/from16 v25, v6

    const/4 v7, 0x1

    :goto_15
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_4

    .line 735
    :try_start_14
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 736
    nop

    .line 737
    const-string v0, "applied"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_26

    .line 738
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    move-object/from16 v20, v0

    move-object/from16 v21, v5

    move-wide/from16 v22, v9

    move-object/from16 v27, v14

    invoke-static/range {v20 .. v27}, Lcom/supertws/dubokutv/LanSyncManager;->acceptRemote(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)V

    .line 740
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_8

    .line 741
    move-object v4, v15

    .line 744
    :cond_26
    if-eqz v4, :cond_27

    .line 745
    :try_start_15
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_2
    .catchall {:try_start_15 .. :try_end_15} :catchall_b

    goto :goto_16

    :catch_2
    move-exception v0

    .line 748
    :cond_27
    :goto_16
    :try_start_16
    monitor-exit v3
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_b

    .line 750
    :try_start_17
    const-string v0, "already_current"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_28

    .line 751
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "already_current"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 752
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_2b

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "already_current"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto/16 :goto_17

    .line 753
    :cond_28
    const-string v0, "applied"

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2b

    .line 754
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v14}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)V

    .line 755
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    move-object/from16 v4, v39

    invoke-static {v0, v3, v2, v14, v4}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    .line 756
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "applied"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 757
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_29

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "applied"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 758
    :cond_29
    if-eqz v7, :cond_2a

    .line 759
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 762
    :cond_2a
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

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ")"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_17} :catch_4
    .catchall {:try_start_17 .. :try_end_17} :catchall_c

    .line 767
    :cond_2b
    :goto_17
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_2d

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2d

    .line 768
    goto :goto_1c

    .line 735
    :catchall_4
    move-exception v0

    goto :goto_18

    :catchall_5
    move-exception v0

    move-object v4, v13

    goto :goto_18

    :catchall_6
    move-exception v0

    move-object/from16 v4, v40

    goto :goto_18

    :catchall_7
    move-exception v0

    move-object v4, v5

    :goto_18
    :try_start_18
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 736
    throw v0
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_8

    .line 744
    :catchall_8
    move-exception v0

    goto :goto_19

    :catchall_9
    move-exception v0

    move-object v4, v5

    goto :goto_19

    :catchall_a
    move-exception v0

    move-object v15, v4

    :goto_19
    move-object v2, v0

    :goto_1a
    if-eqz v4, :cond_2c

    .line 745
    :try_start_19
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_19
    .catch Ljava/lang/Exception; {:try_start_19 .. :try_end_19} :catch_3
    .catchall {:try_start_19 .. :try_end_19} :catchall_b

    goto :goto_1b

    :catch_3
    move-exception v0

    .line 747
    :cond_2c
    :goto_1b
    :try_start_1a
    throw v2

    .line 748
    :catchall_b
    move-exception v0

    monitor-exit v3
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_b

    :try_start_1b
    throw v0
    :try_end_1b
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_1b} :catch_4
    .catchall {:try_start_1b .. :try_end_1b} :catchall_c

    .line 767
    :catchall_c
    move-exception v0

    goto :goto_1d

    .line 764
    :catch_4
    move-exception v0

    .line 765
    :try_start_1c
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
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_c

    .line 767
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_2d

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2d

    .line 768
    :goto_1c
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 771
    :cond_2d
    return-void

    .line 767
    :goto_1d
    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v2, :cond_2e

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v4, "pending"

    invoke-virtual {v2, v3, v4}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2e

    .line 768
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 770
    :cond_2e
    throw v0
.end method
