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


# direct methods
.method constructor <init>()V
    .locals 0

    .line 186
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 13

    .line 194
    nop

    :goto_0
    const/4 v0, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 195
    :try_start_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()Z

    move-result v2

    if-nez v2, :cond_0

    .line 196
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 197
    monitor-exit v1

    return-void

    .line 199
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v9

    .line 200
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v11

    .line 201
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()Z

    move-result v4

    .line 202
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$502(Z)Z

    .line 203
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v3

    .line 204
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 205
    if-eqz v3, :cond_1

    .line 206
    move-wide v5, v9

    move-wide v7, v11

    :try_start_2
    invoke-static/range {v3 .. v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700(Landroid/content/Context;ZJJ)V

    .line 208
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 209
    :try_start_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v2

    cmp-long v4, v9, v2

    if-nez v4, :cond_2

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v2

    cmp-long v4, v2, v11

    if-nez v4, :cond_2

    .line 210
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$102(Z)Z

    .line 211
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 212
    monitor-exit v1

    return-void

    .line 214
    :cond_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()Z

    move-result v2

    if-nez v2, :cond_3

    .line 215
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 216
    monitor-exit v1

    return-void

    .line 218
    :cond_3
    monitor-exit v1

    .line 219
    goto :goto_0

    .line 218
    :catchall_0
    move-exception v2

    monitor-exit v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw v2
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 204
    :catchall_1
    move-exception v2

    :try_start_5
    monitor-exit v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    :try_start_6
    throw v2
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 220
    :catchall_2
    move-exception v1

    .line 221
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v2

    monitor-enter v2

    .line 222
    :try_start_7
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 223
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$102(Z)Z

    .line 224
    monitor-exit v2
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    .line 225
    instance-of v0, v1, Ljava/lang/Error;

    if-nez v0, :cond_4

    .line 226
    const-string v0, "R2Sync"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Capture worker failed: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 228
    return-void

    .line 225
    :cond_4
    check-cast v1, Ljava/lang/Error;

    throw v1

    .line 224
    :catchall_3
    move-exception v0

    :try_start_8
    monitor-exit v2
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    throw v0
.end method
