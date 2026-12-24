package com.supertws.dubokutv;

public final class SyncClockMathTest {
    public static void main(String[] args) {
        assert SyncClockMath.offsetMillis(1000, 1510, 1520, 1030) == 500;
        assert SyncClockMath.roundTripMillis(1000, 1510, 1520, 1030) == 20;
        assert SyncClockMath.offsetMillis(1000, 990, 995, 1020) == -17;
        assert SyncClockMath.roundTripMillis(1000, 990, 995, 1020) == 15;
        assert SyncClockMath.correctedTime(1000, 500, 2000, 10) == 2010;
        assert SyncClockMath.correctedTime(1000, -500, 2000, 0) == 2000;
        assert SyncClockMath.validRoundTrip(1000, 1510, 1520, 1030, 5000);
        assert !SyncClockMath.validRoundTrip(1000, 1510, 1520, 1005, 5000);
        assert !SyncClockMath.validRoundTrip(1000, 1510, 1520, 8000, 5000);
        assert !SyncClockMath.validRoundTrip(-1, 1510, 1520, 1030, 5000);
        assert !SyncClockMath.validRoundTrip(253_402_300_800_000L, 1510, 1520, 1030, 5000);
        assert SyncClockMath.wallStepCorrection(3_601_000, 1000) == -3_600_000;
        assert SyncClockMath.wallStepCorrection(-3_599_000, 1000) == 3_600_000;
        assert SyncClockMath.wallStepCorrection(1500, 1000) == 0;

        // Finding 6: monotonic floor bound to boot/session and backward-jump safe
        // Normal same-boot slight backward slew keeps floor
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, -5_000L,
                1_700_000_010_000L, 10_000L, 15_000L, 3, 3) == 1_700_000_010_000L;
        // API 24+ boot count change resets floor
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, 0L,
                1_700_000_010_000L, 10_000L, 15_000L, 3, 4) == 0L;
        // API 22 reboot (currentElapsed < savedFloorElapsed, bootCount = -1) resets floor
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, 0L,
                1_700_000_010_000L, 60_000L, 5_000L, -1, -1) == 0L;
        // Missing persisted elapsed baseline resets legacy floor
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, 0L,
                1_700_000_010_000L, -1L, 50_000L, -1, -1) == 0L;
        // Large backward wall-clock jump (> 5 minutes) resets floor even if uptime grew
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, 0L,
                1_700_000_600_000L, 10_000L, 20_000L, -1, -1) == 0L;
        // Reset floor (0) does not add slewElapsed to 0
        assert SyncClockMath.correctedTime(1_000L, 0L, 0L, 5_000L) == 1_000L;

        // API < 24 boot_id change resets floor even when currentElapsed >= savedFloorElapsed and backward wall step is small
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, -5_000L,
                1_700_000_010_000L, 10_000L, 25_000L, -1, -1,
                "boot-uuid-1", "boot-uuid-2", 1_699_999_990_000L) == 0L;
        // API < 24 same boot_id keeps floor on small backward wall step
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_000_000L, -5_000L,
                1_700_000_010_000L, 10_000L, 25_000L, -1, -1,
                "boot-uuid-1", "boot-uuid-1", 1_699_999_990_000L) == 1_700_000_010_000L;
        // API < 24 unreadable boot_id falls back to bootEpoch shift (> 2s forward) to detect reboot even when uptime grew
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_050_000L, -10_000L,
                1_700_000_055_000L, 10_000L, 20_000L, -1, -1,
                "", "", 1_700_000_000_000L) == 0L;
        // API < 24 unreadable boot_id on same boot with backward wall step (bootEpoch decreased) keeps floor
        assert SyncClockMath.sessionMonotonicFloor(1_700_000_005_000L, 0L,
                1_700_000_010_000L, 10_000L, 20_000L, -1, -1,
                "", "", 1_700_000_000_000L) == 1_700_000_010_000L;

        System.out.println("Sync clock math tests passed");
    }
}
