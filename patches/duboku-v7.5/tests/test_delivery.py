import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import delivery


class TrackedDelivery(unittest.TestCase):
    def test_current_release(self):
        result = subprocess.run([sys.executable, delivery.__file__], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


class DeliveryFixtures(unittest.TestCase):
    def setUp(self):
        storage = tempfile.TemporaryDirectory()
        self.addCleanup(storage.cleanup)
        self.root = Path(storage.name)
        self.repo = self.root / "source"
        self.repo.mkdir()
        self.git("init", "-q")
        self.commit("original")
        self.original = self.git("rev-parse", "HEAD")
        repo = patch.object(delivery, "PATCH", self.repo)
        repo.start()
        self.addCleanup(repo.stop)
        self.manifest = self.root / delivery.MANIFEST
        for paths in delivery.PATHS.values():
            for path in paths:
                apk = self.root / path
                apk.parent.mkdir(parents=True, exist_ok=True)
                with zipfile.ZipFile(apk, "w") as archive:
                    archive.writestr("classes3.dex", b"markCloudDirtyRevision\0")
                    archive.writestr("classes4.dex", b"acknowledgeDirtyRevision\0")
        self.manifest.write_bytes(delivery.render(self.root, dict.fromkeys(delivery.PATHS, self.original)))

    def git(self, *args):
        return subprocess.check_output(["git", "-c", "user.name=test", "-c", "user.email=test@example.org",
                                        "-c", "commit.gpgsign=false", *args], cwd=self.repo, text=True).strip()

    def commit(self, value):
        (self.repo / "sync.smali").write_text(value)
        self.git("add", ".")
        self.git("commit", "-qm", value)

    def test_publish_records_only_rebuilt_variant_and_is_deterministic(self):
        self.commit("changed")
        with patch.dict(os.environ, VERIFY_DELIVERY="1"):
            with self.assertRaisesRegex(ValueError, "build inputs changed"):
                delivery.delivery(self.root)
        for variant, paths in delivery.PATHS.items():
            with patch.object(delivery, "VARIANT", variant):
                for path in paths:
                    with (self.root / path).open("ab") as apk:
                        apk.write(b"new bytes")
                delivery.delivery(self.root, self.root / paths[0])
                first = self.manifest.read_bytes()
                self.assertIn(f"# cleanyourtv {variant} {self.git('rev-parse', 'HEAD')}\n".encode(), first)
                if variant == "main":
                    self.assertIn(f"# cleanyourtv hisense-suzhou {self.original}\n".encode(), first)
                delivery.delivery(self.root, self.root / paths[0])
                self.assertEqual(first, self.manifest.read_bytes())
                delivery.delivery(self.root)

    def test_reject_changed_sibling_and_usb(self):
        with patch.object(delivery, "VARIANT", "main"):
            (self.root / delivery.PATHS["hisense-suzhou"][0]).write_bytes(b"changed")
            for publish in (None, self.root / delivery.PATHS["main"][0]):
                with self.assertRaisesRegex(ValueError, "checksum"):
                    delivery.delivery(self.root, publish)
            (self.root / delivery.PATHS["main"][1]).write_bytes(b"changed")
            with self.assertRaisesRegex(ValueError, "USB"):
                delivery.delivery(self.root)

    def test_matching_checksum_cannot_hide_old_dex(self):
        for path in delivery.PATHS[delivery.VARIANT]:
            with zipfile.ZipFile(self.root / path, "w") as archive:
                archive.writestr("classes3.dex", b"markCloudDirtyRevision\0")
                archive.writestr("classes4.dex", b"obsolete")
        self.manifest.write_bytes(delivery.render(self.root, dict.fromkeys(delivery.PATHS, self.original)))
        with self.assertRaisesRegex(ValueError, "acknowledgeDirtyRevision"):
            delivery.delivery(self.root)


if __name__ == "__main__":
    unittest.main()
