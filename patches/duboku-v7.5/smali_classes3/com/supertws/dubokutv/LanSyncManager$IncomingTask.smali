.class abstract Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;
.super Ljava/lang/Object;
.source "LanSyncManager.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/supertws/dubokutv/LanSyncManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x408
    name = "IncomingTask"
.end annotation


# instance fields
.field final claimKey:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .locals 0

    .line 77
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/supertws/dubokutv/LanSyncManager$IncomingTask;->claimKey:Ljava/lang/String;

    return-void
.end method
