package com.supertws.dubokutv;

public final class CloudSyncSchedulingTest {
    public static void main(String[] args) {
        assert CloudSyncClient.pendingDrainDelay(30_000L, false) == 30_000L;
        assert CloudSyncClient.pendingDrainDelay(30_000L, true) == 0L;
        assert CloudSyncClient.shouldPreemptDrain(true, false);
        assert !CloudSyncClient.shouldPreemptDrain(true, true);
        assert !CloudSyncClient.shouldPreemptDrain(false, false);
        assert CloudSyncClient.isPermanentUploadRejection(400);
        assert CloudSyncClient.isPermanentUploadRejection(413);
        assert CloudSyncClient.isPermanentUploadRejection(422);
        assert !CloudSyncClient.isPermanentUploadRejection(401);
        assert !CloudSyncClient.isPermanentUploadRejection(403);
        assert !CloudSyncClient.isPermanentUploadRejection(404);
        assert !CloudSyncClient.isPermanentUploadRejection(408);
        assert !CloudSyncClient.isPermanentUploadRejection(429);
        assert !CloudSyncClient.isPermanentUploadRejection(500);
        assert !CloudSyncClient.isPermanentUploadRejection(0);
        System.out.println("Cloud sync scheduling tests passed");
    }
}
