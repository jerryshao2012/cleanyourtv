package com.supertws.dubokutv;

import android.content.Context;
import android.content.SharedPreferences;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import org.json.JSONObject;
import java.security.MessageDigest;
import android.util.Base64;

/** SQLite companion for per-row HLC values that must commit with progress rows. */
final class SyncVersionSqlStore {
    private static final String TABLE = "cloud_sync_versions";
    private static final String PREFS = "r2_sync_clock";
    private static final String ROW = "row.";
    private static final String SQL_MIGRATED = "sql_version_migrated";

    private SyncVersionSqlStore() { }

    static synchronized void migrateLegacy(Context context) {
        if (context == null) return;
        SQLiteDatabase db = null;
        try {
            db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
            ensureTable(db);
            SharedPreferences prefs = context.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
            boolean importLegacy = !"1".equals(prefs.getString(SQL_MIGRATED, "0"));
            db.beginTransaction();
            try {
                Cursor deleted = db.rawQuery("SELECT rowName,rowDetail FROM cloud_sync_version_deletions", null);
                try {
                    SharedPreferences.Editor cleanup = null;
                    while (deleted.moveToNext()) {
                        if (cleanup == null) cleanup = prefs.edit();
                        cleanup.remove(ROW + rowKey(deleted.getString(0), deleted.getString(1)))
                                .remove("used." + rowKey(deleted.getString(0), deleted.getString(1)));
                    }
                    // Retain the deletion queue until stale mirrors are removed durably.
                    if (cleanup != null && !cleanup.commit()) throw new IllegalStateException("sync_cleanup_failed");
                } finally { deleted.close(); }
                db.execSQL("DELETE FROM cloud_sync_version_deletions");
                Cursor rows = db.rawQuery("SELECT name,detailPageUrl,modifiedAt FROM records", null);
                try {
                    while (rows.moveToNext()) {
                        String name = rows.getString(0), detail = rows.getString(1);
                        String key = rowKey(name, detail);
                        DbVersion existing = read(db, key);
                        if (existing != null) {
                            write(db, key, existing.version, existing.recordModifiedAt, name, detail);
                            continue;
                        }
                        if (!importLegacy) continue;
                        Object raw = prefs.getAll().get(ROW + key);
                        if (!(raw instanceof String)) continue;
                        SyncVersion version;
                        try {
                            version = SyncVersionStore.fromJson(new JSONObject((String) raw));
                        } catch (Exception malformed) { continue; }
                        // Let SQL failures roll back the transaction and leave migration pending.
                        if (version != null) write(db, key, version, 0L, name, detail);
                    }
                } finally { rows.close(); }
                // Legacy side-table rows whose source record was already deleted cannot be
                // mapped back from their one-way row hash; discard them after backfilling live rows.
                db.execSQL("DELETE FROM cloud_sync_versions WHERE rowName = ''");
                db.setTransactionSuccessful();
            } finally { db.endTransaction(); }
            // Future SharedPreferences mirrors are compatibility bookkeeping only. They must not
            // resurrect a clock after a history delete and same-key recreation.
            prefs.edit().putString(SQL_MIGRATED, "1").apply();
        } finally { if (db != null) db.close(); }
    }

    static SyncVersion get(SQLiteDatabase db, String name, String detail,
                           long modifiedAt, String deviceId) {
        ensureTable(db);
        String key = rowKey(name, detail);
        DbVersion stored = read(db, key);
        if (stored == null) {
            SyncVersion initial = new SyncVersion(Math.max(0L, modifiedAt), 0L, deviceId);
            write(db, key, initial, modifiedAt, name, detail);
            return initial;
        }
        if (stored.recordModifiedAt == 0L) {
            write(db, key, stored.version, modifiedAt, name, detail);
            return stored.version;
        }
        if (modifiedAt > stored.recordModifiedAt) {
            // Recover a Room write whose legacy callback did not persist its HLC.
            // Reserving the counter range makes the changed row beat stale peers.
            SyncVersion recovered = new SyncVersion(Math.max(stored.version.utcMillis, modifiedAt),
                    SyncVersion.MAX_COUNTER, deviceId);
            write(db, key, recovered, modifiedAt, name, detail);
            return recovered;
        }
        return stored.version;
    }

    static void rememberRemote(SQLiteDatabase db, String name, String detail,
                               SyncVersion version, long recordModifiedAt) {
        ensureTable(db);
        write(db, rowKey(name, detail), version, recordModifiedAt, name, detail);
        deleteOrphans(db);
    }

