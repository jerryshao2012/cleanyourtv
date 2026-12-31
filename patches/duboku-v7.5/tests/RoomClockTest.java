package com.supertws.dubokutv;

import android.content.Context;
import android.database.sqlite.SQLiteDatabase;
import java.sql.*;

// The lambda and records write share one JDBC transaction. A separate Android
// adapter reopens the file to exercise the production cloud read after restart.
public final class RoomClockTest {
    static class StatementAdapter implements w5.c {
        final PreparedStatement stmt;
        ResultSet rows;
        StatementAdapter(Connection db, String sql) {
            try { stmt = db.prepareStatement(sql); }
            catch (SQLException e) { throw new IllegalStateException(e); }
        }
        public void a(int i, long value) {
            try { stmt.setLong(i, value); } catch (SQLException e) { throw new IllegalStateException(e); }
        }
        public void z(int i, String value) {
            try { stmt.setString(i, value); } catch (SQLException e) { throw new IllegalStateException(e); }
        }
        public long getLong(int i) {
            try { return rows.getLong(i + 1); } catch (SQLException e) { throw new IllegalStateException(e); }
        }
        public boolean k0() {
            try {
                if (!stmt.execute()) return false;
                rows = stmt.getResultSet();
                return rows.next();
            } catch (SQLException e) { throw new IllegalStateException(e); }
        }
        public void close() {
            try { stmt.close(); } catch (SQLException e) { throw new IllegalStateException(e); }
        }
    }

    static SyncVersion save(long modified, boolean commit) throws Exception {
        pa.c row = new pa.c();
        row.g = modified;
        try (Connection db = DriverManager.getConnection("jdbc:sqlite:clock.db")) {
            db.setAutoCommit(false);
            w5.a room = sql -> new StatementAdapter(db, sql);
            SyncVersion next = RoomClock.next(room, row);
            try (Statement s = db.createStatement()) {
                s.execute("INSERT OR REPLACE INTO records VALUES('title','detail'," + modified + ")");
                RoomClock.write(room, row, next);
                assert LanSyncManager.token == next;
            }
            if (commit) db.commit(); else db.rollback();
            return next;
        }
    }

    static void check(SyncVersion expected, long modified) {
        SQLiteDatabase db = new SQLiteDatabase();
        android.database.Cursor cursor = db.rawQuery("SELECT modifiedAt FROM records", null);
        assert cursor.moveToFirst() && cursor.getLong(0) == modified;
        cursor.close();
        SyncVersion actual = SyncVersionSqlStore.get(db, "title", "detail", modified, "cloud");
        assert actual.utcMillis == expected.utcMillis && actual.logicalCounter == expected.logicalCounter;
        assert actual.deviceId.equals(expected.deviceId);
        assert actual.logicalCounter != SyncVersion.MAX_COUNTER;
        db.close();
    }

    public static void main(String[] args) throws Exception {
        Context context = new Context();
        context.db.execSQL("CREATE TABLE records(name TEXT PRIMARY KEY,detailPageUrl TEXT,modifiedAt INTEGER)");
        SyncVersionSqlStore.migrateLegacy(context);
        SyncVersion first = save(999, true);
        check(first, 999);
        SyncVersion update = save(1000, true);
        check(update, 1000);
        assert update.utcMillis == 1000 && update.logicalCounter == 1;
        SyncVersion peer = SyncVersion.next(1000, 0, 0, update.utcMillis, update.logicalCounter, "peer");
        assert SyncVersion.compare(peer.utcMillis, peer.logicalCounter, peer.deviceId,
                update.utcMillis, update.logicalCounter, update.deviceId) > 0;
        save(1001, false);
        check(update, 1000);
    }
}
