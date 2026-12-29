.class final Lcom/supertws/dubokutv/SyncVersionSqlStore;
.super Ljava/lang/Object;
.source "SyncVersionSqlStore.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;
    }
.end annotation


# static fields
.field private static final PREFS:Ljava/lang/String; = "r2_sync_clock"

.field private static final ROW:Ljava/lang/String; = "row."

.field private static final TABLE:Ljava/lang/String; = "cloud_sync_versions"


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V
    .locals 1

    .line 79
    const-string v0, "CREATE TABLE IF NOT EXISTS cloud_sync_versions(rowKey TEXT PRIMARY KEY NOT NULL,utcMillis INTEGER NOT NULL,logicalCounter INTEGER NOT NULL,deviceId TEXT NOT NULL,recordModifiedAt INTEGER NOT NULL)"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 80
    return-void
.end method

.method static get(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;
    .locals 9

    .line 49
    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 50
    invoke-static {p1, p2}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 51
    invoke-static {p0, p1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;

    move-result-object p2

    .line 52
    const-wide/16 v0, 0x0

    if-nez p2, :cond_0

    .line 53
    new-instance p2, Lcom/supertws/dubokutv/SyncVersion;

    invoke-static {v0, v1, p3, p4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    const-wide/16 v5, 0x0

    move-object v2, p2

    move-object v7, p5

    invoke-direct/range {v2 .. v7}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    .line 54
    invoke-static {p0, p1, p2, p3, p4}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 55
    return-object p2

    .line 57
    :cond_0
    iget-wide v2, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    cmp-long v4, v2, v0

    if-nez v4, :cond_1

    .line 58
    iget-object p5, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    invoke-static {p0, p1, p5, p3, p4}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 59
    iget-object p0, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    return-object p0

    .line 61
    :cond_1
    iget-wide v0, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    cmp-long v2, p3, v0

    if-lez v2, :cond_2

    .line 64
    new-instance v0, Lcom/supertws/dubokutv/SyncVersion;

    iget-object p2, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v1, p2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v1, v2, p3, p4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    const-wide v6, 0x1fffffffffffffL

    move-object v3, v0

    move-object v8, p5

    invoke-direct/range {v3 .. v8}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    .line 66
    invoke-static {p0, p1, v0, p3, p4}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 67
    return-object v0

    .line 69
    :cond_2
    iget-object p0, p2, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    return-object p0
.end method

.method static migrateLegacy(Landroid/content/Context;)V
    .locals 6

    .line 20
    const-string v0, "row."

    if-nez p0, :cond_0

    return-void

    .line 21
    :cond_0
    nop

    .line 23
    const/4 v1, 0x0

    :try_start_0
    const-string v2, "record_database"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3, v1}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v1

    .line 24
    invoke-static {v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 25
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    const-string v2, "r2_sync_clock"

    invoke-virtual {p0, v2, v3}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    .line 26
    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 28
    :try_start_1
    invoke-interface {p0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :cond_1
    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_5

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/Map$Entry;

    .line 29
    invoke-interface {v2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 30
    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    .line 31
    invoke-virtual {v3, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1

    instance-of v4, v2, Ljava/lang/String;

    if-nez v4, :cond_2

    goto :goto_0

    .line 32
    :cond_2
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    .line 33
    invoke-static {v1, v3}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;

    move-result-object v4
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v4, :cond_3

    goto :goto_0

    .line 35
    :cond_3
    :try_start_2
    new-instance v4, Lorg/json/JSONObject;

    check-cast v2, Ljava/lang/String;

    invoke-direct {v4, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-static {v4}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v2

    .line 39
    if-eqz v2, :cond_4

    const-wide/16 v4, 0x0

    invoke-static {v1, v3, v2, v4, v5}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 40
    :catch_0
    move-exception v2

    :cond_4
    :goto_1
    nop

    .line 41
    goto :goto_0

    .line 42
    :cond_5
    :try_start_3
    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 43
    :try_start_4
    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    .line 44
    if-eqz v1, :cond_6

    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 45
    :cond_6
    return-void

    .line 43
    :catchall_0
    move-exception p0

    :try_start_5
    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    throw p0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    .line 44
    :catchall_1
    move-exception p0

    if-eqz v1, :cond_7

    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    :cond_7
    throw p0
.end method

.method private static read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;
    .locals 7

    .line 83
    const-string v0, "SELECT utcMillis,logicalCounter,deviceId,recordModifiedAt FROM cloud_sync_versions WHERE rowKey = ? LIMIT 1"

    filled-new-array {p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object p0

    .line 85
    :try_start_0
    invoke-interface {p0}, Landroid/database/Cursor;->moveToFirst()Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez p1, :cond_0

    .line 87
    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    .line 85
    const/4 p0, 0x0

    return-object p0

    .line 86
    :cond_0
    :try_start_1
    new-instance p1, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;

    new-instance v6, Lcom/supertws/dubokutv/SyncVersion;

    const/4 v0, 0x0

    invoke-interface {p0, v0}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v1

    const/4 v0, 0x1

    invoke-interface {p0, v0}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v3

    const/4 v0, 0x2

    invoke-interface {p0, v0}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v5

    move-object v0, v6

    invoke-direct/range {v0 .. v5}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    const/4 v0, 0x3

    invoke-interface {p0, v0}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v0

    invoke-direct {p1, v6, v0, v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;-><init>(Lcom/supertws/dubokutv/SyncVersion;J)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 87
    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    .line 86
    return-object p1

    .line 87
    :catchall_0
    move-exception p1

    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    throw p1
.end method

.method static rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V
    .locals 0

    .line 74
    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 75
    invoke-static {p1, p2}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p0, p1, p3, p4, p5}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 76
    return-void
.end method

.method private static rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 97
    :try_start_0
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 98
    const-string v2, ""

    if-nez p0, :cond_0

    move-object p0, v2

    :cond_0
    :try_start_1
    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v1, "\u0000"

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    if-nez p1, :cond_1

    move-object p1, v2

    :cond_1
    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string p1, "UTF-8"

    invoke-virtual {p0, p1}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    .line 99
    const/16 p1, 0xb

    invoke-static {p0, p1}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    return-object p0

    .line 100
    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "sync_key_unavailable"

    invoke-direct {p1, v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1
.end method

.method private static write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V
    .locals 3

    .line 91
    const/4 v0, 0x5

    new-array v0, v0, [Ljava/lang/Object;

    const/4 v1, 0x0

    aput-object p1, v0, v1

    iget-wide v1, p2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    .line 92
    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p1

    const/4 v1, 0x1

    aput-object p1, v0, v1

    iget-wide v1, p2, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p1

    const/4 v1, 0x2

    aput-object p1, v0, v1

    const/4 p1, 0x3

    iget-object p2, p2, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    aput-object p2, v0, p1

    const-wide/16 p1, 0x0

    invoke-static {p1, p2, p3, p4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p1

    invoke-static {p1, p2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p1

    const/4 p2, 0x4

    aput-object p1, v0, p2

    .line 91
    const-string p1, "INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt) VALUES(?,?,?,?,?)"

    invoke-virtual {p0, p1, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;[Ljava/lang/Object;)V

    .line 93
    return-void
.end method
