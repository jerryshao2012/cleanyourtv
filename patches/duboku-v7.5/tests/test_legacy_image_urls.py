from pathlib import Path
import re
import unittest

PATCH = Path(__file__).parents[1]


def method(source, name):
    match = re.search(rf"\.method[^\n]*{re.escape(name)}\([^\n]*\n(.*?)\.end method", source, re.S)
    if not match:
        raise AssertionError(f"Missing method {name}")
    return match.group(0)


class LegacyImageUrlTest(unittest.TestCase):
    def test_api22_23_fallback_converts_any_https_host_without_affecting_api24_plus(self):
        java = (PATCH / "shim/DubokuCompat.java").read_text()
        source = java[java.index("public static String fixImageUrl"):]
        source = source[:source.index("\n    }") + 6]
        self.assertIn("Build.VERSION.SDK_INT < 24", source)
        self.assertNotIn("Build.VERSION.SDK_INT < 26", source)
        self.assertIn('url.startsWith("https://")', source)
        self.assertIn('"http://" + url.substring(8)', source)
        self.assertNotIn("pic.dbokutv.com", source)

        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali").read_text()
        body = method(smali, "fixImageUrl")
        self.assertRegex(body, r"const/16 v\d+, 0x18\s+if-ge v\d+, v\d+")
        self.assertNotIn("0x1a", body)
        self.assertIn('const-string v0, "https://"', body)
        self.assertIn('const-string v1, "http://"', body)
        self.assertNotIn("pic.dbokutv.com", body)

    def test_enable_tls12_remains_enabled_for_api24_25_https(self):
        java = (PATCH / "shim/DubokuCompat.java").read_text()
        source = java[java.index("public static void enableTls12"):]
        source = source[:source.index("\n    }") + 6]
        self.assertIn("Build.VERSION.SDK_INT < 26", source)

        smali = (PATCH / "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali").read_text()
        body = method(smali, "enableTls12")
        self.assertRegex(body, r"const/16 v\d+, 0x1a\s+if-ge v\d+, v\d+")


if __name__ == "__main__":
    unittest.main()
