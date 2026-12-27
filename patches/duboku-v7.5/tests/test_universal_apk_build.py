from pathlib import Path
import unittest

PATCH = Path(__file__).parents[1]
SCRIPT = PATCH / "build_universal_apks.sh"


class UniversalApkBuildTest(unittest.TestCase):
    def test_release_builder_requires_legacy_base_and_updates_every_distribution_copy(self):
        self.assertTrue(SCRIPT.is_file(), "Use the checked-in universal APK builder")
        source = SCRIPT.read_text()
        self.assertIn("Updated独播库TV_v7.5.apk", source)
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
        orig_guard = 'if [ -f "$ORIG_APK" ] && [ ! "$ORIG_APK" -ef "$BASE" ]; then'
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


if __name__ == "__main__":
    unittest.main()
