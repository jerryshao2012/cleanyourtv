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

    move-result-object v6

    .line 45
    const-string v1, "records"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v7

    .line 46
    if-eqz v6, :cond_17

    if-eqz v7, :cond_17

    .line 47
    nop

    .line 48
    new-instance v8, Ljava/util/ArrayList;

    invoke-direct {v8}, Ljava/util/ArrayList;-><init>()V

    .line 49
    new-instance v9, Ljava/util/ArrayList;

    invoke-direct {v9}, Ljava/util/ArrayList;-><init>()V

    .line 50
    const-string v1, "deviceId"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v16

    .line 51
    invoke-static {v6}, Lcom/supertws/dubokutv/FamilyIdentity;->get(Landroid/content/Context;)Lcom/supertws/dubokutv/FamilyIdentity;

    move-result-object v0

    invoke-virtual {v0}, Lcom/supertws/dubokutv/FamilyIdentity;->deviceId()Ljava/lang/String;

    move-result-object v5

    .line 52
    const-class v17, Lcom/supertws/dubokutv/LanSyncManager;

    monitor-enter v17

    .line 53
    :try_start_0
    const-string v0, "record_database"

    const/4 v3, 0x0

    const/4 v4, 0x0

    invoke-virtual {v6, v0, v4, v3}, Landroid/content/Context;->openOrCreateDatabase(Ljava/lang/String;ILandroid/database/sqlite/SQLiteDatabase$CursorFactory;)Landroid/database/sqlite/SQLiteDatabase;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 55
    :try_start_1
    invoke-virtual {v2}, Landroid/database/sqlite/SQLiteDatabase;->beginTransaction()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_5

    .line 57
    const/4 v1, 0x0

    const/16 v18, 0x0

    :goto_0
    :try_start_2
    invoke-virtual {v7}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-ge v1, v0, :cond_12

    .line 58
    invoke-virtual {v7, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v0

    .line 59
    if-eqz v0, :cond_11

    .line 60
    const-string v10, "name"

    const-string v12, ""

    invoke-virtual {v0, v10, v12}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    const-string v10, "detailPageUrl"

    const-string v3, ""

    invoke-virtual {v0, v10, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 61
    const-string v10, "videoPageUrl"

    const-string v11, ""

    invoke-virtual {v0, v10, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    const-string v10, "episode"

    const-string v13, ""

    invoke-virtual {v0, v10, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    .line 62
    const-string v10, "progressInMillis"

    const-wide/16 v14, -0x1

    invoke-virtual {v0, v10, v14, v15}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v31

    const-string v10, "durationInMillis"

    invoke-virtual {v0, v10, v14, v15}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v33

    .line 63
    const-string v10, "modifiedAt"

    invoke-virtual {v0, v10, v14, v15}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v14

    const-string v10, "createdAt"

    move-object/from16 v35, v5

    const-wide/16 v4, 0x0

    invoke-virtual {v0, v10, v4, v5}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v37

    .line 64
    move-object/from16 v19, v12

    move-wide/from16 v20, v31

    move-wide/from16 v22, v33

    move-wide/from16 v24, v14

    move-object/from16 v26, v3

    move-object/from16 v27, v11

    invoke-static/range {v19 .. v27}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isValidProgressFields(Ljava/lang/String;JJJLjava/lang/String;Ljava/lang/String;)Z

    move-result v10

    if-nez v10, :cond_0

    move/from16 v28, v1

    move-object/from16 v41, v2

    move-object/from16 v23, v7

    move-object/from16 v25, v8

    move-object/from16 v24, v9

    move-object/from16 v21, v35

    const/16 v19, 0x0

    move-object/from16 v35, v6

    goto/16 :goto_7

    .line 65
    :cond_0
    invoke-static {v3}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->isHttpUrl(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_1

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v10

    goto :goto_1

    :cond_1
    const-string v10, ""

    .line 66
    :goto_1
    const-string v4, "clockVersion"

    invoke-virtual {v0, v4}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v4

    invoke-static {v4}, Lcom/supertws/dubokutv/SyncVersionStore;->fromJson(Lorg/json/JSONObject;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v4

    .line 67
    if-nez v4, :cond_2

    new-instance v4, Lcom/supertws/dubokutv/SyncVersion;

    const-wide/16 v21, 0x0

    move-object v5, v10

    move-object v10, v4

    move-object/from16 v23, v7

    move-object/from16 v25, v8

    move-object/from16 v24, v9

    move-object v9, v11

    move-object v7, v12

    const/4 v8, 0x1

    move-wide v11, v14

    move-wide/from16 v39, v14

    move-object v15, v13

    move-wide/from16 v13, v21

    move-object/from16 v42, v15

    move-object/from16 v15, v16

    invoke-direct/range {v10 .. v15}, Lcom/supertws/dubokutv/SyncVersion;-><init>(JJLjava/lang/String;)V

    goto :goto_2

    :cond_2
    move-object/from16 v23, v7

    move-object/from16 v25, v8

    move-object/from16 v24, v9

    move-object v5, v10

    move-object v9, v11

    move-object v7, v12

    move-object/from16 v42, v13

    move-wide/from16 v39, v14

    const/4 v8, 0x1

    :goto_2
    move-object v15, v4

    .line 68
    const-string v4, "SELECT id,episode,progressInMillis,modifiedAt,durationInMillis,videoPageUrl,detailPageUrl,posterUrl,createdAt FROM records WHERE name = ? OR (detailPageUrl != \'\' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1"

    filled-new-array {v7, v5}, [Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v2, v4, v10}, Landroid/database/sqlite/SQLiteDatabase;->rawQuery(Ljava/lang/String;[Ljava/lang/String;)Landroid/database/Cursor;

    move-result-object v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 69
    nop

    .line 70
    nop

    .line 72
    :try_start_3
    invoke-interface {v4}, Landroid/database/Cursor;->moveToFirst()Z

    move-result v10

    const/4 v14, 0x5

    if-eqz v10, :cond_3

    .line 73
    const/4 v10, 0x0

    invoke-interface {v4, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v11

    invoke-interface {v4, v8}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    const/4 v13, 0x2

    invoke-interface {v4, v13}, Landroid/database/Cursor;->getLong(I)J

    const/4 v12, 0x3

    invoke-interface {v4, v12}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v21

    .line 74
    const/4 v8, 0x4

    invoke-interface {v4, v8}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v26

    invoke-interface {v4, v14}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v28

    const/4 v10, 0x6

    invoke-interface {v4, v10}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v10

    const/4 v12, 0x7

    invoke-interface {v4, v12}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;

    move-result-object v12

    const/16 v13, 0x8

    invoke-interface {v4, v13}, Landroid/database/Cursor;->getLong(I)J

    move-result-wide v29
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    move-object/from16 v13, v28

    move-object/from16 v57, v12

    move-object v12, v11

    move-object/from16 v11, v57

    goto :goto_3

    .line 72
    :cond_3
    const/4 v8, 0x4

    const/4 v10, 0x0

    const/4 v11, 0x0

    const/4 v12, 0x0

    const/4 v13, 0x0

    const-wide/16 v21, 0x0

    const-wide/16 v26, 0x0

    const-wide/16 v29, 0x0

    .line 76
    :goto_3
    :try_start_4
    invoke-interface {v4}, Landroid/database/Cursor;->close()V

    .line 77
    nop

    .line 78
    if-eqz v10, :cond_5

    invoke-virtual {v10}, Ljava/lang/String;->isEmpty()Z

    move-result v4
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    if-eqz v4, :cond_4

    goto :goto_4

    :cond_4
    move-object v5, v10

    .line 77
    :cond_5
    :goto_4
    move-object v4, v0

    move-object v0, v6

    move/from16 v28, v1

    move-object v1, v7

    move-object/from16 v41, v2

    move-object v2, v5

    move-object v14, v3

    move-object v5, v4

    const/4 v8, 0x0

    const/16 v19, 0x0

    const-wide/16 v43, 0x0

    move-wide/from16 v3, v21

    move-object v8, v5

    move-object/from16 v21, v35

    move-object/from16 v5, v21

    :try_start_5
    invoke-static/range {v0 .. v5}, Lcom/supertws/dubokutv/SyncVersionStore;->get(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)Lcom/supertws/dubokutv/SyncVersion;

    move-result-object v0

    .line 79
    iget-wide v1, v15, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    iget-wide v3, v15, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v5, v15, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-object/from16 v35, v6

    move-object/from16 v36, v7

    iget-wide v6, v0, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-object/from16 v55, v9

    move-object/from16 v56, v10

    iget-wide v9, v0, Lcom/supertws/dubokutv/SyncVersion;->logicalCounter:J

    iget-object v0, v0, Lcom/supertws/dubokutv/SyncVersion;->deviceId:Ljava/lang/String;

    move-wide/from16 v45, v1

    move-wide/from16 v47, v3

    move-object/from16 v49, v5

    move-wide/from16 v50, v6

    move-wide/from16 v52, v9

    move-object/from16 v54, v0

    invoke-static/range {v45 .. v54}, Lcom/supertws/dubokutv/SyncVersion;->compare(JJLjava/lang/String;JJLjava/lang/String;)I

    move-result v0

    .line 81
    if-eqz v12, :cond_7

    if-lez v0, :cond_6

    goto :goto_5

    :cond_6
    const/4 v4, 0x0

    goto :goto_6

    :cond_7
    :goto_5
    const/4 v4, 0x1

    .line 82
    :goto_6
    if-nez v4, :cond_8

    .line 57
    :goto_7
    move-object/from16 v1, v24

    move-object/from16 v2, v25

    move-object/from16 v10, v41

    const/4 v11, 0x0

    goto/16 :goto_d

    .line 83
    :cond_8
    const-string v0, "posterUrl"

    const-string v1, ""

    invoke-virtual {v8, v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0, v11}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 84
    move-object/from16 v10, v56

    invoke-static {v14, v10}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 85
    move-object/from16 v2, v55

    invoke-static {v2, v13}, Lcom/supertws/dubokutv/CloudSnapshotMerger;->resolveHttpUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 86
    new-instance v3, Landroid/content/ContentValues;

    invoke-direct {v3}, Landroid/content/ContentValues;-><init>()V

    .line 87
    const-string v4, "id"

    const-string v5, ""

    invoke-virtual {v8, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 88
    const-string v5, "id"

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_9

    goto :goto_8

    :cond_9
    if-eqz v12, :cond_a

    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_a

    move-object v4, v12

    goto :goto_8

    :cond_a
    move-object/from16 v4, v36

    :goto_8
    invoke-virtual {v3, v5, v4}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 89
    const-string v4, "name"

    move-object/from16 v5, v36

    invoke-virtual {v3, v4, v5}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "episode"

    move-object/from16 v6, v42

    invoke-virtual {v3, v4, v6}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "progressInMillis"

    invoke-static/range {v31 .. v32}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v3, v4, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 90
    const-string v4, "durationInMillis"

    cmp-long v7, v33, v43

    if-lez v7, :cond_b

    goto :goto_9

    :cond_b
    move-wide/from16 v33, v26

    :goto_9
    invoke-static/range {v33 .. v34}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v7

    invoke-virtual {v3, v4, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 91
    iget-wide v7, v15, Lcom/supertws/dubokutv/SyncVersion;->utcMillis:J

    move-wide/from16 v9, v39

    invoke-static {v9, v10, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v7

    .line 92
    const-string v4, "createdAt"

    cmp-long v9, v29, v43

    if-lez v9, :cond_c

    move-wide/from16 v37, v29

    goto :goto_a

    :cond_c
    cmp-long v9, v37, v43

    if-lez v9, :cond_d

    goto :goto_a

    :cond_d
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v37

    :goto_a
    invoke-static/range {v37 .. v38}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v3, v4, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    .line 93
    const-string v4, "modifiedAt"

    invoke-static {v7, v8}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v9

    invoke-virtual {v3, v4, v9}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V

    const-string v4, "videoPageUrl"

    invoke-virtual {v3, v4, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "detailPageUrl"

    invoke-virtual {v3, v4, v1}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "posterUrl"

    invoke-virtual {v3, v4, v0}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 94
    if-nez v12, :cond_e

    move-object/from16 v18, v15

    const/4 v0, 0x0

    const/4 v4, 0x5

    const/4 v9, 0x2

    goto :goto_b

    :cond_e
    const-string v11, "records"

    const-string v13, "id = ?"

    filled-new-array {v12}, [Ljava/lang/String;

    move-result-object v14

    const/4 v0, 0x5

    move-object/from16 v10, v41

    const/4 v4, 0x3

    move-object v12, v3

    const/4 v9, 0x2

    const/4 v4, 0x5

    move-object/from16 v18, v15

    move v15, v0

    invoke-virtual/range {v10 .. v15}, Landroid/database/sqlite/SQLiteDatabase;->updateWithOnConflict(Ljava/lang/String;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;I)I

    move-result v0

    .line 95
    :goto_b
    if-nez v0, :cond_10

    const-string v0, "records"
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    move-object/from16 v10, v41

    const/4 v11, 0x0

    :try_start_6
    invoke-virtual {v10, v0, v11, v3, v4}, Landroid/database/sqlite/SQLiteDatabase;->insertWithOnConflict(Ljava/lang/String;Ljava/lang/String;Landroid/content/ContentValues;I)J

    move-result-wide v12

    cmp-long v0, v12, v43

    if-ltz v0, :cond_f

    goto :goto_c

    :cond_f
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Record write failed"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_10
    move-object/from16 v10, v41

    const/4 v11, 0x0

    .line 96
    :goto_c
    new-array v0, v4, [Ljava/lang/Object;

    aput-object v5, v0, v19

    const/4 v3, 0x1

    aput-object v6, v0, v3

    invoke-static/range {v31 .. v32}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v3

    aput-object v3, v0, v9

    const/4 v3, 0x3

    aput-object v2, v0, v3

    invoke-static {v7, v8}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v2

    const/4 v3, 0x4

    aput-object v2, v0, v3

    move-object/from16 v2, v25

    invoke-virtual {v2, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 97
    const/4 v0, 0x3

    new-array v0, v0, [Ljava/lang/Object;

    aput-object v5, v0, v19

    const/4 v3, 0x1

    aput-object v1, v0, v3

    aput-object v18, v0, v9

    move-object/from16 v1, v24

    invoke-virtual {v1, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 98
    const/16 v18, 0x1

    .line 57
    :goto_d
    add-int/lit8 v0, v28, 0x1

    move-object v9, v1

    move-object v8, v2

    move-object v2, v10

    move-object v3, v11

    move-object/from16 v5, v21

    move-object/from16 v7, v23

    move-object/from16 v6, v35

    const/4 v4, 0x0

    move v1, v0

    goto/16 :goto_0

    .line 101
    :catchall_0
    move-exception v0

    move-object/from16 v10, v41

    goto/16 :goto_11

    .line 76
    :catchall_1
    move-exception v0

    move-object v10, v2

    invoke-interface {v4}, Landroid/database/Cursor;->close()V

    throw v0

    .line 59
    :cond_11
    move-object v10, v2

    new-instance v0, Ljava/lang/IllegalArgumentException;

    const-string v1, "Invalid record"

    invoke-direct {v0, v1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 100
    :cond_12
    move-object v10, v2

    move-object/from16 v21, v5

    move-object/from16 v35, v6

    move-object v2, v8

    move-object v1, v9

    const/4 v9, 0x2

    const/16 v19, 0x0

    invoke-virtual {v10}, Landroid/database/sqlite/SQLiteDatabase;->setTransactionSuccessful()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 101
    :try_start_7
    invoke-virtual {v10}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 102
    :try_start_8
    invoke-virtual {v10}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    .line 103
    monitor-exit v17
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 104
    invoke-virtual {v2}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_e
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_13

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, [Ljava/lang/Object;

    aget-object v4, v3, v19

    check-cast v4, Ljava/lang/String;

    const/4 v5, 0x4

    aget-object v3, v3, v5

    check-cast v3, Ljava/lang/Long;

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v5

    invoke-static {v4, v5, v6}, Lcom/supertws/dubokutv/LanSyncManager;->onRemoteProgress(Ljava/lang/String;J)V

    goto :goto_e

    .line 105
    :cond_13
    invoke-virtual {v1}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_f
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_14

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [Ljava/lang/Object;

    aget-object v3, v1, v19

    check-cast v3, Ljava/lang/String;

    const/4 v4, 0x1

    aget-object v5, v1, v4

    check-cast v5, Ljava/lang/String;

    aget-object v1, v1, v9

    check-cast v1, Lcom/supertws/dubokutv/SyncVersion;

    move-object/from16 v6, v21

    move-object/from16 v4, v35

    invoke-static {v4, v3, v5, v1, v6}, Lcom/supertws/dubokutv/SyncVersionStore;->rememberRemote(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Lcom/supertws/dubokutv/SyncVersion;Ljava/lang/String;)V

    goto :goto_f

    .line 107
    :cond_14
    invoke-virtual {v2}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_10
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_15

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [Ljava/lang/Object;

    aget-object v2, v1, v19

    move-object v10, v2

    check-cast v10, Ljava/lang/String;

    const/4 v2, 0x1

    aget-object v3, v1, v2

    move-object v11, v3

    check-cast v11, Ljava/lang/String;

    aget-object v3, v1, v9

    check-cast v3, Ljava/lang/Long;

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v12

    const/4 v3, 0x3

    aget-object v4, v1, v3

    move-object v14, v4

    check-cast v14, Ljava/lang/String;

    const/4 v4, 0x4

    aget-object v1, v1, v4

    check-cast v1, Ljava/lang/Long;

    invoke-virtual {v1}, Ljava/lang/Long;->longValue()J

    move-result-wide v15

    invoke-static/range {v10 .. v16}, Lcom/supertws/dubokutv/LanSyncManager;->offerCloudHandoff(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;J)V

    goto :goto_10

    .line 108
    :cond_15
    if-eqz v18, :cond_16

    invoke-static {}, Lcom/supertws/dubokutv/LanSyncManager;->bumpSyncVersion()V

    .line 109
    :cond_16
    return v18

    .line 101
    :catchall_2
    move-exception v0

    goto :goto_11

    :catchall_3
    move-exception v0

    move-object v10, v2

    :goto_11
    :try_start_9
    invoke-virtual {v10}, Landroid/database/sqlite/SQLiteDatabase;->endTransaction()V

    throw v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 102
    :catchall_4
    move-exception v0

    goto :goto_12

    :catchall_5
    move-exception v0

    move-object v10, v2

    :goto_12
    :try_start_a
    invoke-virtual {v10}, Landroid/database/sqlite/SQLiteDatabase;->close()V

    throw v0

    .line 103
    :catchall_6
    move-exception v0

    monitor-exit v17
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_6

    throw v0

    .line 46
    :cond_17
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
