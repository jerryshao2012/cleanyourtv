.class final Lcom/supertws/dubokutv/SyncClockMath;
.super Ljava/lang/Object;
.source "SyncClockMath.java"


# static fields
.field static final BOOT_EPOCH_DRIFT_MS:J = 0x7d0L

.field static final MAX_BACKWARD_FLOOR_MS:J = 0x493e0L


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 8
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static correctedTime(JJJJ)J
    .locals 1

    .line 71
    add-long/2addr p0, p2

    .line 72
    const-wide/16 p2, 0x0

    cmp-long v0, p4, p2

    if-lez v0, :cond_0

    invoke-static {p2, p3, p6, p7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p6

    add-long/2addr p4, p6

    invoke-static {p2, p3, p4, p5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p2

    .line 73
    :cond_0
    invoke-static {p0, p1, p2, p3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p0

    return-wide p0
.end method

.method static offsetMillis(JJJJ)J
    .locals 0

    .line 11
    sub-long/2addr p2, p0

    sub-long/2addr p4, p6

    add-long/2addr p2, p4

    const-wide/16 p0, 0x2

    div-long/2addr p2, p0

    return-wide p2
.end method

.method static roundTripMillis(JJJJ)J
    .locals 0

    .line 15
    sub-long/2addr p6, p0

    sub-long/2addr p4, p2

    sub-long/2addr p6, p4

    return-wide p6
.end method

.method static sessionMonotonicFloor(JJJJJII)J
    .locals 16

    .line 34
    const/4 v12, 0x0

    const/4 v13, 0x0

    const-wide/16 v14, -0x1

    move-wide/from16 v0, p0

    move-wide/from16 v2, p2

    move-wide/from16 v4, p4

    move-wide/from16 v6, p6

    move-wide/from16 v8, p8

    move/from16 v10, p10

    move/from16 v11, p11

    invoke-static/range {v0 .. v15}, Lcom/supertws/dubokutv/SyncClockMath;->sessionMonotonicFloor(JJJJJIILjava/lang/String;Ljava/lang/String;J)J

    move-result-wide v0

    return-wide v0
.end method

.method static sessionMonotonicFloor(JJJJJIILjava/lang/String;Ljava/lang/String;J)J
    .locals 8

    .line 44
    move/from16 v0, p10

    move/from16 v1, p11

    const-wide/16 v2, 0x0

    cmp-long v4, p4, v2

    if-gtz v4, :cond_0

    return-wide v2

    .line 45
    :cond_0
    if-ltz v0, :cond_1

    if-ltz v1, :cond_1

    if-eq v0, v1, :cond_1

    .line 46
    return-wide v2

    .line 48
    :cond_1
    const/4 v4, 0x1

    const/4 v5, 0x0

    if-eqz p12, :cond_2

    invoke-virtual/range {p12 .. p12}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_2

    if-eqz p13, :cond_2

    .line 49
    invoke-virtual/range {p13 .. p13}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_2

    const/4 v6, 0x1

    goto :goto_0

    :cond_2
    const/4 v6, 0x0

    .line 50
    :goto_0
    if-eqz v6, :cond_3

    invoke-virtual/range {p12 .. p13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_3

    .line 51
    return-wide v2

    .line 53
    :cond_3
    cmp-long v7, p6, v2

    if-ltz v7, :cond_b

    cmp-long v7, p8, p6

    if-gez v7, :cond_4

    goto :goto_3

    .line 56
    :cond_4
    if-ltz v0, :cond_5

    if-gez v1, :cond_6

    :cond_5
    if-eqz v6, :cond_7

    :cond_6
    goto :goto_1

    :cond_7
    const/4 v4, 0x0

    .line 57
    :goto_1
    if-nez v4, :cond_8

    cmp-long v0, p14, v2

    if-lez v0, :cond_8

    .line 58
    sub-long v0, p0, p8

    .line 59
    sub-long v0, v0, p14

    const-wide/16 v4, 0x7d0

    cmp-long v6, v0, v4

    if-lez v6, :cond_8

    .line 60
    return-wide v2

    .line 63
    :cond_8
    add-long v0, p0, p2

    .line 64
    cmp-long v4, v0, v2

    if-lez v4, :cond_a

    sub-long v0, p4, v0

    const-wide/32 v4, 0x493e0

    cmp-long v6, v0, v4

    if-lez v6, :cond_9

    goto :goto_2

    .line 67
    :cond_9
    return-wide p4

    .line 65
    :cond_a
    :goto_2
    return-wide v2

    .line 54
    :cond_b
    :goto_3
    return-wide v2
.end method

.method static validRoundTrip(JJJJJ)Z
    .locals 6

    .line 19
    const/4 v0, 0x0

    const-wide/16 v1, 0x0

    cmp-long v3, p8, v1

    if-ltz v3, :cond_2

    cmp-long v3, p0, v1

    if-lez v3, :cond_2

    cmp-long v3, p2, v1

    if-lez v3, :cond_2

    cmp-long v3, p4, v1

    if-lez v3, :cond_2

    cmp-long v3, p6, v1

    if-lez v3, :cond_2

    const-wide v3, 0xe677d21fdbffL

    cmp-long v5, p0, v3

    if-gtz v5, :cond_2

    cmp-long v5, p2, v3

    if-gtz v5, :cond_2

    cmp-long v5, p4, v3

    if-gtz v5, :cond_2

    cmp-long v5, p6, v3

    if-lez v5, :cond_0

    goto :goto_0

    .line 22
    :cond_0
    invoke-static/range {p0 .. p7}, Lcom/supertws/dubokutv/SyncClockMath;->roundTripMillis(JJJJ)J

    move-result-wide p0

    .line 23
    cmp-long p2, p0, v1

    if-ltz p2, :cond_1

    cmp-long p2, p0, p8

    if-gtz p2, :cond_1

    const/4 v0, 0x1

    :cond_1
    return v0

    .line 21
    :cond_2
    :goto_0
    return v0
.end method

.method static wallStepCorrection(JJ)J
    .locals 3

    .line 27
    sub-long/2addr p0, p2

    .line 28
    invoke-static {p0, p1}, Ljava/lang/Math;->abs(J)J

    move-result-wide p2

    const-wide/16 v0, 0x3e8

    cmp-long v2, p2, v0

    if-lez v2, :cond_0

    neg-long p0, p0

    goto :goto_0

    :cond_0
    const-wide/16 p0, 0x0

    :goto_0
    return-wide p0
.end method
