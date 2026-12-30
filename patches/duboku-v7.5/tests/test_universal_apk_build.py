import hashlib
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile
import importlib.util

PATCH = Path(__file__).parents[1]
SCRIPT = PATCH / "build_universal_apks.sh"
CAPACITY_CHECK = PATCH / "tests/verify_dex_method_capacity.py"
ORIG_EXPECTED_SHA256 = "28b8e7ade8bd6958e3e80f8f3fa520ceb541f51f67a13e7cfcf26bdd9651fbee"

_capacity_spec = importlib.util.spec_from_file_location("verify_dex_method_capacity", CAPACITY_CHECK)
_capacity = importlib.util.module_from_spec(_capacity_spec)
_capacity_spec.loader.exec_module(_capacity)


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


def _make_minimal_dex_with_classes(
    class_descs: list[str],
    *,
    access_flags: dict[str, int] | None = None,
) -> bytes:
    """Build a minimal valid DEX file whose class_defs table declares class_descs."""
    strings = sorted(set(class_descs))
    str_idx = {s: i for i, s in enumerate(strings)}
    flags = access_flags or {}
    header_size = 112
    s_off = header_size
    t_off = s_off + len(strings) * 4
    c_off = t_off + len(strings) * 4
    data_off = c_off + len(strings) * 32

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
        len(strings), t_off,
        0, 0,
        0, 0,
        0, 0,
        len(strings), c_off,
    )
    dex.extend(struct.pack(f"<{len(str_offs)}I", *str_offs))
    dex.extend(struct.pack(f"<{len(strings)}I", *(str_idx[s] for s in strings)))
    for i, s in enumerate(strings):
        dex.extend(struct.pack("<8I", i, flags.get(s, 1), 0xFFFFFFFF, 0, 0xFFFFFFFF, 0, 0, 0))
    dex.extend(str_data)
    return bytes(dex)


