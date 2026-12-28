import hashlib
from pathlib import Path
import re
import stat
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile

PATCH = Path(__file__).parents[1]
SCRIPT = PATCH / "build_universal_apks.sh"
ORIG_EXPECTED_SHA256 = "28b8e7ade8bd6958e3e80f8f3fa520ceb541f51f67a13e7cfcf26bdd9651fbee"


def _make_minimal_dex(class_desc: str, method_name: str, ret_desc: str = "V") -> bytes:
    """Build a minimal valid DEX file whose method_ids table references class_desc->method_name()ret_desc."""
    strings = sorted({class_desc, method_name, ret_desc})
    str_idx = {s: i for i, s in enumerate(strings)}

    # Encode string_data section after header + tables
    header_size = 112
    s_off = header_size
    t_off = s_off + len(strings) * 4
    types = [class_desc, ret_desc]
    p_off = t_off + len(types) * 4
    m_off = p_off + 12
    data_off = m_off + 8

    str_data = bytearray()
    str_offs = []
    for s in strings:
        str_offs.append(data_off + len(str_data))
        raw = s.encode("utf-8")
        str_data.append(len(raw))
        str_data.extend(raw)
        str_data.append(0)

    dex = bytearray(header_size)
    dex[0:8] = b"dex\n035\x00"
    file_size = data_off + len(str_data)
    struct.pack_into("<I", dex, 32, file_size)
    struct.pack_into("<I", dex, 36, header_size)
    struct.pack_into("<I", dex, 40, 0x12345678)
    struct.pack_into(
        "<12I",
        dex,
        56,
        len(strings), s_off,
        len(types), t_off,
        1, p_off,
        0, 0,
        1, m_off,
        0, 0,
    )
    dex.extend(struct.pack(f"<{len(str_offs)}I", *str_offs))
    dex.extend(struct.pack(f"<{len(types)}I", str_idx[class_desc], str_idx[ret_desc]))
    dex.extend(struct.pack("<III", str_idx[ret_desc], 1, 0))
    dex.extend(struct.pack("<HHI", 0, 0, str_idx[method_name]))
    dex.extend(str_data)
    return bytes(dex)


