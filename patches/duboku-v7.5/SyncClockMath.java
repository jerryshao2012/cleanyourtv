package com.supertws.dubokutv;

/** NTP-style clock offset and delay calculations, in milliseconds. */
final class SyncClockMath {
    static final long MAX_BACKWARD_FLOOR_MS = 300_000L;
    static final long BOOT_EPOCH_DRIFT_MS = 2_000L;

    private SyncClockMath() { }

    static long offsetMillis(long t1, long t2, long t3, long t4) {
        return ((t2 - t1) + (t3 - t4)) / 2;
    }

    static long roundTripMillis(long t1, long t2, long t3, long t4) {
        return (t4 - t1) - (t3 - t2);
    }

    static boolean validRoundTrip(long t1, long t2, long t3, long t4, long maxMillis) {
        if (maxMillis < 0 || t1 <= 0 || t2 <= 0 || t3 <= 0 || t4 <= 0
                || t1 > 253_402_300_799_999L || t2 > 253_402_300_799_999L
                || t3 > 253_402_300_799_999L || t4 > 253_402_300_799_999L) return false;
        long delay = roundTripMillis(t1, t2, t3, t4);
        return delay >= 0 && delay <= maxMillis;
    }

    static long wallStepCorrection(long wallDelta, long elapsedDelta) {
        long difference = wallDelta - elapsedDelta;
        return Math.abs(difference) > 1000L ? -difference : 0L;
    }

    static long sessionMonotonicFloor(long wallMillis, long offsetMillis, long savedEffective,
                                      long savedFloorElapsed, long currentElapsed,
                                      int savedBootCount, int currentBootCount) {
        return sessionMonotonicFloor(wallMillis, offsetMillis, savedEffective,
                savedFloorElapsed, currentElapsed, savedBootCount, currentBootCount,
                null, null, -1L);
    }

    static long sessionMonotonicFloor(long wallMillis, long offsetMillis, long savedEffective,
                                      long savedFloorElapsed, long currentElapsed,
                                      int savedBootCount, int currentBootCount,
                                      String savedBootId, String currentBootId,
                                      long savedBootEpoch) {
        if (savedEffective <= 0L) return 0L;
        if (savedBootCount >= 0 && currentBootCount >= 0 && savedBootCount != currentBootCount) {
            return 0L;
        }
        boolean hasBootId = savedBootId != null && !savedBootId.isEmpty()
                && currentBootId != null && !currentBootId.isEmpty();
        if (hasBootId && !savedBootId.equals(currentBootId)) {
            return 0L;
        }
        if (savedFloorElapsed < 0L || currentElapsed < savedFloorElapsed) {
            return 0L;
        }
        boolean bootIdentityConfirmed = (savedBootCount >= 0 && currentBootCount >= 0) || hasBootId;
        if (!bootIdentityConfirmed && savedBootEpoch > 0L) {
            long currentBootEpoch = wallMillis - currentElapsed;
            if (currentBootEpoch - savedBootEpoch > BOOT_EPOCH_DRIFT_MS) {
                return 0L;
            }
        }
        long candidate = wallMillis + offsetMillis;
        if (candidate <= 0L || savedEffective - candidate > MAX_BACKWARD_FLOOR_MS) {
            return 0L;
        }
        return savedEffective;
    }

    static long correctedTime(long wallMillis, long offsetMillis, long lastEffective, long slewElapsed) {
        long candidate = wallMillis + offsetMillis;
        long floor = lastEffective > 0L ? Math.max(0L, lastEffective + Math.max(0L, slewElapsed)) : 0L;
        return Math.max(candidate, floor);
    }
}
