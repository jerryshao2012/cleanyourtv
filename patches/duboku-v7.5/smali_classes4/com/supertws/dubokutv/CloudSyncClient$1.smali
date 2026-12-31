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

    .line 249
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 13

    .line 257
    nop

    :goto_0
    const/4 v0, 0x0

    :try_start_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 258
    :try_start_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()Z

    move-result v2

    if-nez v2, :cond_0

    .line 259
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 260
    monitor-exit v1

    return-void

    .line 262
    :cond_0
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v9

    .line 263
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v11

    .line 264
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()Z

    move-result v4

    .line 265
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$502(Z)Z

    .line 266
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()Landroid/content/Context;

    move-result-object v3

    .line 267
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 268
    if-eqz v3, :cond_1

    .line 269
    move-wide v5, v9

    move-wide v7, v11

    :try_start_2
    invoke-static/range {v3 .. v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700(Landroid/content/Context;ZJJ)V

    .line 271
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 272
    :try_start_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$300()J

    move-result-wide v2

    cmp-long v4, v9, v2

    if-nez v4, :cond_2

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()J

    move-result-wide v2

    cmp-long v4, v2, v11

    if-nez v4, :cond_2

    .line 273
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$102(Z)Z

    .line 274
    :cond_2
    monitor-exit v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 275
    :try_start_4
    invoke-static {v9, v10, v11, v12}, Lcom/supertws/dubokutv/CloudSyncClient;->access$800(JJ)V

    .line 276
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 277
    :try_start_5
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()Z

    move-result v2

    if-nez v2, :cond_3

    .line 278
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 279
    monitor-exit v1

    return-void

    .line 281
    :cond_3
    monitor-exit v1

    .line 282
    goto :goto_0

    .line 281
    :catchall_0
    move-exception v2

    monitor-exit v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    :try_start_6
    throw v2
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 274
    :catchall_1
    move-exception v2

    :try_start_7
    monitor-exit v1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    :try_start_8
    throw v2
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 267
    :catchall_2
    move-exception v2

    :try_start_9
    monitor-exit v1
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    :try_start_a
    throw v2
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    .line 283
    :catchall_3
    move-exception v1

    .line 284
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v2

    monitor-enter v2

    .line 285
    :try_start_b
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$202(Z)Z

    .line 286
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->access$102(Z)Z

    .line 287
    monitor-exit v2
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    .line 288
    instance-of v0, v1, Ljava/lang/Error;

    if-nez v0, :cond_4

    .line 289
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

    .line 291
    return-void

    .line 288
    :cond_4
    check-cast v1, Ljava/lang/Error;

    throw v1

    .line 287
    :catchall_4
    move-exception v0

    :try_start_c
    monitor-exit v2
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    throw v0
.end method
