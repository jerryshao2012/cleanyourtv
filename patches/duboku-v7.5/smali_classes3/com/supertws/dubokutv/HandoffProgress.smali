.class final Lcom/supertws/dubokutv/HandoffProgress;
.super Ljava/lang/Object;
.source "HandoffProgress.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/supertws/dubokutv/HandoffProgress$Record;
    }
.end annotation


# static fields
.field private static final NUMBER:Ljava/util/regex/Pattern;


# instance fields
.field private final latest:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Lcom/supertws/dubokutv/SyncVersion;",
            ">;"
        }
    .end annotation
.end field

.field private final pending:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Lcom/supertws/dubokutv/HandoffProgress$Record;",
            ">;"
        }
    .end annotation
.end field

.field private final records:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Lcom/supertws/dubokutv/HandoffProgress$Record;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 19
    const-string v0, "(\\d+)"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/supertws/dubokutv/HandoffProgress;->NUMBER:Ljava/util/regex/Pattern;

    return-void
.end method

.method constructor <init>()V
    .locals 1

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 18
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    .line 21
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->pending:Ljava/util/HashMap;

    .line 23
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->latest:Ljava/util/HashMap;

    return-void
.end method


# virtual methods
.method declared-synchronized advance(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z
    .locals 11

    monitor-enter p0

    .line 26
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->latest:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/supertws/dubokutv/SyncVersion;

    .line 27
    if-eqz v0, :cond_0

    iget-wide v1, p2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v3, p2, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v5, p2, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    iget-wide v6, v0, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v8, v0, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v10, v0, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    invoke-static/range {v1 .. v10}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-gtz v0, :cond_0

    .line 28
    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 29
    :cond_0
    :try_start_1
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->latest:Ljava/util/HashMap;

    invoke-virtual {v0, p1, p2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 30
    iget-object p2, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    invoke-virtual {p2, p1}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 31
    iget-object p2, p0, Lcom/supertws/dubokutv/HandoffProgress;->pending:Ljava/util/HashMap;

    invoke-virtual {p2, p1}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 32
    monitor-exit p0

    const/4 p1, 0x1

    return p1

    .line 25
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized applied(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)V
    .locals 0

    monitor-enter p0

    .line 68
    :try_start_0
    invoke-virtual {p0, p1, p2}, Lcom/supertws/dubokutv/HandoffProgress;->isCurrent(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z

    move-result p2

    if-eqz p2, :cond_0

    iget-object p2, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    invoke-virtual {p2, p1}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 69
    :cond_0
    monitor-exit p0

    return-void

    .line 67
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized claim(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;Z)Z
    .locals 1

    monitor-enter p0

    .line 55
    :try_start_0
    invoke-virtual {p0, p1, p2}, Lcom/supertws/dubokutv/HandoffProgress;->isCurrent(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v0, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 56
    :cond_0
    :try_start_1
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 57
    if-eqz p3, :cond_1

    iget-object p3, p0, Lcom/supertws/dubokutv/HandoffProgress;->pending:Ljava/util/HashMap;

    invoke-virtual {p3, p1, p2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 58
    :cond_1
    monitor-exit p0

    const/4 p1, 0x1

    return p1

    .line 54
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized claimPending(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z
    .locals 1

    monitor-enter p0

    .line 62
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->pending:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eq v0, p2, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 63
    :cond_0
    :try_start_1
    iget-object p2, p0, Lcom/supertws/dubokutv/HandoffProgress;->pending:Ljava/util/HashMap;

    invoke-virtual {p2, p1}, Ljava/util/HashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 64
    monitor-exit p0

    const/4 p1, 0x1

    return p1

    .line 61
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized isCurrent(Ljava/lang/String;Lcom/supertws/dubokutv/HandoffProgress$Record;)Z
    .locals 1

    monitor-enter p0

    .line 51
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-ne p1, p2, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    monitor-exit p0

    return p1

    .line 51
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized localCommit(Ljava/lang/String;J)V
    .locals 7

    monitor-enter p0

    .line 72
    :try_start_0
    new-instance v6, Lcom/supertws/dubokutv/SyncVersion;

    const-wide/16 v3, 0x0

    const-string v5, ""

    move-object v0, v6

    move-wide v1, p2

    invoke-direct/range {v0 .. v5}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    invoke-virtual {p0, p1, v6}, Lcom/supertws/dubokutv/HandoffProgress;->advance(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 73
    monitor-exit p0

    return-void

    .line 71
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V
    .locals 10

    monitor-enter p0

    .line 40
    :try_start_0
    new-instance v9, Lcom/supertws/dubokutv/SyncVersion;

    const-wide/16 v4, 0x0

    const-string v6, ""

    move-object v1, v9

    move-wide/from16 v2, p6

    invoke-direct/range {v1 .. v6}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    move-object v1, p0

    move-object v2, p1

    move-object v3, p2

    move-wide v4, p3

    move-object v6, p5

    move-wide/from16 v7, p6

    invoke-virtual/range {v1 .. v9}, Lcom/supertws/dubokutv/HandoffProgress;->offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 41
    monitor-exit p0

    return-void

    .line 39
    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method declared-synchronized offer(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)Z
    .locals 11

    move-object v1, p0

    move-object v0, p1

    monitor-enter p0

    .line 44
    if-eqz v0, :cond_2

    :try_start_0
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_2

    move-object/from16 v2, p8

    invoke-virtual {p0, p1, v2}, Lcom/supertws/dubokutv/HandoffProgress;->advance(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z

    move-result v2

    if-nez v2, :cond_0

    goto :goto_0

    .line 45
    :cond_0
    if-eqz p2, :cond_1

    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_1

    const-wide/16 v2, 0x0

    cmp-long v4, p3, v2

    if-ltz v4, :cond_1

    .line 46
    iget-object v2, v1, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    new-instance v10, Lcom/supertws/dubokutv/HandoffProgress$Record;

    move-object v3, v10

    move-object v4, p2

    move-wide v5, p3

    move-object/from16 v7, p5

    move-wide/from16 v8, p6

    invoke-direct/range {v3 .. v9}, Lcom/supertws/dubokutv/HandoffProgress$Record;-><init>(Ljava/lang/String;JLjava/lang/String;J)V

    invoke-virtual {v2, p1, v10}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 47
    :cond_1
    monitor-exit p0

    const/4 v0, 0x1

    return v0

    .line 43
    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0

    .line 44
    :cond_2
    :goto_0
    monitor-exit p0

    const/4 v0, 0x0

    return v0
.end method

.method declared-synchronized owns(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)Z
    .locals 1

    monitor-enter p0

    .line 36
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->latest:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-ne p1, p2, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    monitor-exit p0

    return p1

    .line 36
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method declared-synchronized select(Ljava/lang/String;Ljava/lang/String;J)Lcom/supertws/dubokutv/HandoffProgress$Record;
    .locals 5

    monitor-enter p0

    .line 76
    :try_start_0
    iget-object v0, p0, Lcom/supertws/dubokutv/HandoffProgress;->records:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/supertws/dubokutv/HandoffProgress$Record;

    .line 77
    const/4 v0, 0x0

    if-eqz p1, :cond_6

    if-nez p2, :cond_0

    goto :goto_3

    .line 78
    :cond_0
    iget-object v1, p1, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    invoke-virtual {v1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    iget-wide v1, p1, Lcom/supertws/dubokutv/HandoffProgress$Record;->position:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v3, 0x1388

    add-long/2addr p3, v3

    cmp-long p2, v1, p3

    if-lez p2, :cond_1

    goto :goto_0

    :cond_1
    move-object p1, v0

    :goto_0
    monitor-exit p0

    return-object p1

    .line 79
    :cond_2
    :try_start_1
    sget-object p3, Lcom/supertws/dubokutv/HandoffProgress;->NUMBER:Ljava/util/regex/Pattern;

    invoke-virtual {p3, p2}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p2

    iget-object p4, p1, Lcom/supertws/dubokutv/HandoffProgress$Record;->episode:Ljava/lang/String;

    invoke-virtual {p3, p4}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p3

    .line 80
    invoke-virtual {p2}, Ljava/util/regex/Matcher;->find()Z

    move-result p4

    if-eqz p4, :cond_5

    invoke-virtual {p3}, Ljava/util/regex/Matcher;->find()Z

    move-result p4
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-nez p4, :cond_3

    goto :goto_2

    .line 82
    :cond_3
    const/4 p4, 0x1

    :try_start_2
    invoke-virtual {p3, p4}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v1

    invoke-virtual {p2, p4}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p2
    :try_end_2
    .catch Ljava/lang/NumberFormatException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    cmp-long p4, v1, p2

    if-lez p4, :cond_4

    goto :goto_1

    :cond_4
    move-object p1, v0

    :goto_1
    monitor-exit p0

    return-object p1

    .line 83
    :catch_0
    move-exception p1

    .line 84
    monitor-exit p0

    return-object v0

    .line 80
    :cond_5
    :goto_2
    monitor-exit p0

    return-object v0

    .line 77
    :cond_6
    :goto_3
    monitor-exit p0

    return-object v0

    .line 75
    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method
