from pathlib import Path
import subprocess
import unittest

PATCH = Path(__file__).parents[1]
REPO_ROOT = PATCH.parents[1]
D_SMALI = PATCH / "smali/androidx/work/impl/constraints/d.smali"
REL_D_SMALI = "patches/duboku-v7.5/smali/androidx/work/impl/constraints/d.smali"


class WorkManagerApi22PatchTest(unittest.TestCase):
    def test_workmanager_d_smali_exists_is_not_git_ignored_and_uses_compat_helper(self):
        self.assertTrue(D_SMALI.is_file(), f"Missing WorkManager API-22 patch: {D_SMALI}")

        proc = subprocess.run(
            ["git", "check-ignore", REL_D_SMALI],
            cwd=REPO_ROOT,
            capture_output=True,
            text=True,
        )
        self.assertEqual(
            proc.returncode,
            1,
            f"{REL_D_SMALI} must not be git-ignored (rc={proc.returncode}, stdout={proc.stdout.strip()!r}, stderr={proc.stderr.strip()!r})",
        )

        source = D_SMALI.read_text(encoding="utf-8")
        self.assertIn(
            "invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->getActiveNetwork(Landroid/net/ConnectivityManager;)Landroid/net/Network;",
            source,
        )
        self.assertNotIn(
            "Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;",
            source,
        )


if __name__ == "__main__":
    unittest.main()
