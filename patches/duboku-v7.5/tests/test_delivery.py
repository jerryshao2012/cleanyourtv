import hashlib
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import delivery
REAL_VERIFY_BUILD_INPUTS = delivery.verify_build_inputs


class TrackedDelivery(unittest.TestCase):
    def reject_candidate(self, apk, error):
        with patch.object(Path, "hardlink_to", side_effect=AssertionError("unexpected staging")):
            for operation in (delivery.preflight, delivery.delivery):
                with self.assertRaisesRegex(ValueError, error):
                    operation(delivery.ROOT, apk)

    def test_incomplete_and_wrong_signer(self):
        source = delivery.ROOT / delivery.PATHS[delivery.VARIANT][0]
        with tempfile.TemporaryDirectory() as folder:
            apk = Path(folder) / "candidate.apk"
            with zipfile.ZipFile(source) as original:
                for dex_only in (True, False):
                    with zipfile.ZipFile(apk, "w") as out:
                        for name in original.namelist():
                            if name.endswith(".dex") if dex_only else name != "lib/arm64-v8a/libdubokutv.so":
                                out.writestr(name, original.read(name))
                    self.reject_candidate(apk, "required APK entries")
            key = Path(folder) / "wrong.jks"
            subprocess.run(["keytool", "-genkeypair", "-keystore", key, "-storepass", "android",
                            "-alias", "wrong", "-keyalg", "RSA", "-dname", "CN=fixture"], check=True)
            subprocess.run([delivery.BUILD_TOOLS / "apksigner", "sign", "--ks", key,
                            "--ks-pass", "pass:android", "--out", apk, source], check=True)
            self.reject_candidate(apk, "unexpected APK signer")

    def test_current_release(self):
        result = subprocess.run([sys.executable, delivery.__file__], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


class DeliveryEvidence(unittest.TestCase):
    def test_lan_definitions_relocated_intact(self):
        for paths in delivery.PATHS.values():
            delivery.check_lan_layout(delivery.ROOT / paths[0])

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
                    with self.assertRaisesRegex(ValueError, "missing static CloudSyncClient.markCloudDirtyRevision"):
                        delivery.check_markers(apk)
                else:
                    self.assertTrue(required <= methods, required - methods)
                    delivery.check_markers(apk)


LAN = "Lcom/supertws/dubokutv/LanSyncManager;"


def cloud_dex(definitions=2, flags=8, lan=True):
    # Minimal tables consumed by the ABI parser. Both method IDs and strings
    # remain present even if class_data omits one or both definitions.
    strings = [b"Lcom/supertws/dubokutv/CloudSyncClient;", b"Landroid/content/Context;",
               b"J", b"V", b"markCloudDirtyRevision", b"acknowledgeDirtyRevision"]
    data = bytearray(252)
    data[:8] = b"dex\n035\0"
    struct.pack_into("<12I", data, 56, 6, 112, 4, 136, 2, 152, 0, 0, 2, 176, 1, 192)
    struct.pack_into("<4I", data, 136, 0, 1, 2, 3)
    struct.pack_into("<6I", data, 152, 0, 2, 224, 0, 3, 232)
    struct.pack_into("<HHIHHI", data, 176, 0, 0, 4, 0, 1, 5)
    struct.pack_into("<8I", data, 192, 0, 0, 0xffffffff, 0, 0, 0, 240, 0)
    struct.pack_into("<IHHIHH", data, 224, 1, 1, 0, 2, 1, 2)
    data[240:250] = bytes([0, 0, definitions, 0, 0, flags, 0, 1, flags, 0])
    for index, value in enumerate(strings):
        struct.pack_into("<I", data, 112 + index * 4, len(data))
        data.extend(bytes([len(value)]) + value + b"\0")
    if lan:
        # Relocate the tables to append an empty LAN class definition.
        struct.pack_into("<II", data, 96, 2, len(data))
        data.extend(data[192:224])
        data.extend(struct.pack("<8I", 4, 0, 0xffffffff, 0, 0, 0, 0, 0))
        struct.pack_into("<II", data, 64, 5, len(data))
        data.extend(struct.pack("<5I", 0, 1, 2, 3, 6))
        struct.pack_into("<II", data, 56, 7, len(data))
        data.extend(data[112:136])
        data.extend(struct.pack("<IB", len(data) + 4, len(LAN)) + LAN.encode() + b"\0")
    return data


def fixture_apk(path, cloud, free=129, misplaced=False, variant=None):
    if variant is None:
        variant = ("hisense-suzhou" if "china" in path.name else
                   delivery.VARIANT if path.name == "candidate.apk" else "main")
    markers = b"\0".join(delivery.CHINA_MARKERS) if variant == "hisense-suzhou" else b""
    with zipfile.ZipFile(path, "w") as archive:
        for name, count in (("classes.dex", 65521), ("classes3.dex", delivery.DEX_METHOD_LIMIT - free)):
            header = bytearray(112)
            header[:4] = b"dex\n"
            struct.pack_into("<I", header, 88, count)
            archive.writestr(zipfile.ZipInfo(name), header + b"markCloudDirtyRevision\0" + markers)
        archive.writestr(zipfile.ZipInfo("classes4.dex"), cloud)
        if misplaced:
            archive.writestr(zipfile.ZipInfo("classes2.dex"), cloud_dex())


class DeliveryFixtures(unittest.TestCase):
    def setUp(self):
        # Synthetic DEX tables exercise staging independently of Android signing.
        check = patch.object(delivery, "verify_apk")
        check.start()
        self.addCleanup(check.stop)
        evidence = patch.object(delivery, "verify_build_inputs")
        evidence.start()
        self.addCleanup(evidence.stop)
        storage = tempfile.TemporaryDirectory()
        self.addCleanup(storage.cleanup)
        self.root = Path(storage.name)
        self.repo = self.root / "source"
        self.repo.mkdir()
        self.git("init", "-q")
        lan = self.repo / "smali_classes3/com/supertws/dubokutv/LanSyncManager.smali"
        lan.parent.mkdir(parents=True)
        lan.write_text(f".class public {LAN}\n")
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
                fixture_apk(apk, cloud_dex())
        self.notes = self.repo / delivery.NOTES
        self.notes.write_text("History\n" + "".join(
            delivery.release_line(self.root / paths[0], variant, self.original) + "\n"
            for variant, paths in delivery.PATHS.items()))
        self.manifest.write_bytes(delivery.render(self.root, dict.fromkeys(delivery.PATHS, self.original)))

    def git(self, *args):
        return subprocess.check_output(["git", "-c", "user.name=test", "-c", "user.email=test@example.org",
                                        "-c", "commit.gpgsign=false", *args], cwd=self.repo, text=True).strip()

    def commit(self, value):
        (self.repo / "sync.smali").write_text(value)
        self.git("add", ".")
        self.git("commit", "-qm", value)

    def test_tracked_layout_accepts_all_variants(self):
        delivery.delivery(self.root)

    def test_tracked_layout_rejects_missing_or_misplaced_lan_per_variant(self):
        revisions = dict.fromkeys(delivery.PATHS, self.original)
        for variant, paths in delivery.PATHS.items():
            for misplaced, dex in ((False, "classes4.dex"), (True, "classes2.dex")):
                with self.subTest(variant=variant, dex=dex):
                    for path in paths:
                        fixture_apk(self.root / path, cloud_dex(lan=misplaced), misplaced=misplaced)
                    self.manifest.write_bytes(delivery.render(self.root, revisions))
                    self.notes.write_text("".join(
                        delivery.release_line(self.root / copies[0], key, self.original) + "\n"
                        for key, copies in delivery.PATHS.items()))
                    with self.assertRaises(ValueError) as error:
                        delivery.delivery(self.root)
                    self.assertIn(variant, str(error.exception))
                    self.assertIn(paths[0], str(error.exception))
                    self.assertIn(f"LanSyncManager definitions in {dex}", str(error.exception))
            for path in paths:
                fixture_apk(self.root / path, cloud_dex())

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
                notes = self.notes.read_text()
                self.assertIn(hashlib.sha256((self.root / paths[0]).read_bytes()).hexdigest(), notes)
                self.assertIn(f"{variant} {revisions[variant]}", notes)
                self.assertIn("15 / 129", notes)
                self.assertIn("65521 / 65407", notes)
                self.assertTrue(notes.startswith("History\n"))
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
                self.assertEqual(notes, self.notes.read_text())

    def test_method_body_drift_rejected_without_release_mutation(self):
        candidate = self.root / delivery.PATHS[delivery.VARIANT][0]
        source = self.repo / "RoomClock.smali"
        source.write_text(".class public LRoomClock;\n.method public static next()J\n const-wide/16 v0, 1\n return-wide v0\n.end method\n")
        self.commit("original method")
        before = {path: path.read_bytes() for path in (self.manifest, self.notes, candidate)}
        original = source.read_text()
        source.write_text(original.replace("v0, 1", "v0, 2"))
        self.git("add", "RoomClock.smali")
        self.git("commit", "-qm", "method body only")
        self.assertEqual(original.replace("v0, 1", "v0, 2"), source.read_text())
        run = subprocess.run
        def build(args, **kwargs):
            if args[0] != "bash":
                return run(args, **kwargs)
            Path(kwargs["env"]["BUILD_ONLY_CANDIDATE"]).write_bytes(b"changed method body build")
        with patch.object(delivery, "verify_build_inputs", wraps=REAL_VERIFY_BUILD_INPUTS), patch.object(delivery.subprocess, "run", side_effect=build):
            with self.assertRaisesRegex(ValueError, "does not reproduce"):
                delivery.delivery(self.root, candidate)
        for path, data in before.items():
            self.assertEqual(path.read_bytes(), data)

    def test_reject_changed_sibling_and_usb(self):
        with patch.object(delivery, "VARIANT", "main"):
            (self.root / delivery.PATHS["hisense-suzhou"][0]).write_bytes(b"changed")
            for publish in (None, self.root / delivery.PATHS["main"][0]):
                with self.assertRaisesRegex(ValueError, "checksum"):
                    delivery.delivery(self.root, publish)
            (self.root / delivery.PATHS["main"][1]).write_bytes(b"changed")
            with self.assertRaisesRegex(ValueError, "USB"):
                delivery.delivery(self.root)

    def test_preflight_rejects_bad_sibling_before_copy(self):
        candidate = self.root / "candidate.apk"
        fixture_apk(candidate, cloud_dex())
        with candidate.open("ab") as stream:
            stream.write(b"new")
        original = self.manifest.read_bytes()
        for variant, paths in delivery.PATHS.items():
            sibling = next(key for key in delivery.PATHS if key != variant)
            header = f"# cleanyourtv {sibling} {self.original}\n".encode()
            path = delivery.PATHS[sibling][0]
            line = next(row for row in original.splitlines(True) if row.endswith(f"  {path}\n".encode()))
            with patch.object(delivery, "VARIANT", variant):
                fixture_apk(candidate, cloud_dex(), variant=variant)
                self.manifest.write_bytes(original)
                before = self.notes.read_bytes()
                delivery.preflight(self.root, candidate)
                self.assertEqual(before, self.notes.read_bytes())
                for bad in (original.replace(header, b""), original.replace(header, header * 2),
                            original.replace(line, b""), original.replace(line, b"0" * 64 + line[64:]),
                            original.replace(line, line.rstrip() + b"\r\n"), original + b"extra\n"):
                    self.manifest.write_bytes(bad)
                    files = [self.manifest, self.notes, *(self.root / path for path in paths)]
                    snapshot = [file.read_bytes() for file in files]
                    with self.assertRaisesRegex(ValueError, "checksum"):
                        delivery.preflight(self.root, candidate)
                    self.assertEqual(snapshot, [file.read_bytes() for file in files])
                self.manifest.write_bytes(original)
                fixture_apk(candidate, cloud_dex(0))
                with self.assertRaisesRegex(ValueError, "missing static"):
                    delivery.delivery(self.root, candidate)
                fixture_apk(candidate, cloud_dex())
                self.assertEqual(before, self.notes.read_bytes())
                self.assertEqual(original, self.manifest.read_bytes())

    def assert_rejected_before_staging(self, candidate, error):
        files = [self.manifest, self.notes, *(self.root / path for paths in delivery.PATHS.values()
                                             for path in paths)]
        before = [file.read_bytes() for file in files]
        with patch.object(Path, "hardlink_to", side_effect=AssertionError("staged files")):
            for operation in (delivery.preflight, delivery.delivery):
                with self.assertRaisesRegex(ValueError, error):
                    operation(self.root, candidate)
                self.assertEqual(before, [file.read_bytes() for file in files])

    def test_merged_notes_rejected_before_staging(self):
        candidate = self.root / "candidate.apk"
        fixture_apk(candidate, cloud_dex(), free=200)
        original = self.notes.read_text()
        for variant in delivery.PATHS:
            fixture_apk(candidate, cloud_dex(), free=200, variant=variant)
            sibling = next(key for key in delivery.PATHS if key != variant)
            apk = self.root / delivery.PATHS[sibling][0]
            line = delivery.release_line(apk, sibling, self.original)
            for bad in (line + "\n" + line, line.replace(self.original, "0" * 40),
                        line.replace(hashlib.sha256(apk.read_bytes()).hexdigest(), "0" * 64),
                        line.replace("65407", "65408"), line.replace("129。", "130。"),
                        line + "\n" + line.replace(sibling, "extra")):
                with self.subTest(variant=variant, bad=bad), patch.object(delivery, "VARIANT", variant):
                    self.notes.write_text(original.replace(line, bad))
                    self.assert_rejected_before_staging(candidate, "patch-notes")

    def test_candidate_layout_rejected_before_staging(self):
        candidate = self.root / "candidate.apk"
        fixture_apk(candidate, cloud_dex(), free=128)
        self.assert_rejected_before_staging(candidate, "classes3.dex has 128 free")
        fixture_apk(candidate, cloud_dex(lan=False))
        self.assert_rejected_before_staging(candidate, "LanSyncManager definitions in classes4")
        fixture_apk(candidate, cloud_dex(), misplaced=True)
        self.assert_rejected_before_staging(candidate, "LanSyncManager definitions in classes2")

    def test_shell_candidate_failure_stops_before_tracked_copy(self):
        source = Path(delivery.__file__).resolve().parent
        patch_dir = self.root / "source/patches/duboku"
        scripts = patch_dir / "tests"
        scripts.mkdir(parents=True)
        for name in ("delivery.py", "verify_dex_method_capacity.py", "test_smali_invoke_abi.py"):
            shutil.copy(source / name, scripts)
        shutil.copy(self.notes, patch_dir)
        candidate = self.root / "release.apk"
        fixture_apk(candidate, cloud_dex())
        with candidate.open("ab") as stream:
            stream.write(b"new")
        sibling = next(key for key in delivery.PATHS if key != delivery.VARIANT)
        header = f"# cleanyourtv {sibling} ".encode()
        self.manifest.write_bytes(self.manifest.read_bytes().replace(header, header + b"invalid"))
        files = [self.manifest, patch_dir / delivery.NOTES,
                 *(self.root / path for path in delivery.PATHS[delivery.VARIANT])]
        snapshot = [file.read_bytes() for file in files]
        script = (source.parent / "build_universal_apks.sh").read_text()
        start = script.index('python3 "$PATCH_DIR/tests/delivery.py" --candidate')
        self.assertNotIn('cp "$WORK/release.apk" "$ROOT', script[:start])
        result = subprocess.run(["bash", "-ec", script[start:]], capture_output=True, text=True,
                                env=dict(os.environ, PATCH_DIR=str(patch_dir), ROOT=str(self.root),
                                         WORK=str(self.root), VERIFY_DELIVERY="0",
                                         OUT_APK=str(self.root / delivery.PATHS[delivery.VARIANT][0])))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("invalid checksum header", result.stderr)
        self.assertEqual(snapshot, [file.read_bytes() for file in files])

    def test_marker_strings_and_ids_are_insufficient(self):
        apk = self.root / "strings.apk"
        for dex in (cloud_dex(0), cloud_dex(flags=0), cloud_dex().replace(b"J\0", b"I\0")):
            fixture_apk(apk, dex)
            with self.assertRaisesRegex(ValueError, "missing static CloudSyncClient.markCloudDirtyRevision"):
                delivery.check_markers(apk)

    def test_recover_both_stale_one_at_a_time(self):
        for paths in delivery.PATHS.values():
            for path in paths:
                fixture_apk(self.root / path, cloud_dex(1))
        self.manifest.write_bytes(delivery.render(self.root, dict.fromkeys(delivery.PATHS, self.original)))
        self.notes.write_text("".join(
            delivery.release_line(self.root / paths[0], variant, self.original) + "\n"
            for variant, paths in delivery.PATHS.items()))
        candidate = self.root / "candidate.apk"
        self.commit("changed")
        other = self.root / "second"
        # Git may remove maintenance.lock while a recursive copy walks .git.
        self.git("clone", "-q", "--no-local", str(self.repo), str(other))
        for variant, repo in (("main", self.repo), ("hisense-suzhou", other)):
            with patch.object(delivery, "VARIANT", variant), patch.object(delivery, "PATCH", repo):
                fixture_apk(candidate, cloud_dex(), variant=variant)
                if variant != "main":
                    with self.assertRaisesRegex(ValueError, "matching main record"):
                        delivery.preflight(self.root, candidate)
                    delivery.sync_sibling_notes(self.root)
                delivery.delivery(self.root, candidate)
                if variant == "main":
                    with self.assertRaisesRegex(ValueError, "china.apk.*acknowledgeDirtyRevision"):
                        delivery.delivery(self.root)
                else:
                    delivery.delivery(self.root)
        with patch.object(delivery, "VARIANT", "main"):
            delivery.sync_sibling_notes(self.root)
            delivery.delivery(self.root)
        self.assertEqual(self.notes.read_bytes(), (other / delivery.NOTES).read_bytes())

    def test_wrong_variant_and_duplicate_lan_rejected(self):
        candidate = self.root / "candidate.apk"
        for variant in delivery.PATHS:
            with patch.object(delivery, "VARIANT", variant):
                sibling = next(k for k in delivery.PATHS if k != variant)
                self.assert_rejected_before_staging(self.root / delivery.PATHS[sibling][0], "variant markers")
        dex = cloud_dex()
        count, offset = struct.unpack_from("<II", dex, 96)
        struct.pack_into("<II", dex, 96, count + 1, len(dex))
        dex.extend(dex[offset:offset + count * 32] + dex[offset + 32:offset + 64])
        fixture_apk(candidate, dex)
        self.assert_rejected_before_staging(candidate, "duplicate LAN definition")

    def test_patch_notes_drift(self):
        original = self.notes.read_text()
        delivery.delivery(self.root)
        for variant, paths in delivery.PATHS.items():
            apk = self.root / paths[0]
            line = delivery.release_line(apk, variant, self.original)
            for field, changed in (
                (hashlib.sha256(apk.read_bytes()).hexdigest(), "0" * 64),
                (self.original, "0" * 40),
                ("15 / 129", "16 / 129"), ("15 / 129", "15 / 25"),
                ("65521 / 65407", "65520 / 65407"), ("65521 / 65407", "65521 / 65511"),
                ("classes3.dex", "classes4.dex"),
            ):
                with self.subTest(variant=variant, field=field, changed=changed):
                    self.notes.write_text(original.replace(line, line.replace(field, changed)))
                    with self.assertRaisesRegex(ValueError, "patch-notes"):
                        delivery.delivery(self.root)
            for bad in ("", line + "\n" + line, line + "\n" + line + " stale"):
                with self.subTest(variant=variant, bad=bad):
                    self.notes.write_text(original.replace(line, bad))
                    with self.assertRaisesRegex(ValueError, "patch-notes"):
                        delivery.delivery(self.root)

    def test_publish_uses_only_verified_snapshot(self):
        candidate = self.root / "candidate.apk"
        fixture_apk(candidate, cloud_dex(), variant=delivery.VARIANT)
        expected = candidate.read_bytes()

        def swap(snapshot):
            self.assertNotEqual(snapshot, candidate)
            self.assertEqual(snapshot.read_bytes(), expected)
            candidate.write_bytes(b"unverified replacement")

        with patch.object(delivery, "verify_apk", side_effect=swap):
            delivery.delivery(self.root, candidate)
        for path in delivery.PATHS[delivery.VARIANT]:
            self.assertEqual((self.root / path).read_bytes(), expected)

    def test_missing_usb_rollback_and_repair(self):
        primary, usb = (self.root / name for name in delivery.PATHS["main"])
        usb.unlink()
        replace = Path.replace
        def fail_manifest(source, dest):
            if dest == self.manifest:
                raise OSError("late failure")
            return replace(source, dest)
        with patch.object(delivery, "VARIANT", "main"):
            with patch.object(Path, "replace", fail_manifest), self.assertRaisesRegex(OSError, "late failure"):
                delivery.delivery(self.root, primary)
            self.assertFalse(usb.exists())
            delivery.delivery(self.root, primary)
            self.assertEqual(primary.read_bytes(), usb.read_bytes())
            primary.unlink()
            with self.assertRaisesRegex(ValueError, "restore mandatory"):
                delivery.delivery(self.root, usb)

    def test_publish_failure_restores_release(self):
        self.commit("new inputs")
        candidate = self.root / "candidate.apk"
        fixture_apk(candidate, cloud_dex())
        with candidate.open("ab") as stream:
            stream.write(b"new")

        def snapshot():
            return {path: path.read_bytes() if path.is_file() else None
                    for path in self.root.rglob("*") if ".git" not in path.parts}

        for variant, paths in delivery.PATHS.items():
            fixture_apk(candidate, cloud_dex(), free=200, variant=variant)
            before = snapshot()
            targets = [*(self.root / path for path in paths), self.manifest, self.notes]
            for operation in ("write_bytes", "hardlink_to", "replace"):
                original = getattr(Path, operation)
                for index, target in enumerate(targets):
                    calls = []

                    def inject(source, arg):
                        # Rollback uses old.replace and must still succeed.
                        if source.name != "old" or operation == "hardlink_to":
                            calls.append(arg)
                            if len(calls) == index + 1:
                                if operation != "write_bytes":
                                    self.assertEqual(arg, target)
                                raise OSError("injected failure")
                        return original(source, arg)

                    with self.subTest(variant=variant, operation=operation, target=target):
                        with patch.object(delivery, "VARIANT", variant), patch.object(Path, operation, inject):
                            with self.assertRaisesRegex(OSError, "injected failure"):
                                delivery.delivery(self.root, candidate)
                        self.assertEqual(before, snapshot())

    def test_matching_checksum_cannot_hide_old_dex(self):
        for path in delivery.PATHS[delivery.VARIANT]:
            fixture_apk(self.root / path, cloud_dex(definitions=1))
        self.manifest.write_bytes(delivery.render(self.root, dict.fromkeys(delivery.PATHS, self.original)))
        with self.assertRaisesRegex(ValueError, "acknowledgeDirtyRevision"):
            delivery.delivery(self.root)


if __name__ == "__main__":
    unittest.main()
