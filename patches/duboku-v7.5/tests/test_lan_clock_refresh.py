from pathlib import Path
import re
import unittest


PATCH = Path(__file__).resolve().parents[1]


class LanClockRefreshTest(unittest.TestCase):
    def test_clock_probe_repeats_and_lan_enable_triggers_probe(self):
        source = (PATCH / "LanSyncManager.java").read_text()
        sync = source.split("public static synchronized void syncLanClock()", 1)[1].split(
            "private static void sendUdpPacket(", 1
        )[0]
        toggle = source.split("public static void onLanSyncSettingChanged(boolean enabled)", 1)[1].split(
            "private void handleIncomingJson(", 1
        )[0]
        callback = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$8.smali").read_text()
        callback = callback.split(".method public onAvailable(Landroid/net/Network;)V", 1)[1].split(
            ".end method", 1
        )[0]
        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
        sync_smali = smali.split(".method public static declared-synchronized syncLanClock()V", 1)[1].split(
            ".end method", 1
        )[0]
        toggle_smali = smali.split(".method public static onLanSyncSettingChanged(Z)V", 1)[1].split(
            ".end method", 1
        )[0]
        self.assertIn("private static final long CLOCK_PROBE_INTERVAL_MS = 1_800_000L;", source)
        self.assertIn("long sinceLastProbe = now - sLastClockProbeAt;", sync)
        self.assertIn("long nextDelay = sinceLastProbe < 30_000L ? 30_000L - sinceLastProbe : CLOCK_PROBE_INTERVAL_MS;", sync)
        self.assertIn("sClockRefresh = sSyncQueue.schedule(LanSyncManager::syncLanClock", sync)
        self.assertIn("refresh.cancel(false)", toggle)
        self.assertIn("syncLanClock();", toggle)
        self.assertIn("syncLanClock()", callback)
        self.assertIn("0x1b7740", sync_smali)
        self.assertRegex(sync_smali, r"if-(ltz|gez) [vp]\d+,")
        self.assertRegex(sync_smali, r"sub-long(/2addr)? [vp]\d+, [vp]\d+")
        self.assertIn("sClockRefresh", sync_smali)
        self.assertIn("->syncLanClock()V", toggle_smali)

    def test_family_clock_in_memory_wall_step_and_cloud_self_heal(self):
        fc_java = (PATCH / "FamilyClock.java").read_text()
        fc_smali = (PATCH / "smali_classes3/com/supertws/dubokutv/FamilyClock.smali").read_text()
        for text in (fc_java, fc_smali):
            self.assertIn("sLastElapsed", text)
            self.assertIn("sLastWall", text)
            self.assertNotIn('"lastElapsed"', text)
            self.assertNotIn('"lastWall"', text)
        self.assertIn('editor.putLong("appliedOffset", offset);', fc_java)
        accept_smali = fc_smali.split(".method private static accept(", 1)[1].split(".end method", 1)[0]
        self.assertIn('"appliedOffset"', accept_smali)


if __name__ == "__main__":
    unittest.main()
