package com.supertws.dubokutv;

import android.content.Context;
import android.content.SharedPreferences;

final class PlaybackSaveGuard {
    static final PlaybackSaveGuard INSTANCE = new PlaybackSaveGuard();
    private String name;
    private String episode;
    private long position;
    private final java.util.HashMap<String, Long> blocks = new java.util.HashMap<>();
    private String blockedName;
    private long blockedModified;
    private SharedPreferences prefs;
    private boolean initialized;

    synchronized void initialize(Context context) {
        if (initialized || context == null) return;
        prefs = context.getSharedPreferences("playback_save_guard", Context.MODE_PRIVATE);
        name = prefs.getString("name", null);
        episode = prefs.getString("episode", null);
        position = prefs.getLong("position", 0);
        blockedName = prefs.getString("blockedName", null);
        blockedModified = prefs.getLong("blockedModified", 0);
        if (blockedName != null) blocks.put(blockedName, blockedModified);
        initialized = true;
    }

    synchronized boolean isDuplicate(String name, String episode, long position) {
        return name != null && episode != null && name.equals(this.name)
                && episode.equals(this.episode) && position == this.position;
    }

    synchronized boolean isNewPlaybackEvent(String name, String episode) {
        return PlaybackEvent.startsNewEpisode(this.name, this.episode, name, episode);
    }

    synchronized boolean shouldSkip(String name, String episode, long position, boolean playing) {
        return isDuplicate(name, episode, position) || (!playing && blocksFlush(name));
    }

    synchronized void remoteUpdated(String name, long modified) {
        block(name, modified);
        persistBlock();
    }

    synchronized void block(String name, long modified) {
        if (name == null || name.isEmpty()) return;
        blocks.put(name, modified);
        blockedName = name;
        blockedModified = modified;
    }

    synchronized void persistBlock() {
        if (prefs != null) prefs.edit().putString("blockedName", blockedName).putLong("blockedModified", blockedModified).apply();
    }

    synchronized boolean isBlockedByRemote(String name, long modified) {
        return blocksFlush(name) && modified <= blocks.get(name);
    }

    synchronized boolean blocksFlush(String name) {
        return blocks.containsKey(name);
    }

    synchronized void onUserPlay(String name) {
        blocks.remove(name);
        if (name != null && name.equals(blockedName)) {
            blockedName = null;
            blockedModified = 0;
            persistBlock();
        }
    }

    synchronized void committed(String name, String episode, long position) {
        committedIfCurrent(name, episode, position, Long.MAX_VALUE);
    }

    synchronized boolean committedIfCurrent(String name, String episode, long position, long modified) {
        if (isBlockedByRemote(name, modified)) return false;
        blocks.remove(name);
        this.name = name;
        this.episode = episode;
        this.position = position;
        if (name != null && name.equals(blockedName)) { blockedName = null; blockedModified = 0; }
        if (prefs != null) prefs.edit().putString("name", name).putString("episode", episode).putLong("position", position).putString("blockedName", blockedName).putLong("blockedModified", blockedModified).apply();
        return true;
    }
}
