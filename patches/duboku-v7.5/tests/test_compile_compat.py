import importlib.util
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

PATCH = Path(__file__).parents[1]
COMPILE_COMPAT_PATH = PATCH / "shim/compile_compat.py"

_SPEC = importlib.util.spec_from_file_location("compile_compat", COMPILE_COMPAT_PATH)
compile_compat = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(compile_compat)


class CompileCompatToolDiscoveryTest(unittest.TestCase):
    def test_resolve_android_jar_respects_android_jar_override(self):
        with tempfile.TemporaryDirectory() as td:
            custom_jar = Path(td) / "custom-android.jar"
            custom_jar.write_bytes(b"jar")
            with mock.patch.dict(os.environ, {"ANDROID_JAR": str(custom_jar)}, clear=True):
                self.assertEqual(compile_compat.resolve_android_jar(), str(custom_jar))

            missing = Path(td) / "missing.jar"
            with mock.patch.dict(os.environ, {"ANDROID_JAR": str(missing)}, clear=True):
                with self.assertRaises(FileNotFoundError) as ctx:
                    compile_compat.resolve_android_jar()
                self.assertIn("ANDROID_JAR", str(ctx.exception))

    def test_resolve_android_jar_respects_android_home_and_sdk_root(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            sdk_home = root / "sdk_home"
            jar33 = sdk_home / "platforms/android-33/android.jar"
            jar35 = sdk_home / "platforms/android-35/android.jar"
            jar33.parent.mkdir(parents=True)
            jar35.parent.mkdir(parents=True)
            jar33.write_bytes(b"33")
            jar35.write_bytes(b"35")

            # Newest android-* when android-34 is absent, beating default Homebrew SDK
            with mock.patch.dict(os.environ, {"ANDROID_HOME": str(sdk_home)}, clear=True):
                self.assertEqual(compile_compat.resolve_android_jar(), str(jar35))

            # Prefers android-34 when present
            jar34 = sdk_home / "platforms/android-34/android.jar"
            jar34.parent.mkdir(parents=True)
            jar34.write_bytes(b"34")
            with mock.patch.dict(os.environ, {"ANDROID_SDK_ROOT": str(sdk_home)}, clear=True):
                self.assertEqual(compile_compat.resolve_android_jar(), str(jar34))

            # Fails clearly when nothing exists
            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat, "DEFAULT_SDK_ROOTS", (root / "no_sdk",)),
            ):
                with self.assertRaises(FileNotFoundError) as ctx:
                    compile_compat.resolve_android_jar()
                self.assertIn("android.jar", str(ctx.exception))

    def test_resolve_d8_respects_override_sdk_build_tools_and_path(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            custom_d8 = root / "custom-d8"
            custom_d8.write_text("#!/bin/sh\n")
            with mock.patch.dict(os.environ, {"D8_BIN": str(custom_d8)}, clear=True):
                self.assertEqual(compile_compat.resolve_d8(), str(custom_d8))

            sdk = root / "sdk"
            d8_old = sdk / "build-tools/33.0.2/d8"
            d8_new = sdk / "build-tools/34.0.0/d8"
            d8_old.parent.mkdir(parents=True)
            d8_new.parent.mkdir(parents=True)
            d8_old.write_text("#!/bin/sh\n")
            d8_new.write_text("#!/bin/sh\n")
            with (
                mock.patch.dict(os.environ, {"ANDROID_HOME": str(sdk)}, clear=True),
                mock.patch.object(compile_compat, "DEFAULT_SDK_ROOTS", ()),
            ):
                self.assertEqual(compile_compat.resolve_d8(), str(d8_new))

            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat, "DEFAULT_SDK_ROOTS", ()),
                mock.patch.object(compile_compat.shutil, "which", return_value="/usr/local/bin/d8"),
            ):
                self.assertEqual(compile_compat.resolve_d8(), "/usr/local/bin/d8")

            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat, "DEFAULT_SDK_ROOTS", ()),
                mock.patch.object(compile_compat.shutil, "which", return_value=None),
            ):
                with self.assertRaises(FileNotFoundError) as ctx:
                    compile_compat.resolve_d8()
                self.assertIn("D8_BIN", str(ctx.exception))

    def test_resolve_apktool_respects_override_path_and_homebrew_fallback(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            custom_apktool = root / "custom-apktool"
            custom_apktool.write_text("#!/bin/sh\n")
            with mock.patch.dict(os.environ, {"APKTOOL_BIN": str(custom_apktool)}, clear=True):
                self.assertEqual(compile_compat.resolve_apktool(), str(custom_apktool))

            fallback = root / "homebrew-apktool"
            fallback.write_text("#!/bin/sh\n")
            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat.shutil, "which", return_value="/usr/local/bin/apktool"),
                mock.patch.object(compile_compat, "DEFAULT_APKTOOL_PATH", fallback),
            ):
                self.assertEqual(compile_compat.resolve_apktool(), "/usr/local/bin/apktool")

            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat.shutil, "which", return_value=None),
                mock.patch.object(compile_compat, "DEFAULT_APKTOOL_PATH", fallback),
            ):
                self.assertEqual(compile_compat.resolve_apktool(), str(fallback))

            with (
                mock.patch.dict(os.environ, {}, clear=True),
                mock.patch.object(compile_compat.shutil, "which", return_value=None),
                mock.patch.object(compile_compat, "DEFAULT_APKTOOL_PATH", root / "missing-apktool"),
            ):
                with self.assertRaises(FileNotFoundError) as ctx:
                    compile_compat.resolve_apktool()
                self.assertIn("APKTOOL_BIN", str(ctx.exception))


