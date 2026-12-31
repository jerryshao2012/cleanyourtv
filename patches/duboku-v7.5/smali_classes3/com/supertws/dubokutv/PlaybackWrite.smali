.class public final Lcom/supertws/dubokutv/PlaybackWrite;
.super Ljava/lang/Object;
.implements Lrb/k;

.field private final dao:Lpa/d;
.field private final record:Lpa/c;

.method public constructor <init>(Lpa/d;Lpa/c;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/supertws/dubokutv/PlaybackWrite;->dao:Lpa/d;
    iput-object p2, p0, Lcom/supertws/dubokutv/PlaybackWrite;->record:Lpa/c;
    return-void
.end method

# Room runs this lambda on one connection inside its write transaction.
.method public final invoke(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 7
    check-cast p1, Lw5/a;
    iget-object v0, p0, Lcom/supertws/dubokutv/PlaybackWrite;->dao:Lpa/d;
    iget-object v0, v0, Lpa/d;->b:Landroidx/work/impl/model/b;
    iget-object v1, p0, Lcom/supertws/dubokutv/PlaybackWrite;->record:Lpa/c;
    invoke-static {p1, v1}, Lcom/supertws/dubokutv/RoomClock;->next(Lw5/a;Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;
    move-result-object v6
    invoke-virtual {v0, p1, v1}, Landroidx/room/z;->f(Lw5/a;Ljava/lang/Object;)V
    invoke-static {p1}, Landroidx/room/util/a;->i(Lw5/a;)I
    move-result v0
    if-eqz v0, :done

    const-string v2, "DELETE FROM records WHERE id != ? AND (name = ? OR (detailPageUrl != '' AND detailPageUrl = ?)) AND modifiedAt < ?"
    invoke-interface {p1, v2}, Lw5/a;->r0(Ljava/lang/String;)Lw5/c;
    move-result-object v2
    :try_start
    const/4 v3, 0x1
    iget-object v4, v1, Lpa/c;->a:Ljava/lang/String;
    invoke-interface {v2, v3, v4}, Lw5/c;->z(ILjava/lang/String;)V
    const/4 v3, 0x2
    iget-object v4, v1, Lpa/c;->b:Ljava/lang/String;
    invoke-interface {v2, v3, v4}, Lw5/c;->z(ILjava/lang/String;)V
    const/4 v3, 0x3
    iget-object v4, v1, Lpa/c;->i:Ljava/lang/String;
    invoke-interface {v2, v3, v4}, Lw5/c;->z(ILjava/lang/String;)V
    const/4 v3, 0x4
    iget-wide v4, v1, Lpa/c;->g:J
    invoke-interface {v2, v3, v4, v5}, Lw5/c;->a(IJ)V
    invoke-interface {v2}, Lw5/c;->k0()Z
    :try_end
    .catchall {:try_start .. :try_end} :failure
    const/4 v3, 0x0
    invoke-static {v2, v3}, Lmc/d;->f(Ljava/lang/AutoCloseable;Ljava/lang/Throwable;)V

    invoke-static {p1, v1, v6}, Lcom/supertws/dubokutv/RoomClock;->write(Lw5/a;Lpa/c;Lcom/supertws/dubokutv/SyncVersion;)V

    :done
    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v0
    return-object v0

    :failure
    move-exception v3
    invoke-static {v2, v3}, Lmc/d;->f(Ljava/lang/AutoCloseable;Ljava/lang/Throwable;)V
    throw v3
.end method
