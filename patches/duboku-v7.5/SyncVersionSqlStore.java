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

    private SyncVersionSqlStore() { }

    static void migrateLegacy(Context context) {
        if (context == null) return;
        SQLiteDatabase db = null;
        try {
            db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
            ensureTable(db);
            SharedPreferences prefs = context.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
            db.beginTransaction();
            try {
                for (java.util.Map.Entry<String, ?> entry : prefs.getAll().entrySet()) {
                    String prefKey = entry.getKey();
                    Object raw = entry.getValue();
                    if (!prefKey.startsWith(ROW) || !(raw instanceof String)) continue;
                    String key = prefKey.substring(ROW.length());
                    if (read(db, key) != null) continue;
                    try {
                        SyncVersion version = SyncVersionStore.fromJson(new JSONObject((String) raw));
                        // The legacy preference key has no associated record
                        // timestamp. Zero means "baseline from the matching row
                        // on first read" and avoids clock bumps on unchanged rows.
                        if (version != null) write(db, key, version, 0L);
                    } catch (Exception ignored) { }
                }
                db.setTransactionSuccessful();
            } finally { db.endTransaction(); }
        } finally { if (db != null) db.close(); }
    }

    static SyncVersion get(SQLiteDatabase db, String name, String detail,
                           long modifiedAt, String deviceId) {
        ensureTable(db);
        String key = rowKey(name, detail);
        DbVersion stored = read(db, key);
        if (stored == null) {
            SyncVersion initial = new SyncVersion(Math.max(0L, modifiedAt), 0L, deviceId);
            write(db, key, initial, modifiedAt);
            return initial;
        }
        if (stored.recordModifiedAt == 0L) {
            write(db, key, stored.version, modifiedAt);
            return stored.version;
        }
        if (modifiedAt > stored.recordModifiedAt) {
            // Recover a Room write whose legacy callback did not persist its HLC.
            // Reserving the counter range makes the changed row beat stale peers.
            SyncVersion recovered = new SyncVersion(Math.max(stored.version.utcMillis, modifiedAt),
                    SyncVersion.MAX_COUNTER, deviceId);
            write(db, key, recovered, modifiedAt);
            return recovered;
        }
        return stored.version;
    }

    static void rememberRemote(SQLiteDatabase db, String name, String detail,
                               SyncVersion version, long recordModifiedAt) {
        ensureTable(db);
        write(db, rowKey(name, detail), version, recordModifiedAt);
    }

    private static void ensureTable(SQLiteDatabase db) {
        db.execSQL("CREATE TABLE IF NOT EXISTS cloud_sync_versions(rowKey TEXT PRIMARY KEY NOT NULL,utcMillis INTEGER NOT NULL,logicalCounter INTEGER NOT NULL,deviceId TEXT NOT NULL,recordModifiedAt INTEGER NOT NULL)");
    }

    private static DbVersion read(SQLiteDatabase db, String key) {
        Cursor cursor = db.rawQuery("SELECT utcMillis,logicalCounter,deviceId,recordModifiedAt FROM cloud_sync_versions WHERE rowKey = ? LIMIT 1", new String[]{key});
        try {
            if (!cursor.moveToFirst()) return null;
            return new DbVersion(new SyncVersion(cursor.getLong(0), cursor.getLong(1), cursor.getString(2)), cursor.getLong(3));
        } finally { cursor.close(); }
    }

    private static void write(SQLiteDatabase db, String key, SyncVersion version, long recordModifiedAt) {
        db.execSQL("INSERT OR REPLACE INTO cloud_sync_versions(rowKey,utcMillis,logicalCounter,deviceId,recordModifiedAt) VALUES(?,?,?,?,?)",
                new Object[]{key, version.utcMillis, version.logicalCounter, version.deviceId, Math.max(0L, recordModifiedAt)});
    }

    private static String rowKey(String name, String detail) {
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
