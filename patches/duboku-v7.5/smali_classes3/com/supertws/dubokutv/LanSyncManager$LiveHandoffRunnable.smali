.class final Lcom/supertws/dubokutv/LanSyncManager$LiveHandoffRunnable;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.method constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public run()V
    .registers 1

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->applyLiveHandoffOnMain()V

    return-void
.end method
