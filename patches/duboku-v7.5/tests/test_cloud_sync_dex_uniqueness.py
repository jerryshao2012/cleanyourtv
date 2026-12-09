from pathlib import Path
import unittest


PATCH = Path(__file__).resolve().parents[1]
DESCRIPTOR = "Lcom/supertws/dubokutv/CloudSyncClient;"
REQUIRED = (
    "createJoinCode()Ljava/lang/String;",
    "redeemJoinCode(Ljava/lang/String;)Lorg/json/JSONObject;",
    "mergeFamilies(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONArray;Z)Lorg/json/JSONObject;",
    "cancelPendingCloudSync()V",
)


class CloudSyncDexUniquenessTest(unittest.TestCase):
    def test_only_complete_classes4_implementation_is_packaged(self):
        classes3 = PATCH / "smali_classes3/com/supertws/dubokutv"
        classes4 = PATCH / "smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali"
        script = (PATCH / "build_universal_apks.sh").read_text()

        self.assertFalse(list(classes3.glob("CloudSyncClient*.smali")))
        source = classes4.read_text()
        declared = "\n".join(line.split()[-1] for line in source.splitlines() if line.startswith(".method "))
        for signature in REQUIRED:
            self.assertIn(signature, declared)
        self.assertIn('rm -f "$SRC/smali_classes3/com/supertws/dubokutv/CloudSyncClient"*.smali', script)

    def test_family_menu_uses_group_icon_and_builder_overlays_it(self):
        profile = PATCH / "smali_classes3/com/supertws/dubokutv/presentation/screens/profile/ProfileScreens.smali"
        icon = PATCH / "res/drawable/ic_profile_family.xml"
        public = PATCH / "res/values/family_icon_public.xml"
        script = (PATCH / "build_universal_apks.sh").read_text()

        self.assertIn('const v2, 0x7f080102', profile.read_text())
        self.assertIn("android:pathData=", icon.read_text())
        self.assertIn('name="ic_profile_family" id="0x7f080102"', public.read_text())
        self.assertIn('cp "$PATCH_DIR/res/drawable/ic_profile_family.xml" "$SRC/res/drawable/"', script)
        self.assertIn('cp "$PATCH_DIR/res/values/family_icon_public.xml" "$SRC/res/values/"', script)


if __name__ == "__main__":
    unittest.main()
