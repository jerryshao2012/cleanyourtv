from pathlib import Path
import re
import unittest

PATCH = Path(__file__).resolve().parents[1]


class LanSyncAckTimeoutTest(unittest.TestCase):
    def test_ack_wait_covers_measured_persist_latency_and_is_diagnosable(self):
        source = (PATCH / "LanSyncManager.java").read_text()
        self.assertIn("private static final long ACK_TIMEOUT_MS = 3000L;", source)
        self.assertIn('Log.i(TAG, "Progress ACK received");', source)
        ack_handler = source.split('if ("PROGRESS_ACK".equals(action)) {', 1)[1].split('if (!FamilyIdentity.validId(fromDevice)', 1)[0]
        self.assertIn("ScheduledFuture<?> timeout = sPendingProgress.remove(messageId);", ack_handler)
        self.assertNotIn("CloudSyncClient.onCommittedSave(false);", ack_handler)
        self.assertIn("if (revision[0] > sLatestAckedDirtyRevision) sLatestAckedDirtyRevision = revision[0];", ack_handler)
        self.assertIn("CloudSyncClient.acknowledgeDirtyRevision(mContext, acknowledgedRevision)", ack_handler)
        publish = source.split("private static void publishPlaybackProgress", 1)[1].split("new Thread", 1)[0]
        self.assertIn("final long dirtyRevision = CloudSyncClient.markCloudDirtyRevision(context);", publish)
        self.assertNotIn('"cloudDirtyRevision"', source)
        self.assertIn("sPendingProgressRevision.put(messageId, new long[] { dirtyRevision });", source)
        self.assertIn('Log.i(TAG, "Progress ACK sent");', source)
        self.assertIn("if (sPendingProgress.remove(messageId) != null) {", source)
        self.assertIn("sPendingProgressRevision.remove(messageId);", source)
        self.assertIn("CloudSyncClient.onCommittedSave(false);", source)
        self.assertIn("if (!critical) CloudSyncClient.onCommittedSave(false);", source)

        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
        self.assertIn(".field private static final ACK_TIMEOUT_MS:J = 0xbb8L", smali)
        self.assertIn('"Progress ACK received"', smali)
        self.assertIn("->acknowledgeDirtyRevision(Landroid/content/Context;J)V", smali)
        self.assertRegex(smali, r"(?s)->markCloudDirtyRevision.*?move-result-wide v5.*?invoke-direct/range \{v1 \.\. v6\}, .*?LanSyncManager\$5;-><init>\(ZLjava/lang/Object;Lcom/supertws/dubokutv/SyncVersion;J\)V")
        self.assertIn('"Progress ACK sent"', smali)
        ack_runnable = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$5.smali").read_text()
        self.assertNotIn('"cloudDirtyRevision"', ack_runnable)
        self.assertIn("->val$dirtyRevision:J", ack_runnable)
        self.assertRegex(ack_runnable, r"const-wide/16 [vp]\d+, 0xbb8")
        self.assertNotIn("handleProgressAck(Ljava/lang/String;Landroid/content/Context;)V", smali)
        self.assertIn("sPendingProgressRevision", smali)
        self.assertNotIn("cloudDirtyRevision(Landroid/content/Context;)J", smali)
        self.assertIn("CloudSyncClient;->onCommittedSave(Z)V", ack_runnable)
        timeout = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$5$1.smali").read_text()
        self.assertRegex(timeout, r"const/4 ([vp]\d+), 0x0\s+invoke-static \{\1\}, Lcom/supertws/dubokutv/CloudSyncClient;->onCommittedSave\(Z\)V")

    def test_clean_peer_read_does_not_force_cloud_upload(self):
        client = (PATCH / "CloudSyncClient.java").read_text()
        self.assertIn('if (dirtyPrefs().getBoolean("cloudDirty", false)) onCommittedSave(true);', client)
        read_task = (PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient$3.smali").read_text()
        upload_gate = read_task.split('"cloudDirty"', 1)[1].split("onCommittedSave(Z)V", 1)[0]
        self.assertIn("SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z", upload_gate)
        self.assertRegex(upload_gate, r"if-eqz [vp]\d+, :")


if __name__ == "__main__":
    unittest.main()
