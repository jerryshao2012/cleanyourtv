from pathlib import Path
import re
import unittest


PATCH = Path(__file__).parents[1]
SMALI = PATCH / "smali_classes4/mc/c.smali"
MANIFEST = PATCH / "AndroidManifest.xml"
COMPAT_JAVA = PATCH / "shim/DubokuCompat.java"
COMPAT_SMALI = PATCH / "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali"


class Android22CleartextPolicyTest(unittest.TestCase):
    def test_api22_returns_default_without_loading_api23_policy_class(self):
        source = SMALI.read_text()
        method = re.search(
            r"\.method public final h\(Ljava/lang/String;\)Z(.*?)\.end method",
            source,
            re.S,
        ).group(1)

        api23_guard = re.search(
            r"const/16 v1, 0x17\s+if-lt v0, v1, :(\w+)", method
        )
        self.assertIsNotNone(api23_guard, "API 22 must branch before referencing NetworkSecurityPolicy")
        legacy_label = re.search(
            rf":{api23_guard.group(1)}\s+const/4 p1, 0x1\s+return p1",
            method,
        )
        self.assertIsNotNone(legacy_label, "API <23 should use Android's default cleartext behavior")

    def test_api24_25_cleartext_boundary_preserves_https_image_urls(self):
        manifest = MANIFEST.read_text()
        self.assertIn('android:usesCleartextTraffic="true"', manifest)
        self.assertIn('android:networkSecurityConfig="@xml/network_security_config"', manifest)
        self.assertFalse(
            (PATCH / "res/xml/network_security_config.xml").exists(),
            "main must restore vanilla cleartextTrafficPermitted=false config on API >= 24",
        )

        # Confirm mc/c.smali delegates API >= 24 (0x18) to per-host NetworkSecurityPolicy
        # (enforcing networkSecurityConfig) while API 23 uses manifest usesCleartextTraffic.
        mc_method = re.search(
            r"\.method public final h\(Ljava/lang/String;\)Z(.*?)\.end method",
            SMALI.read_text(),
            re.S,
        ).group(1)
        self.assertRegex(mc_method, r"const/16 v1, 0x18\s+(?:\.line \d+\s+)*if-lt v0, v1, :\w+")
        self.assertIn(
            "Landroid/security/NetworkSecurityPolicy;->isCleartextTrafficPermitted(Ljava/lang/String;)Z",
            mc_method,
        )
        self.assertIn(
            "Landroid/security/NetworkSecurityPolicy;->isCleartextTrafficPermitted()Z",
            mc_method,
        )

        # Downgrading HTTPS -> HTTP only on API < 24 keeps API 22-23 working while
        # preventing API 24-25 from being blocked by vanilla cleartextTrafficPermitted=false.
        java = COMPAT_JAVA.read_text()
        fix_java = java[java.index("public static String fixImageUrl"):]
        fix_java = fix_java[:fix_java.index("\n    }") + 6]
        self.assertIn("Build.VERSION.SDK_INT < 24", fix_java)
        self.assertNotIn("Build.VERSION.SDK_INT < 26", fix_java)

        tls_java = java[java.index("public static void enableTls12"):]
        tls_java = tls_java[:tls_java.index("\n    }") + 6]
        self.assertIn("Build.VERSION.SDK_INT < 26", tls_java)

        compat_smali = COMPAT_SMALI.read_text()
        fix_smali = re.search(
            r"\.method public static fixImageUrl\(Ljava/lang/String;\)Ljava/lang/String;(.*?)\.end method",
            compat_smali,
            re.S,
        ).group(1)
        self.assertRegex(fix_smali, r"const/16 v\d+, 0x18\s+if-ge v\d+, v\d+")
        self.assertNotIn("0x1a", fix_smali)

        tls_smali = re.search(
            r"\.method public static enableTls12\(Ljavax/net/ssl/SSLSocket;\)V(.*?)\.end method",
            compat_smali,
            re.S,
        ).group(1)
        self.assertRegex(tls_smali, r"const/16 v\d+, 0x1a\s+if-ge v\d+, v\d+")


if __name__ == "__main__":
    unittest.main()
