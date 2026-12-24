.class Lcom/supertws/dubokutv/CloudSyncClient$1;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$captureContext:Landroid/content/Context;

.field final synthetic val$scheduledGeneration:J


# direct methods
.method constructor <init>(JLandroid/content/Context;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 175
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$scheduledGeneration:J

    iput-object p3, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$captureContext:Landroid/content/Context;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 9

    .line 180
    nop

    :goto_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v0

    monitor-enter v0

    .line 181
    :try_start_0
    iget-wide v1, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$scheduledGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v3

    cmp-long v5, v1, v3

    if-eqz v5, :cond_0

    monitor-exit v0

    return-void

    .line 182
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$200()J

    move-result-wide v1

    .line 183
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()Z

    move-result v3

    .line 184
    const/4 v4, 0x0

    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$302(Z)Z

    .line 185
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 186
    iget-object v0, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$captureContext:Landroid/content/Context;

    iget-wide v5, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$scheduledGeneration:J

    invoke-static {v0, v3, v5, v6}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400(Landroid/content/Context;ZJ)V

    .line 187
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3

    .line 188
    :try_start_1
    iget-wide v5, p0, Lcom/supertws/dubokutv/CloudSyncClient$1;->val$scheduledGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v7

    cmp-long v0, v5, v7

    if-eqz v0, :cond_1

    monitor-exit v3

    return-void

    .line 189
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$200()J

    move-result-wide v5

    cmp-long v0, v5, v1

    if-nez v0, :cond_2

    .line 190
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$502(Z)Z

    .line 191
    monitor-exit v3

    return-void

    .line 193
    :cond_2
    monitor-exit v3

    .line 194
    goto :goto_0

    .line 193
    :catchall_0
    move-exception v0

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0

    .line 185
    :catchall_1
    move-exception v1

    :try_start_2
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    throw v1
.end method
