.class final Lcom/supertws/dubokutv/SyncClockMath;
.super Ljava/lang/Object;
.source "SyncClockMath.java"


# static fields
.field static final MAX_BACKWARD_FLOOR_MS:J = 0x493e0L


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static correctedTime(JJJJ)J
    .locals 1

    .line 48
    add-long/2addr p0, p2

    .line 49
    const-wide/16 p2, 0x0

    cmp-long v0, p4, p2

    if-lez v0, :cond_0

    invoke-static {p2, p3, p6, p7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p6

    add-long/2addr p4, p6

    invoke-static {p2, p3, p4, p5}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p2

    .line 50
    :cond_0
    invoke-static {p0, p1, p2, p3}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p0

    return-wide p0
.end method

.method static offsetMillis(JJJJ)J
    .locals 0

    .line 10
    sub-long/2addr p2, p0

    sub-long/2addr p4, p6

    add-long/2addr p2, p4

    const-wide/16 p0, 0x2

    div-long/2addr p2, p0

    return-wide p2
.end method

.method static roundTripMillis(JJJJ)J
    .locals 0

    .line 14
    sub-long/2addr p6, p0

    sub-long/2addr p4, p2

    sub-long/2addr p6, p4

    return-wide p6
.end method

.method static sessionMonotonicFloor(JJJJJII)J
    .locals 3

    .line 33
    const-wide/16 v0, 0x0

    cmp-long v2, p4, v0

    if-gtz v2, :cond_0

    return-wide v0

    .line 34
    :cond_0
    if-ltz p10, :cond_1

    if-ltz p11, :cond_1

    if-eq p10, p11, :cond_1

    .line 35
    return-wide v0

    .line 37
    :cond_1
    cmp-long p10, p6, v0

    if-ltz p10, :cond_5

    cmp-long p10, p8, p6

    if-gez p10, :cond_2

    goto :goto_1

    .line 40
    :cond_2
    add-long/2addr p0, p2

    .line 41
    cmp-long p2, p0, v0

    if-lez p2, :cond_4

    sub-long p0, p4, p0

    const-wide/32 p2, 0x493e0

    cmp-long p6, p0, p2

    if-lez p6, :cond_3

    goto :goto_0

    .line 44
    :cond_3
    return-wide p4

    .line 42
    :cond_4
    :goto_0
    return-wide v0

    .line 38
    :cond_5
    :goto_1
    return-wide v0
.end method

.method static validRoundTrip(JJJJJ)Z
    .locals 6

    .line 18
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

    .line 21
    :cond_0
    invoke-static/range {p0 .. p7}, Lcom/supertws/dubokutv/SyncClockMath;->roundTripMillis(JJJJ)J

    move-result-wide p0

    .line 22
    cmp-long p2, p0, v1

    if-ltz p2, :cond_1

    cmp-long p2, p0, p8

    if-gtz p2, :cond_1

    const/4 v0, 0x1

    :cond_1
    return v0

    .line 20
    :cond_2
    :goto_0
    return v0
.end method

.method static wallStepCorrection(JJ)J
    .locals 3

    .line 26
    sub-long/2addr p0, p2

    .line 27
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
