package com.supertws.dubokutv;

/** Runs inside PlaybackWrite, on the exact connection borrowed from Room.
 * Migration creates the side table before the coroutine submits the transaction. */
final class RoomClock {
    static SyncVersion next(w5.a db, pa.c row) {
        long utc = 0, counter = 0;
        // Read before REPLACE or duplicate cleanup can fire deletion triggers.
        w5.c query = db.r0("SELECT utcMillis,logicalCounter FROM cloud_sync_versions WHERE rowName = ? OR (rowDetail != '' AND rowDetail = ?) ORDER BY utcMillis DESC,logicalCounter DESC LIMIT 1");
        try {
            query.z(1, row.b);
            query.z(2, row.i);
            if (query.k0()) {
                utc = query.getLong(0);
                counter = query.getLong(1);
            }
        } finally { query.close(); }
        return SyncVersion.next(row.g, utc, counter, row.g, 0,
                FamilyIdentity.get(LanSyncManager.getAppContext()).deviceId());
    }

    static void write(w5.a db, pa.c row, SyncVersion version) {
        w5.c stmt = db.r0(SyncVersionSqlStore.UPSERT);
        try {
            stmt.z(1, SyncVersionSqlStore.rowKey(row.b, row.i));
            stmt.a(2, version.utcMillis);
            stmt.a(3, version.logicalCounter);
            stmt.z(4, version.deviceId);
            stmt.a(5, row.g);
            stmt.z(6, row.b);
            stmt.z(7, row.i);
            stmt.k0();
        } finally { stmt.close(); }
        // A tentative token is never sufficient. The continuation checks SQL ownership.
        LanSyncManager.rememberWrite(row, version);
    }
}
