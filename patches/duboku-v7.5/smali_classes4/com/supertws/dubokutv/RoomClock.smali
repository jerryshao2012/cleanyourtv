.class final Lcom/supertws/dubokutv/RoomClock;
.super Ljava/lang/Object;
.source "RoomClock.java"


# direct methods
.method constructor <init>()V
    .locals 0

    .line 5
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static next(Lw5/a;Lpa/c;)Lcom/supertws/dubokutv/SyncVersion;
    .locals 17

    .line 7
    move-object/from16 v0, p1

    .line 9
    const-string v1, "SELECT utcMillis,logicalCounter FROM cloud_sync_versions WHERE rowName = ? OR (rowDetail != \'\' AND rowDetail = ?) ORDER BY utcMillis DESC,logicalCounter DESC LIMIT 1"

    move-object/from16 v2, p0

    invoke-interface {v2, v1}, Lw5/a;->r0(Ljava/lang/String;)Lw5/c;

    move-result-object v1

    .line 11
    :try_start_0
    iget-object v2, v0, Lpa/c;->b:Ljava/lang/String;

    const/4 v3, 0x1

    invoke-interface {v1, v3, v2}, Lw5/c;->z(ILjava/lang/String;)V

    .line 12
    iget-object v2, v0, Lpa/c;->i:Ljava/lang/String;

    const/4 v4, 0x2

    invoke-interface {v1, v4, v2}, Lw5/c;->z(ILjava/lang/String;)V

    .line 13
    invoke-interface {v1}, Lw5/c;->k0()Z

    move-result v2

    if-eqz v2, :cond_0

    .line 14
    const/4 v2, 0x0

    invoke-interface {v1, v2}, Lw5/c;->getLong(I)J

    move-result-wide v4

    .line 15
    invoke-interface {v1, v3}, Lw5/c;->getLong(I)J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    move-wide v10, v2

    move-wide v8, v4

    goto :goto_0

    .line 13
    :cond_0
    const-wide/16 v4, 0x0

    move-wide v8, v4

    move-wide v10, v8

    .line 17
    :goto_0
    invoke-interface {v1}, Lw5/c;->close()V

    .line 18
    iget-wide v6, v0, Lpa/c;->g:J

    iget-wide v12, v0, Lpa/c;->g:J

    const-wide/16 v14, 0x0

    .line 19
    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v16

    .line 18
    invoke-static/range {v6 .. v16}, Lcom/supertws/dubokutv/SyncVersion;->next(JJJJJLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v0

    return-object v0

    .line 17
    :catchall_0
    move-exception v0

    invoke-interface {v1}, Lw5/c;->close()V

    throw v0
.end method

.method static write(Lw5/a;Lpa/c;Lcom/supertws/dubokutv/SyncVersion;)V
    .locals 3

    .line 23
    const-string v0, "INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt,rowName,rowDetail) VALUES(?,?,?,?,?,?,?)"

    invoke-interface {p0, v0}, Lw5/a;->r0(Ljava/lang/String;)Lw5/c;

    move-result-object p0

    .line 25
    :try_start_0
    iget-object v0, p1, Lpa/c;->b:Ljava/lang/String;

    iget-object v1, p1, Lpa/c;->i:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x1

    invoke-interface {p0, v1, v0}, Lw5/c;->z(ILjava/lang/String;)V

    .line 26
    iget-wide v0, p2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    const/4 v2, 0x2

    invoke-interface {p0, v2, v0, v1}, Lw5/c;->a(IJ)V

    .line 27
    iget-wide v0, p2, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    const/4 v2, 0x3

    invoke-interface {p0, v2, v0, v1}, Lw5/c;->a(IJ)V

    .line 28
    iget-object v0, p2, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    const/4 v1, 0x4

    invoke-interface {p0, v1, v0}, Lw5/c;->z(ILjava/lang/String;)V

    .line 29
    iget-wide v0, p1, Lpa/c;->g:J

    const/4 v2, 0x5

    invoke-interface {p0, v2, v0, v1}, Lw5/c;->a(IJ)V

    .line 30
    iget-object v0, p1, Lpa/c;->b:Ljava/lang/String;

    const/4 v1, 0x6

    invoke-interface {p0, v1, v0}, Lw5/c;->z(ILjava/lang/String;)V

    .line 31
    iget-object v0, p1, Lpa/c;->i:Ljava/lang/String;

    const/4 v1, 0x7

    invoke-interface {p0, v1, v0}, Lw5/c;->z(ILjava/lang/String;)V

    .line 32
    invoke-interface {p0}, Lw5/c;->k0()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 33
    invoke-interface {p0}, Lw5/c;->close()V

    .line 35
    invoke-static {p1, p2}, Lcom/supertws/dubokutv/LanSyncManager;->rememberWrite(Lpa/c;Lcom/supertws/dubokutv/SyncVersion;)V

    .line 36
    return-void

    .line 33
    :catchall_0
    move-exception p1

    invoke-interface {p0}, Lw5/c;->close()V

    throw p1
.end method
