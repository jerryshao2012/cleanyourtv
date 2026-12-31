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

    .line 702
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 22

    .line 704
    move-object/from16 v1, p0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->beginRead()J

    move-result-wide v2

    .line 705
    nop

    .line 706
    nop

    .line 707
    new-instance v4, Ljava/util/LinkedHashSet;

    invoke-direct {v4}, Ljava/util/LinkedHashSet;-><init>()V

    .line 709
    const/4 v9, 0x1

    const/4 v10, 0x0

    const/4 v11, 0x0

    :try_start_0
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v14

    cmp-long v0, v12, v14

    if-nez v0, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_f

    .line 710
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v12

    monitor-enter v12
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    :try_start_1
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    monitor-exit v12
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 711
    :try_start_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 712
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v12

    .line 713
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v13

    .line 714
    iget-wide v14, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v16

    cmp-long v18, v14, v16

    if-nez v18, :cond_15

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v14

    if-eqz v14, :cond_15

    .line 715
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-nez v14, :cond_1

    goto/16 :goto_d

    .line 716
    :cond_1
    invoke-static {v12, v13}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v14

    .line 717
    nop

    .line 718
    nop

    .line 719
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v15

    .line 720
    if-eqz v14, :cond_7

    invoke-interface {v15}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v16

    const/4 v0, 0x0

    const/16 v17, 0x0

    :goto_0
    invoke-interface/range {v16 .. v16}, Ljava/util/Iterator;->hasNext()Z

    move-result v18

    if-eqz v18, :cond_6

    invoke-interface/range {v16 .. v16}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v18

    move-object/from16 v5, v18

    check-cast v5, Ljava/lang/String;

    .line 721
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v19

    cmp-long v8, v6, v19

    if-nez v8, :cond_4

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v6
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    if-nez v6, :cond_2

    goto :goto_3

    .line 722
    :cond_2
    add-int/lit8 v6, v0, 0x1

    .line 724
    :try_start_3
    invoke-static {v12, v5, v13}, Lcom/supertws/dubokutv/CloudSyncClient;->get(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    .line 725
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v19

    cmp-long v21, v7, v19

    if-nez v21, :cond_3

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v7

    if-eqz v7, :cond_3

    const-string v7, "familyId"

    .line 726
    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v12, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_3

    const-string v7, "deviceId"

    .line 727
    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v5, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_3

    .line 728
    invoke-static {v0}, Lcom/supertws/dubokutv/ProgressSnapshot;->valid(Lorg/json/JSONObject;)Z

    move-result v7

    if-eqz v7, :cond_3

    .line 729
    invoke-static {v0, v5}, Lcom/supertws/dubokutv/LanSyncManager;->mergeCloudSnapshot(Lorg/json/JSONObject;Ljava/lang/String;)Z

    move-result v0

    or-int v0, v17, v0

    move/from16 v17, v0

    goto :goto_1

    .line 730
    :cond_3
    invoke-interface {v4, v5}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_2
    .catchall {:try_start_3 .. :try_end_3} :catchall_6

    .line 732
    :goto_1
    goto :goto_2

    :catch_0
    move-exception v0

    :try_start_4
    invoke-interface {v4, v5}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    const-string v5, "R2Sync"

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "Peer read failed: "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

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
    :try_end_4
    .catch Ljava/lang/RuntimeException; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    goto :goto_1

    .line 733
    :goto_2
    move v0, v6

    goto/16 :goto_0

    .line 740
    :cond_4
    :goto_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_5
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_5

    goto :goto_4

    .line 743
    :cond_5
    nop

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 780
    :goto_4
    monitor-exit v5

    .line 721
    return-void

    .line 780
    :catchall_0
    move-exception v0

    monitor-exit v5
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    throw v0

    .line 720
    :cond_6
    move/from16 v5, v17

    goto :goto_5

    :cond_7
    const/4 v0, 0x0

    const/4 v5, 0x0

    .line 734
    :goto_5
    :try_start_6
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v8, v6, v12

    if-nez v8, :cond_13

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v6
    :try_end_6
    .catch Ljava/lang/RuntimeException; {:try_start_6 .. :try_end_6} :catch_2
    .catchall {:try_start_6 .. :try_end_6} :catchall_6

    if-nez v6, :cond_8

    goto/16 :goto_b

    .line 735
    :cond_8
    nop

    .line 736
    :try_start_7
    const-string v6, "R2Sync"

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "Cloud read result peers="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-interface {v15}, Ljava/util/Set;->size()I

    move-result v8

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, " attempted="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v7, " failed="

    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-interface {v4}, Ljava/util/Set;->size()I

    move-result v7

    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v7, " merged="

    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " success="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    if-eqz v14, :cond_9

    invoke-interface {v4}, Ljava/util/Set;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_9

    const/4 v5, 0x1

    goto :goto_6

    :cond_9
    const/4 v5, 0x0

    :goto_6
    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v6, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_7
    .catch Ljava/lang/RuntimeException; {:try_start_7 .. :try_end_7} :catch_1
    .catchall {:try_start_7 .. :try_end_7} :catchall_8

    .line 740
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_8
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_a

    goto/16 :goto_a

    .line 743
    :cond_a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_b

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto/16 :goto_a

    .line 748
    :cond_b
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v14}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 749
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3302(J)J

    .line 750
    if-eqz v14, :cond_f

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_f

    .line 751
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 752
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 753
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3402(I)I

    .line 754
    invoke-interface {v4}, Ljava/util/Set;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 755
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_c

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-interface {v0, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 756
    :cond_c
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 757
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(I)I

    goto :goto_7

    .line 759
    :cond_d
    iget-wide v2, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {v4, v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3000(Ljava/util/Set;J)V

    .line 761
    :goto_7
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 762
    const-wide/16 v2, 0x0

    invoke-static {v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 763
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 764
    invoke-static {v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 765
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$908()J

    .line 766
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-interface {v0, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 767
    :cond_e
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 768
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2502(Z)Z

    .line 769
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 770
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "cloudDirty"

    invoke-interface {v0, v2, v11}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_12

    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_a

    .line 772
    :cond_f
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 773
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 774
    const/4 v4, 0x4

    new-array v0, v4, [J

    fill-array-data v0, :array_0

    .line 775
    if-nez v14, :cond_11

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v4

    invoke-virtual {v4, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_10

    goto :goto_8

    :cond_10
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3408()I

    move-result v2

    const/4 v3, 0x3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v7, v0, v2

    goto :goto_9

    :cond_11
    :goto_8
    const-wide/16 v7, 0x0

    .line 776
    :goto_9
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v0, v1, v7, v8, v2}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 777
    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 780
    :cond_12
    :goto_a
    monitor-exit v5

    goto/16 :goto_16

    :catchall_1
    move-exception v0

    monitor-exit v5
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    throw v0

    .line 737
    :catch_1
    move-exception v0

    goto/16 :goto_11

    .line 740
    :cond_13
    :goto_b
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_9
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_14

    goto :goto_c

    .line 743
    :cond_14
    nop

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 780
    :goto_c
    monitor-exit v5

    .line 734
    return-void

    .line 780
    :catchall_2
    move-exception v0

    monitor-exit v5
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    throw v0

    .line 715
    :cond_15
    :goto_d
    nop

    .line 740
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_a
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_16

    goto :goto_e

    .line 743
    :cond_16
    nop

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 780
    :goto_e
    monitor-exit v5

    .line 715
    return-void

    .line 780
    :catchall_3
    move-exception v0

    monitor-exit v5
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    throw v0

    .line 710
    :catchall_4
    move-exception v0

    :try_start_b
    monitor-exit v12
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    :try_start_c
    throw v0
    :try_end_c
    .catch Ljava/lang/RuntimeException; {:try_start_c .. :try_end_c} :catch_2
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 740
    :cond_17
    :goto_f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_d
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_18

    goto :goto_10

    .line 743
    :cond_18
    nop

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 780
    :goto_10
    monitor-exit v5

    .line 709
    return-void

    .line 780
    :catchall_5
    move-exception v0

    monitor-exit v5
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    throw v0

    .line 740
    :catchall_6
    move-exception v0

    const/4 v14, 0x0

    goto/16 :goto_17

    .line 737
    :catch_2
    move-exception v0

    const/4 v14, 0x0

    .line 738
    :goto_11
    :try_start_e
    const-string v5, "R2Sync"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "Cloud read deferred: "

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
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_8

    .line 740
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_f
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v0, v6, v12

    if-eqz v0, :cond_19

    goto/16 :goto_15

    .line 743
    :cond_19
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v0

    if-nez v0, :cond_1a

    .line 744
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto/16 :goto_15

    .line 748
    :cond_1a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0, v2, v3, v14}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 749
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3302(J)J

    .line 750
    if-eqz v14, :cond_1e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_1e

    .line 751
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 752
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 753
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3402(I)I

    .line 754
    invoke-interface {v4}, Ljava/util/Set;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1c

    .line 755
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-interface {v0, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 756
    :cond_1b
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 757
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(I)I

    goto :goto_12

    .line 759
    :cond_1c
    iget-wide v2, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {v4, v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3000(Ljava/util/Set;J)V

    .line 761
    :goto_12
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 762
    const-wide/16 v2, 0x0

    invoke-static {v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 763
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 764
    invoke-static {v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 765
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$908()J

    .line 766
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    if-eqz v0, :cond_1d

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-interface {v0, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 767
    :cond_1d
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 768
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2502(Z)Z

    .line 769
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 770
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "cloudDirty"

    invoke-interface {v0, v2, v11}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_21

    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_15

    .line 772
    :cond_1e
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 773
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 774
    const/4 v4, 0x4

    new-array v0, v4, [J

    fill-array-data v0, :array_1

    .line 775
    if-nez v14, :cond_20

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v4

    invoke-virtual {v4, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_1f

    goto :goto_13

    :cond_1f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3408()I

    move-result v2

    const/4 v3, 0x3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v7, v0, v2

    goto :goto_14

    :cond_20
    :goto_13
    const-wide/16 v7, 0x0

    .line 776
    :goto_14
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v0

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v0, v1, v7, v8, v2}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 777
    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 780
    :cond_21
    :goto_15
    monitor-exit v5

    .line 781
    :goto_16
    nop

    .line 782
    return-void

    .line 780
    :catchall_7
    move-exception v0

    monitor-exit v5
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    throw v0

    .line 740
    :catchall_8
    move-exception v0

    :goto_17
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v5

    monitor-enter v5

    .line 741
    :try_start_10
    iget-wide v6, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v12

    cmp-long v8, v6, v12

    if-nez v8, :cond_29

    .line 743
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v6

    if-eqz v6, :cond_28

    .line 748
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v6

    invoke-virtual {v6, v2, v3, v14}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 749
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3302(J)J

    .line 750
    if-eqz v14, :cond_25

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v6

    invoke-virtual {v6}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v6

    if-eqz v6, :cond_25

    .line 751
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 752
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 753
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3402(I)I

    .line 754
    invoke-interface {v4}, Ljava/util/Set;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_23

    .line 755
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    if-eqz v2, :cond_22

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2800()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    invoke-interface {v2, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 756
    :cond_22
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 757
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(I)I

    goto :goto_18

    .line 759
    :cond_23
    iget-wide v2, v1, Lcom/supertws/dubokutv/CloudSyncClient$3;->val$requestGeneration:J

    invoke-static {v4, v2, v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3000(Ljava/util/Set;J)V

    .line 761
    :goto_18
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 762
    const-wide/16 v6, 0x0

    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(J)J

    .line 763
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 764
    invoke-static {v6, v7}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1602(J)J

    .line 765
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$908()J

    .line 766
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    if-eqz v2, :cond_24

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    invoke-interface {v2, v11}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 767
    :cond_24
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 768
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2502(Z)Z

    .line 769
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2602(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 770
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v2

    const-string v3, "cloudDirty"

    invoke-interface {v2, v3, v11}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-eqz v2, :cond_29

    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V

    goto :goto_1b

    .line 750
    :cond_25
    const-wide/16 v6, 0x0

    .line 772
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 773
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 774
    const/4 v4, 0x4

    new-array v4, v4, [J

    fill-array-data v4, :array_2

    .line 775
    if-nez v14, :cond_27

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v8

    invoke-virtual {v8, v2, v3}, Lcom/supertws/dubokutv/CloudSyncGate;->isCurrent(J)Z

    move-result v2

    if-nez v2, :cond_26

    goto :goto_19

    :cond_26
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3408()I

    move-result v2

    const/4 v3, 0x3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    aget-wide v7, v4, v2

    goto :goto_1a

    :cond_27
    :goto_19
    move-wide v7, v6

    .line 776
    :goto_1a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3500()Ljava/util/concurrent/ScheduledExecutorService;

    move-result-object v2

    sget-object v3, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v2, v1, v7, v8, v3}, Ljava/util/concurrent/ScheduledExecutorService;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object v2

    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 777
    invoke-static {v9}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    goto :goto_1b

    .line 744
    :cond_28
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v4

    invoke-virtual {v4, v2, v3, v9}, Lcom/supertws/dubokutv/CloudSyncGate;->completeRead(JZ)V

    .line 745
    invoke-static {v11}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3202(Z)Z

    .line 746
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3102(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 780
    :cond_29
    :goto_1b
    monitor-exit v5
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_9

    .line 781
    throw v0

    .line 780
    :catchall_9
    move-exception v0

    :try_start_11
    monitor-exit v5
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_9

    throw v0

    nop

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
