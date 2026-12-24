from pathlib import Path
import re
import unittest

PATCH = Path(__file__).resolve().parents[1]


class LanSyncMessageDedupTest(unittest.TestCase):
    def test_duplicate_progress_message_is_acknowledged_without_another_db_worker(self):
        source = (PATCH / "LanSyncManager.java").read_text()
        self.assertIn("ConcurrentHashMap<String, String> sIncomingProgress", source)
        self.assertIn("sIncomingProgress.putIfAbsent(key, \"pending\")", source)
        self.assertIn("completeIncomingProgress(fromDevice, dedupeKey, \"applied\")", source)
        self.assertIn("completeIncomingProgress(fromDevice, dedupeKey, \"already_current\")", source)
        self.assertIn("if (!claimIncomingProgress(fromDevice, dedupeKey, wireMessageId, senderIp)) return;", source)
        self.assertIn('"snapshot:" + id + ":" + episode + ":" + progressInMillis', source)
        self.assertIn("if (wireMessageId != null) sendProgressAck(fromDevice, wireMessageId, senderIp, \"applied\");", source)
        self.assertIn("if (wireMessageId != null) sendProgressAck(fromDevice, wireMessageId, senderIp, \"already_current\");", source)

        handler = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali").read_text()
        self.assertIn("sIncomingProgress:Ljava/util/concurrent/ConcurrentHashMap;", handler)
        self.assertIn("claimIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z", handler)
        self.assertRegex(handler, r"check-cast [vp]\d+, Ljava/lang/String;")
        self.assertIn('"snapshot:"', handler)
        self.assertIn("Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;", handler)
        self.assertRegex(handler, r"FamilyIdentity;->validId\(Ljava/lang/String;\)Z\s+move-result ([vp]\d+)\s+if-eqz \1, :")
        worker = (PATCH / "smali_classes3/com/supertws/dubokutv/LanSyncManager$2.smali").read_text()
        self.assertIn("completeIncomingProgress(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V", worker)


if __name__ == "__main__":
    unittest.main()
