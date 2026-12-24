.class final Lcom/supertws/dubokutv/FamilyClock;
.super Ljava/lang/Object;
.source "FamilyClock.java"


# static fields
.field private static final MAX_OFFSET_MS:J = 0x493e0L

.field private static final MAX_RTT_MS:J = 0x1388L

.field private static final MAX_SAMPLE_AGE_MS:J = 0x1499700L

.field private static final PREFS:Ljava/lang/String; = "r2_sync_clock"

.field private static final UNCALIBRATED_MS:J = 0x5265c00L

.field static sBootId:Ljava/lang/String;

.field static sBootIdPath:Ljava/lang/String;

.field private static sLastElapsed:J

.field private static sLastWall:J


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 20
    const-wide/16 v0, -0x1

    sput-wide v0, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 21
    sput-wide v0, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    .line 22
    const-string v0, "/proc/sys/kernel/random/boot_id"

    sput-object v0, Lcom/supertws/dubokutv/FamilyClock;->sBootIdPath:Ljava/lang/String;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 25
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static accept(Landroid/content/Context;JJZLjava/lang/String;)V
    .locals 21

    .line 112
    move-wide/from16 v0, p1

    move-wide/from16 v2, p3

    move/from16 v4, p5

    move-object/from16 v5, p6

    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v6

    .line 113
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v7

    .line 114
    invoke-static {v6, v7, v8}, Lcom/supertws/dubokutv/FamilyClock;->trusted(Landroid/content/SharedPreferences;J)Z

    move-result v9

    .line 115
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v10

    invoke-virtual {v10}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v10

    .line 116
    const-string v11, "source"

    const-string v12, ""

    invoke-interface {v6, v11, v12}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    .line 117
    invoke-static {v6, v7, v8}, Lcom/supertws/dubokutv/FamilyClock;->uncertainty(Landroid/content/SharedPreferences;J)J

    move-result-wide v14

    .line 118
    move-object/from16 p0, v11

    const-string v11, "cloud"

    if-eqz v4, :cond_1

    .line 119
    if-eqz v9, :cond_0

    invoke-virtual {v11, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-nez v10, :cond_0

    cmp-long v10, v2, v14

    if-ltz v10, :cond_0

    return-void

    .line 120
    :cond_0
    if-eqz v9, :cond_2

    invoke-virtual {v11, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_2

    cmp-long v9, v2, v14

    if-lez v9, :cond_2

    return-void

    .line 122
    :cond_1
    if-nez v9, :cond_6

    invoke-virtual {v5, v10}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result v9

    if-gez v9, :cond_6

    .line 123
    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v9

    if-nez v9, :cond_2

    invoke-virtual {v13, v5}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result v9

    if-gtz v9, :cond_2

    goto/16 :goto_1

    .line 125
    :cond_2
    invoke-static/range {p1 .. p2}, Ljava/lang/Math;->abs(J)J

    move-result-wide v9

    const-wide/32 v13, 0x493e0

    const-string v15, "candidateCount"

    move-object/from16 v16, v11

    const-string v11, "candidateSource"

    const-string v4, "candidateOffset"

    cmp-long v17, v9, v13

    if-lez v17, :cond_4

    .line 126
    const-wide/high16 v9, -0x8000000000000000L

    invoke-interface {v6, v4, v9, v10}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v17

    .line 127
    invoke-interface {v6, v11, v12}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 130
    const/16 v19, 0x1

    cmp-long v20, v17, v9

    if-eqz v20, :cond_3

    .line 128
    invoke-virtual {v5, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_3

    const-wide v9, 0x7ffffffffffff82fL

    cmp-long v12, v17, v9

    if-gtz v12, :cond_3

    const-wide v9, -0x7ffffffffffff830L    # -9.88E-321

    cmp-long v12, v17, v9

    if-ltz v12, :cond_3

    sub-long v17, v17, v0

    .line 130
    invoke-static/range {v17 .. v18}, Ljava/lang/Math;->abs(J)J

    move-result-wide v9

    const-wide/16 v17, 0x7d0

    cmp-long v12, v9, v17

    if-gtz v12, :cond_3

    .line 131
    const/4 v9, 0x0

    invoke-interface {v6, v15, v9}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v9

    add-int/lit8 v19, v9, 0x1

    move/from16 v9, v19

    goto :goto_0

    :cond_3
    const/4 v9, 0x1

    .line 132
    :goto_0
    const/4 v10, 0x3

    if-ge v9, v10, :cond_4

    .line 133
    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v4, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v11, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 134
    invoke-interface {v0, v15, v9}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 135
    return-void

    .line 138
    :cond_4
    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v9

    const-string v10, "targetOffset"

    invoke-interface {v9, v10, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v9

    const-string v10, "uncertainty"

    invoke-interface {v9, v10, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 139
    const-string v3, "sampleElapsed"

    invoke-interface {v2, v3, v7, v8}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    const-string v3, "trusted"

    move-object v7, v4

    move/from16 v4, p5

    invoke-interface {v2, v3, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 140
    move-object/from16 v3, p0

    invoke-interface {v2, v3, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v7}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v11}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 141
    invoke-interface {v2, v15}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 142
    if-eqz v4, :cond_5

    move-object/from16 v3, v16

    invoke-virtual {v3, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    .line 143
    const-string v3, "appliedOffset"

    const-wide/16 v4, 0x0

    invoke-interface {v6, v3, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v4

    sub-long v4, v0, v4

    invoke-static {v4, v5}, Ljava/lang/Math;->abs(J)J

    move-result-wide v4

    cmp-long v6, v4, v13

    if-lez v6, :cond_5

    .line 144
    invoke-interface {v2, v3, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    .line 145
    const-string v0, "lastEffective"

    invoke-interface {v2, v0}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "floorElapsed"

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "floorBootCount"

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 146
    const-string v1, "floorBootId"

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "floorBootEpoch"

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 148
    :cond_5
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 149
    return-void

    .line 123
    :cond_6
    :goto_1
    return-void
.end method

.method private static bootCount(Landroid/content/Context;)I
    .locals 3

    .line 67
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x18

    const/4 v2, -0x1

    if-ge v0, v1, :cond_0

    return v2

    .line 69
    :cond_0
    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "boot_count"

    invoke-static {p0, v0, v2}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return p0

    .line 70
    :catchall_0
    move-exception p0

    .line 71
    return v2
.end method

.method private static bootId()Ljava/lang/String;
    .locals 7

    .line 76
    sget-object v0, Lcom/supertws/dubokutv/FamilyClock;->sBootId:Ljava/lang/String;

    if-eqz v0, :cond_0

    return-object v0

    .line 77
    :cond_0
    const-string v0, ""

    .line 78
    nop

    .line 80
    const/4 v1, 0x0

    :try_start_0
    new-instance v2, Ljava/io/FileInputStream;

    new-instance v3, Ljava/io/File;

    sget-object v4, Lcom/supertws/dubokutv/FamilyClock;->sBootIdPath:Ljava/lang/String;

    invoke-direct {v3, v4}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    invoke-direct {v2, v3}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 81
    const/16 v1, 0x40

    :try_start_1
    new-array v1, v1, [B

    .line 82
    invoke-virtual {v2, v1}, Ljava/io/FileInputStream;->read([B)I

    move-result v3

    .line 83
    if-lez v3, :cond_1

    new-instance v4, Ljava/lang/String;

    sget-object v5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    const/4 v6, 0x0

    invoke-direct {v4, v1, v6, v3, v5}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 86
    :cond_1
    :try_start_2
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V

    goto :goto_1

    :catchall_0
    move-exception v1

    goto :goto_1

    .line 84
    :catchall_1
    move-exception v1

    move-object v1, v2

    goto :goto_0

    :catchall_2
    move-exception v2

    .line 86
    :goto_0
    if-eqz v1, :cond_2

    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 88
    :cond_2
    :goto_1
    sput-object v0, Lcom/supertws/dubokutv/FamilyClock;->sBootId:Ljava/lang/String;

    .line 89
    return-object v0
.end method

.method static declared-synchronized isTrusted(Landroid/content/Context;)Z
    .locals 3

    const-class v0, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v0

    .line 156
    if-eqz p0, :cond_0

    :try_start_0
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object p0

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    invoke-static {p0, v1, v2}, Lcom/supertws/dubokutv/FamilyClock;->trusted(Landroid/content/SharedPreferences;J)Z

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    .line 156
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0

    .line 156
    :cond_0
    const/4 p0, 0x0

    :goto_0
    monitor-exit v0

    return p0
.end method

.method static declared-synchronized now(Landroid/content/Context;)J
    .locals 34

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 28
    if-nez p0, :cond_0

    :try_start_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    monitor-exit v1

    return-wide v2

    .line 29
    :cond_0
    :try_start_1
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 30
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v14

    .line 31
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v18

    .line 32
    sget-wide v2, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 33
    const-wide/16 v12, 0x0

    cmp-long v4, v2, v12

    if-ltz v4, :cond_2

    cmp-long v5, v14, v2

    if-gez v5, :cond_1

    goto :goto_0

    :cond_1
    sub-long v5, v14, v2

    move-wide v10, v5

    goto :goto_1

    :cond_2
    :goto_0
    move-wide v10, v12

    .line 34
    :goto_1
    const-string v5, "targetOffset"

    invoke-interface {v0, v5, v12, v13}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v5

    .line 35
    const-string v7, "appliedOffset"

    invoke-interface {v0, v7, v12, v13}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v7

    .line 36
    sget-wide v16, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    .line 37
    if-ltz v4, :cond_3

    cmp-long v4, v14, v2

    if-ltz v4, :cond_3

    cmp-long v2, v16, v12

    if-lez v2, :cond_3

    .line 38
    sub-long v2, v18, v16

    invoke-static {v2, v3, v10, v11}, Lcom/supertws/dubokutv/SyncClockMath;->wallStepCorrection(JJ)J

    move-result-wide v2

    .line 39
    add-long/2addr v5, v2

    .line 40
    add-long/2addr v7, v2

    move-wide v2, v7

    move-wide v8, v5

    goto :goto_2

    .line 42
    :cond_3
    move-wide v2, v7

    move-wide v8, v5

    :goto_2
    const-wide/16 v4, 0x14

    div-long v4, v10, v4

    const-wide/16 v6, 0x1

    invoke-static {v6, v7, v4, v5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    .line 43
    sub-long v6, v8, v2

    .line 44
    cmp-long v16, v6, v4

    if-lez v16, :cond_4

    add-long/2addr v2, v4

    move-wide v12, v2

    goto :goto_3

    .line 45
    :cond_4
    neg-long v12, v4

    cmp-long v20, v6, v12

    if-gez v20, :cond_5

    sub-long/2addr v2, v4

    move-wide v12, v2

    goto :goto_3

    .line 46
    :cond_5
    move-wide v12, v8

    .line 47
    :goto_3
    invoke-static/range {p0 .. p0}, Lcom/supertws/dubokutv/FamilyClock;->bootCount(Landroid/content/Context;)I

    move-result v6

    .line 48
    invoke-static {}, Lcom/supertws/dubokutv/FamilyClock;->bootId()Ljava/lang/String;

    move-result-object v7

    .line 49
    const-string v2, "lastEffective"

    .line 50
    const-wide/16 v4, 0x0

    invoke-interface {v0, v2, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v16

    const-string v2, "floorElapsed"

    const-wide/16 v4, -0x1

    invoke-interface {v0, v2, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v23

    const-string v2, "floorBootCount"

    .line 51
    const/4 v3, -0x1

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v20

    const-string v2, "floorBootId"

    const-string v3, ""

    .line 52
    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v25

    const-string v2, "floorBootEpoch"

    .line 53
    invoke-interface {v0, v2, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v26
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 49
    move-wide/from16 v2, v18

    const-wide/16 v21, 0x0

    move-wide v4, v12

    move/from16 p0, v6

    move-object/from16 v28, v7

    move-wide/from16 v6, v16

    move-wide/from16 v29, v8

    move-wide/from16 v8, v23

    move-wide/from16 v23, v10

    move-wide v10, v14

    move-wide/from16 v31, v12

    move/from16 v12, v20

    move/from16 v13, p0

    move-object/from16 v33, v0

    move-object/from16 v20, v1

    move-wide v0, v14

    move-object/from16 v14, v25

    move-object/from16 v15, v28

    move-wide/from16 v16, v26

    :try_start_2
    invoke-static/range {v2 .. v17}, Lcom/supertws/dubokutv/SyncClockMath;->sessionMonotonicFloor(JJJJJIILjava/lang/String;Ljava/lang/String;J)J

    move-result-wide v6

    .line 54
    cmp-long v2, v6, v21

    if-lez v2, :cond_6

    move-wide/from16 v8, v23

    goto :goto_4

    :cond_6
    move-wide/from16 v8, v21

    :goto_4
    move-wide/from16 v2, v18

    move-wide/from16 v4, v31

    invoke-static/range {v2 .. v9}, Lcom/supertws/dubokutv/SyncClockMath;->correctedTime(JJJJ)J

    move-result-wide v2

    .line 55
    sput-wide v0, Lcom/supertws/dubokutv/FamilyClock;->sLastElapsed:J

    .line 56
    sput-wide v18, Lcom/supertws/dubokutv/FamilyClock;->sLastWall:J

    .line 57
    invoke-interface/range {v33 .. v33}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "targetOffset"

    move-wide/from16 v6, v29

    invoke-interface {v4, v5, v6, v7}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "appliedOffset"

    move-wide/from16 v8, v31

    invoke-interface {v4, v5, v8, v9}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "lastEffective"

    .line 58
    invoke-interface {v4, v5, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "floorElapsed"

    invoke-interface {v4, v5, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "floorBootCount"

    .line 59
    move/from16 v6, p0

    invoke-interface {v4, v5, v6}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "floorBootId"

    .line 60
    move-object/from16 v6, v28

    invoke-interface {v4, v5, v6}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    const-string v5, "floorBootEpoch"

    sub-long v0, v18, v0

    .line 61
    invoke-interface {v4, v5, v0, v1}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 62
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 63
    monitor-exit v20

    return-wide v2

    .line 27
    :catchall_0
    move-exception v0

    goto :goto_5

    :catchall_1
    move-exception v0

    move-object/from16 v20, v1

    :goto_5
    monitor-exit v20

    throw v0
.end method

.method static declared-synchronized observeLanTime(Landroid/content/Context;Ljava/lang/String;JJJJJZ)V
    .locals 13

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 103
    if-eqz p0, :cond_1

    :try_start_0
    invoke-static {p1}, Lcom/supertws/dubokutv/FamilyIdentity;->validId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 104
    invoke-static {p0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->peers()Ljava/util/Set;

    move-result-object v0

    move-object v2, p1

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-wide/16 v11, 0x1388

    .line 105
    move-wide v3, p2

    move-wide/from16 v5, p4

    move-wide/from16 v7, p6

    move-wide/from16 v9, p8

    invoke-static/range {v3 .. v12}, Lcom/supertws/dubokutv/SyncClockMath;->validRoundTrip(JJJJJ)Z

    move-result v0

    if-eqz v0, :cond_1

    const-wide/16 v3, 0x0

    cmp-long v0, p10, v3

    if-ltz v0, :cond_1

    const-wide/32 v3, 0x5265c00

    cmp-long v0, p10, v3

    if-lez v0, :cond_0

    goto :goto_0

    .line 107
    :cond_0
    invoke-static/range {p2 .. p9}, Lcom/supertws/dubokutv/SyncClockMath;->roundTripMillis(JJJJ)J

    move-result-wide v3

    const-wide/16 v5, 0x2

    div-long/2addr v3, v5

    const-wide/16 v5, 0x1

    invoke-static {v5, v6, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    add-long v3, p10, v3

    .line 108
    invoke-static/range {p2 .. p9}, Lcom/supertws/dubokutv/SyncClockMath;->offsetMillis(JJJJ)J

    move-result-wide v5

    move-object p2, p0

    move-wide/from16 p3, v5

    move-wide/from16 p5, v3

    move/from16 p7, p12

    move-object/from16 p8, p1

    invoke-static/range {p2 .. p8}, Lcom/supertws/dubokutv/FamilyClock;->accept(Landroid/content/Context;JJZLjava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 109
    monitor-exit v1

    return-void

    .line 102
    :catchall_0
    move-exception v0

    monitor-exit v1

    throw v0

    .line 106
    :cond_1
    :goto_0
    monitor-exit v1

    return-void
.end method

.method static declared-synchronized observeServerTime(Landroid/content/Context;JJJ)V
    .locals 8

    const-class v1, Lcom/supertws/dubokutv/FamilyClock;

    monitor-enter v1

    .line 93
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

    .line 95
    :cond_0
    const-wide/16 v4, 0x2

    :try_start_0
    div-long v6, v2, v4

    add-long/2addr v6, p3

    .line 96
    sub-long v6, p1, v6

    div-long/2addr v2, v4

    const-wide/16 v4, 0x3e8

    add-long/2addr v2, v4

    invoke-static {v4, v5, v2, v3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    const/4 v0, 0x1

    const-string v4, "cloud"

    move-wide p1, v6

    move-wide p3, v2

    move p5, v0

    move-object p6, v4

    invoke-static/range {p0 .. p6}, Lcom/supertws/dubokutv/FamilyClock;->accept(Landroid/content/Context;JJZLjava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 98
    monitor-exit v1

    return-void

    .line 92
    :catchall_0
    move-exception v0

    monitor-exit v1

    throw v0

    .line 94
    :cond_1
    :goto_0
    monitor-exit v1

    return-void
.end method

.method private static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .locals 2

    .line 176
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

    .line 160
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

    .line 160
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method private static trusted(Landroid/content/SharedPreferences;J)Z
    .locals 6

    .line 170
    const-string v0, "sampleElapsed"

    const-wide/16 v1, -0x1

    invoke-interface {p0, v0, v1, v2}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v0

    .line 171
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

    .line 152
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

    .line 152
    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method private static uncertainty(Landroid/content/SharedPreferences;J)J
    .locals 7

    .line 164
    const-string v0, "sampleElapsed"

    const-wide/16 v1, -0x1

    invoke-interface {p0, v0, v1, v2}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v0

    .line 165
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

    .line 166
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

    .line 165
    :cond_1
    :goto_0
    return-wide v4
.end method
