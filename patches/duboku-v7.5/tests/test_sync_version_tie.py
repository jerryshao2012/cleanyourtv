from pathlib import Path
import re
import unittest


PATCH = Path(__file__).resolve().parents[1]


class SyncVersionTieTest(unittest.TestCase):
    def test_android_mergers_accept_only_strictly_newer_versions(self):
        cloud = (PATCH / "CloudSnapshotMerger.java").read_text()
        lan = (PATCH / "LanSyncManager.java").read_text()
        self.assertIn("boolean accept = id == null || versionOrder > 0;", cloud)
        self.assertIn("if (versionOrder > 0) accept = true;", lan)
        self.assertNotIn("versionOrder == 0 && remoteVersion.logicalCounter == 0L", cloud + lan)

    def test_packaged_smali_matches_strict_version_rule(self):
        cloud = (PATCH / "smali_classes3/com/supertws/dubokutv/CloudSnapshotMerger.smali").read_text()
        lan = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        cloud_cmp = cloud[cloud.index("SyncVersion;->compare"):cloud.index('"posterUrl"')]
        self.assertRegex(cloud_cmp, r"if-(lez|gtz) [vp]\d+, :")
        self.assertNotIn("ProgressSnapshot;->winsEqualTimestamp", cloud)
        lan_cmp = lan[lan.index("SyncVersion;->compare"):lan.index('"already_current"')]
        self.assertRegex(lan_cmp, r"if-(lez|gtz) [vp]\d+, :")
        self.assertNotIn("parseEpisodeNum", lan_cmp)


if __name__ == "__main__":
    unittest.main()