def _missing_toolchain_reason() -> str | None:
    if shutil.which("javac") is None:
        return "javac not installed"
    for resolver in (
        compile_compat.resolve_android_jar,
        compile_compat.resolve_d8,
        compile_compat.resolve_apktool,
    ):
        try:
            resolver()
        except FileNotFoundError as exc:
            return str(exc)
    if not any(os.path.isfile(apk) for apk in compile_compat.BASELINE_APKS):
        return "no baseline APK available for ABI validation"
    return None


class CompileCompatFreshnessTest(unittest.TestCase):
    def test_check_mode_passes_for_checked_in_smali_and_fails_on_stale_smali(self):
        missing = _missing_toolchain_reason()
        if missing is not None:
            self.skipTest(f"Android SDK / apktool toolchain unavailable: {missing}")

        # 1. Checked-in DubokuCompat.smali must match freshly compiled DubokuCompat.java
        proc = subprocess.run(
            [sys.executable, str(COMPILE_COMPAT_PATH), "--check"],
            capture_output=True,
            text=True,
        )
        self.assertEqual(
            proc.returncode,
            0,
            f"compile_compat.py --check failed:\nSTDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}",
        )
        self.assertIn("Toolchain: d8=", proc.stdout)
        self.assertIn("apktool=", proc.stdout)
        self.assertIn("android.jar=", proc.stdout)
        self.assertIn("OK:", proc.stdout)

        # 2. Stale/mismatched smali file must fail non-zero without being modified
        with tempfile.TemporaryDirectory() as td:
            stale = Path(td) / "DubokuCompat.smali"
            stale_text = ".class public final Lcom/supertws/dubokutv/DubokuCompat;\n# stale\n"
            stale.write_text(stale_text, encoding="utf-8")

            proc_stale = subprocess.run(
                [sys.executable, str(COMPILE_COMPAT_PATH), "--check", "--smali-dest", str(stale)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc_stale.returncode, 0)
            self.assertIn("DubokuCompat.smali drift", proc_stale.stderr)
            self.assertEqual(stale.read_text(encoding="utf-8"), stale_text)


if __name__ == "__main__":
    unittest.main()
