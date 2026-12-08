.class final Lcom/supertws/dubokutv/FamilyClock;
.super Ljava/lang/Object;
.source "FamilyClock.java"


# static fields
.field private static final MAX_OFFSET_MS:J = 0x493e0L

.field private static final MAX_RTT_MS:J = 0x1388L

.field private static final MAX_SAMPLE_AGE_MS:J = 0x1499700L

.field private static final PREFS:Ljava/lang/String; = "r2_sync_clock"

.field private static final UNCALIBRATED_MS:J = 0x5265c00L

.field private static sLastElapsed:J

.field private static sLastWall:J


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 14
    const-wide/16 v0, -0x1

    sput-wide v0, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 15
    sput-wide v0, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static accept(Landroid/content/Context;JJZLjava/lang/String;)V
    .locals 23

    .line 68
    move-wide/from16 v0, p1

    move-wide/from16 v2, p3

    move/from16 v4, p5

    move-object/from16 v5, p6

    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v6

    .line 69
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    .line 70
    invoke-static {v6, v7, v8}, Lcom/supertws/dubokutv/FamilyClock;->trusted(Landroid/content/SharedPreferences;J)Z

    move-result v9

    .line 71
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v10

    invoke-virtual {v10}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v10

    .line 72
    const-string v11, "source"

    const-string v12, ""

    invoke-interface {v6, v11, v12}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    .line 73
    invoke-static {v6, v7, v8}, Lcom/supertws/dubokutv/FamilyClock;->uncertainty(Landroid/content/SharedPreferences;J)J

    move-result-wide v14

    .line 74
    move/from16 v16, v9

    const-string v9, "cloud"

    if-eqz v4, :cond_1

    .line 75
    if-eqz v16, :cond_0

    invoke-virtual {v9, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-nez v10, :cond_0

    cmp-long v10, v2, v14

    if-ltz v10, :cond_0

    return-void

    .line 76
    :cond_0
    if-eqz v16, :cond_2

    invoke-virtual {v9, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_2

    cmp-long v10, v2, v14

    if-lez v10, :cond_2

    return-void

    .line 78
    :cond_1
    if-nez v16, :cond_7

    invoke-virtual {v5, v10}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result v10

    if-gez v10, :cond_7

    .line 79
    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v10

    if-nez v10, :cond_2

    invoke-virtual {v13, v5}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result v10

    if-gtz v10, :cond_2

    goto/16 :goto_1

    .line 81
    :cond_2
    invoke-static {v0, v1}, Ljava/lang/Math;->abs(J)J

    move-result-wide v13

    const-string v10, "candidateCount"

    const-wide/32 v17, 0x493e0

    const-string v15, "candidateSource"

    move-wide/from16 v19, v13

    const-string v13, "candidateOffset"

    cmp-long v14, v19, v17

    if-lez v14, :cond_4

    .line 82
    move-wide/from16 v19, v7

    const-wide/high16 v7, -0x8000000000000000L

    invoke-interface {v6, v13, v7, v8}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v21

    .line 83
    invoke-interface {v6, v15, v12}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 86
    const/4 v14, 0x1

    cmp-long v16, v21, v7

    if-eqz v16, :cond_3

    .line 84
    invoke-virtual {v5, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_3

    const-wide v7, 0x7ffffffffffff82fL

    cmp-long v12, v21, v7

    if-gtz v12, :cond_3

    const-wide v7, -0x7ffffffffffff830L    # -9.88E-321

    cmp-long v12, v21, v7

    if-ltz v12, :cond_3

    sub-long v21, v21, v0

    .line 86
    invoke-static/range {v21 .. v22}, Ljava/lang/Math;->abs(J)J

    move-result-wide v7

    const-wide/16 v21, 0x7d0

    cmp-long v12, v7, v21

    if-gtz v12, :cond_3

    .line 87
    const/4 v7, 0x0

    invoke-interface {v6, v10, v7}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v7

    add-int/2addr v14, v7

    goto :goto_0

    :cond_3
    nop

    .line 88
    :goto_0
    const/4 v7, 0x3

    if-ge v14, v7, :cond_5

    .line 89
    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v13, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v15, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 90
    invoke-interface {v0, v10, v14}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 91
    return-void

    .line 81
    :cond_4
    move-wide/from16 v19, v7

    .line 94
    :cond_5
    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v7

    const-string v8, "targetOffset"

    invoke-interface {v7, v8, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v7

    const-string v8, "uncertainty"

    invoke-interface {v7, v8, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 95
    const-string v3, "sampleElapsed"

    move-wide/from16 v7, v19

    invoke-interface {v2, v3, v7, v8}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    const-string v3, "trusted"

    invoke-interface {v2, v3, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 96
    invoke-interface {v2, v11, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v13}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v15}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 97
    invoke-interface {v2, v10}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 98
    if-eqz v4, :cond_6

    invoke-virtual {v9, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_6

    .line 99
    const-string v3, "appliedOffset"

    const-wide/16 v4, 0x0

    invoke-interface {v6, v3, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v4

    sub-long v4, v0, v4

    invoke-static {v4, v5}, Ljava/lang/Math;->abs(J)J

    move-result-wide v4

    cmp-long v6, v4, v17

    if-lez v6, :cond_6

    .line 100
    invoke-interface {v2, v3, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    .line 102
    :cond_6
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 103
    return-void

    .line 79
    :cond_7
    :goto_1
    return-void
.end method

.method static declared-synchronized isTrusted(Landroid/content/Context;)Z
    .locals 3

    const-class v0, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v0

    .line 110
    if-eqz p0, :cond_0

    :try_start_0
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    invoke-static {p0, v1, v2}, Lcom/supertws/dubokutv/FamilyClock;->trusted(Landroid/content/SharedPreferences;J)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    .line 110
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p0

    .line 110
    :cond_0
    const/4 p0, 0x0

    :goto_0
    monitor-exit v0

    return p0
.end method

.method static declared-synchronized now(Landroid/content/Context;)J
    .locals 21

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 20
    if-nez p0, :cond_0

    :try_start_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit v1

    return-wide v2

    .line 21
    :cond_0
    :try_start_1
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 22
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    .line 23
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    .line 24
    sget-wide v6, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 25
    const-wide/16 v8, 0x0

    cmp-long v10, v6, v8

    if-ltz v10, :cond_2

    cmp-long v11, v2, v6

    if-gez v11, :cond_1

    goto :goto_0

    :cond_1
    sub-long v11, v2, v6

    goto :goto_1

    :cond_2
    :goto_0
    move-wide v11, v8

    .line 26
    :goto_1
    const-string v13, "targetOffset"

    invoke-interface {v0, v13, v8, v9}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v13

    .line 27
    const-string v15, "appliedOffset"

    invoke-interface {v0, v15, v8, v9}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v15

    .line 28
    sget-wide v17, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    .line 29
    if-ltz v10, :cond_3

    cmp-long v10, v2, v6

    if-ltz v10, :cond_3

    cmp-long v6, v17, v8

    if-lez v6, :cond_3

    .line 30
    sub-long v6, v4, v17

    invoke-static {v6, v7, v11, v12}, Lcom/supertws/dubokutv/SyncClockMath;->wallStepCorrection(JJ)J

    move-result-wide v6

    .line 31
    add-long/2addr v13, v6

    .line 32
    add-long/2addr v15, v6

    .line 34
    :cond_3
    const-wide/16 v6, 0x14

    div-long v6, v11, v6

    const-wide/16 v8, 0x1

    invoke-static {v8, v9, v6, v7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v6

    .line 35
    sub-long v8, v13, v15

    .line 36
    cmp-long v10, v8, v6

    if-lez v10, :cond_4

    add-long/2addr v15, v6

    move-wide/from16 v19, v2

    move-wide v6, v15

    goto :goto_2

    .line 37
    :cond_4
    move-wide/from16 v19, v2

    neg-long v2, v6

    cmp-long v10, v8, v2

    if-gez v10, :cond_5

    sub-long/2addr v15, v6

    move-wide v6, v15

    goto :goto_2

    .line 38
    :cond_5
    move-wide v6, v13

    .line 39
    :goto_2
    const-string v2, "lastEffective"

    .line 40
    const-wide/16 v8, 0x0

    invoke-interface {v0, v2, v8, v9}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v8

    .line 39
    move-wide v10, v11

    invoke-static/range {v4 .. v11}, Lcom/supertws/dubokutv/SyncClockMath;->correctedTime(JJJJ)J

    move-result-wide v2

    .line 41
    sput-wide v19, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 42
    sput-wide v4, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    .line 43
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v4, "targetOffset"

    invoke-interface {v0, v4, v13, v14}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v4, "appliedOffset"

    invoke-interface {v0, v4, v6, v7}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v4, "lastEffective"

    invoke-interface {v0, v4, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 44
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 45
    monitor-exit v1

    return-wide v2

    .line 19
    :catchall_0
    move-exception v0

    :try_start_2
    monitor-exit v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw v0
.end method

.method static declared-synchronized observeLanTime(Landroid/content/Context;Ljava/lang/String;JJJJJZ)V
    .locals 12

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 59
    if-eqz p0, :cond_1

    :try_start_0
    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 60
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 61
    const-wide/16 v10, 0x1388

    move-wide v2, p2

    move-wide/from16 v4, p4

    move-wide/from16 v6, p6

    move-wide/from16 v8, p8

    invoke-static/range {v2 .. v11}, Lcom/supertws/dubokutv/SyncClockMath;->validRoundTrip(JJJJJ)Z

    move-result v0

    if-eqz v0, :cond_1

    const-wide/16 v2, 0x0

    cmp-long v0, p10, v2

    if-ltz v0, :cond_1

    const-wide/32 v2, 0x5265c00

    cmp-long v0, p10, v2

    if-lez v0, :cond_0

    goto :goto_0

    .line 63
    :cond_0
    invoke-static/range {p2 .. p9}, Lcom/supertws/dubokutv/SyncClockMath;->roundTripMillis(JJJJ)J

    move-result-wide v2

    const-wide/16 v4, 0x2

    div-long/2addr v2, v4

    const-wide/16 v4, 0x1

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    add-long v2, p10, v2

    .line 64
    invoke-static/range {p2 .. p9}, Lcom/supertws/dubokutv/SyncClockMath;->offsetMillis(JJJJ)J

    move-result-wide p2

    move-object/from16 p8, p1

    move-wide p3, p2

    move/from16 p7, p12

    move-wide/from16 p5, v2

    move-object p2, p0

    invoke-static/range {p2 .. p8}, Lcom/supertws/dubokutv/FamilyClock;->accept(Landroid/content/Context;JJZLjava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 65
    monitor-exit v1

    return-void

    .line 58
    :catchall_0
    move-exception v0

    move-object p0, v0

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0

    .line 62
    :cond_1
    :goto_0
    monitor-exit v1

    return-void
.end method

.method static declared-synchronized observeServerTime(Landroid/content/Context;JJJ)V
    .locals 15

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 49
    if-eqz p0, :cond_1

    const-wide/16 v2, 0x0

    cmp-long v0, p1, v2

    if-lez v0, :cond_1

    cmp-long v0, p5, p3

    if-ltz v0, :cond_1

    sub-long v2, p5, p3

    const-wide/16 v4, 0x1388

    cmp-long v0, v2, v4

    if-lez v0, :cond_0

    goto :goto_0

    .line 51
    :cond_0
    const-wide/16 v4, 0x2

    :try_start_0
    div-long v6, v2, v4

    add-long v6, p3, v6

    .line 52
    sub-long v9, p1, v6

    div-long/2addr v2, v4

    const-wide/16 v4, 0x3e8

    add-long/2addr v2, v4

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v11

    const-string v14, "cloud"

    const/4 v13, 0x1

    move-object v8, p0

    invoke-static/range {v8 .. v14}, Lcom/supertws/dubokutv/FamilyClock;->accept(Landroid/content/Context;JJZLjava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 54
    monitor-exit v1

    return-void

    .line 48
    :catchall_0
    move-exception v0

    move-object p0, v0

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0

    .line 50
    :cond_1
    :goto_0
    monitor-exit v1

    return-void
.end method

.method private static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .locals 2

    .line 130
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    const-string v0, "r2_sync_clock"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    return-object p0
.end method

.method static declared-synchronized source(Landroid/content/Context;)Ljava/lang/String;
    .locals 3

    const-class v0, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v0

    .line 114
    if-nez p0, :cond_0

    :try_start_0
    const-string p0, ""

    goto :goto_0

    :cond_0
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v1, "source"

    const-string v2, ""

    invoke-interface {p0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :goto_0
    monitor-exit v0

    return-object p0

    .line 114
    :catchall_0
    move-exception p0

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method private static trusted(Landroid/content/SharedPreferences;J)Z
    .locals 6

    .line 124
    const-string v0, "sampleElapsed"

    const-wide/16 v1, -0x1

    invoke-interface {p0, v0, v1, v2}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v0

    .line 125
    const-string v2, "trusted"

    const/4 v3, 0x0

    invoke-interface {p0, v2, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result p0

    if-eqz p0, :cond_0

    const-wide/16 v4, 0x0

    cmp-long p0, v0, v4

    if-ltz p0, :cond_0

    cmp-long p0, p1, v0

    if-ltz p0, :cond_0

    sub-long/2addr p1, v0

    const-wide/32 v0, 0x1499700

    cmp-long p0, p1, v0

    if-gtz p0, :cond_0

    const/4 v3, 0x1

    :cond_0
    return v3
.end method

.method static declared-synchronized uncertainty(Landroid/content/Context;)J
    .locals 3

    const-class v0, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v0

    .line 106
    if-nez p0, :cond_0

    const-wide/32 v1, 0x5265c00

    goto :goto_0

    :cond_0
    :try_start_0
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    invoke-static {p0, v1, v2}, Lcom/supertws/dubokutv/FamilyClock;->uncertainty(Landroid/content/SharedPreferences;J)J

    move-result-wide v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :goto_0
    monitor-exit v0

    return-wide v1

    .line 106
    :catchall_0
    move-exception p0

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method private static uncertainty(Landroid/content/SharedPreferences;J)J
    .locals 7

    .line 118
    const-string v0, "sampleElapsed"

    const-wide/16 v1, -0x1

    invoke-interface {p0, v0, v1, v2}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v0

    .line 119
    const-wide/16 v2, 0x0

    const-wide/32 v4, 0x5265c00

    cmp-long v6, v0, v2

    if-ltz v6, :cond_1

    cmp-long v2, p1, v0

    if-ltz v2, :cond_1

    sub-long/2addr p1, v0

    const-wide/32 v0, 0x1499700

    cmp-long v2, p1, v0

    if-lez v2, :cond_0

    goto :goto_0

    .line 120
    :cond_0
    const-string v0, "uncertainty"

    invoke-interface {p0, v0, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v0

    const-wide/32 v2, 0xea60

    div-long/2addr p1, v2

    add-long/2addr v0, p1

    invoke-static {v4, v5, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p0

    return-wide p0

    .line 119
    :cond_1
    :goto_0
    return-wide v4
.end method
