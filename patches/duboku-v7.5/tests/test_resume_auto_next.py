from pathlib import Path
import re
import unittest


PATCH = Path(__file__).resolve().parents[1]


class ResumeAutoNextTest(unittest.TestCase):
    def test_java_and_smali_implement_15s_threshold_and_hooks(self):
        java = (PATCH / "LanSyncManager.java").read_text()
        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
        p0 = (PATCH / "smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/p0.smali").read_text()
        patcher = (PATCH / "patch_player_pause.py").read_text()

        self.assertIn("RESUME_AUTO_NEXT_THRESHOLD_MS = 100_000L", java)
        self.assertIn("querySavedProgress(", java)
        self.assertIn("querySavedDuration(", java)
        self.assertIn("applyLiveHandoffIfActive(", java)
        self.assertIn("dedupeOtherEpisodes(", java)
        self.assertIn("sResumeSyncHoldUntilMs", java)
        self.assertIn("maybeAutoNextOnResume(", java)
        self.assertIn("recordResumeStartOffset(", java)

        self.assertIn(".method public static recordResumeStartOffset(Ljava/lang/Object;J)V", smali)
        self.assertIn(".method private static querySavedProgress(Ljava/lang/String;Ljava/lang/String;)J", smali)
        self.assertIn(".method private static querySavedDuration(Ljava/lang/String;Ljava/lang/String;)J", smali)
        self.assertIn(".method private static dedupeOtherEpisodes(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V", smali)
        self.assertIn(".method public static applyLiveHandoffIfActive()V", smali)
        self.assertIn(".method static applyLiveHandoffOnMain()V", smali)
        self.assertIn(".method static shouldAutoNextOnResume(JJZLjava/lang/String;)Z", smali)
        self.assertRegex(smali, r"const-wide/32 [vp]\d+, 0x186a0")
        self.assertIn(".method public static maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z", smali)

        self.assertIn("LanSyncManager;->recordResumeStartOffset(Ljava/lang/Object;J)V", p0)
        self.assertIn("LanSyncManager;->maybeAutoNextOnResume(Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;Ljava/lang/Object;)Z", patcher)

        self.assertNotIn("Lrb/k;->invoke(Ljava/lang/String;)", smali)
        method_start = smali.index(".method static applyLiveHandoffOnMain()V")
        method_end = smali.index(".end method", method_start)
        self.assertNotIn("sResumeSyncHoldUntilMs", smali[method_start:method_end])


if __name__ == "__main__":
    unittest.main()
