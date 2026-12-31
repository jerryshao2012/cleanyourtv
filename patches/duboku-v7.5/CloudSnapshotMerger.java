package com.supertws.dubokutv;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import org.json.JSONArray;
import org.json.JSONObject;
import java.util.ArrayList;
import java.util.Locale;

/** Applies a validated cloud snapshot atomically with the LAN merge lock. */
final class CloudSnapshotMerger {
    private static final int MAX_URL_LENGTH = 2048;

    static boolean isValidProgressFields(String name, long progress, long duration, long modified,
                                         String detailUrl, String videoUrl) {
        return name != null && !name.isEmpty()
                && progress >= 0L && duration >= 0L && modified >= 0L
                && !containsExampleHost(detailUrl) && !containsExampleHost(videoUrl);
    }

    static boolean isHttpUrl(String value) {
        if (value == null) return false;
        String candidate = value.trim();
        if (candidate.isEmpty() || candidate.length() > MAX_URL_LENGTH || containsExampleHost(candidate)) return false;
        String lower = candidate.toLowerCase(Locale.US);
        int hostStart = lower.startsWith("https://") ? 8 : (lower.startsWith("http://") ? 7 : -1);
        if (hostStart < 0 || candidate.length() <= hostStart) return false;
        char first = candidate.charAt(hostStart);
        return first != '/' && first != '?' && first != '#' && !Character.isWhitespace(first);
    }

    static String resolveHttpUrl(String incoming, String fallback) {
        if (isHttpUrl(incoming)) return incoming.trim();
        return fallback != null ? fallback : "";
    }

    private static boolean containsExampleHost(String value) {
        return value != null && value.toLowerCase(Locale.US).contains("example.com");
    }

