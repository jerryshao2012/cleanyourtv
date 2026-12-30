package com.supertws.dubokutv;

public final class FamilyIdentityTest {
    public static void main(String[] args) {
        assert FamilyIdentity.validId("00000000-0000-0000-0000-000000000001");
        assert !FamilyIdentity.validId("not-a-uuid");
        assert !FamilyIdentity.validId("00000000-0000-0000-0000-00000000000A");

        // Equal timestamps use the logical counter and device ID, never playback position.
        String first = "00000000-0000-0000-0000-000000000001";
        String second = "00000000-0000-0000-0000-000000000002";
        assert SyncVersion.compare(100, 7, first, 100, 6, second) > 0;
        assert SyncVersion.compare(100, 7, second, 100, 7, first) > 0;
        assert SyncVersion.compare(100, 6, second, 100, 7, first) < 0;
        assert SyncVersion.compare(100, 7, first, 100, 7, first) == 0;
    }
}
