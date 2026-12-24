.class Lcom/supertws/dubokutv/CloudSyncClient$2;
.super Ljava/lang/Object;
.source "CloudSyncClient.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/supertws/dubokutv/CloudSyncClient;->enqueueUploadForGeneration(Landroid/content/Context;Lcom/supertws/dubokutv/ProgressSnapshot;ZJ)V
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

    .line 270
    iput-wide p1, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    iput-wide p3, p0, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 18

    .line 272
    move-object/from16 v1, p0

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v2

    monitor-enter v2

    .line 273
    :try_start_0
    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_37

    iget-wide v3, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v5

    cmp-long v0, v3, v5

    if-nez v0, :cond_37

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_10

    .line 274
    :cond_0
    const/4 v3, 0x0

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 275
    const/4 v4, 0x0

    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 276
    monitor-exit v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_b

    .line 277
    nop

    .line 280
    :goto_0
    const-wide/16 v5, 0x0

    const/4 v2, 0x1

    :try_start_1
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v9

    cmp-long v0, v7, v9

    if-nez v0, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-eqz v0, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_1

    goto/16 :goto_7

    .line 284
    :cond_1
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 285
    :try_start_2
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_2

    monitor-exit v7

    goto/16 :goto_7

    .line 286
    :cond_2
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_3

    const/4 v0, 0x1

    goto :goto_1

    :cond_3
    const/4 v0, 0x0

    .line 287
    :goto_1
    if-eqz v0, :cond_4

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    goto :goto_2

    :cond_4
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 288
    :goto_2
    if-eqz v0, :cond_5

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    goto :goto_3

    :cond_5
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 289
    :goto_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v9

    .line 290
    if-eqz v0, :cond_6

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_7

    :cond_6
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 291
    :cond_7
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$200()J

    move-result-wide v10

    .line 292
    monitor-exit v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    .line 293
    if-nez v8, :cond_8

    goto/16 :goto_7

    .line 294
    :cond_8
    :try_start_3
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1400()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    .line 295
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v7

    .line 296
    iget-object v12, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-virtual {v7, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_9

    .line 297
    const-string v0, "R2Sync"

    const-string v7, "Discarding stale-family queued cloud snapshot"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 298
    goto/16 :goto_0

    .line 300
    :cond_9
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v12

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1500()J

    move-result-wide v14

    sub-long/2addr v12, v14

    const-wide/16 v14, 0x7530

    sub-long/2addr v14, v12

    .line 301
    if-nez v9, :cond_f

    cmp-long v9, v14, v5

    if-lez v9, :cond_f

    .line 303
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_8

    .line 304
    :try_start_4
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v16

    cmp-long v9, v12, v16

    if-eqz v9, :cond_a

    monitor-exit v7

    goto/16 :goto_7

    .line 305
    :cond_a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v9

    .line 306
    if-eqz v9, :cond_c

    .line 307
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-eqz v12, :cond_b

    .line 308
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    .line 309
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 311
    :cond_b
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    goto :goto_4

    .line 312
    :cond_c
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-nez v12, :cond_d

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v12

    if-nez v12, :cond_d

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 313
    :cond_d
    :goto_4
    monitor-exit v7
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 314
    if-nez v9, :cond_e

    .line 315
    nop

    .line 316
    goto/16 :goto_8

    .line 318
    :cond_e
    nop

    .line 319
    :try_start_5
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v7

    .line 320
    iget-object v9, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-virtual {v7, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_f

    .line 321
    const-string v0, "R2Sync"

    const-string v7, "Discarding stale-family queued cloud snapshot"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0
    .catchall {:try_start_5 .. :try_end_5} :catchall_8

    .line 322
    goto/16 :goto_0

    .line 313
    :catchall_0
    move-exception v0

    :try_start_6
    monitor-exit v7
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    :try_start_7
    throw v0

    .line 325
    :cond_f
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v14

    cmp-long v9, v12, v14

    if-nez v9, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v9

    if-nez v9, :cond_10

    goto/16 :goto_7

    .line 326
    :cond_10
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familySecret()Ljava/lang/String;

    move-result-object v9

    .line 327
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v14

    cmp-long v16, v12, v14

    if-nez v16, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v12

    if-eqz v12, :cond_21

    .line 328
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v7, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_11

    .line 329
    goto/16 :goto_7

    .line 331
    :cond_11
    iget-object v12, v8, Lcom/supertws/dubokutv/ProgressSnapshot;->familyId:Ljava/lang/String;

    invoke-static {v12, v9}, Lcom/supertws/dubokutv/CloudSyncClient;->registerFamily(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v12

    .line 332
    iget-wide v13, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v15

    cmp-long v17, v13, v15

    if-nez v17, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v13

    if-eqz v13, :cond_21

    .line 333
    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->familyId()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_12

    goto/16 :goto_7

    .line 334
    :cond_12
    if-nez v12, :cond_14

    .line 335
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v7, "cloudDirty"

    invoke-interface {v0, v7, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 336
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v7, "cloudAuthRejected"

    invoke-interface {v0, v7, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-nez v0, :cond_21

    .line 337
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_8

    .line 338
    :try_start_8
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_13

    monitor-exit v7

    goto/16 :goto_7

    .line 339
    :cond_13
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 340
    monitor-exit v7
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    .line 341
    :try_start_9
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_0
    .catchall {:try_start_9 .. :try_end_9} :catchall_8

    goto/16 :goto_8

    .line 340
    :catchall_1
    move-exception v0

    :try_start_a
    monitor-exit v7
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    :try_start_b
    throw v0

    .line 345
    :cond_14
    iget-wide v12, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v14

    cmp-long v0, v12, v14

    if-nez v0, :cond_1f

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-eqz v0, :cond_1f

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_15

    goto/16 :goto_6

    .line 351
    :cond_15
    invoke-static {v8, v9}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1700(Lcom/supertws/dubokutv/ProgressSnapshot;Ljava/lang/String;)I

    move-result v0

    .line 352
    const/16 v7, 0xcc

    if-ne v0, v7, :cond_18

    .line 353
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v12

    cmp-long v0, v7, v12

    if-nez v0, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_16

    goto/16 :goto_7

    .line 354
    :cond_16
    const-string v0, "R2Sync"

    const-string v7, "Cloud upload succeeded"

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 355
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(I)I

    .line 356
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1502(J)J

    .line 357
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_0
    .catchall {:try_start_b .. :try_end_b} :catchall_8

    .line 358
    :try_start_c
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v12

    cmp-long v0, v8, v12

    if-nez v0, :cond_17

    .line 359
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$200()J

    move-result-wide v8

    cmp-long v0, v10, v8

    if-nez v0, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()Z

    move-result v0

    if-nez v0, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_17

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_17

    .line 360
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v8, "cloudDirty"

    invoke-interface {v0, v8, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 362
    :cond_17
    monitor-exit v7

    goto/16 :goto_5

    :catchall_2
    move-exception v0

    monitor-exit v7
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_2

    :try_start_d
    throw v0

    .line 363
    :cond_18
    invoke-static {v0}, Lcom/supertws/dubokutv/CloudSyncClient;->isPermanentUploadRejection(I)Z

    move-result v7

    if-eqz v7, :cond_1c

    .line 364
    iget-wide v7, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v12

    cmp-long v9, v7, v12

    if-nez v9, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v7

    if-nez v7, :cond_19

    goto/16 :goto_7

    .line 365
    :cond_19
    const-string v7, "R2Sync"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "Cloud upload permanently rejected HTTP "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v8, "; dropping snapshot"

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v7, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 366
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1802(I)I

    .line 367
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_8

    .line 368
    :try_start_e
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v12

    cmp-long v0, v8, v12

    if-eqz v0, :cond_1a

    monitor-exit v7

    goto/16 :goto_7

    .line 369
    :cond_1a
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 370
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$200()J

    move-result-wide v8

    cmp-long v0, v10, v8

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$500()Z

    move-result v0

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_1b

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_1b

    .line 371
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v8, "cloudDirty"

    invoke-interface {v0, v8, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 373
    :cond_1b
    monitor-exit v7

    .line 384
    :goto_5
    goto/16 :goto_0

    .line 373
    :catchall_3
    move-exception v0

    monitor-exit v7
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_3

    :try_start_f
    throw v0

    .line 375
    :cond_1c
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_21

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_1d

    goto :goto_7

    .line 376
    :cond_1d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->dirtyPrefs()Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v7, "cloudDirty"

    invoke-interface {v0, v7, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 377
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_0
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    .line 378
    :try_start_10
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-eqz v0, :cond_1e

    monitor-exit v7

    goto :goto_7

    .line 379
    :cond_1e
    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 380
    monitor-exit v7
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_4

    .line 381
    :try_start_11
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_0
    .catchall {:try_start_11 .. :try_end_11} :catchall_8

    .line 382
    goto :goto_8

    .line 380
    :catchall_4
    move-exception v0

    :try_start_12
    monitor-exit v7
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_4

    :try_start_13
    throw v0

    .line 346
    :cond_1f
    :goto_6
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_0
    .catchall {:try_start_13 .. :try_end_13} :catchall_8

    .line 347
    :try_start_14
    iget-wide v9, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v11

    cmp-long v0, v9, v11

    if-nez v0, :cond_20

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-nez v0, :cond_20

    invoke-static {v8}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 348
    :cond_20
    monitor-exit v7

    .line 349
    goto :goto_7

    .line 348
    :catchall_5
    move-exception v0

    monitor-exit v7
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_5

    :try_start_15
    throw v0
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_0
    .catchall {:try_start_15 .. :try_end_15} :catchall_8

    .line 292
    :catchall_6
    move-exception v0

    :try_start_16
    monitor-exit v7
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_6

    :try_start_17
    throw v0
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_17 .. :try_end_17} :catch_0
    .catchall {:try_start_17 .. :try_end_17} :catchall_8

    .line 387
    :cond_21
    :goto_7
    move-wide v14, v5

    :goto_8
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 388
    :try_start_18
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_29

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_22

    goto/16 :goto_a

    .line 390
    :cond_22
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_23

    .line 391
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 392
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 393
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 394
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 395
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 396
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_a

    .line 397
    :cond_23
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_24

    .line 398
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 399
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_a

    .line 400
    :cond_24
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_26

    .line 401
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 402
    cmp-long v0, v14, v5

    if-lez v0, :cond_25

    goto :goto_9

    :cond_25
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v14

    :goto_9
    invoke-static {v14, v15, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_a

    .line 403
    :cond_26
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_28

    .line 404
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 405
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_27

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v0

    invoke-static {v14, v15, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_a

    .line 406
    :cond_27
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_a

    .line 408
    :cond_28
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 409
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 410
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 411
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 413
    :cond_29
    :goto_a
    monitor-exit v7

    .line 414
    :goto_b
    goto/16 :goto_d

    .line 413
    :catchall_7
    move-exception v0

    monitor-exit v7
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_7

    throw v0

    .line 387
    :catchall_8
    move-exception v0

    goto/16 :goto_e

    .line 385
    :catch_0
    move-exception v0

    :try_start_19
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
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_8

    .line 387
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 388
    :try_start_1a
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-nez v0, :cond_30

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v0, v8, v10

    if-eqz v0, :cond_2a

    goto :goto_c

    .line 390
    :cond_2a
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v0

    if-nez v0, :cond_2b

    .line 391
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 392
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 393
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 394
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 395
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 396
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    goto :goto_c

    .line 397
    :cond_2b
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-nez v0, :cond_2c

    .line 398
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 399
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_c

    .line 400
    :cond_2c
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_2d

    .line 401
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 402
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_c

    .line 403
    :cond_2d
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v0

    if-eqz v0, :cond_2f

    .line 404
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 405
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v0

    if-eqz v0, :cond_2e

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v0

    invoke-static {v5, v6, v0}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_c

    .line 406
    :cond_2e
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_c

    .line 408
    :cond_2f
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 409
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 410
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 411
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    .line 413
    :cond_30
    :goto_c
    monitor-exit v7

    goto/16 :goto_b

    .line 415
    :goto_d
    return-void

    .line 413
    :catchall_9
    move-exception v0

    monitor-exit v7
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_9

    throw v0

    .line 387
    :goto_e
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$000()Ljava/lang/Object;

    move-result-object v7

    monitor-enter v7

    .line 388
    :try_start_1b
    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$generation:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$100()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_36

    iget-wide v8, v1, Lcom/supertws/dubokutv/CloudSyncClient$2;->val$myDrainGeneration:J

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$600()J

    move-result-wide v10

    cmp-long v12, v8, v10

    if-nez v12, :cond_36

    .line 390
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$700()Z

    move-result v8

    if-eqz v8, :cond_35

    .line 397
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v8

    invoke-virtual {v8}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v8

    if-eqz v8, :cond_34

    .line 400
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1100()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-nez v8, :cond_33

    .line 403
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1200()Lcom/supertws/dubokutv/ProgressSnapshot;

    move-result-object v8

    if-eqz v8, :cond_32

    .line 404
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 405
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1000()Lcom/supertws/dubokutv/CloudSyncGate;

    move-result-object v2

    invoke-virtual {v2}, Lcom/supertws/dubokutv/CloudSyncGate;->mayUpload()Z

    move-result v2

    if-eqz v2, :cond_31

    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1300()Z

    move-result v2

    invoke-static {v5, v6, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->pendingDrainDelay(JZ)J

    move-result-wide v2

    invoke-static {v2, v3, v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_f

    .line 406
    :cond_31
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_f

    .line 408
    :cond_32
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 409
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 410
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 411
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$902(Z)Z

    goto :goto_f

    .line 401
    :cond_33
    invoke-static {v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 402
    invoke-static {}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1600()J

    move-result-wide v3

    invoke-static {v3, v4, v2}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2100(JZ)V

    goto :goto_f

    .line 398
    :cond_34
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 399
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    goto :goto_f

    .line 391
    :cond_35
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1202(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 392
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1102(Lcom/supertws/dubokutv/ProgressSnapshot;)Lcom/supertws/dubokutv/ProgressSnapshot;

    .line 393
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1302(Z)Z

    .line 394
    invoke-static {v4}, Lcom/supertws/dubokutv/CloudSyncClient;->access$1902(Z)Z

    .line 395
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$2002(Ljava/lang/Runnable;)Ljava/lang/Runnable;

    .line 396
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSyncClient;->access$802(Ljava/util/concurrent/ScheduledFuture;)Ljava/util/concurrent/ScheduledFuture;

    .line 413
    :cond_36
    :goto_f
    monitor-exit v7
    :try_end_1b
    .catchall {:try_start_1b .. :try_end_1b} :catchall_a

    .line 414
    throw v0

    .line 413
    :catchall_a
    move-exception v0

    :try_start_1c
    monitor-exit v7
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_a

    throw v0

    .line 273
    :cond_37
    :goto_10
    :try_start_1d
    monitor-exit v2

    return-void

    .line 276
    :catchall_b
    move-exception v0

    monitor-exit v2
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_b

    throw v0
.end method