    /** Prune metadata left by REPLACE/deletion paths whose triggers did not fire. */
    static void deleteOrphans(SQLiteDatabase db) {
        ensureTable(db);
        db.execSQL("INSERT OR IGNORE INTO cloud_sync_version_deletions(rowName,rowDetail) SELECT rowName,rowDetail FROM cloud_sync_versions WHERE rowName != '' AND NOT EXISTS (SELECT 1 FROM records WHERE records.name = cloud_sync_versions.rowName AND records.detailPageUrl = cloud_sync_versions.rowDetail)");
        db.execSQL("DELETE FROM cloud_sync_versions WHERE rowName != '' AND NOT EXISTS (SELECT 1 FROM records WHERE records.name = cloud_sync_versions.rowName AND records.detailPageUrl = cloud_sync_versions.rowDetail)");
    }

    private static void ensureTable(SQLiteDatabase db) {
        db.execSQL("CREATE TABLE IF NOT EXISTS cloud_sync_versions(rowKey TEXT PRIMARY KEY NOT NULL,utcMillis INTEGER NOT NULL,logicalCounter INTEGER NOT NULL,deviceId TEXT NOT NULL,recordModifiedAt INTEGER NOT NULL,rowName TEXT NOT NULL DEFAULT '',rowDetail TEXT NOT NULL DEFAULT '')");
        try { db.execSQL("ALTER TABLE cloud_sync_versions ADD COLUMN rowName TEXT NOT NULL DEFAULT ''"); } catch (Exception ignored) { }
        try { db.execSQL("ALTER TABLE cloud_sync_versions ADD COLUMN rowDetail TEXT NOT NULL DEFAULT ''"); } catch (Exception ignored) { }
        db.execSQL("CREATE TABLE IF NOT EXISTS cloud_sync_version_deletions(rowName TEXT NOT NULL,rowDetail TEXT NOT NULL,PRIMARY KEY(rowName,rowDetail))");
        db.execSQL("CREATE TRIGGER IF NOT EXISTS cloud_sync_versions_cleanup AFTER DELETE ON records BEGIN INSERT OR IGNORE INTO cloud_sync_version_deletions(rowName,rowDetail) SELECT rowName,rowDetail FROM cloud_sync_versions WHERE rowName = OLD.name AND rowDetail = OLD.detailPageUrl AND NOT EXISTS (SELECT 1 FROM records WHERE name = OLD.name AND detailPageUrl = OLD.detailPageUrl); DELETE FROM cloud_sync_versions WHERE rowName = OLD.name AND rowDetail = OLD.detailPageUrl AND NOT EXISTS (SELECT 1 FROM records WHERE name = OLD.name AND detailPageUrl = OLD.detailPageUrl); END");
    }

    private static DbVersion read(SQLiteDatabase db, String key) {
        Cursor cursor = db.rawQuery("SELECT utcMillis,logicalCounter,deviceId,recordModifiedAt FROM cloud_sync_versions WHERE rowKey = ? LIMIT 1", new String[]{key});
        try {
            if (!cursor.moveToFirst()) return null;
            return new DbVersion(new SyncVersion(cursor.getLong(0), cursor.getLong(1), cursor.getString(2)), cursor.getLong(3));
        } finally { cursor.close(); }
    }

    static final String UPSERT = "INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt,rowName,rowDetail) VALUES(?,?,?,?,?,?,?)";

    private static void write(SQLiteDatabase db, String key, SyncVersion version, long recordModifiedAt, String name, String detail) {
        db.execSQL(UPSERT,
                new Object[]{key, version.utcMillis, version.logicalCounter, version.deviceId, Math.max(0L, recordModifiedAt), name == null ? "" : name, detail == null ? "" : detail});
    }

    static String rowKey(String name, String detail) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(((name == null ? "" : name) + "\u0000" + (detail == null ? "" : detail)).getBytes("UTF-8"));
            return Base64.encodeToString(digest, Base64.URL_SAFE | Base64.NO_WRAP | Base64.NO_PADDING);
        } catch (Exception e) { throw new IllegalStateException("sync_key_unavailable", e); }
    }

    private static final class DbVersion {
        final SyncVersion version;
        final long recordModifiedAt;
        DbVersion(SyncVersion version, long recordModifiedAt) {
            this.version = version;
            this.recordModifiedAt = recordModifiedAt;
        }
    }
}
