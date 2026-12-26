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
    .locals 43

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
    :try_start_0
    const-class v3, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_5
    .catchall {:try_start_0 .. :try_end_0} :catchall_11

    .line 606
    :try_start_1
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v4

    if-nez v4, :cond_1

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_f

    .line 776
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_0

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 777
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 606
    :cond_0
    return-void

    .line 607
    :cond_1
    nop

    .line 609
    const/4 v4, 0x0

    :try_start_2
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v5, v5, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    const-string v6, "record_database"

    const/4 v7, 0x0

    invoke-virtual {v5, v6, v7, v4}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v5
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_e

    .line 610
    if-nez v5, :cond_4

    .line 752
    if-eqz v5, :cond_2

    .line 753
    :try_start_3
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_f

    goto :goto_0

    :catch_0
    move-exception v0

    :cond_2
    :goto_0
    :try_start_4
    monitor-exit v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_f

    .line 776
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_3

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 777
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 610
    :cond_3
    return-void

    .line 612
    :cond_4
    :try_start_5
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
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_d

    .line 614
    nop

    .line 615
    nop

    .line 616
    nop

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
    const-wide/16 v12, 0x0

    if-eqz v6, :cond_6

    .line 624
    :try_start_6
    invoke-interface {v6}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    if-eqz v8, :cond_5

    .line 625
    invoke-interface {v6, v7}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    .line 626
    invoke-interface {v6, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    .line 627
    invoke-interface {v6, v14}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v10

    .line 628
    const/4 v4, 0x3

    invoke-interface {v6, v4}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v16

    .line 629
    const/4 v4, 0x4

    invoke-interface {v6, v4}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v18

    .line 630
    const/4 v4, 0x5

    invoke-interface {v6, v4}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v4

    .line 631
    const/4 v15, 0x6

    invoke-interface {v6, v15}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v15

    .line 632
    const/4 v14, 0x7

    invoke-interface {v6, v14}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v14
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    goto :goto_1

    .line 624
    :cond_5
    move-wide v10, v12

    move-wide/from16 v16, v10

    move-wide/from16 v18, v16

    const/4 v4, 0x0

    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v14, 0x0

    const/4 v15, 0x0

    .line 635
    :goto_1
    :try_start_7
    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 636
    move-object v6, v8

    move-object v8, v14

    move-object v14, v9

    move-wide/from16 v41, v10

    move-wide/from16 v9, v16

    move-wide/from16 v16, v41

    goto :goto_2

    .line 752
    :catchall_0
    move-exception v0

    move-object v2, v0

    move-object/from16 v21, v3

    move-object v4, v5

    goto/16 :goto_1e

    .line 635
    :catchall_1
    move-exception v0

    invoke-interface {v6}, Landroid/database/Cursor;->close()V

    .line 636
    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    .line 622
    :cond_6
    move-wide v9, v12

    move-wide/from16 v16, v9

    move-wide/from16 v18, v16

    const/4 v4, 0x0

    const/4 v6, 0x0

    const/4 v8, 0x0

    const/4 v14, 0x0

    const/4 v15, 0x0

    .line 639
    :goto_2
    :try_start_8
    iget-object v11, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$versionJson:Lorg/json/JSONObject;

    invoke-static {v11}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v11
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_d

    .line 640
    if-nez v11, :cond_7

    :try_start_9
    new-instance v11, Lcom/supertws/dubokutv/SyncVersion;

    move-object/from16 v27, v8

    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-static {v12, v13, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v22

    const-wide/16 v24, 0x0

    iget-object v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    move-object/from16 v21, v11

    move-object/from16 v26, v7

    invoke-direct/range {v21 .. v26}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_0

    goto :goto_3

    :cond_7
    move-object/from16 v27, v8

    :goto_3
    move-object v7, v11

    .line 641
    :try_start_a
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$identity:Lcom/supertws/dubokutv/FamilyIdentity;

    invoke-virtual {v8}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v11

    .line 642
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v8, v8, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v12, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_d

    .line 643
    if-eqz v15, :cond_9

    :try_start_b
    invoke-virtual {v15}, Ljava/lang/String;->isEmpty()Z

    move-result v13
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_0

    if-eqz v13, :cond_8

    goto :goto_4

    :cond_8
    move-object/from16 v23, v15

    goto :goto_5

    :cond_9
    :goto_4
    :try_start_c
    iget-object v13, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$queryDetailUrl:Ljava/lang/String;

    move-object/from16 v23, v13

    .line 642
    :goto_5
    move-object/from16 v21, v8

    move-object/from16 v22, v12

    move-wide/from16 v24, v9

    move-object/from16 v26, v11

    invoke-static/range {v21 .. v26}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v8

    .line 646
    nop

    .line 647
    if-nez v6, :cond_a

    .line 648
    move-object/from16 v23, v0

    move-object/from16 v22, v2

    move-object/from16 v21, v3

    move-object/from16 v24, v5

    move-object/from16 v25, v6

    move-wide/from16 v39, v9

    const/4 v0, 0x1

    goto :goto_6

    .line 650
    :cond_a
    iget-wide v12, v7, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_d

    move-object/from16 v22, v2

    move-object/from16 v21, v3

    :try_start_d
    iget-wide v2, v7, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    move-object/from16 v23, v0

    iget-object v0, v7, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_c

    move-object/from16 v24, v5

    move-object/from16 v25, v6

    :try_start_e
    iget-wide v5, v8, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-wide/from16 v39, v9

    iget-wide v9, v8, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v8, v8, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v29, v12

    move-wide/from16 v31, v2

    move-object/from16 v33, v0

    move-wide/from16 v34, v5

    move-wide/from16 v36, v9

    move-object/from16 v38, v8

    invoke-static/range {v29 .. v38}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v0
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_b

    .line 653
    if-lez v0, :cond_b

    const/4 v0, 0x1

    goto :goto_6

    :cond_b
    const/4 v0, 0x0

    .line 656
    :goto_6
    const-wide/16 v2, 0x3e8

    if-nez v0, :cond_c

    .line 657
    :try_start_f
    const-string v0, "already_current"

    .line 658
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

    invoke-virtual {v5, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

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

    move-wide/from16 v12, v39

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

    move-object v3, v11

    move-object/from16 v12, v22

    move-object/from16 v9, v23

    move-object/from16 v5, v24

    const-wide/16 v6, 0x0

    const/4 v13, 0x0

    const/4 v14, 0x0

    goto/16 :goto_18

    .line 752
    :catchall_2
    move-exception v0

    move-object v2, v0

    move-object/from16 v4, v24

    goto/16 :goto_1e

    .line 661
    :cond_c
    :try_start_10
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$posterUrl:Ljava/lang/String;

    move-object/from16 v5, v27

    invoke-static {v0, v5}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 662
    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$detailPageUrl:Ljava/lang/String;

    invoke-static {v5, v15}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 663
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$videoPageUrl:Ljava/lang/String;

    invoke-static {v6, v4}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 665
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$id:Ljava/lang/String;
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_b

    if-eqz v6, :cond_d

    :try_start_11
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_2

    goto :goto_7

    :cond_d
    :try_start_12
    const-string v6, ""

    .line 666
    :goto_7
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v8
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_b

    const/16 v9, 0x200

    if-le v8, v9, :cond_e

    :try_start_13
    const-string v6, ""
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_2

    .line 667
    :cond_e
    const/4 v8, 0x0

    :goto_8
    :try_start_14
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v9
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_b

    if-ge v8, v9, :cond_11

    .line 668
    :try_start_15
    invoke-virtual {v6, v8}, Ljava/lang/String;->charAt(I)C

    move-result v9

    .line 669
    const/16 v10, 0x20

    if-lt v9, v10, :cond_10

    const/16 v10, 0x7f

    if-ne v9, v10, :cond_f

    goto :goto_9

    .line 667
    :cond_f
    add-int/lit8 v8, v8, 0x1

    goto :goto_8

    .line 669
    :cond_10
    :goto_9
    const-string v6, ""
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_2

    .line 671
    :cond_11
    nop

    .line 672
    :try_start_16
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v8
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_b

    if-nez v8, :cond_15

    move-object/from16 v15, v25

    :try_start_17
    invoke-virtual {v6, v15}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_14

    .line 673
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_4

    move-object/from16 v13, v24

    :try_start_18
    invoke-virtual {v13, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_5

    .line 674
    if-eqz v8, :cond_16

    .line 676
    :try_start_19
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_13

    .line 677
    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v10, 0x0

    invoke-interface {v8, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v9, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_12

    const-string v6, ""
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_3

    const/4 v9, 0x0

    goto :goto_a

    .line 678
    :cond_12
    if-eqz v15, :cond_13

    const/4 v9, 0x1

    goto :goto_a

    .line 681
    :cond_13
    const/4 v9, 0x0

    :goto_a
    :try_start_1a
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 682
    move v10, v9

    goto :goto_d

    .line 681
    :catchall_3
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 682
    throw v0
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_5

    .line 672
    :cond_14
    move-object/from16 v13, v24

    goto :goto_c

    .line 752
    :catchall_4
    move-exception v0

    move-object/from16 v13, v24

    :goto_b
    move-object v2, v0

    move-object v4, v13

    goto/16 :goto_1e

    .line 672
    :cond_15
    move-object/from16 v13, v24

    move-object/from16 v15, v25

    .line 685
    :cond_16
    :goto_c
    const/4 v10, 0x0

    :goto_d
    :try_start_1b
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v8
    :try_end_1b
    .catchall {:try_start_1b .. :try_end_1b} :catchall_a

    if-nez v8, :cond_17

    goto :goto_e

    .line 686
    :cond_17
    if-eqz v15, :cond_18

    :try_start_1c
    invoke-virtual {v15}, Ljava/lang/String;->isEmpty()Z

    move-result v6
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_5

    if-nez v6, :cond_18

    move-object v6, v15

    goto :goto_e

    .line 752
    :catchall_5
    move-exception v0

    goto :goto_b

    .line 686
    :cond_18
    :try_start_1d
    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_a

    .line 687
    :goto_e
    if-nez v15, :cond_1a

    :try_start_1e
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_1a

    .line 688
    const-string v8, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v6}, [Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v13, v8, v9}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v8
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_5

    .line 689
    if-eqz v8, :cond_1a

    .line 691
    :try_start_1f
    invoke-interface {v8}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v9

    if-eqz v9, :cond_19

    iget-object v9, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/4 v12, 0x0

    invoke-interface {v8, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_19

    .line 692
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ":"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v3

    invoke-virtual {v3}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_6

    move-object v6, v2

    .line 695
    :cond_19
    :try_start_20
    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 696
    goto :goto_f

    .line 695
    :catchall_6
    move-exception v0

    invoke-interface {v8}, Landroid/database/Cursor;->close()V

    .line 696
    throw v0
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_5

    .line 700
    :cond_1a
    :goto_f
    :try_start_21
    new-instance v2, Landroid/content/ContentValues;

    invoke-direct {v2}, Landroid/content/ContentValues;-><init>()V

    .line 701
    const-string v3, "id"

    invoke-virtual {v2, v3, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 702
    const-string v3, "name"

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-virtual {v2, v3, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 703
    const-string v3, "episode"

    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    invoke-virtual {v2, v3, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 704
    const-string v3, "progressInMillis"

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v2, v3, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 705
    const-string v3, "durationInMillis"

    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    const-wide/16 v24, 0x0

    cmp-long v12, v8, v24

    if-lez v12, :cond_1b

    goto :goto_10

    :cond_1b
    move-wide/from16 v8, v18

    :goto_10
    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v2, v3, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 706
    const-string v3, "createdAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v8

    invoke-static {v8, v9}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v2, v3, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 707
    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    move-object v3, v11

    iget-wide v11, v7, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v8, v9, v11, v12}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v8

    .line 708
    const-wide/16 v24, 0x0

    cmp-long v11, v8, v24

    if-lez v11, :cond_1c

    :goto_11
    move-wide/from16 v27, v8

    goto :goto_12

    :cond_1c
    iget-object v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v8, v8, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    invoke-static {v8}, Lcom/supertws/dubokutv/FamilyClock;->now(Landroid/content/Context;)J

    move-result-wide v8

    goto :goto_11

    .line 709
    :goto_12
    const-string v8, "modifiedAt"

    invoke-static/range {v27 .. v28}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v2, v8, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 710
    const-string v8, "videoPageUrl"

    invoke-virtual {v2, v8, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 711
    const-string v8, "detailPageUrl"

    invoke-virtual {v2, v8, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 712
    const-string v8, "posterUrl"

    invoke-virtual {v2, v8, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 713
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v0
    :try_end_21
    .catchall {:try_start_21 .. :try_end_21} :catchall_a

    if-nez v0, :cond_1f

    .line 752
    if-eqz v13, :cond_1d

    .line 753
    :try_start_22
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_22
    .catch Ljava/lang/Exception; {:try_start_22 .. :try_end_22} :catch_1
    .catchall {:try_start_22 .. :try_end_22} :catchall_10

    goto :goto_13

    :catch_1
    move-exception v0

    :cond_1d
    :goto_13
    :try_start_23
    monitor-exit v21
    :try_end_23
    .catchall {:try_start_23 .. :try_end_23} :catchall_10

    .line 776
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_1e

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 777
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 713
    :cond_1e
    return-void

    .line 714
    :cond_1f
    :try_start_24
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_24
    .catchall {:try_start_24 .. :try_end_24} :catchall_a

    .line 716
    if-eqz v10, :cond_20

    .line 717
    :try_start_25
    const-string v0, "DELETE FROM records WHERE id = ? AND name = ?"

    const/4 v8, 0x2

    new-array v9, v8, [Ljava/lang/Object;

    const/16 v26, 0x0

    aput-object v6, v9, v26

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    const/16 v20, 0x1

    aput-object v6, v9, v20

    invoke-virtual {v13, v0, v9}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;[Ljava/lang/Object;)V

    goto :goto_14

    .line 726
    :catchall_7
    move-exception v0

    move-object v6, v13

    goto/16 :goto_1b

    .line 716
    :cond_20
    const/16 v20, 0x1

    const/16 v26, 0x0

    .line 719
    :goto_14
    if-nez v15, :cond_21

    move-object v6, v13

    const/4 v10, 0x0

    goto :goto_15

    :cond_21
    const-string v9, "records"

    const-string v11, "id = ?"

    filled-new-array {v15}, [Ljava/lang/String;

    move-result-object v12
    :try_end_25
    .catchall {:try_start_25 .. :try_end_25} :catchall_7

    const/4 v0, 0x2

    move-object v8, v13

    move-object v10, v2

    move-object v6, v13

    move v13, v0

    :try_start_26
    invoke-virtual/range {v8 .. v13}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v10

    .line 721
    :goto_15
    if-nez v10, :cond_23

    const-string v0, "records"

    const/4 v8, 0x2

    const/4 v9, 0x0

    invoke-virtual {v6, v0, v9, v2, v8}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v10

    cmp-long v0, v10, v24

    if-ltz v0, :cond_22

    goto :goto_16

    .line 722
    :cond_22
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v2, "Record write failed"

    invoke-direct {v0, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 721
    :cond_23
    const/4 v9, 0x0

    .line 724
    :goto_16
    invoke-virtual {v6}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_26
    .catchall {:try_start_26 .. :try_end_26} :catchall_8

    .line 726
    :try_start_27
    invoke-virtual {v6}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :try_end_27
    .catchall {:try_start_27 .. :try_end_27} :catchall_9

    .line 727
    nop

    .line 732
    :try_start_28
    invoke-virtual {v6}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_28
    .catch Ljava/lang/Exception; {:try_start_28 .. :try_end_28} :catch_2
    .catchall {:try_start_28 .. :try_end_28} :catchall_9

    .line 733
    nop

    .line 734
    move-object v6, v9

    goto :goto_17

    :catch_2
    move-exception v0

    .line 735
    :goto_17
    :try_start_29
    const-string v0, "applied"

    .line 736
    nop

    .line 739
    nop

    .line 740
    if-eqz v15, :cond_25

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    if-eqz v2, :cond_25

    invoke-virtual {v2, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_25

    .line 741
    iget-wide v8, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$durationInMillis:J

    cmp-long v2, v8, v24

    if-lez v2, :cond_24

    move-wide/from16 v18, v8

    .line 742
    :cond_24
    cmp-long v2, v18, v24

    if-lez v2, :cond_25

    .line 743
    const-wide/16 v8, 0x64

    mul-long v16, v16, v8

    div-long v10, v16, v18

    long-to-int v2, v10

    .line 744
    iget-wide v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    mul-long v10, v10, v8

    div-long v10, v10, v18
    :try_end_29
    .catchall {:try_start_29 .. :try_end_29} :catchall_9

    long-to-int v8, v10

    .line 745
    if-ne v2, v8, :cond_25

    .line 746
    move-object v2, v0

    move-object v9, v4

    move-object v12, v5

    move-object v5, v6

    move-object v13, v7

    move-wide/from16 v6, v27

    const/4 v14, 0x0

    goto :goto_18

    .line 752
    :cond_25
    move-object v2, v0

    move-object v9, v4

    move-object v12, v5

    move-object v5, v6

    move-object v13, v7

    move-wide/from16 v6, v27

    const/4 v14, 0x1

    :goto_18
    if-eqz v5, :cond_26

    .line 753
    :try_start_2a
    invoke-virtual {v5}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_2a
    .catch Ljava/lang/Exception; {:try_start_2a .. :try_end_2a} :catch_3
    .catchall {:try_start_2a .. :try_end_2a} :catchall_10

    goto :goto_19

    :catch_3
    move-exception v0

    .line 756
    :cond_26
    :goto_19
    :try_start_2b
    monitor-exit v21
    :try_end_2b
    .catchall {:try_start_2b .. :try_end_2b} :catchall_10

    .line 758
    :try_start_2c
    const-string v0, "already_current"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_27

    .line 759
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "already_current"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 760
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_2a

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "already_current"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto/16 :goto_1a

    .line 761
    :cond_27
    const-string v0, "applied"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2a

    .line 762
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v6, v7}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;J)V

    .line 763
    sget-object v4, Lcom/supertws/dubokutv/LanSyncManager;->sHandoff:Lcom/supertws/dubokutv/HandoffProgress;

    iget-object v5, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    iget-object v6, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$episode:Ljava/lang/String;

    iget-wide v7, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$progressInMillis:J

    iget-wide v10, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$remoteModifiedAt:J

    invoke-virtual/range {v4 .. v11}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V

    .line 764
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->this$0:Lcom/supertws/dubokutv/LanSyncManager;

    iget-object v0, v0, Lcom/supertws/dubokutv/LanSyncManager;->mContext:Landroid/content/Context;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$name:Ljava/lang/String;

    invoke-static {v0, v2, v12, v13, v3}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    .line 765
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$dedupeKey:Ljava/lang/String;

    const-string v3, "applied"

    invoke-static {v0, v2, v3}, Lcom/supertws/dubokutv/LanSyncManager;->completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 766
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$wireMessageId:Ljava/lang/String;

    if-eqz v0, :cond_28

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$fromDevice:Ljava/lang/String;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->val$senderIp:Ljava/lang/String;

    const-string v4, "applied"

    invoke-static {v2, v0, v3, v4}, Lcom/supertws/dubokutv/LanSyncManager;->sendProgressAck(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 767
    :cond_28
    if-eqz v14, :cond_29

    .line 768
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 770
    :cond_29
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->applyLiveHandoffIfActive()V

    .line 771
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

    invoke-virtual {v2, v14}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, ")"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2c
    .catch Ljava/lang/Exception; {:try_start_2c .. :try_end_2c} :catch_5
    .catchall {:try_start_2c .. :try_end_2c} :catchall_11

    .line 776
    :cond_2a
    :goto_1a
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_2c

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2c

    .line 777
    goto/16 :goto_21

    .line 726
    :catchall_8
    move-exception v0

    :goto_1b
    :try_start_2d
    invoke-virtual {v6}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 727
    throw v0
    :try_end_2d
    .catchall {:try_start_2d .. :try_end_2d} :catchall_9

    .line 752
    :catchall_9
    move-exception v0

    goto :goto_1d

    :catchall_a
    move-exception v0

    move-object v6, v13

    goto :goto_1d

    :catchall_b
    move-exception v0

    move-object/from16 v6, v24

    goto :goto_1d

    :catchall_c
    move-exception v0

    goto :goto_1c

    :catchall_d
    move-exception v0

    move-object/from16 v21, v3

    :goto_1c
    move-object v6, v5

    :goto_1d
    move-object v2, v0

    move-object v4, v6

    goto :goto_1e

    :catchall_e
    move-exception v0

    move-object/from16 v21, v3

    move-object v9, v4

    move-object v2, v0

    :goto_1e
    if-eqz v4, :cond_2b

    .line 753
    :try_start_2e
    invoke-virtual {v4}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_2e
    .catch Ljava/lang/Exception; {:try_start_2e .. :try_end_2e} :catch_4
    .catchall {:try_start_2e .. :try_end_2e} :catchall_10

    goto :goto_1f

    :catch_4
    move-exception v0

    .line 755
    :cond_2b
    :goto_1f
    :try_start_2f
    throw v2

    .line 756
    :catchall_f
    move-exception v0

    move-object/from16 v21, v3

    :goto_20
    monitor-exit v21
    :try_end_2f
    .catchall {:try_start_2f .. :try_end_2f} :catchall_10

    :try_start_30
    throw v0
    :try_end_30
    .catch Ljava/lang/Exception; {:try_start_30 .. :try_end_30} :catch_5
    .catchall {:try_start_30 .. :try_end_30} :catchall_11

    :catchall_10
    move-exception v0

    goto :goto_20

    .line 776
    :catchall_11
    move-exception v0

    goto :goto_22

    .line 773
    :catch_5
    move-exception v0

    .line 774
    :try_start_31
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
    :try_end_31
    .catchall {:try_start_31 .. :try_end_31} :catchall_11

    .line 776
    iget-object v0, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v0, :cond_2c

    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v3, "pending"

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2c

    .line 777
    :goto_21
    sget-object v0, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 780
    :cond_2c
    return-void

    .line 776
    :goto_22
    iget-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    if-eqz v2, :cond_2d

    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    const-string v4, "pending"

    invoke-virtual {v2, v3, v4}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2d

    .line 777
    sget-object v2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    iget-object v3, v1, Lcom/supertws/dubokutv/LanSyncManager$2;->claimKey:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 779
    :cond_2d
    throw v0
.end method
