package com.supertws.dubokutv;
public class HandoffProgressTest {
    public static void main(String[] args) {
        HandoffProgress p = new HandoffProgress();
        p.offer("show", "第2集", 60000, "episode2", 20);
        p.offer("show", "第2集", 30000, "old", 10);
        assert p.select("show", "第2集", 10000) != null;
        assert p.select("show", "第2集", 61000) == null;
        assert p.select("other", "第2集", 0) == null;
        assert p.select("show", "第3集", 0) == null;
        assert p.select("show", "第1集", 0) != null;
        assert p.select("show", "第2集", 59000) == null;
        HandoffProgress.Record old = p.select("show", "第2集", 0);
        p.offer("show", "第2集", 90000, "new", 30);
        p.applied("show", old);
        p.localCommit("show", 25);
        assert p.select("show", "第2集", 0).modified == 30;
        p.localCommit("show", 31);
        assert p.select("show", "第2集", 0) == null;
        p.offer("show", "2", 90000, "", 200, new SyncVersion(200, 1, "a"));
        HandoffProgress.Record pending = p.select("show", "1", 0);
        assert pending != null;
        p.offer("show", "2", 10000, "", 200, new SyncVersion(200, 2, "a"));
        assert !p.isCurrent("show", pending);
        assert p.select("show", "2", 20000) == null;
        p.applied("show", p.select("show", "2", 0));
        p.offer("show", "2", 90000, "", 200, new SyncVersion(200, 1, "a"));
        assert p.select("show", "2", 0) == null;
        p.localCommit("show", 201);
        p.offer("show", "2", 90000, "", 200);
        assert p.select("show", "2", 0) == null;
        System.out.println("Handoff progress tests passed");
    }
}