class UniversalApkBuildTest(unittest.TestCase):
    def test_release_builder_requires_legacy_base_and_updates_every_distribution_copy(self):
        self.assertTrue(SCRIPT.is_file(), "Use the checked-in universal APK builder")
        source = SCRIPT.read_text()
        self.assertIn("Updated独播库TV_v7.5.apk", source)
        self.assertIn("package: name='com.supertws.dubokutv' versionCode='33' versionName='7.5'", source)
        self.assertIn("sdkVersion:'22'", source)
        self.assertIn("libdubokushim.so", source)
        self.assertIn('PATCH_DIR="$SCRIPT_DIR"', source)
        self.assertIn("DubokuCompat.smali", source)
        self.assertIn('cp "$PATCH_DIR/res/raw/isrg_root_x1.pem" "$SRC/res/raw/"', source)
        self.assertIn("smali_classes6", source)
        self.assertIn("devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk", source)
        self.assertIn("apks/common/Updated独播库TV_v7.5.apk", source)
        self.assertNotIn('cp "$WORK/release.apk" "$ROOT/apks/common/独播库TV_v7.5.apk"', source)
        self.assertIn('"$PATCH_DIR"/tests/test_*.py', source)
        self.assertIn("smali/androidx/appcompat/widget/s.smali", source)
        self.assertIn("UpdateScreenViewModel", source)
        self.assertIn("res/xml/network_security_config.xml", source)
        for token in (
            'b"cleanyourtv-img-proxy"',
            'b"wsrv.nl"',
            'b"weserv.nl"',
            'b"119.29.29.29"',
            'b"executeImageRequest"',
            'b"resolveHost"',
            'b"isChinaEnvironment"',
            'b"duboku_net_cache.properties"',
            'DubokuCompat;->init',
        ):
            self.assertIn(token, source)

    def test_release_builder_fail_closed_orig_apk_and_post_build_guards(self):
        source = SCRIPT.read_text()
        # Hardening 1: fail-closed ORIG_APK with no silent-skip if [ -f "$ORIG_APK" ]
        self.assertIn('if [ ! -f "$ORIG_APK" ]; then', source)
        self.assertNotIn('if [ -f "$ORIG_APK" ]', source)

        # Hardening 2: immutable ORIG_APK SHA-256 pin (and no self-invalidating BASE SHA-256 pin)
        self.assertIn(f'ORIG_APK_EXPECTED_SHA256="{ORIG_EXPECTED_SHA256}"', source)
        self.assertNotIn("BASE_EXPECTED_SHA256", source)

        # Hardening 2: post-build whole-APK DubokuCompat DEX method resolution + network_security_config match
        self.assertIn("Dangling DubokuCompat method reference(s)", source)
        self.assertIn('Lcom/supertws/dubokutv/DubokuCompat;', source)
        self.assertIn("ORIG_NSC_TREE", source)
        self.assertIn("REL_NSC_TREE", source)
        self.assertIn('Built APK res/xml/network_security_config.xml does not match original baseline APK', source)

    def test_release_builder_runs_dual_baseline_and_post_patch_abi_gates(self):
        source = SCRIPT.read_text()
        base_gate = 'python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$BASE" "$PATCH_DIR"'
        orig_gate = 'python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$ORIG_APK" "$PATCH_DIR"'
        pause_patch = 'python3 "$PATCH_DIR/patch_player_pause.py" "$PLAYER_LISTENER"'
        move_listener = (
            'mv "$PLAYER_LISTENER" '
            '"$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"'
        )
        reassign_listener = (
            'PLAYER_LISTENER='
            '"$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"'
        )
        post_patch_gate = (
            'python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" '
            '--check --require-android-jar "$BASE" "$PATCH_DIR" --extra-smali "$PLAYER_LISTENER"'
        )
        post_patch_orig_gate = (
            'python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" '
            '--check --require-android-jar "$ORIG_APK" "$PATCH_DIR" --extra-smali "$PLAYER_LISTENER"'
        )
        orig_guard = 'if [ ! "$ORIG_APK" -ef "$BASE" ]; then'
        apktool_build = '"$APKTOOL" b "$SRC" -o "$WORK/unsigned.apk"'

        self.assertIn('ORIG_APK="$ROOT/apks/common/独播库TV_v7.5.apk"', source)
        self.assertIn(base_gate, source)
        self.assertEqual(source.count(orig_guard), 2)
        self.assertIn(orig_gate, source)
        self.assertIn(move_listener, source)
        self.assertIn(post_patch_gate, source)
        self.assertIn(post_patch_orig_gate, source)

        pause_idx = source.index(pause_patch)
        move_idx = source.index(move_listener)
        reassign_idx = source.index(reassign_listener, move_idx)
        post_gate_idx = source.index(post_patch_gate)
        post_orig_guard_idx = source.index(orig_guard, post_gate_idx)
        post_orig_gate_idx = source.index(post_patch_orig_gate, post_orig_guard_idx)
        build_idx = source.index(apktool_build)
        self.assertLess(pause_idx, move_idx)
        self.assertLess(move_idx, reassign_idx)
        self.assertLess(reassign_idx, post_gate_idx)
        self.assertLess(post_gate_idx, post_orig_guard_idx)
        self.assertLess(post_orig_guard_idx, post_orig_gate_idx)
        self.assertLess(post_orig_gate_idx, build_idx)

    def _stage_script_workspace(self, root: Path) -> Path:
        patch_dir = root / "cleanyourtv/patches/duboku-v7.5"
        (patch_dir / "smali_classes3/com/supertws/dubokutv").mkdir(parents=True)
        (patch_dir / "smali_classes6/com/supertws/dubokutv").mkdir(parents=True)
        (root / "apks/common").mkdir(parents=True)
        (patch_dir / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali").write_text("same\n")
        (patch_dir / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali").write_text("same\n")
        (root / "apks/debug.keystore").write_bytes(b"ks")
        (root / "apks/common/Updated独播库TV_v7.5.apk").write_bytes(b"base")
        staged = patch_dir / "build_universal_apks.sh"
        staged.write_text(SCRIPT.read_text())
        staged.chmod(staged.stat().st_mode | stat.S_IXUSR)
        return staged

    def test_builder_fails_closed_when_orig_apk_missing_or_sha_mismatched(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            staged = self._stage_script_workspace(root)

            # 1. Missing ORIG_APK
            proc = subprocess.run(["bash", str(staged)], capture_output=True, text=True)
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("Missing original baseline APK", proc.stderr)

            # 2. Wrong SHA-256 ORIG_APK
            (root / "apks/common/独播库TV_v7.5.apk").write_bytes(b"not-the-original-apk")
            proc = subprocess.run(["bash", str(staged)], capture_output=True, text=True)
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("SHA-256 mismatch", proc.stderr)

    def test_builder_fails_closed_on_foreign_base_package_or_version_name(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            staged = self._stage_script_workspace(root)
            fake_bt = root / "bt"
            fake_bt.mkdir()
            for tool in ("apksigner", "zipalign"):
                p = fake_bt / tool
                p.write_text("#!/usr/bin/env bash\nexit 0\n")
                p.chmod(0o755)
            fake_aapt = fake_bt / "aapt"
            fake_aapt.write_text(
                "#!/usr/bin/env bash\n"
                "echo \"package: name='com.supertws.dubokutv' versionCode='33' versionName='9.9'\"\n"
                "echo \"sdkVersion:'22'\"\n"
            )
            fake_aapt.chmod(0o755)

            orig_bytes = b"synthetic-orig"
            orig_sha = hashlib.sha256(orig_bytes).hexdigest()
            (root / "apks/common/独播库TV_v7.5.apk").write_bytes(orig_bytes)
            staged.write_text(staged.read_text().replace(ORIG_EXPECTED_SHA256, orig_sha))

            env = {"PATH": "/usr/bin:/bin:/opt/homebrew/bin", "ANDROID_BUILD_TOOLS": str(fake_bt)}
            proc = subprocess.run(["bash", str(staged)], capture_output=True, text=True, env=env)
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("Refusing unexpected base APK identity", proc.stderr)

    def test_post_build_dex_verifier_rejects_dangling_dubokucompat_call(self):
        source = SCRIPT.read_text()
        match = re.search(
            r"python3 - \"\$WORK/release\.apk\".*?<<'PY'\n(.*?)\nPY",
            source,
            re.S,
        )
        self.assertIsNotNone(match, "Could not locate embedded post-build DEX verifier")
        verifier_code = match.group(1)

        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            app_smali = td_path / "DubokuTvApplication.smali"
            app_smali.write_text(".class public Lcom/supertws/dubokutv/DubokuTvApplication;\n")
            compat_smali = PATCH / "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali"

            bad_apk = td_path / "bad.apk"
            with zipfile.ZipFile(bad_apk, "w") as zf:
                zf.writestr(
                    "classes2.dex",
                    _make_minimal_dex("Lcom/supertws/dubokutv/DubokuCompat;", "staleRemovedHelper", "V"),
                )

            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(bad_apk), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("Dangling DubokuCompat method reference(s)", proc.stderr)
            self.assertIn("classes2.dex: Lcom/supertws/dubokutv/DubokuCompat;->staleRemovedHelper()V", proc.stderr)

            good_apk = td_path / "good.apk"
            with zipfile.ZipFile(good_apk, "w") as zf:
                zf.writestr(
                    "classes2.dex",
                    _make_minimal_dex("Lcom/supertws/dubokutv/DubokuCompat;", "<init>", "V"),
                )
            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(good_apk), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)


if __name__ == "__main__":
    unittest.main()
