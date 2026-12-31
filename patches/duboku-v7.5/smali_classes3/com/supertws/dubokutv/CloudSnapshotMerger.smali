.class final Lcom/supertws/dubokutv/CloudSnapshotMerger;
.super Ljava/lang/Object;
.source "CloudSnapshotMerger.java"


# static fields
.field private static final MAX_URL_LENGTH:I = 0x800


# direct methods
.method constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static containsExampleHost(Ljava/lang/String;)Z
    .locals 1

    .line 40
    if-eqz p0, :cond_0

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    const-string v0, "example.com"

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method static isHttpUrl(Ljava/lang/String;)Z
    .locals 3

    .line 24
    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    .line 25
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 26
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_7

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x800

    if-gt v1, v2, :cond_7

    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->containsExampleHost(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_2

    .line 27
    :cond_1
    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v1

    .line 28
    const-string v2, "https://"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v1, 0x8

    goto :goto_0

    :cond_2
    const-string v2, "http://"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_3

    const/4 v1, 0x7

    goto :goto_0

    :cond_3
    const/4 v1, -0x1

    .line 29
    :goto_0
    if-ltz v1, :cond_6

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    if-gt v2, v1, :cond_4

    goto :goto_1

    .line 30
    :cond_4
    invoke-virtual {p0, v1}, Ljava/lang/String;->charAt(I)C

    move-result p0

    .line 31
    const/16 v1, 0x2f

    if-eq p0, v1, :cond_5

    const/16 v1, 0x3f

    if-eq p0, v1, :cond_5

    const/16 v1, 0x23

    if-eq p0, v1, :cond_5

    invoke-static {p0}, Ljava/lang/Character;->isWhitespace(C)Z

    move-result p0

    if-nez p0, :cond_5

    const/4 v0, 0x1

    :cond_5
    return v0

    .line 29
    :cond_6
    :goto_1
    return v0

    .line 26
    :cond_7
    :goto_2
    return v0
.end method

.method static isValidProgressFields(Ljava/lang/String;JJJLjava/lang/String;Ljava/lang/String;)Z
    .locals 2

    .line 18
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_0

    const-wide/16 v0, 0x0

    cmp-long p0, p1, v0

    if-ltz p0, :cond_0

    cmp-long p0, p3, v0

    if-ltz p0, :cond_0

    cmp-long p0, p5, v0

    if-ltz p0, :cond_0

    .line 20
    invoke-static {p7}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->containsExampleHost(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    invoke-static {p8}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->containsExampleHost(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 18
    :goto_0
    return p0
.end method

.method static merge(Lorg/json/JSONObject;)Z
    .locals 58

    .line 44
    move-object/from16 v0, p0

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->getAppContext()Landroid/content/Context;

    move-result-object v1

    .line 45
    const-string v2, "records"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    .line 46
    if-eqz v1, :cond_1a

    if-eqz v2, :cond_1a

    .line 47
    nop

    .line 48
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    .line 49
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 50
    const-string v5, "deviceId"

    const-string v6, ""

    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 51
    invoke-static {v1}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v5

    invoke-virtual {v5}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v5

    .line 54
    invoke-static {v1}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->migrateLegacy(Landroid/content/Context;)V

    .line 55
    invoke-static {v1}, Lcom/supertws/dubokutv/LanSyncManager;->prepareRemote(Landroid/content/Context;)V

    .line 56
    const-class v13, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v13

    .line 57
    :try_start_0
    const-string v6, "record_database"

    const/4 v14, 0x0

    const/4 v15, 0x0

    invoke-virtual {v1, v6, v15, v14}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_9

    .line 59
    :try_start_1
    invoke-virtual {v6}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 61
    const/4 v12, 0x0

    const/16 v16, 0x0

    :goto_0
    :try_start_2
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v7

    if-ge v12, v7, :cond_15

    .line 62
    invoke-virtual {v2, v12}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v7

    .line 63
    if-eqz v7, :cond_14

    .line 64
    const-string v8, "name"

    const-string v9, ""

    invoke-virtual {v7, v8, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    const-string v9, "detailPageUrl"

    const-string v10, ""

    invoke-virtual {v7, v9, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 65
    const-string v9, "videoPageUrl"

    const-string v11, ""

    invoke-virtual {v7, v9, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    const-string v9, "episode"

    const-string v14, ""

    invoke-virtual {v7, v9, v14}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    .line 66
    const-string v9, "progressInMillis"

    move-object/from16 v30, v1

    move-object/from16 v31, v2

    const-wide/16 v1, -0x1

    invoke-virtual {v7, v9, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v32

    const-string v9, "durationInMillis"

    invoke-virtual {v7, v9, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v34

    .line 67
    const-string v9, "modifiedAt"

    invoke-virtual {v7, v9, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v1

    const-string v9, "createdAt"

    move-object/from16 v36, v3

    move-object/from16 v37, v4

    const-wide/16 v3, 0x0

    invoke-virtual {v7, v9, v3, v4}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v38

    .line 68
    move-object/from16 v19, v8

    move-wide/from16 v20, v32

    move-wide/from16 v22, v34

    move-wide/from16 v24, v1

    move-object/from16 v26, v10

    move-object/from16 v27, v11

    invoke-static/range {v19 .. v27}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isValidProgressFields(Ljava/lang/String;JJJLjava/lang/String;Ljava/lang/String;)Z

    move-result v9

    if-nez v9, :cond_0

    move-object/from16 v29, v0

    move-object/from16 v57, v6

    move/from16 v21, v12

    move-object/from16 v22, v13

    goto/16 :goto_7

    .line 69
    :cond_0
    invoke-static {v10}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isHttpUrl(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-virtual {v10}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v9

    goto :goto_1

    :cond_1
    const-string v9, ""

    .line 70
    :goto_1
    const-string v3, "clockVersion"

    invoke-virtual {v7, v3}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    invoke-static {v3}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v3

    .line 71
    if-nez v3, :cond_2

    new-instance v3, Lcom/supertws/dubokutv/SyncVersion;

    const-wide/16 v21, 0x0

    move-object v4, v7

    move-object v7, v3

    move-object/from16 v17, v3

    move-object v15, v8

    move-object v3, v9

    move-object/from16 v18, v14

    const/4 v14, 0x2

    move-wide v8, v1

    move-object/from16 v40, v10

    move-object/from16 v41, v11

    move-wide/from16 v10, v21

    move/from16 v21, v12

    move-object v12, v0

    invoke-direct/range {v7 .. v12}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    move-object/from16 v12, v17

    goto :goto_2

    :cond_2
    move-object v4, v7

    move-object v15, v8

    move-object/from16 v40, v10

    move-object/from16 v41, v11

    move/from16 v21, v12

    move-object/from16 v18, v14

    const/4 v14, 0x2

    move-object v7, v3

    move-object v3, v9

    move-object v12, v7

    .line 72
    :goto_2
    const-string v7, "SELECT id,episode,progressInMillis,modifiedAt,durationInMillis,videoPageUrl,detailPageUrl,posterUrl,createdAt FROM records WHERE name = ? OR (detailPageUrl != \'\' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1"

    filled-new-array {v15, v3}, [Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v6, v7, v8}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    .line 73
    nop

    .line 74
    nop

    .line 76
    :try_start_3
    invoke-interface {v7}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    const/4 v11, 0x6

    if-eqz v8, :cond_3

    .line 77
    const/4 v8, 0x0

    invoke-interface {v7, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    const/4 v8, 0x1

    invoke-interface {v7, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    invoke-interface {v7, v14}, Landroid/database/Cursor;->getLong(I)J

    const/4 v10, 0x3

    invoke-interface {v7, v10}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v25

    .line 78
    const/4 v8, 0x4

    invoke-interface {v7, v8}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v27

    const/4 v8, 0x5

    invoke-interface {v7, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v17

    invoke-interface {v7, v11}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v8

    const/4 v10, 0x7

    invoke-interface {v7, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    const/16 v11, 0x8

    invoke-interface {v7, v11}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v43
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_4

    move-object v11, v8

    move-object/from16 v8, v17

    goto :goto_3

    .line 76
    :cond_3
    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v11, 0x0

    const-wide/16 v25, 0x0

    const-wide/16 v27, 0x0

    const-wide/16 v43, 0x0

    .line 80
    :goto_3
    :try_start_4
    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    .line 81
    nop

    .line 82
    if-eqz v11, :cond_5

    invoke-virtual {v11}, Ljava/lang/String;->isEmpty()Z

    move-result v7
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    if-eqz v7, :cond_4

    goto :goto_4

    :cond_4
    move-object v3, v11

    .line 81
    :cond_5
    :goto_4
    move-object v7, v6

    move-object v14, v7

    move-object v7, v15

    move-object/from16 v29, v0

    move-object v0, v8

    const/16 v42, 0x4

    move-object v8, v3

    move-wide/from16 v45, v1

    move-object v3, v9

    move-object v1, v10

    const/4 v2, 0x3

    move-wide/from16 v9, v25

    move-object v2, v11

    move-object v11, v5

    :try_start_5
    invoke-static/range {v6 .. v11}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->get(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v6

    .line 83
    iget-wide v7, v12, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v9, v12, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v11, v12, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    move-object/from16 v25, v12

    move-object/from16 v22, v13

    :try_start_6
    iget-wide v12, v6, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    move-object/from16 v57, v14

    move-object/from16 v26, v15

    :try_start_7
    iget-wide v14, v6, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v6, v6, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v47, v7

    move-wide/from16 v49, v9

    move-object/from16 v51, v11

    move-wide/from16 v52, v12

    move-wide/from16 v54, v14

    move-object/from16 v56, v6

    invoke-static/range {v47 .. v56}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v6

    .line 85
    if-eqz v3, :cond_7

    if-lez v6, :cond_6

    goto :goto_5

    :cond_6
    const/4 v6, 0x0

    goto :goto_6

    :cond_7
    :goto_5
    const/4 v6, 0x1

    .line 86
    :goto_6
    if-nez v6, :cond_8

    .line 61
    :goto_7
    move-object/from16 v0, v36

    move-object/from16 v1, v37

    move-object/from16 v13, v57

    const/4 v3, 0x0

    goto/16 :goto_f

    .line 87
    :cond_8
    const-string v6, "posterUrl"

    const-string v7, ""

    invoke-virtual {v4, v6, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6, v1}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 88
    move-object/from16 v6, v40

    invoke-static {v6, v2}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 89
    move-object/from16 v6, v41

    invoke-static {v6, v0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 90
    new-instance v6, Landroid/content/ContentValues;

    invoke-direct {v6}, Landroid/content/ContentValues;-><init>()V

    .line 91
    const-string v7, "id"

    const-string v8, ""

    invoke-virtual {v4, v7, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 92
    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_b

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_b

    .line 93
    const-string v7, "SELECT name FROM records WHERE id = ? LIMIT 1"

    filled-new-array {v4}, [Ljava/lang/String;

    move-result-object v8
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    move-object/from16 v13, v57

    :try_start_8
    invoke-virtual {v13, v7, v8}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v7
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_5

    .line 95
    :try_start_9
    invoke-interface {v7}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v8

    if-eqz v8, :cond_9

    const/4 v8, 0x0

    invoke-interface {v7, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v9

    move-object/from16 v14, v26

    invoke-virtual {v14, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_a

    const-string v4, ""
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_0

    goto :goto_8

    :cond_9
    move-object/from16 v14, v26

    .line 96
    :cond_a
    :goto_8
    :try_start_a
    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    move-object v8, v4

    goto :goto_9

    :catchall_0
    move-exception v0

    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    throw v0

    .line 92
    :cond_b
    move-object/from16 v14, v26

    move-object/from16 v13, v57

    .line 98
    move-object v8, v4

    :goto_9
    const-string v4, "id"

    invoke-virtual {v8}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_c

    goto :goto_a

    :cond_c
    if-eqz v3, :cond_d

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_d

    move-object v8, v3

    goto :goto_a

    :cond_d
    move-object v8, v14

    :goto_a
    invoke-virtual {v6, v4, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 99
    const-string v4, "name"

    invoke-virtual {v6, v4, v14}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "episode"

    move-object/from16 v15, v18

    invoke-virtual {v6, v4, v15}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "progressInMillis"

    invoke-static/range {v32 .. v33}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v6, v4, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 100
    const-string v4, "durationInMillis"

    const-wide/16 v7, 0x0

    cmp-long v9, v34, v7

    if-lez v9, :cond_e

    goto :goto_b

    :cond_e
    move-wide/from16 v34, v27

    :goto_b
    invoke-static/range {v34 .. v35}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v6, v4, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 101
    move-object/from16 v4, v25

    iget-wide v7, v4, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-wide/from16 v9, v45

    invoke-static {v9, v10, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v25

    .line 102
    const-string v7, "createdAt"

    const-wide/16 v8, 0x0

    cmp-long v10, v43, v8

    if-lez v10, :cond_f

    move-wide/from16 v38, v43

    goto :goto_c

    :cond_f
    cmp-long v10, v38, v8

    if-lez v10, :cond_10

    goto :goto_c

    :cond_10
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v38

    :goto_c
    invoke-static/range {v38 .. v39}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v6, v7, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 103
    const-string v7, "modifiedAt"

    invoke-static/range {v25 .. v26}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v8

    invoke-virtual {v6, v7, v8}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    const-string v7, "videoPageUrl"

    invoke-virtual {v6, v7, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v7, "detailPageUrl"

    invoke-virtual {v6, v7, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v7, "posterUrl"

    invoke-virtual {v6, v7, v1}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 104
    if-nez v3, :cond_11

    move-object v1, v4

    const/4 v3, 0x0

    goto :goto_d

    :cond_11
    const-string v8, "records"

    const-string v10, "id = ?"

    filled-new-array {v3}, [Ljava/lang/String;

    move-result-object v11

    const/4 v12, 0x5

    move-object v7, v13

    move-object v9, v6

    move-object v1, v4

    invoke-virtual/range {v7 .. v12}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v3

    .line 105
    :goto_d
    if-nez v3, :cond_13

    const-string v3, "records"

    const/4 v4, 0x5

    const/4 v11, 0x0

    invoke-virtual {v13, v3, v11, v6, v4}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v6

    const-wide/16 v3, 0x0

    cmp-long v8, v6, v3

    if-ltz v8, :cond_12

    goto :goto_e

    :cond_12
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Record write failed"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_13
    const/4 v11, 0x0

    .line 108
    :goto_e
    move-object v7, v13

    move-object v8, v14

    move-object v9, v2

    move-object v10, v1

    move-object v3, v11

    move-wide/from16 v11, v25

    invoke-static/range {v7 .. v12}, Lcom/supertws/dubokutv/SyncVersionSqlStore;->rememberRemote(Landroid/database/sqlite/SQLiteDatabase;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;J)V

    .line 109
    const/4 v4, 0x6

    new-array v4, v4, [Ljava/lang/Object;

    const/4 v6, 0x0

    aput-object v14, v4, v6

    const/4 v6, 0x1

    aput-object v15, v4, v6

    invoke-static/range {v32 .. v33}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v6

    const/4 v7, 0x2

    aput-object v6, v4, v7

    const/4 v6, 0x3

    aput-object v0, v4, v6

    invoke-static/range {v25 .. v26}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    aput-object v0, v4, v42

    const/4 v0, 0x5

    aput-object v1, v4, v0

    move-object/from16 v0, v36

    invoke-virtual {v0, v4}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 110
    const/4 v4, 0x3

    new-array v4, v4, [Ljava/lang/Object;

    const/4 v6, 0x0

    aput-object v14, v4, v6

    const/4 v6, 0x1

    aput-object v2, v4, v6

    const/4 v2, 0x2

    aput-object v1, v4, v2

    move-object/from16 v1, v37

    invoke-virtual {v1, v4}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 111
    const/16 v16, 0x1

    .line 61
    :goto_f
    add-int/lit8 v12, v21, 0x1

    move-object v4, v1

    move-object v14, v3

    move-object v6, v13

    move-object/from16 v13, v22

    move-object/from16 v1, v30

    move-object/from16 v2, v31

    const/4 v15, 0x0

    move-object v3, v0

    move-object/from16 v0, v29

    goto/16 :goto_0

    .line 114
    :catchall_1
    move-exception v0

    move-object/from16 v13, v57

    goto/16 :goto_14

    :catchall_2
    move-exception v0

    goto :goto_10

    :catchall_3
    move-exception v0

    move-object/from16 v22, v13

    :goto_10
    move-object v13, v14

    goto/16 :goto_14

    .line 80
    :catchall_4
    move-exception v0

    move-object/from16 v22, v13

    move-object v13, v6

    invoke-interface {v7}, Landroid/database/Cursor;->close()V

    throw v0

    .line 63
    :cond_14
    move-object/from16 v22, v13

    move-object v13, v6

    new-instance v0, Ljava/lang/IllegalArgumentException;

    const-string v1, "Invalid record"

    invoke-direct {v0, v1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 113
    :cond_15
    move-object/from16 v30, v1

    move-object v0, v3

    move-object v1, v4

    move-object/from16 v22, v13

    const/16 v42, 0x4

    move-object v13, v6

    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 114
    :try_start_b
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    .line 115
    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_11
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_16

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, [Ljava/lang/Object;

    const/4 v4, 0x0

    aget-object v6, v3, v4

    move-object/from16 v31, v6

    check-cast v31, Ljava/lang/String;

    const/4 v4, 0x1

    aget-object v6, v3, v4

    move-object/from16 v32, v6

    check-cast v32, Ljava/lang/String;

    const/4 v4, 0x2

    aget-object v6, v3, v4

    check-cast v6, Ljava/lang/Long;

    .line 116
    invoke-virtual {v6}, Ljava/lang/Long;->longValue()J

    move-result-wide v33

    const/4 v4, 0x3

    aget-object v6, v3, v4

    move-object/from16 v35, v6

    check-cast v35, Ljava/lang/String;

    aget-object v6, v3, v42

    check-cast v6, Ljava/lang/Long;

    invoke-virtual {v6}, Ljava/lang/Long;->longValue()J

    move-result-wide v36

    const/4 v6, 0x5

    aget-object v3, v3, v6

    move-object/from16 v38, v3

    check-cast v38, Lcom/supertws/dubokutv/SyncVersion;

    .line 115
    invoke-static/range {v31 .. v38}, Lcom/supertws/dubokutv/LanSyncManager;->acceptRemote(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;JLcom/supertws/dubokutv/SyncVersion;)V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_7

    goto :goto_11

    .line 117
    :cond_16
    :try_start_c
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 118
    monitor-exit v22
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_a

    .line 121
    invoke-virtual {v1}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_12
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_17

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [Ljava/lang/Object;

    const/4 v3, 0x0

    aget-object v4, v2, v3

    check-cast v4, Ljava/lang/String;

    const/4 v3, 0x1

    aget-object v6, v2, v3

    check-cast v6, Ljava/lang/String;

    const/4 v7, 0x2

    aget-object v2, v2, v7

    check-cast v2, Lcom/supertws/dubokutv/SyncVersion;

    move-object/from16 v8, v30

    invoke-static {v8, v4, v6, v2, v5}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    goto :goto_12

    .line 123
    :cond_17
    invoke-virtual {v0}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_13
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_18

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [Ljava/lang/Object;

    const/4 v2, 0x0

    aget-object v3, v1, v2

    check-cast v3, Ljava/lang/String;

    const/4 v4, 0x5

    aget-object v1, v1, v4

    check-cast v1, Lcom/supertws/dubokutv/SyncVersion;

    invoke-static {v3, v1}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;)V

    goto :goto_13

    .line 124
    :cond_18
    if-eqz v16, :cond_19

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 125
    :cond_19
    return v16

    .line 114
    :catchall_5
    move-exception v0

    goto :goto_14

    :catchall_6
    move-exception v0

    move-object/from16 v22, v13

    move-object v13, v6

    :goto_14
    :try_start_d
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    throw v0
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    .line 117
    :catchall_7
    move-exception v0

    goto :goto_15

    :catchall_8
    move-exception v0

    move-object/from16 v22, v13

    move-object v13, v6

    :goto_15
    :try_start_e
    invoke-virtual {v13}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    throw v0

    .line 118
    :catchall_9
    move-exception v0

    move-object/from16 v22, v13

    :goto_16
    monitor-exit v22
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_a

    throw v0

    :catchall_a
    move-exception v0

    goto :goto_16

    .line 46
    :cond_1a
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Snapshot unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method static resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 35
    invoke-static {p0}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isHttpUrl(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 36
    :cond_0
    if-eqz p1, :cond_1

    goto :goto_0

    :cond_1
    const-string p1, ""

    :goto_0
    return-object p1
.end method
