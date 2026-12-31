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

.field private static final SQL_MIGRATED:Ljava/lang/String; = "sql_version_migrated"

.field private static final TABLE:Ljava/lang/String; = "cloud_sync_versions"

.field static final UPSERT:Ljava/lang/String; = "INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt,rowName,rowDetail) VALUES(?,?,?,?,?,?,?)"


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 18
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static deleteOrphans(Landroid/database/sqlite/SQLiteDatabase;)V
    .locals 1

    .line 108
    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 109
    const-string v0, "INSERT OR IGNORE INTO cloud_sync_version_deletions(rowName,rowDetail) SELECT rowName,rowDetail FROM cloud_sync_versions WHERE rowName != \'\' AND NOT EXISTS (SELECT 1 FROM records WHERE records.name = cloud_sync_versions.rowName AND records.detailPageUrl = cloud_sync_versions.rowDetail)"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 110
    const-string v0, "DELETE FROM cloud_sync_versions WHERE rowName != \'\' AND NOT EXISTS (SELECT 1 FROM records WHERE records.name = cloud_sync_versions.rowName AND records.detailPageUrl = cloud_sync_versions.rowDetail)"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 111
    return-void
.end method

.method private static ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V
    .locals 1

    .line 114
    const-string v0, "CREATE TABLE IF NOT EXISTS cloud_sync_versions(rowKey TEXT PRIMARY KEY NOT NULL,utcMillis INTEGER NOT NULL,logicalCounter INTEGER NOT NULL,deviceId TEXT NOT NULL,recordModifiedAt INTEGER NOT NULL,rowName TEXT NOT NULL DEFAULT \'\',rowDetail TEXT NOT NULL DEFAULT \'\')"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 115
    :try_start_0
    const-string v0, "ALTER TABLE cloud_sync_versions ADD COLUMN rowName TEXT NOT NULL DEFAULT \'\'"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    move-exception v0

    .line 116
    :goto_0
    :try_start_1
    const-string v0, "ALTER TABLE cloud_sync_versions ADD COLUMN rowDetail TEXT NOT NULL DEFAULT \'\'"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_1

    :catch_1
    move-exception v0

    .line 117
    :goto_1
    const-string v0, "CREATE TABLE IF NOT EXISTS cloud_sync_version_deletions(rowName TEXT NOT NULL,rowDetail TEXT NOT NULL,PRIMARY KEY(rowName,rowDetail))"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 118
    const-string v0, "CREATE TRIGGER IF NOT EXISTS cloud_sync_versions_cleanup AFTER DELETE ON records BEGIN INSERT OR IGNORE INTO cloud_sync_version_deletions(rowName,rowDetail) SELECT rowName,rowDetail FROM cloud_sync_versions WHERE rowName = OLD.name AND rowDetail = OLD.detailPageUrl AND NOT EXISTS (SELECT 1 FROM records WHERE name = OLD.name AND detailPageUrl = OLD.detailPageUrl); DELETE FROM cloud_sync_versions WHERE rowName = OLD.name AND rowDetail = OLD.detailPageUrl AND NOT EXISTS (SELECT 1 FROM records WHERE name = OLD.name AND detailPageUrl = OLD.detailPageUrl); END"

    invoke-virtual {p0, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 119
    return-void
.end method

.method static get(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;
    .locals 15

    .line 76
    move-wide/from16 v3, p3

    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 77
    invoke-static/range {p1 .. p2}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 78
    move-object v0, p0

    invoke-static {p0, v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;

    move-result-object v7

    .line 79
    const-wide/16 v5, 0x0

    if-nez v7, :cond_0

    .line 80
    new-instance v7, Lcom/supertws/dubokutv/SyncVersion;

    invoke-static {v5, v6, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v9

    const-wide/16 v11, 0x0

    move-object v8, v7

    move-object/from16 v13, p5

    invoke-direct/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    .line 81
    move-object v0, p0

    move-object v2, v7

    move-wide/from16 v3, p3

    move-object/from16 v5, p1

    move-object/from16 v6, p2

    invoke-static/range {v0 .. v6}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V

    .line 82
    return-object v7

    .line 84
    :cond_0
    iget-wide v8, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    cmp-long v2, v8, v5

    if-nez v2, :cond_1

    .line 85
    iget-object v2, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    move-object v0, p0

    move-wide/from16 v3, p3

    move-object/from16 v5, p1

    move-object/from16 v6, p2

    invoke-static/range {v0 .. v6}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V

    .line 86
    iget-object v0, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    return-object v0

    .line 88
    :cond_1
    iget-wide v5, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    cmp-long v2, v3, v5

    if-lez v2, :cond_2

    .line 91
    new-instance v14, Lcom/supertws/dubokutv/SyncVersion;

    iget-object v2, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v5, v2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    invoke-static {v5, v6, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v9

    const-wide v11, 0x1fffffffffffffL

    move-object v8, v14

    move-object/from16 v13, p5

    invoke-direct/range {v8 .. v13}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    .line 93
    move-object v0, p0

    move-object v2, v14

    move-wide/from16 v3, p3

    move-object/from16 v5, p1

    move-object/from16 v6, p2

    invoke-static/range {v0 .. v6}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V

    .line 94
    return-object v14

    .line 96
    :cond_2
    iget-object v0, v7, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    return-object v0
.end method

.method static declared-synchronized migrateLegacy(Landroid/content/Context;)V
    .locals 13

    const-class v0, Lcom/supertws/dubokutv/SyncVersionSqlStore;

    monitor-enter v0

    .line 21
    if-nez p0, :cond_0

    monitor-exit v0

    return-void

    .line 22
    :cond_0
    nop

    .line 24
    const/4 v1, 0x0

    :try_start_0
    const-string v2, "record_database"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3, v1}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 25
    :try_start_1
    invoke-static {v2}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 26
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    const-string v4, "r2_sync_clock"

    invoke-virtual {p0, v4, v3}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    .line 27
    const-string v4, "1"

    const-string v5, "sql_version_migrated"

    const-string v6, "0"

    invoke-interface {p0, v5, v6}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    const/4 v11, 0x1

    if-nez v4, :cond_1

    const/4 v12, 0x1

    goto :goto_0

    :cond_1
    const/4 v12, 0x0

    .line 28
    :goto_0
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    .line 30
    :try_start_2
    const-string v4, "SELECT rowName,rowDetail FROM cloud_sync_version_deletions"

    invoke-virtual {v2, v4, v1}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 32
    move-object v5, v1

    .line 33
    :goto_1
    :try_start_3
    invoke-interface {v4}, Landroid/database/Cursor;->moveToNext()Z

    move-result v6

    if-eqz v6, :cond_3

    .line 34
    if-nez v5, :cond_2

    invoke-interface {p0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v5

    .line 35
    :cond_2
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "row."

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-interface {v4, v3}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v7

    invoke-interface {v4, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    invoke-static {v7, v8}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v5, v6}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v6

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "used."

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    .line 36
    invoke-interface {v4, v3}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    invoke-interface {v4, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    invoke-static {v8, v9}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-interface {v6, v7}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_1

    .line 39
    :cond_3
    if-eqz v5, :cond_5

    invoke-interface {v5}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v5

    if-eqz v5, :cond_4

    goto :goto_2

    :cond_4
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v1, "sync_cleanup_failed"

    invoke-direct {p0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 40
    :cond_5
    :goto_2
    :try_start_4
    invoke-interface {v4}, Landroid/database/Cursor;->close()V

    .line 41
    const-string v4, "DELETE FROM cloud_sync_version_deletions"

    invoke-virtual {v2, v4}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 42
    const-string v4, "SELECT name,detailPageUrl,modifiedAt FROM records"

    invoke-virtual {v2, v4, v1}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 44
    :goto_3
    :try_start_5
    invoke-interface {v1}, Landroid/database/Cursor;->moveToNext()Z

    move-result v4

    if-eqz v4, :cond_a

    .line 45
    invoke-interface {v1, v3}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    invoke-interface {v1, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    .line 46
    invoke-static {v9, v10}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 47
    invoke-static {v2, v5}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;

    move-result-object v4

    .line 48
    if-eqz v4, :cond_6

    .line 49
    iget-object v6, v4, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->version:Lcom/supertws/dubokutv/SyncVersion;

    iget-wide v7, v4, Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;->recordModifiedAt:J

    move-object v4, v2

    invoke-static/range {v4 .. v10}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V

    .line 50
    goto :goto_3

    .line 52
    :cond_6
    if-nez v12, :cond_7

    goto :goto_3

    .line 53
    :cond_7
    invoke-interface {p0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v4

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "row."

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v4, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    .line 54
    instance-of v6, v4, Ljava/lang/String;
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    if-nez v6, :cond_8

    goto :goto_3

    .line 57
    :cond_8
    :try_start_6
    new-instance v6, Lorg/json/JSONObject;

    check-cast v4, Ljava/lang/String;

    invoke-direct {v6, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-static {v6}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v6
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    .line 58
    nop

    .line 60
    if-eqz v6, :cond_9

    const-wide/16 v7, 0x0

    move-object v4, v2

    :try_start_7
    invoke-static/range {v4 .. v10}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    .line 61
    :cond_9
    goto :goto_3

    .line 58
    :catch_0
    move-exception v4

    goto :goto_3

    .line 62
    :cond_a
    :try_start_8
    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    .line 65
    const-string v1, "DELETE FROM cloud_sync_versions WHERE rowName = \'\'"

    invoke-virtual {v2, v1}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;)V

    .line 66
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    .line 67
    :try_start_9
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 70
    invoke-interface {p0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    const-string v1, "sql_version_migrated"

    const-string v3, "1"

    invoke-interface {p0, v1, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    invoke-interface {p0}, Landroid/content/SharedPreferences$Editor;->apply()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 71
    if-eqz v2, :cond_b

    :try_start_a
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 72
    :cond_b
    monitor-exit v0

    return-void

    .line 62
    :catchall_0
    move-exception p0

    :try_start_b
    invoke-interface {v1}, Landroid/database/Cursor;->close()V

    throw p0

    .line 40
    :catchall_1
    move-exception p0

    invoke-interface {v4}, Landroid/database/Cursor;->close()V

    throw p0
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_2

    .line 67
    :catchall_2
    move-exception p0

    :try_start_c
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    throw p0
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_3

    .line 71
    :catchall_3
    move-exception p0

    move-object v1, v2

    goto :goto_4

    :catchall_4
    move-exception p0

    :goto_4
    if-eqz v1, :cond_c

    :try_start_d
    invoke-virtual {v1}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    :cond_c
    throw p0
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    .line 20
    :catchall_5
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method private static read(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;)Lcom/supertws/dubokutv/SyncVersionSqlStore$DbVersion;
    .locals 7

    .line 122
    const-string v0, "SELECT utcMillis,logicalCounter,deviceId,recordModifiedAt FROM cloud_sync_versions WHERE rowKey = ? LIMIT 1"

    filled-new-array {p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object p0

    .line 124
    :try_start_0
    invoke-interface {p0}, Landroid/database/Cursor;->moveToFirst()Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez p1, :cond_0

    .line 126
    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    .line 124
    const/4 p0, 0x0

    return-object p0

    .line 125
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

    .line 126
    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    .line 125
    return-object p1

    .line 126
    :catchall_0
    move-exception p1

    invoke-interface {p0}, Landroid/database/Cursor;->close()V

    throw p1
.end method

.method static rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V
    .locals 7

    .line 101
    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->ensureTable(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 102
    invoke-static {p1, p2}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    move-object v0, p0

    move-object v2, p3

    move-wide v3, p4

    move-object v5, p1

    move-object v6, p2

    invoke-static/range {v0 .. v6}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V

    .line 103
    invoke-static {p0}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->deleteOrphans(Landroid/database/sqlite/SQLiteDatabase;)V

    .line 104
    return-void
.end method

.method static rowKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 138
    :try_start_0
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 139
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

    .line 140
    const/16 p1, 0xb

    invoke-static {p0, p1}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    return-object p0

    .line 141
    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "sync_key_unavailable"

    invoke-direct {p1, v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1
.end method

.method private static write(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;JLjava/lang/String;Ljava/lang/String;)V
    .locals 3

    .line 132
    const/4 v0, 0x7

    new-array v0, v0, [Ljava/lang/Object;

    const/4 v1, 0x0

    aput-object p1, v0, v1

    iget-wide v1, p2, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    .line 133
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

    const-string p1, ""

    if-nez p5, :cond_0

    move-object p5, p1

    :cond_0
    const/4 p2, 0x5

    aput-object p5, v0, p2

    if-nez p6, :cond_1

    move-object p6, p1

    :cond_1
    const/4 p1, 0x6

    aput-object p6, v0, p1

    .line 132
    const-string p1, "INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt,rowName,rowDetail) VALUES(?,?,?,?,?,?,?)"

    invoke-virtual {p0, p1, v0}, Landroid/database/sqlite/SQLiteDatabase;->execSQL(Ljava/lang/String;[Ljava/lang/Object;)V

    .line 134
    return-void
.end method