    static boolean merge(JSONObject snapshot) {
        Context context = LanSyncManager.getAppContext();
        JSONArray rows = snapshot.optJSONArray("records");
        if (context == null || rows == null) throw new IllegalStateException("Snapshot unavailable");
        boolean changed = false;
        ArrayList<Object[]> handoffs = new ArrayList<>();
        ArrayList<Object[]> versions = new ArrayList<>();
        String snapshotDevice = snapshot.optString("deviceId", "");
        String localDevice = FamilyIdentity.get(context).deviceId();
        // Migrate old preference HLC rows before entering the merge monitor. No
        // preference reads or writes are needed while the row transaction is held.
        SyncVersionSqlStore.migrateLegacy(context);
        LanSyncManager.prepareRemote(context);
        synchronized (LanSyncManager.class) {
            SQLiteDatabase db = context.openOrCreateDatabase("record_database", Context.MODE_PRIVATE, null);
            try {
                db.beginTransaction();
                try {
                    for (int i = 0; i < rows.length(); i++) {
                        JSONObject row = rows.optJSONObject(i);
                        if (row == null) throw new IllegalArgumentException("Invalid record");
                        String name = row.optString("name", ""), detail = row.optString("detailPageUrl", "");
                        String video = row.optString("videoPageUrl", ""), episode = row.optString("episode", "");
                        long progress = row.optLong("progressInMillis", -1), duration = row.optLong("durationInMillis", -1);
                        long modified = row.optLong("modifiedAt", -1), created = row.optLong("createdAt", 0);
                        if (!isValidProgressFields(name, progress, duration, modified, detail, video)) continue;
                        String queryDetail = isHttpUrl(detail) ? detail.trim() : "";
                        SyncVersion remoteVersion = SyncVersionStore.fromJson(row.optJSONObject("clockVersion"));
                        if (remoteVersion == null) remoteVersion = new SyncVersion(modified, 0L, snapshotDevice);
                        Cursor c = db.rawQuery("SELECT id,episode,progressInMillis,modifiedAt,durationInMillis,videoPageUrl,detailPageUrl,posterUrl,createdAt FROM records WHERE name = ? OR (detailPageUrl != '' AND detailPageUrl = ?) ORDER BY modifiedAt DESC LIMIT 1", new String[]{name, queryDetail});
                        String id = null, oldEpisode = null, oldVideo = null, oldDetail = null, oldPoster = null;
                        long oldProgress = 0, oldModified = 0, oldDuration = 0, oldCreated = 0;
                        try {
                            if (c.moveToFirst()) {
                                id = c.getString(0); oldEpisode = c.getString(1); oldProgress = c.getLong(2); oldModified = c.getLong(3);
                                oldDuration = c.getLong(4); oldVideo = c.getString(5); oldDetail = c.getString(6); oldPoster = c.getString(7); oldCreated = c.getLong(8);
                            }
                        } finally { c.close(); }
                        SyncVersion localVersion = SyncVersionSqlStore.get(db, name,
                                oldDetail == null || oldDetail.isEmpty() ? queryDetail : oldDetail, oldModified, localDevice);
                        int versionOrder = SyncVersion.compare(remoteVersion.utcMillis, remoteVersion.logicalCounter, remoteVersion.deviceId,
                                localVersion.utcMillis, localVersion.logicalCounter, localVersion.deviceId);
                        boolean accept = id == null || versionOrder > 0;
                        if (!accept) continue;
                        String poster = resolveHttpUrl(row.optString("posterUrl", ""), oldPoster);
                        detail = resolveHttpUrl(detail, oldDetail);
                        video = resolveHttpUrl(video, oldVideo);
                        ContentValues values = new ContentValues();
                        String remoteId = row.optString("id", "");
                        if (!remoteId.isEmpty() && !remoteId.equals(id)) {
                            Cursor clash = db.rawQuery("SELECT name FROM records WHERE id = ? LIMIT 1", new String[]{remoteId});
                            try {
                                if (clash.moveToFirst() && !name.equals(clash.getString(0))) remoteId = "";
                            } finally { clash.close(); }
                        }
                        values.put("id", !remoteId.isEmpty() ? remoteId : (id != null && !id.isEmpty() ? id : name));
                        values.put("name", name); values.put("episode", episode); values.put("progressInMillis", progress);
                        values.put("durationInMillis", duration > 0 ? duration : oldDuration);
                        long storedModified = Math.max(modified, remoteVersion.utcMillis);
                        values.put("createdAt", oldCreated > 0 ? oldCreated : (created > 0 ? created : System.currentTimeMillis()));
                        values.put("modifiedAt", storedModified); values.put("videoPageUrl", video); values.put("detailPageUrl", detail); values.put("posterUrl", poster);
                        int updated = id == null ? 0 : db.updateWithOnConflict("records", values, "id = ?", new String[]{id}, SQLiteDatabase.CONFLICT_REPLACE);
                        if (updated == 0 && db.insertWithOnConflict("records", null, values, SQLiteDatabase.CONFLICT_REPLACE) < 0) throw new IllegalStateException("Record write failed");
                        // This side table is outside Room's entity set and shares
                        // the same SQLite transaction as the records write.
                        SyncVersionSqlStore.rememberRemote(db, name, detail, remoteVersion, storedModified);
                        handoffs.add(new Object[]{name, episode, progress, video, storedModified, remoteVersion});
                        versions.add(new Object[]{name, detail, remoteVersion});
                        changed = true;
                    }
                    db.setTransactionSuccessful();
                } finally { db.endTransaction(); }
                for (Object[] h : handoffs) LanSyncManager.acceptRemote((String) h[0], (String) h[1],
                        (Long) h[2], (String) h[3], (Long) h[4], (SyncVersion) h[5]);
            } finally { db.close(); }
        }
        // Keep global HLC preference bookkeeping off the merge lock. Per-row HLC
        // state already committed atomically with records above.
        for (Object[] version : versions) SyncVersionStore.rememberRemote(context, (String) version[0],
                (String) version[1], (SyncVersion) version[2], localDevice);
        for (Object[] handoff : handoffs) LanSyncManager.onRemoteProgress((String) handoff[0], (SyncVersion) handoff[5]);
        if (changed) LanSyncManager.bumpSyncVersion();
        return changed;
    }
}
