.class final Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;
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
    name = "AnnounceRunnable"
.end annotation


# instance fields
.field private final context:Landroid/content/Context;


# direct methods
.method constructor <init>(Landroid/content/Context;)V
    .locals 0

    .line 378
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 379
    iput-object p1, p0, Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;->context:Landroid/content/Context;

    .line 380
    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 383
    iget-object v0, p0, Lcom/supertws/dubokutv/LanSyncManager$AnnounceRunnable;->context:Landroid/content/Context;

    invoke-static {v0}, Lcom/supertws/dubokutv/LanSyncManager;->announceFamilyAndSyncNow(Landroid/content/Context;)V

    .line 384
    return-void
.end method
