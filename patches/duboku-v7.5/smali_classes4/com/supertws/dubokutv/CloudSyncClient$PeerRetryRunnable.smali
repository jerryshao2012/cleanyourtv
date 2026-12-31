.class final Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/supertws/dubokutv/CloudSyncClient;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "PeerRetryRunnable"
.end annotation


# instance fields
.field private final peersToRetry:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private final requestGeneration:J


# direct methods
.method constructor <init>(Ljava/util/Set;J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;J)V"
        }
    .end annotation

    .line 641
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 642
    iput-object p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->peersToRetry:Ljava/util/Set;

    .line 643
    iput-wide p2, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    .line 644
    return-void
.end method


# virtual methods
.method public run()V
    .locals 14

    .line 647
    new-instance v0, Ljava/util/LinkedHashSet;

    invoke-direct {v0}, Ljava/util/LinkedHashSet;-><init>()V

    .line 648
    nop

    .line 650
    const/4 v1, 0x0

    const/4 v2, 0x0

    :try_start_0
    iget-wide v3, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v5

    cmp-long v7, v3, v5

    if-nez v7, :cond_d

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v3

    if-nez v3, :cond_0

    goto/16 :goto_7

    .line 651
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_5

    :try_start_1
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    .line 652
    :try_start_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v3

    invoke-static {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v3

    .line 653
    invoke-virtual {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->ensure()V

    .line 654
    invoke-virtual {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v4

    .line 655
    invoke-virtual {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v5

    .line 656
    iget-wide v6, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v8

    cmp-long v10, v6, v8

    if-nez v10, :cond_c

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v6

    if-eqz v6, :cond_c

    .line 657
    invoke-virtual {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_1

    goto/16 :goto_6

    .line 658
    :cond_1
    invoke-static {v4, v5}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v6

    .line 659
    invoke-virtual {v3}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v3

    .line 660
    if-nez v6, :cond_3

    .line 661
    iget-object v4, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->peersToRetry:Ljava/util/Set;

    invoke-interface {v4}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :cond_2
    :goto_0
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_8

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-interface {v3, v5}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_2

    invoke-interface {v0, v5}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    goto :goto_0

    .line 663
    :cond_3
    iget-object v6, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->peersToRetry:Ljava/util/Set;

    invoke-interface {v6}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :goto_1
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v7

    if-eqz v7, :cond_8

    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/lang/String;

    .line 664
    iget-wide v8, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_7

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v8

    if-nez v8, :cond_4

    goto :goto_4

    .line 665
    :cond_4
    invoke-interface {v3, v7}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v8
    :try_end_2
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    if-nez v8, :cond_5

    goto :goto_1

    .line 667
    :cond_5
    :try_start_3
    invoke-static {v4, v7, v5}, Lcom/supertws/dubokutv/CloudSyncClient;->get(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    .line 668
    iget-wide v9, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v11

    cmp-long v13, v9, v11

    if-nez v13, :cond_6

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v9

    if-eqz v9, :cond_6

    const-string v9, "familyId"

    .line 669
    invoke-virtual {v8, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v4, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_6

    const-string v9, "deviceId"

    .line 670
    invoke-virtual {v8, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v7, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_6

    .line 671
    invoke-static {v8}, Lcom/supertws/dubokutv/ProgressSnapshot;->valid(Lorg/json/JSONObject;)Z

    move-result v9

    if-eqz v9, :cond_6

    .line 672
    invoke-static {v8, v7}, Lcom/supertws/dubokutv/LanSyncManager;->mergeCloudSnapshot(Lorg/json/JSONObject;Ljava/lang/String;)Z

    goto :goto_2

    .line 674
    :cond_6
    invoke-interface {v0, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catch Ljava/lang/RuntimeException; {:try_start_3 .. :try_end_3} :catch_1
    .catchall {:try_start_3 .. :try_end_3} :catchall_5

    .line 679
    :goto_2
    goto :goto_3

    .line 676
    :catch_0
    move-exception v8

    .line 677
    :try_start_4
    invoke-interface {v0, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 678
    const-string v7, "R2Sync"

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "Deferred peer retry failed: "

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v8}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v9, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-static {v7, v8}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catch Ljava/lang/RuntimeException; {:try_start_4 .. :try_end_4} :catch_1
    .catchall {:try_start_4 .. :try_end_4} :catchall_5

    .line 680
    :goto_3
    goto/16 :goto_1

    .line 686
    :cond_7
    :goto_4
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 687
    :try_start_5
    iget-wide v0, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v4

    cmp-long v2, v0, v4

    .line 695
    monitor-exit v3

    .line 664
    return-void

    .line 695
    :catchall_0
    move-exception v0

    monitor-exit v3
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    throw v0

    .line 686
    :cond_8
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 687
    :try_start_6
    iget-wide v4, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v6

    cmp-long v8, v4, v6

    if-nez v8, :cond_b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v4

    if-nez v4, :cond_9

    goto :goto_5

    .line 689
    :cond_9
    invoke-interface {v0}, Ljava/util/Set;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_a

    .line 690
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 691
    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3002(I)I

    goto :goto_5

    .line 693
    :cond_a
    iget-wide v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3100(Ljava/util/Set;J)V

    .line 695
    :cond_b
    :goto_5
    monitor-exit v3

    goto/16 :goto_9

    :catchall_1
    move-exception v0

    monitor-exit v3
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    throw v0

    .line 657
    :cond_c
    :goto_6
    nop

    .line 686
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 687
    :try_start_7
    iget-wide v0, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v4

    cmp-long v2, v0, v4

    .line 695
    monitor-exit v3

    .line 657
    return-void

    .line 695
    :catchall_2
    move-exception v0

    monitor-exit v3
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    throw v0

    .line 651
    :catchall_3
    move-exception v4

    :try_start_8
    monitor-exit v3
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    :try_start_9
    throw v4
    :try_end_9
    .catch Ljava/lang/RuntimeException; {:try_start_9 .. :try_end_9} :catch_1
    .catchall {:try_start_9 .. :try_end_9} :catchall_5

    .line 686
    :cond_d
    :goto_7
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 687
    :try_start_a
    iget-wide v0, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v4

    cmp-long v2, v0, v4

    .line 695
    monitor-exit v3

    .line 650
    return-void

    .line 695
    :catchall_4
    move-exception v0

    monitor-exit v3
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    throw v0

    .line 686
    :catchall_5
    move-exception v3

    goto :goto_a

    .line 682
    :catch_1
    move-exception v3

    .line 683
    :try_start_b
    iget-object v4, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->peersToRetry:Ljava/util/Set;

    invoke-interface {v0, v4}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 684
    const-string v4, "R2Sync"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "Peer retry deferred: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v4, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    .line 686
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 687
    :try_start_c
    iget-wide v4, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v6

    cmp-long v8, v4, v6

    if-nez v8, :cond_10

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v4

    if-nez v4, :cond_e

    goto :goto_8

    .line 689
    :cond_e
    invoke-interface {v0}, Ljava/util/Set;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_f

    .line 690
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 691
    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3002(I)I

    goto :goto_8

    .line 693
    :cond_f
    iget-wide v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3100(Ljava/util/Set;J)V

    .line 695
    :cond_10
    :goto_8
    monitor-exit v3

    .line 696
    :goto_9
    nop

    .line 697
    return-void

    .line 695
    :catchall_6
    move-exception v0

    monitor-exit v3
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    throw v0

    .line 686
    :goto_a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v4

    monitor-enter v4

    .line 687
    :try_start_d
    iget-wide v5, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v7

    cmp-long v9, v5, v7

    if-nez v9, :cond_12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Z

    move-result v5

    if-eqz v5, :cond_12

    .line 689
    invoke-interface {v0}, Ljava/util/Set;->isEmpty()Z

    move-result v5

    if-eqz v5, :cond_11

    .line 690
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2902(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 691
    invoke-static {v1}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3002(I)I

    goto :goto_b

    .line 693
    :cond_11
    iget-wide v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$PeerRetryRunnable;->requestGeneration:J

    invoke-static {v0, v1, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$3100(Ljava/util/Set;J)V

    .line 695
    :cond_12
    :goto_b
    monitor-exit v4
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    .line 696
    throw v3

    .line 695
    :catchall_7
    move-exception v0

    :try_start_e
    monitor-exit v4
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_7

    throw v0
.end method
