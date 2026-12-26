.class final Lcom/supertws/dubokutv/LanSyncManager$IncomingRejectedHandler;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/util/concurrent/RejectedExecutionHandler;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/supertws/dubokutv/LanSyncManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "IncomingRejectedHandler"
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 88
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public rejectedExecution(Ljava/lang/Runnable;Ljava/util/concurrent/ThreadPoolExecutor;)V
    .locals 4

    .line 90
    invoke-virtual {p2}, Ljava/util/concurrent/ThreadPoolExecutor;->isShutdown()Z

    move-result v0

    const-string v1, "pending"

    if-nez v0, :cond_1

    .line 91
    invoke-virtual {p2}, Ljava/util/concurrent/ThreadPoolExecutor;->getQueue()Ljava/util/concurrent/BlockingQueue;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/concurrent/BlockingQueue;->poll()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Runnable;

    .line 92
    instance-of v2, v0, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;

    if-eqz v2, :cond_0

    .line 93
    move-object v2, v0

    check-cast v2, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;

    iget-object v2, v2, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;->claimKey:Ljava/lang/String;

    .line 94
    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v3, v2, v1}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    sget-object v3, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {v3, v2}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 96
    :cond_0
    if-eqz v0, :cond_1

    .line 97
    invoke-virtual {p2, p1}, Ljava/util/concurrent/ThreadPoolExecutor;->execute(Ljava/lang/Runnable;)V

    .line 98
    return-void

    .line 101
    :cond_1
    instance-of p2, p1, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;

    if-eqz p2, :cond_2

    .line 102
    check-cast p1, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;

    iget-object p1, p1, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;->claimKey:Ljava/lang/String;

    .line 103
    sget-object p2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {p2, p1, v1}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_2

    sget-object p2, Lcom/supertws/dubokutv/LanSyncManager;->sIncomingProgressAt:Ljava/util/concurrent/ConcurrentHashMap;

    invoke-virtual {p2, p1}, Ljava/util/concurrent/ConcurrentHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 105
    :cond_2
    return-void
.end method
