from pathlib import Path
import unittest


PATCH = Path(__file__).resolve().parents[1]


class SyncedEpisodeIdTest(unittest.TestCase):
    def test_lan_merge_prefers_id_for_the_remote_episode(self):
        java = (PATCH / "LanSyncManager.java").read_text()
        self.assertIn(
            "String finalId = !remoteId.isEmpty() ? remoteId",
            java,
        )
        self.assertIn("SQLiteDatabase.CONFLICT_ABORT", java)
        self.assertNotIn("SQLiteDatabase.CONFLICT_REPLACE", java)

        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        cv_idx = smali.index("Landroid/content/ContentValues;-><init>()V")
        id_block = smali[smali.rindex("val$id", 0, cv_idx):smali.index('"name"', cv_idx)]
        self.assertIn("val$id", id_block)
        self.assertIn("String;->isEmpty()Z", id_block)
        self.assertIn("SELECT name FROM records WHERE id = ? LIMIT 1", smali)
        self.assertIn("updateWithOnConflict", java)
        self.assertIn("updateWithOnConflict", smali)

        helper = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManagerPatch.smali").read_text()
        helper_id_block = helper.split('const-string v3, "id"', 1)[1].split(
            'const-string v3, "name"', 1
        )[0]
        self.assertIn("p3", helper_id_block)
        self.assertNotIn("p8", helper_id_block)

    def test_cloud_merge_prefers_id_for_the_remote_episode(self):
        java = (PATCH / "CloudSnapshotMerger.java").read_text()
        self.assertIn('String remoteId = row.optString("id", "");', java)
        self.assertIn(
            'values.put("id", !remoteId.isEmpty() ? remoteId : (id != null && !id.isEmpty() ? id : name));',
            java,
        )
        self.assertIn("updateWithOnConflict", java)

        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/CloudSnapshotMerger.smali").read_text()
        cv_idx = smali.index("Landroid/content/ContentValues;-><init>()V")
        id_block = smali[smali.index('"id"', cv_idx):smali.index('"name"', cv_idx)]
        self.assertIn("JSONObject;->optString", id_block)
        self.assertIn("ContentValues;->put", id_block)
        self.assertIn("updateWithOnConflict", smali)

        android_test = (PATCH / "tests/android/com/supertws/dubokutv/CloudSnapshotMergerTest.java").read_text()
        self.assertIn('"episode-4".equals(id()) && count() == 1', android_test)


if __name__ == "__main__":
    unittest.main()
