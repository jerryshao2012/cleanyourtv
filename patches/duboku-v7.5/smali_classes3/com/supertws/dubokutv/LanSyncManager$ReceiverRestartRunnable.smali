.class final Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/supertws/dubokutv/LanSyncManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "ReceiverRestartRunnable"
.end annotation


# instance fields
.field private final expectedGeneration:J

.field private final manager:Lcom/supertws/dubokutv/LanSyncManager;


# direct methods
.method constructor <init>(Lcom/supertws/dubokutv/LanSyncManager;J)V
    .locals 0

    .line 132
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 133
    iput-object p1, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    .line 134
    iput-wide p2, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->expectedGeneration:J

    .line 135
    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 138
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v0

    .line 139
    :try_start_0
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    iget-wide v1, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverGeneration:J

    iget-wide v3, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->expectedGeneration:J

    cmp-long v5, v1, v3

    if-nez v5, :cond_2

    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    iget-boolean v1, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRunning:Z

    if-eqz v1, :cond_0

    goto :goto_0

    .line 140
    :cond_0
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    const/4 v2, 0x0

    iput-object v2, v1, Lcom/supertws/dubokutv/LanSyncManager;->mReceiverRestart:Ljava/util/concurrent/ScheduledFuture;

    .line 141
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->isLanSyncEnabled()Z

    move-result v1

    if-nez v1, :cond_1

    monitor-exit v0

    return-void

    .line 142
    :cond_1
    iget-object v1, p0, Lcom/supertws/dubokutv/LanSyncManager$ReceiverRestartRunnable;->manager:Lcom/supertws/dubokutv/LanSyncManager;

    invoke-virtual {v1}, Lcom/supertws/dubokutv/LanSyncManager;->startReceiver()V

    .line 143
    monitor-exit v0

    .line 144
    return-void

    .line 139
    :cond_2
    :goto_0
    monitor-exit v0

    return-void

    .line 143
    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v1
.end method
