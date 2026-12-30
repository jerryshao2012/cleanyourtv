package com.supertws.dubokutv;

import android.content.Context;
import android.database.sqlite.SQLiteDatabase;
import java.security.MessageDigest;
import java.util.Base64;

public class LegacyMigration {
    static String key(String name) throws Exception {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(
            MessageDigest.getInstance("SHA-256").digest((name + "\0detail").getBytes("UTF-8")));
    }

    public static void main(String[] args) throws Exception {
        Context ctx = new Context();
        SQLiteDatabase db = ctx.db;
        db.execSQL("CREATE TABLE records(name TEXT,detailPageUrl TEXT,modifiedAt INTEGER)");
        db.execSQL("CREATE TABLE cloud_sync_versions(rowKey TEXT PRIMARY KEY,utcMillis INTEGER," +
                   "logicalCounter INTEGER,deviceId TEXT,recordModifiedAt INTEGER)");
        db.execSQL("INSERT INTO cloud_sync_versions VALUES(?,77,9,'existing',45)", new Object[]{key("old")});
        String id = "00000000-0000-0000-0000-000000000001";
        String valid = "{\"utcMillis\":100,\"logicalCounter\":2,\"deviceId\":\"" + id + "\"}";
        String[] inputs = {valid, "{", valid.replace("100", "\"100\""), valid.replace("100", "1.5"),
                           valid.replace(id, "bad"), valid.replace("100", "-1"),
                           valid.replace("100", "9007199254740992"), valid.replace("}", ",\"extra\":0}"), valid};
        for (int i = 0; i < inputs.length; i++) {
            String name = "row" + i;
            db.execSQL("INSERT INTO records VALUES(?,'detail',45)", new Object[]{name});
            ctx.prefs.edit().putString("row." + key(name), inputs[i]).apply();
        }
        db.execSQL("INSERT INTO records VALUES('old','detail',45)");
        ctx.prefs.edit().putString("row." + key("old"), valid).apply();
        db.execSQL("CREATE TRIGGER fail_write BEFORE INSERT ON cloud_sync_versions WHEN NEW.rowName='row8' " +
                   "BEGIN SELECT RAISE(ABORT,'forced failure'); END");
        try {
            SyncVersionSqlStore.migrateLegacy(ctx);
            throw new AssertionError("migration swallowed SQL failure");
        } catch (IllegalStateException e) {
            if (!e.toString().contains("forced failure")) throw e;
        }
        assert ctx.prefs.getString("sql_version_migrated", null) == null;
        ctx.db = new SQLiteDatabase();
        android.database.Cursor count = ctx.db.rawQuery("SELECT count(*) FROM cloud_sync_versions", null);
        assert count.moveToFirst() && count.getLong(0) == 1;
        count.close();
        ctx.db.execSQL("DROP TRIGGER fail_write");
        ctx.db.execSQL("INSERT INTO cloud_sync_version_deletions VALUES('deleted','detail')");
        ctx.db.execSQL("INSERT INTO records VALUES('deleted','detail',45)");
        ctx.prefs.edit().putString("row." + key("deleted"), valid).apply();
        ctx.prefs.failCommit = true;
        try {
            SyncVersionSqlStore.migrateLegacy(ctx);
            throw new AssertionError("migration ignored preference cleanup failure");
        } catch (IllegalStateException e) {
            assert "sync_cleanup_failed".equals(e.getMessage());
        }
        assert ctx.prefs.getString("sql_version_migrated", null) == null;
        ctx.db = new SQLiteDatabase();
        ctx.prefs.failCommit = false;
        SyncVersionSqlStore.migrateLegacy(ctx);
        assert ctx.prefs.getAll().get("row." + key("deleted")) == null;
        assert "1".equals(ctx.prefs.getString("sql_version_migrated", null));
        ctx.prefs.failCommit = true; // No pending deletions should require no commit.
        ctx.prefs.edit().putString("row." + key("row1"), valid).apply();
        ctx.db = new SQLiteDatabase();
        SyncVersionSqlStore.migrateLegacy(ctx);
    }
}
