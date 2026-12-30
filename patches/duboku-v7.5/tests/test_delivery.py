import hashlib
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


class DeliveryEvidence(unittest.TestCase):
    def test_gate_matches_source_and_tracked_method_definitions(self):
        from test_smali_invoke_abi import _parse_dex_bytes

        package = "com/supertws/dubokutv"
        lan = (delivery.PATCH / "smali_classes3" / package / "LanSyncManager.smali").read_text()
        cloud = (delivery.PATCH / "smali_classes4" / package / "CloudSyncClient.smali").read_text()
        required = {("markCloudDirtyRevision", "(Landroid/content/Context;)J"),
                    ("acknowledgeDirtyRevision", "(Landroid/content/Context;J)V")}
        for name, descriptor in required:
            self.assertIn(f"CloudSyncClient;->{name}{descriptor}", lan)
            self.assertIn(f".method static {name}{descriptor}", cloud)

        for paths in delivery.PATHS.values():
            apk = delivery.ROOT / paths[0]
            with self.subTest(apk=apk), zipfile.ZipFile(apk) as archive:
                classes = {}
                _parse_dex_bytes(archive.read("classes4.dex"), classes)
                methods = classes[f"L{package}/CloudSyncClient;"].static_methods
                # Identify the old release independently by its void return type.
                if ("persistDirtyMarker", "(Landroid/content/Context;)V") in methods:
                    self.assertTrue(required.isdisjoint(methods))
                    self.assertNotIn(b"markCloudDirtyRevision\0", archive.read("classes3.dex"))
                    with self.assertRaisesRegex(ValueError, "stale classes3.dex, missing markCloudDirtyRevision"):
                        delivery.check_markers(apk)
                else:
                    self.assertTrue(required <= methods, required - methods)
                    delivery.check_markers(apk)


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
        revisions = dict.fromkeys(delivery.PATHS, self.original)
        for variant, paths in delivery.PATHS.items():
            self.commit(variant)
            revisions[variant] = self.git("rev-parse", "HEAD")
            with patch.object(delivery, "VARIANT", variant):
                for path in paths:
                    with (self.root / path).open("ab") as apk:
                        apk.write(variant.encode())
                delivery.delivery(self.root, self.root / paths[0])
                first = self.manifest.read_bytes()
                expected = []
                for branch, artifacts in delivery.PATHS.items():
                    expected.append(f"# cleanyourtv {branch} {revisions[branch]}\n")
                    for path in artifacts:
                        digest = hashlib.sha256((self.root / path).read_bytes()).hexdigest()
                        expected.append(f"{digest}  {path}\n")
                self.assertEqual(first, "".join(expected).encode())
                delivery.check_markers(self.root / paths[0])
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
