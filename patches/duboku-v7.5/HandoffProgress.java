package com.supertws.dubokutv;

import java.util.HashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

final class HandoffProgress {
    static final class Record {
        final String episode, url;
        final long position, modified;
        Record(String episode, long position, String url, long modified) {
            this.episode = episode;
            this.position = position;
            this.url = url;
            this.modified = modified;
        }
    }
    private final HashMap<String, Record> records = new HashMap<>();
    private static final Pattern NUMBER = Pattern.compile("(\\d+)");

    private final HashMap<String, Record> pending = new HashMap<>();

    private final HashMap<String, SyncVersion> latest = new HashMap<>();

    synchronized boolean advance(String name, SyncVersion version) {
        SyncVersion old = latest.get(name);
        if (old != null && SyncVersion.compare(version.utcMillis, version.logicalCounter, version.deviceId,
                old.utcMillis, old.logicalCounter, old.deviceId) <= 0) return false;
        latest.put(name, version);
        records.remove(name);
        pending.remove(name);
        return true;
    }

    synchronized boolean owns(String name, SyncVersion version) {
        return latest.get(name) == version;
    }

    synchronized void offer(String name, String episode, long position, String url, long modified) {
        offer(name, episode, position, url, modified, new SyncVersion(modified, 0, ""));
    }

    synchronized boolean offer(String name, String episode, long position, String url, long modified, SyncVersion version) {
        if (name == null || name.isEmpty() || !advance(name, version)) return false;
        if (episode != null && !episode.isEmpty() && position >= 0)
            records.put(name, new Record(episode, position, url, modified));
        return true;
    }

    synchronized boolean isCurrent(String name, Record selected) {
        return records.get(name) == selected;
    }

    synchronized boolean claim(String name, Record selected, boolean continuation) {
        if (!isCurrent(name, selected)) return false;
        records.remove(name);
        if (continuation) pending.put(name, selected);
        return true;
    }

    synchronized boolean claimPending(String name, Record selected) {
        if (pending.get(name) != selected) return false;
        pending.remove(name);
        return true;
    }

    synchronized void applied(String name, Record selected) {
        if (isCurrent(name, selected)) records.remove(name);
    }

    synchronized void localCommit(String name, long modified) {
        advance(name, new SyncVersion(modified, 0, ""));
    }

    synchronized Record select(String name, String episode, long position) {
        Record remote = records.get(name);
        if (remote == null || episode == null) return null;
        if (remote.episode.equals(episode)) return remote.position > position + 5000 ? remote : null;
        Matcher current = NUMBER.matcher(episode), target = NUMBER.matcher(remote.episode);
        if (!current.find() || !target.find()) return null;
        try {
            return Long.parseLong(target.group(1)) > Long.parseLong(current.group(1)) ? remote : null;
        } catch (NumberFormatException ignored) {
            return null;
        }
    }
}
