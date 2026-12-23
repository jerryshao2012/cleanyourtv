.class Lcom/supertws/dubokutv/CloudSyncClient$2;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/CloudSyncClient;->enqueueUpload(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$generation:J

.field final synthetic val$myDrainGeneration:J


# direct methods
.method constructor <init>(JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 239
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    iput-wide p3, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 18

    .line 241
    move-object/from16 v1, p0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v2

    monitor-enter v2

    .line 242
    :try_start_0
    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_31

    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_31

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_10

    .line 243
    :cond_0
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 244
    const/4 v4, 0x0

    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 245
    monitor-exit v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_a

    .line 246
    nop

    .line 249
    :goto_0
    const-wide/16 v5, 0x0

    const/4 v2, 0x1

    :try_start_1
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v9

    cmp-long v0, v7, v9

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-eqz v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_1

    goto/16 :goto_7

    .line 253
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_7

    .line 254
    :try_start_2
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_2

    monitor-exit v7

    goto/16 :goto_7

    .line 255
    :cond_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_3

    const/4 v0, 0x1

    goto :goto_1

    :cond_3
    const/4 v0, 0x0

    .line 256
    :goto_1
    if-eqz v0, :cond_4

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    goto :goto_2

    :cond_4
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 257
    :goto_2
    if-eqz v0, :cond_5

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    goto :goto_3

    :cond_5
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 258
    :goto_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v9

    .line 259
    if-eqz v0, :cond_6

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_7

    :cond_6
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 260
    :cond_7
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v10

    .line 261
    monitor-exit v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_5

    .line 262
    if-nez v8, :cond_8

    goto/16 :goto_7

    .line 263
    :cond_8
    :try_start_3
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()J

    move-result-wide v14

    sub-long/2addr v12, v14

    const-wide/16 v14, 0x7530

    sub-long/2addr v14, v12

    .line 264
    if-nez v9, :cond_e

    cmp-long v0, v14, v5

    if-lez v0, :cond_e

    .line 266
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_7

    .line 267
    :try_start_4
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v16

    cmp-long v0, v12, v16

    if-eqz v0, :cond_9

    monitor-exit v7

    goto/16 :goto_7

    .line 268
    :cond_9
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v0

    .line 269
    if-eqz v0, :cond_b

    .line 270
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v9

    if-eqz v9, :cond_a

    .line 271
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 272
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 274
    :cond_a
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    goto :goto_4

    .line 275
    :cond_b
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v9

    if-nez v9, :cond_c

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v9

    if-nez v9, :cond_c

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 276
    :cond_c
    :goto_4
    monitor-exit v7

    .line 277
    if-nez v0, :cond_d

    .line 278
    nop

    .line 279
    goto/16 :goto_8

    .line 281
    :cond_d
    goto :goto_5

    .line 276
    :catchall_0
    move-exception v0

    monitor-exit v7
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    :try_start_5
    throw v0

    .line 283
    :cond_e
    :goto_5
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v14

    cmp-long v0, v12, v14

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_f

    goto/16 :goto_7

    .line 284
    :cond_f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v0

    .line 285
    iget-object v7, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-static {v7, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v7

    .line 286
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v14

    cmp-long v9, v12, v14

    if-nez v9, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v9

    if-nez v9, :cond_10

    goto/16 :goto_7

    .line 287
    :cond_10
    if-nez v7, :cond_12

    .line 288
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v7, "cloudDirty"

    invoke-interface {v0, v7, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 289
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v7, "cloudAuthRejected"

    invoke-interface {v0, v7, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-nez v0, :cond_1b

    .line 290
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0
    .catchall {:try_start_5 .. :try_end_5} :catchall_7

    .line 291
    :try_start_6
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_11

    monitor-exit v7

    goto/16 :goto_7

    .line 292
    :cond_11
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 293
    monitor-exit v7
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    .line 294
    :try_start_7
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_7

    goto/16 :goto_8

    .line 293
    :catchall_1
    move-exception v0

    :try_start_8
    monitor-exit v7
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    :try_start_9
    throw v0

    .line 298
    :cond_12
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v14

    cmp-long v7, v12, v14

    if-nez v7, :cond_19

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v7

    if-eqz v7, :cond_19

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v7

    invoke-virtual {v7}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v7

    if-nez v7, :cond_13

    goto/16 :goto_6

    .line 304
    :cond_13
    invoke-static {v8, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->put(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_16

    .line 305
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v12

    cmp-long v0, v7, v12

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_14

    goto/16 :goto_7

    .line 306
    :cond_14
    const-string v0, "R2Sync"

    const-string v7, "Cloud upload succeeded"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 307
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1702(I)I

    .line 308
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1402(J)J

    .line 309
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_0
    .catchall {:try_start_9 .. :try_end_9} :catchall_7

    .line 310
    :try_start_a
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v12

    cmp-long v0, v8, v12

    if-nez v0, :cond_15

    .line 311
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v8

    cmp-long v0, v10, v8

    if-nez v0, :cond_15

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$400()Z

    move-result v0

    if-nez v0, :cond_15

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_15

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_15

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_15

    .line 312
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v8, "cloudDirty"

    invoke-interface {v0, v8, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 314
    :cond_15
    monitor-exit v7

    .line 325
    goto/16 :goto_0

    .line 314
    :catchall_2
    move-exception v0

    monitor-exit v7
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    :try_start_b
    throw v0

    .line 316
    :cond_16
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_17

    goto :goto_7

    .line 317
    :cond_17
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v7, "cloudDirty"

    invoke-interface {v0, v7, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 318
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_0
    .catchall {:try_start_b .. :try_end_b} :catchall_7

    .line 319
    :try_start_c
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_18

    monitor-exit v7

    goto :goto_7

    .line 320
    :cond_18
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 321
    monitor-exit v7
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_3

    .line 322
    :try_start_d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    .line 323
    goto :goto_8

    .line 321
    :catchall_3
    move-exception v0

    :try_start_e
    monitor-exit v7
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_3

    :try_start_f
    throw v0

    .line 299
    :cond_19
    :goto_6
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_0
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    .line 300
    :try_start_10
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_1a

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_1a

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 301
    :cond_1a
    monitor-exit v7

    .line 302
    goto :goto_7

    .line 301
    :catchall_4
    move-exception v0

    monitor-exit v7
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_4

    :try_start_11
    throw v0
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_0
    .catchall {:try_start_11 .. :try_end_11} :catchall_7

    .line 261
    :catchall_5
    move-exception v0

    :try_start_12
    monitor-exit v7
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_5

    :try_start_13
    throw v0
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_0
    .catchall {:try_start_13 .. :try_end_13} :catchall_7

    .line 328
    :cond_1b
    :goto_7
    move-wide v14, v5

    :goto_8
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 329
    :try_start_14
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_23

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_1c

    goto/16 :goto_a

    .line 331
    :cond_1c
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_1d

    .line 332
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 333
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 334
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 335
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 336
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 337
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_a

    .line 338
    :cond_1d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_1e

    .line 339
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 340
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_a

    .line 341
    :cond_1e
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_20

    .line 342
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 343
    cmp-long v0, v14, v5

    if-lez v0, :cond_1f

    goto :goto_9

    :cond_1f
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14

    :goto_9
    invoke-static {v14, v15, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_a

    .line 344
    :cond_20
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_22

    .line 345
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 346
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v0

    invoke-static {v14, v15, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_a

    .line 347
    :cond_21
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_a

    .line 349
    :cond_22
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 350
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 351
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 352
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 354
    :cond_23
    :goto_a
    monitor-exit v7

    .line 355
    :goto_b
    goto/16 :goto_d

    .line 354
    :catchall_6
    move-exception v0

    monitor-exit v7
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_6

    throw v0

    .line 328
    :catchall_7
    move-exception v0

    goto/16 :goto_e

    .line 326
    :catch_0
    move-exception v0

    :try_start_15
    const-string v7, "R2Sync"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "Upload deferred: "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v7, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_7

    .line 328
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 329
    :try_start_16
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_2a

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_24

    goto :goto_c

    .line 331
    :cond_24
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_25

    .line 332
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 333
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 334
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 335
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 336
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 337
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_c

    .line 338
    :cond_25
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_26

    .line 339
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 340
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_c

    .line 341
    :cond_26
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_27

    .line 342
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 343
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_c

    .line 344
    :cond_27
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_29

    .line 345
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 346
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_28

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v0

    invoke-static {v5, v6, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_c

    .line 347
    :cond_28
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_c

    .line 349
    :cond_29
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 350
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 351
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 352
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 354
    :cond_2a
    :goto_c
    monitor-exit v7

    goto/16 :goto_b

    .line 356
    :goto_d
    return-void

    .line 354
    :catchall_8
    move-exception v0

    monitor-exit v7
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_8

    throw v0

    .line 328
    :goto_e
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 329
    :try_start_17
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_30

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_30

    .line 331
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v8

    if-eqz v8, :cond_2f

    .line 338
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v8

    invoke-virtual {v8}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v8

    if-eqz v8, :cond_2e

    .line 341
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-nez v8, :cond_2d

    .line 344
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-eqz v8, :cond_2c

    .line 345
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 346
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v2

    invoke-virtual {v2}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v2

    if-eqz v2, :cond_2b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v2

    invoke-static {v5, v6, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_f

    .line 347
    :cond_2b
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_f

    .line 349
    :cond_2c
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 350
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 351
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 352
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    goto :goto_f

    .line 342
    :cond_2d
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 343
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2000(JZ)V

    goto :goto_f

    .line 339
    :cond_2e
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 340
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_f

    .line 332
    :cond_2f
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 333
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 334
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 335
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(Z)Z

    .line 336
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 337
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 354
    :cond_30
    :goto_f
    monitor-exit v7
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_9

    .line 355
    throw v0

    .line 354
    :catchall_9
    move-exception v0

    :try_start_18
    monitor-exit v7
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_9

    throw v0

    .line 242
    :cond_31
    :goto_10
    :try_start_19
    monitor-exit v2

    return-void

    .line 245
    :catchall_a
    move-exception v0

    monitor-exit v2
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_a

    throw v0
.end method