class UniversalApkBuildTest(unittest.TestCase):
    def test_final_apk_method_capacity_warns_per_dex_at_inclusive_boundary(self):
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / "capacity.apk"
            # DEX headers expose method_ids_size at byte 88. Keep the other
            # fields zero: this check only needs valid magic and header size.
            def dex_with_methods(count):
                data = bytearray(112)
                data[:8] = b"dex\n035\x00"
                struct.pack_into("<I", data, 88, count)
                return bytes(data)

            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("classes.dex", dex_with_methods(65_408))
                zf.writestr("classes2.dex", dex_with_methods(65_407))
                zf.writestr("classes3.dex", dex_with_methods(1))
            warnings = _capacity.inspect_apk(apk)
            self.assertEqual(len(warnings), 1)
            self.assertIn("classes.dex", warnings[0])
            self.assertIn("method_ids_size=65408, free=128", warnings[0])

            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("classes.dex", dex_with_methods(65_409))
            warning = _capacity.inspect_apk(apk)[0]
            self.assertIn("free=127", warning)

            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("classes.dex", dex_with_methods(65_407))
            self.assertEqual(_capacity.inspect_apk(apk), [])

    def test_final_apk_method_capacity_fails_for_invalid_or_overflowing_dex(self):
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / "capacity.apk"
            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("classes.dex", b"not dex")
            with self.assertRaisesRegex(ValueError, "Invalid DEX header.*classes.dex"):
                _capacity.inspect_apk(apk)

            data = bytearray(112)
            data[:8] = b"dex\n035\x00"
            struct.pack_into("<I", data, 88, 65_537)
            with zipfile.ZipFile(apk, "w") as zf:
                zf.writestr("classes.dex", data)
            with self.assertRaisesRegex(ValueError, "exceeds DEX limit"):
                _capacity.inspect_apk(apk)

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

        # Hardening 3: dead FamilyPanelFocusListener purge & toolchain pin/strict default gate
        self.assertIn("FamilyPanelFocusListener.smali' -delete", source)
        self.assertIn("Forbidden dead/purged class found in built APK", source)
        self.assertIn('EXPECTED_APKTOOL_VERSION="3.0.3"', source)
        self.assertIn('EXPECTED_BUILD_TOOLS_VERSION="34.0.0"', source)
        self.assertIn('REQUIRE_EXPECTED_TOOLCHAIN="${REQUIRE_EXPECTED_TOOLCHAIN:-1}"', source)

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

            env = {
                "PATH": "/usr/bin:/bin:/opt/homebrew/bin",
                "ANDROID_BUILD_TOOLS": str(fake_bt),
                "REQUIRE_EXPECTED_TOOLCHAIN": "0",
            }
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

            # Dead FamilyPanelFocusListener present in built APK fails closed
            dead_apk = td_path / "dead.apk"
            with zipfile.ZipFile(dead_apk, "w") as zf:
                zf.writestr(
                    "classes3.dex",
                    _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/presentation/screens/profile/FamilyPanelFocusListener;"]
                    ),
                )
            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(dead_apk), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("Forbidden dead/purged class found in built APK", proc.stderr)
            self.assertIn("FamilyPanelFocusListener", proc.stderr)

            # Unexpected duplicate class across DEX files fails closed
            dup_apk = td_path / "dup.apk"
            with zipfile.ZipFile(dup_apk, "w") as zf:
                zf.writestr("classes.dex", _make_minimal_dex_with_classes(["Lcom/orig/Dup;"]))
                zf.writestr("classes2.dex", _make_minimal_dex_with_classes(["Lcom/orig/Dup;"]))
            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(dup_apk), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("unexpected duplicate class descriptor", proc.stderr)
            self.assertIn("Lcom/orig/Dup;", proc.stderr)

            # Identical FamilyIdentity in classes3.dex + classes6.dex passes; mismatched copy fails
            fi_ok = td_path / "fi-ok.apk"
            with zipfile.ZipFile(fi_ok, "w") as zf:
                fi_dex = _make_minimal_dex_with_classes(["Lcom/supertws/dubokutv/FamilyIdentity;"])
                zf.writestr("classes3.dex", fi_dex)
                zf.writestr("classes6.dex", fi_dex)
            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(fi_ok), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)

            fi_bad = td_path / "fi-bad.apk"
            with zipfile.ZipFile(fi_bad, "w") as zf:
                zf.writestr(
                    "classes3.dex",
                    _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/FamilyIdentity;"],
                        access_flags={"Lcom/supertws/dubokutv/FamilyIdentity;": 1},
                    ),
                )
                zf.writestr(
                    "classes6.dex",
                    _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/FamilyIdentity;"],
                        access_flags={"Lcom/supertws/dubokutv/FamilyIdentity;": 0x11},
                    ),
                )
            proc = subprocess.run(
                [sys.executable, "-c", verifier_code, str(fi_bad), str(app_smali), str(compat_smali)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("cross-DEX duplicate class", proc.stderr)

    def test_provenance_exemptions_match_overlay_commands(self):
        source = SCRIPT.read_text()
        copies = re.findall(r'^\s*cp "\$PATCH_DIR/(res/[^"]+)"', source, re.M)
        manifest = source.split("resource_overlays = {", 1)[1].split("}", 1)[0]
        self.assertCountEqual(copies, re.findall(r'"(res/[^"]+)"', manifest))
        roots = re.search(r"for part in (smali .*?); do", source).group(1).split()
        roots += re.findall(r'cp -R "\$PATCH_DIR/(smali\w*)/\."', source)
        for prefix in ("for part in (", "if rel.parts[0] in ("):
            allowed = source.split(prefix, 1)[1].split(")", 1)[0]
            self.assertCountEqual(roots, re.findall(r'"(smali\w*)"', allowed))

    def test_base_provenance_gate_accepts_valid_base_and_rejects_stale_class_or_mismatched_lib(self):
        source = SCRIPT.read_text()
        match = re.search(
            r'python3 - "\$BASE" "\$ORIG_APK" "\$PATCH_DIR" <<\'PY\'\n(.*?)\nPY',
            source,
            re.S,
        )
        self.assertIsNotNone(match, "Could not locate embedded base provenance gate")
        gate_code = match.group(1)

        real_hashes = {
            "lib/arm64-v8a/libdubokutv.so": "47878f41b276394e0aeee8feb2aef239dbca5966c8f357f9f8b37b31328fdb2c",
            "lib/armeabi-v7a/libdubokutv.so": "71703108e4768babd42183d6cfe0d6db9cc5c2d2ba08ff61e7f8e48e9a375a08",
            "lib/x86/libdubokutv.so": "15ae5f2016cb3337aec2a6cf88a592133f07928de5f8f6760adbf3f43db88984",
            "lib/x86_64/libdubokutv.so": "b74557317923ba09d3ac00e0d6e6fc0f46652cbdf769a0905dff3cccc185c89f",
        }
        synth_patched = {
            k: f"patched-{k}".encode() for k in real_hashes
        }
        adapted_gate = gate_code
        for k, real_hex in real_hashes.items():
            self.assertIn(real_hex, adapted_gate)
            adapted_gate = adapted_gate.replace(
                real_hex, hashlib.sha256(synth_patched[k]).hexdigest()
            )

        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            patch_dir = td_path / "patch"
            (patch_dir / "shim").mkdir(parents=True)
            (patch_dir / "smali_classes3/com/supertws/dubokutv").mkdir(parents=True)
            arm64_shim = b"arm64-shim-bytes"
            v7a_shim = b"v7a-shim-bytes"
            (patch_dir / "shim/libdubokushim.arm64.so").write_bytes(arm64_shim)
            (patch_dir / "shim/libdubokushim.v7a.so").write_bytes(v7a_shim)
            (patch_dir / "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali").write_text(
                ".class public final Lcom/supertws/dubokutv/DubokuCompat;\n"
            )
            (patch_dir / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali").write_text(
                ".class public final Lcom/supertws/dubokutv/FamilyIdentity;\n"
            )

            orig_apk = td_path / "orig.apk"
            with zipfile.ZipFile(orig_apk, "w") as zf:
                zf.writestr("classes.dex", _make_minimal_dex_with_classes(["Lcom/orig/Main;", "Lcom/orig/Other;"]))
                for k in real_hashes:
                    zf.writestr(k, f"orig-{k}".encode())
                zf.writestr("lib/arm64-v8a/libandroidx.graphics.path.so", b"orig-graphics")
                zf.writestr("assets/dexopt/baseline.prof", b"orig-prof")
                zf.writestr("kotlin-tooling-metadata.json", b"orig-kt-meta")
                zf.writestr("META-INF/services/wb.a", b"orig-service")

            def build_base(
                name: str,
                *,
                dex_files: dict[str, bytes] | None = None,
                classes: list[str] | None = None,
                shim_override: tuple[str, bytes] | None = None,
                libduboku_override: tuple[str, bytes] | None = None,
                untouched_override: bytes | None = None,
                extra_entries: dict[str, bytes] | None = None,
                asset_override: bytes | None = None,
            ) -> Path:
                apk = td_path / name
                with zipfile.ZipFile(apk, "w") as zf:
                    if dex_files is not None:
                        for dex_name, dex_bytes in dex_files.items():
                            zf.writestr(dex_name, dex_bytes)
                    else:
                        cls_list = classes if classes is not None else [
                            "Lcom/orig/Main;",
                            "Lcom/orig/Other;",
                            "Lcom/supertws/dubokutv/DubokuCompat;",
                            "Lcom/android/tools/r8/annotations/LambdaMethod;",
                        ]
                        zf.writestr("classes.dex", _make_minimal_dex_with_classes(cls_list))
                    for k, data in synth_patched.items():
                        zf.writestr(k, libduboku_override[1] if libduboku_override and libduboku_override[0] == k else data)
                    zf.writestr(
                        "lib/arm64-v8a/libdubokushim.so",
                        shim_override[1] if shim_override and shim_override[0] == "arm64" else arm64_shim,
                    )
                    zf.writestr(
                        "lib/armeabi-v7a/libdubokushim.so",
                        shim_override[1] if shim_override and shim_override[0] == "v7a" else v7a_shim,
                    )
                    zf.writestr(
                        "lib/arm64-v8a/libandroidx.graphics.path.so",
                        untouched_override if untouched_override is not None else b"orig-graphics",
                    )
                    zf.writestr(
                        "assets/dexopt/baseline.prof",
                        asset_override if asset_override is not None else b"orig-prof",
                    )
                    zf.writestr("kotlin-tooling-metadata.json", b"orig-kt-meta")
                    zf.writestr("META-INF/MANIFEST.MF", b"Manifest-Version: 1.0\n")
                    for entry_name, entry_bytes in (extra_entries or {}).items():
                        zf.writestr(entry_name, entry_bytes)
                return apk

            # 1. Clean synthetic base passes (including identical FamilyIdentity in classes3 + classes6)
            good_base = build_base(
                "good-base.apk",
                dex_files={
                    "classes.dex": _make_minimal_dex_with_classes(
                        ["Lcom/orig/Main;", "Lcom/orig/Other;", "Lcom/android/tools/r8/annotations/LambdaMethod;"]
                    ),
                    "classes3.dex": _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/DubokuCompat;", "Lcom/supertws/dubokutv/FamilyIdentity;"]
                    ),
                    "classes6.dex": _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/FamilyIdentity;"]
                    ),
                },
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(good_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)

            unsupported = patch_dir / "smali_classes5/com/supertws/dubokutv/StaleChinaProxy.smali"
            unsupported.parent.mkdir(parents=True)
            unsupported.write_text(".class public Lcom/supertws/dubokutv/StaleChinaProxy;\n")

            # 2. Stale/unaccounted extra class (including purged FamilyPanelFocusListener) fails closed
            for stale_cls, apk_name in (
                ("Lcom/supertws/dubokutv/StaleChinaProxy;", "stale-base.apk"),
                ("Lcom/supertws/dubokutv/presentation/screens/profile/FamilyPanelFocusListener;", "stale-focus-listener.apk"),
            ):
                stale_base = build_base(
                    apk_name,
                    classes=[
                        "Lcom/orig/Main;",
                        "Lcom/orig/Other;",
                        "Lcom/supertws/dubokutv/DubokuCompat;",
                        stale_cls,
                    ],
                )
                proc = subprocess.run(
                    [sys.executable, "-c", adapted_gate, str(stale_base), str(orig_apk), str(patch_dir)],
                    capture_output=True,
                    text=True,
                )
                self.assertNotEqual(proc.returncode, 0, f"Expected base gate to reject {stale_cls}")
                self.assertIn("unaccounted/stale class(es)", proc.stderr)
                self.assertIn(stale_cls, proc.stderr)

            # 3. Missing original class descriptor fails closed
            missing_orig_base = build_base(
                "missing-orig.apk",
                classes=["Lcom/orig/Main;", "Lcom/supertws/dubokutv/DubokuCompat;"],
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(missing_orig_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("missing 1 class(es) from original baseline APK", proc.stderr)
            self.assertIn("Lcom/orig/Other;", proc.stderr)

            # 4. Duplicate class across two DEX files (other than FamilyIdentity in classes3+classes6) fails closed
            dup_dex_base = build_base(
                "dup-dex.apk",
                dex_files={
                    "classes.dex": _make_minimal_dex_with_classes(["Lcom/orig/Main;", "Lcom/orig/Other;"]),
                    "classes2.dex": _make_minimal_dex_with_classes(["Lcom/orig/Other;"]),
                },
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(dup_dex_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("unexpected duplicate class descriptor across DEX files", proc.stderr)
            self.assertIn("Lcom/orig/Other;", proc.stderr)

            # 5. FamilyIdentity duplicated in wrong DEX pair or with differing signature fails closed
            bad_fi_dex = build_base(
                "bad-fi-dex.apk",
                dex_files={
                    "classes.dex": _make_minimal_dex_with_classes(["Lcom/orig/Main;", "Lcom/orig/Other;"]),
                    "classes2.dex": _make_minimal_dex_with_classes(["Lcom/supertws/dubokutv/FamilyIdentity;"]),
                    "classes6.dex": _make_minimal_dex_with_classes(["Lcom/supertws/dubokutv/FamilyIdentity;"]),
                },
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(bad_fi_dex), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("unexpected duplicate class descriptor", proc.stderr)

            bad_fi_sig = build_base(
                "bad-fi-sig.apk",
                dex_files={
                    "classes.dex": _make_minimal_dex_with_classes(["Lcom/orig/Main;", "Lcom/orig/Other;"]),
                    "classes3.dex": _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/FamilyIdentity;"],
                        access_flags={"Lcom/supertws/dubokutv/FamilyIdentity;": 1},
                    ),
                    "classes6.dex": _make_minimal_dex_with_classes(
                        ["Lcom/supertws/dubokutv/FamilyIdentity;"],
                        access_flags={"Lcom/supertws/dubokutv/FamilyIdentity;": 0x11},
                    ),
                },
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(bad_fi_sig), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("cross-DEX duplicate class", proc.stderr)

            # 6. Structurally modified non-patched original class fails closed
            mod_orig_base = build_base(
                "mod-orig.apk",
                dex_files={
                    "classes.dex": _make_minimal_dex_with_classes(
                        ["Lcom/orig/Main;", "Lcom/orig/Other;"],
                        access_flags={"Lcom/orig/Other;": 0x11},
                    ),
                },
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(mod_orig_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("non-patched original class(es) with structural or DEX mismatch", proc.stderr)
            self.assertIn("Lcom/orig/Other;", proc.stderr)

            # 7. Stale asset, tampered asset, stale root file, and stale non-sig META-INF entry fail closed
            for label, kwargs, expected_msg in (
                ("stale-asset.apk", {"extra_entries": {"assets/stale-secret-marker.txt": b"secret"}}, "assets/stale-secret-marker.txt"),
                ("tampered-asset.apk", {"asset_override": b"tampered-prof"}, "assets/dexopt/baseline.prof"),
                ("stale-root.apk", {"extra_entries": {"stale-root.properties": b"x=1"}}, "stale-root.properties"),
                ("stale-meta.apk", {"extra_entries": {"META-INF/stale-secret.txt": b"nope"}}, "META-INF/stale-secret.txt"),
            ):
                bad_entry_base = build_base(label, **kwargs)
                proc = subprocess.run(
                    [sys.executable, "-c", adapted_gate, str(bad_entry_base), str(orig_apk), str(patch_dir)],
                    capture_output=True,
                    text=True,
                )
                self.assertNotEqual(proc.returncode, 0, f"Expected failure for {label}")
                self.assertIn(expected_msg, proc.stderr)

            # 8. Mismatched shim fails closed
            bad_shim_base = build_base("bad-shim.apk", shim_override=("arm64", b"wrong-shim"))
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(bad_shim_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("does not match checked-in", proc.stderr)

            # 9. Mismatched patched libdubokutv.so fails closed
            bad_lib_base = build_base(
                "bad-lib.apk",
                libduboku_override=("lib/arm64-v8a/libdubokutv.so", b"tampered-libdubokutv"),
            )
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(bad_lib_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("SHA-256 mismatch", proc.stderr)

            # 10. Tampered untouched baseline lib fails closed
            bad_untouched_base = build_base("bad-untouched.apk", untouched_override=b"tampered-graphics")
            proc = subprocess.run(
                [sys.executable, "-c", adapted_gate, str(bad_untouched_base), str(orig_apk), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("differs from original baseline APK", proc.stderr)

    def test_decoded_res_tree_parity_gate_rejects_stale_or_missing_res_and_mismatched_family_identity(self):
        source = SCRIPT.read_text()
        match = re.search(
            r'python3 - "\$SRC" "\$ORIG_SRC" "\$PATCH_DIR" <<\'PY\'\n(.*?)\nPY',
            source,
            re.S,
        )
        self.assertIsNotNone(match, "Could not locate embedded decoded res/ parity gate")
        res_gate_code = match.group(1)

        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            src_dir = td_path / "src"
            orig_dir = td_path / "orig"
            patch_dir = td_path / "patch"
            (orig_dir / "res/values").mkdir(parents=True)
            (orig_dir / "res/values/strings.xml").write_text("<resources/>\n")
            (patch_dir / "res/raw").mkdir(parents=True)
            (patch_dir / "res/raw/isrg_root_x1.pem").write_text("pem\n")

            (src_dir / "res/values").mkdir(parents=True)
            (src_dir / "res/values/strings.xml").write_text("<resources/>\n")
            (src_dir / "res/raw").mkdir(parents=True)
            (src_dir / "res/raw/isrg_root_x1.pem").write_text("pem\n")
            (src_dir / "smali_classes3/com/supertws/dubokutv").mkdir(parents=True)
            (src_dir / "smali_classes6/com/supertws/dubokutv").mkdir(parents=True)
            (src_dir / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali").write_text("same\n")
            (src_dir / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali").write_text("same\n")

            # 1. Clean decoded res/ + matching FamilyIdentity passes
            proc = subprocess.run(
                [sys.executable, "-c", res_gate_code, str(src_dir), str(orig_dir), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertEqual(proc.returncode, 0, proc.stderr)

            # A same-path patch file in an uncopied location grants no exemption.
            for rel in ("res/raw/omsdk_v1_6_2.js", "smali_classes5/example/B.smali"):
                (patch_dir / rel).parent.mkdir(parents=True, exist_ok=True)
                (patch_dir / rel).write_text("unused")
            for rel, clean, changed in [
                ("smali_classes5/example/B.smali", "original", "tampered"),
                ("res/raw/omsdk_v1_6_2.js", "original", "tampered"),
                ("smali/example/A.smali", "const/4 v0, 0x1", "const/4 v0, 0x2"),
                ("smali/example/A.smali", ".catchall :a", ".catchall :b"),
                ("smali/example/A.smali", ".annotation runtime LA;", ".annotation runtime LB;"),
                ("smali/example/A.smali", ".field static x:I = 1", ".field static x:I = 2"),
            ]:
                with self.subTest(rel=rel, change=changed):
                    for root in (orig_dir, src_dir):
                        (root / rel).parent.mkdir(parents=True, exist_ok=True)
                        (root / rel).write_text(clean)
                    (src_dir / rel).write_text(changed)
                    proc = subprocess.run(
                        [sys.executable, "-c", res_gate_code, str(src_dir), str(orig_dir), str(patch_dir)],
                        capture_output=True, text=True,
                    )
                    self.assertNotEqual(proc.returncode, 0)
                    self.assertIn(rel, proc.stderr)
                    (src_dir / rel).write_text(clean)

            # 2. Stale extra decoded res/ file fails closed
            stale_res = src_dir / "res/raw/stale_extra.txt"
            stale_res.write_text("stale\n")
            proc = subprocess.run(
                [sys.executable, "-c", res_gate_code, str(src_dir), str(orig_dir), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("Decoded base res/ tree mismatch", proc.stderr)
            self.assertIn("raw/stale_extra.txt", proc.stderr)
            stale_res.unlink()

            # 3. Missing original decoded res/ file fails closed
            (src_dir / "res/values/strings.xml").unlink()
            proc = subprocess.run(
                [sys.executable, "-c", res_gate_code, str(src_dir), str(orig_dir), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("values/strings.xml", proc.stderr)
            (src_dir / "res/values/strings.xml").write_text("<resources/>\n")

            # 4. Mismatched decoded FamilyIdentity.smali fails closed
            (src_dir / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali").write_text("different\n")
            proc = subprocess.run(
                [sys.executable, "-c", res_gate_code, str(src_dir), str(orig_dir), str(patch_dir)],
                capture_output=True,
                text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("FamilyIdentity.smali differs", proc.stderr)

    def test_toolchain_version_gate_logs_and_enforces_strict_default_with_opt_out(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            staged = self._stage_script_workspace(root)
            orig_bytes = b"synthetic-orig"
            orig_sha = hashlib.sha256(orig_bytes).hexdigest()
            (root / "apks/common/独播库TV_v7.5.apk").write_bytes(orig_bytes)
            staged.write_text(staged.read_text().replace(ORIG_EXPECTED_SHA256, orig_sha))

            def make_fake_tools(bt_name: str, apktool_ver: str) -> tuple[Path, Path]:
                bt = root / "sdk" / bt_name
                bt.mkdir(parents=True, exist_ok=True)
                (bt / "zipalign").write_text("#!/usr/bin/env bash\nexit 0\n")
                (bt / "zipalign").chmod(0o755)
                (bt / "apksigner").write_text("#!/usr/bin/env bash\necho '0.9'\n")
                (bt / "apksigner").chmod(0o755)
                (bt / "d8").write_text("#!/usr/bin/env bash\necho 'D8 8.2.2-dev (build facedf41bbd28b563d1e9e09c5f72d7c5ca598d5 from test)'\n")
                (bt / "d8").chmod(0o755)
                (bt / "aapt").write_text(
                    "#!/usr/bin/env bash\n"
                    "echo \"package: name='com.supertws.dubokutv' versionCode='33' versionName='9.9'\"\n"
                )
                (bt / "aapt").chmod(0o755)
                apktool_bin = root / f"apktool-{apktool_ver}"
                apktool_bin.write_text(f"#!/usr/bin/env bash\necho '{apktool_ver}'\n")
                apktool_bin.chmod(0o755)
                return bt, apktool_bin

            # 1. Expected versions pass toolchain gate cleanly by default (REQUIRE_EXPECTED_TOOLCHAIN unset -> 1)
            bt_ok, apktool_ok = make_fake_tools("34.0.0", "3.0.3")
            for name, version in (("python3", "Python 3.13.1"),
                                  ("java", 'openjdk version "17.0.21.1" 2026-11-17')):
                tool = bt_ok / name
                tool.write_text(f"#!/bin/sh\necho '{version}'\n")
                tool.chmod(0o755)
            env_ok = {
                "PATH": "/usr/bin:/bin:/opt/homebrew/bin",
                "ANDROID_BUILD_TOOLS": str(bt_ok),
                "APKTOOL_BIN": str(apktool_ok),
            }
            env_ok["PATH"] = str(bt_ok) + ":" + env_ok["PATH"]
            proc_ok = subprocess.run(["bash", str(staged)], capture_output=True, text=True, env=env_ok)
            self.assertIn(
                "Toolchain: apktool=3.0.3 build-tools=34.0.0 (apksigner=0.9) d8=D8 8.2.2-dev",
                proc_ok.stdout,
            )
            self.assertIn("python=", proc_ok.stdout)
            self.assertIn("java=", proc_ok.stdout)
            self.assertNotIn("WARNING:", proc_ok.stderr)
            self.assertIn("Refusing unexpected base APK identity", proc_ok.stderr)

            override = bt_ok / "python-alt"
            override.write_text("#!/bin/sh\necho Python 3.14.2\n")
            override.chmod(0o755)
            alternate = subprocess.run(["bash", str(staged)], capture_output=True, text=True,
                                       env=dict(env_ok, PYTHON_BIN=str(override)))
            self.assertIn("python=Python 3.14.2", alternate.stdout)
            self.assertNotIn("WARNING:", alternate.stderr)

            for name in ("python3", "java", "d8", "apksigner"):
                tool = bt_ok / name
                original = tool.read_text()
                tool.write_text("#!/bin/sh\necho wrong\n")
                bad = subprocess.run(["bash", str(staged)], capture_output=True, text=True, env=env_ok)
                tool.write_text(original)
                self.assertIn("Refusing build due to toolchain version mismatch", bad.stderr, name)

            # 2. Mismatched versions fail closed by default (when REQUIRE_EXPECTED_TOOLCHAIN is unset)
            bt_bad, apktool_bad = make_fake_tools("35.0.0", "2.9.3")
            env_default_strict = {
                "PATH": "/usr/bin:/bin:/opt/homebrew/bin",
                "ANDROID_BUILD_TOOLS": str(bt_bad),
                "APKTOOL_BIN": str(apktool_bad),
            }
            proc_strict = subprocess.run(["bash", str(staged)], capture_output=True, text=True, env=env_default_strict)
            self.assertNotEqual(proc_strict.returncode, 0)
            self.assertIn("WARNING: apktool version mismatch", proc_strict.stderr)
            self.assertIn("WARNING: build-tools version mismatch", proc_strict.stderr)
            self.assertIn("Refusing build due to toolchain version mismatch", proc_strict.stderr)
            self.assertNotIn("Refusing unexpected base APK identity", proc_strict.stderr)

            # 3. Explicit REQUIRE_EXPECTED_TOOLCHAIN=0 overrides strict failure and warns only
            env_opt_out = dict(env_default_strict, REQUIRE_EXPECTED_TOOLCHAIN="0")
            proc_warn = subprocess.run(["bash", str(staged)], capture_output=True, text=True, env=env_opt_out)
            self.assertIn("WARNING: apktool version mismatch", proc_warn.stderr)
            self.assertIn("WARNING: build-tools version mismatch", proc_warn.stderr)
            self.assertNotIn("Refusing build due to toolchain version mismatch", proc_warn.stderr)
            self.assertIn("Refusing unexpected base APK identity", proc_warn.stderr)

    def test_zip_timestamp_normalizer_preserves_order_compression_and_normalizes_dates(self):
        source = SCRIPT.read_text()
        match = re.search(
            r'python3 - "\$WORK/unsigned\.apk" "\$WORK/unsigned\.normalized\.apk" <<\'PY\'\n(.*?)\nPY',
            source,
            re.S,
        )
        self.assertIsNotNone(match, "Could not locate embedded ZIP timestamp normalizer")
        norm_code = match.group(1)

        # Normalizer must run after apktool b and before zipalign
        build_idx = source.index('"$APKTOOL" b "$SRC" -o "$WORK/unsigned.apk"')
        norm_idx = source.index('"$WORK/unsigned.normalized.apk"')
        align_idx = source.index('"$BT/zipalign" -p -f 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"')
        self.assertLess(build_idx, norm_idx)
        self.assertLess(norm_idx, align_idx)

        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            apk1 = td_path / "u1.apk"
            apk2 = td_path / "u2.apk"
            for apk, dt in ((apk1, (2026, 12, 27, 10, 0, 0)), (apk2, (2026, 12, 27, 10, 0, 10))):
                with zipfile.ZipFile(apk, "w") as zf:
                    z1 = zipfile.ZipInfo("resources.arsc", date_time=dt)
                    z1.compress_type = zipfile.ZIP_STORED
                    z1.external_attr = 0o644 << 16
                    z1.create_system = 3
                    zf.writestr(z1, b"raw-arsc-bytes", compress_type=zipfile.ZIP_STORED)

                    z2 = zipfile.ZipInfo("classes.dex", date_time=dt)
                    z2.compress_type = zipfile.ZIP_DEFLATED
                    z2.external_attr = 0o644 << 16
                    z2.create_system = 3
                    zf.writestr(z2, b"dex-payload" * 30, compress_type=zipfile.ZIP_DEFLATED)

            # apktool marks even ASCII names UTF-8. Patch both headers because
            # Python 3.13 silently clears the flag when constructing fixtures.
            data = bytearray(apk2.read_bytes())
            for signature, offset in ((b"PK\x03\x04", 6), (b"PK\x01\x02", 8)):
                headers = list(re.finditer(re.escape(signature), data))
                self.assertEqual(len(headers), 2)
                for header in headers:
                    struct.pack_into("<H", data, header.start() + offset, 0x800)
            apk2.write_bytes(data)
            with zipfile.ZipFile(apk2) as archive:
                self.assertEqual([i.flag_bits for i in archive.infolist()], [0x800] * 2)

            for version in ("python3.13", "python3.14"):
                interpreter = shutil.which(version)
                if interpreter:
                    other = td_path / version
                    shutil.copyfile(apk2, other)
                    subprocess.run([interpreter, "-c", norm_code, str(other), str(other) + ".norm"],
                                   check=True)

            for apk in (apk1, apk2):
                proc = subprocess.run(
                    [sys.executable, "-c", norm_code, str(apk), str(apk) + ".norm"],
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(proc.returncode, 0, proc.stderr)

            self.assertEqual(apk1.read_bytes(), apk2.read_bytes())
            for other in td_path.glob("python3.*"):
                self.assertEqual(other.read_bytes(), apk1.read_bytes(), other.name)
            with zipfile.ZipFile(apk1, "r") as zf:
                infos = zf.infolist()
                self.assertEqual([i.flag_bits for i in infos], [0x800] * 2)
                self.assertEqual([i.filename for i in infos], ["resources.arsc", "classes.dex"])
                self.assertEqual([i.compress_type for i in infos], [zipfile.ZIP_STORED, zipfile.ZIP_DEFLATED])
                self.assertEqual([i.date_time for i in infos], [(2008, 2, 29, 0, 0, 0)] * 2)
                self.assertEqual([i.external_attr for i in infos], [0o644 << 16, 0o644 << 16])
                self.assertEqual([i.create_system for i in infos], [3, 3])


if __name__ == "__main__":
    unittest.main()
