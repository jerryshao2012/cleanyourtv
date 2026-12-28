from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

PATCH = Path(__file__).parents[1]
REPO_ROOT = PATCH.parents[1]
D_SMALI = PATCH / "smali/androidx/work/impl/constraints/d.smali"
REL_D_SMALI = "patches/duboku-v7.5/smali/androidx/work/impl/constraints/d.smali"
COMPAT_CALL = (
    "invoke-static {v0}, Lcom/supertws/dubokutv/DubokuCompat;->"
    "getActiveNetwork(Landroid/net/ConnectivityManager;)Landroid/net/Network;"
)
RAW_API23_CALL = "Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;"


def _find_unanchored_work_ignore_lines(gitignore_path: Path) -> list[str]:
    if not gitignore_path.is_file():
        return []
    bad = []
    for raw in gitignore_path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith("!"):
            continue
        if line in {"work", "work/", "**/work", "**/work/"}:
            bad.append(line)
    return bad


def _is_git_work_tree(repo_root: Path) -> bool:
    if shutil.which("git") is None:
        return False
    proc = subprocess.run(
        ["git", "rev-parse", "--is-inside-work-tree"],
        cwd=repo_root,
        capture_output=True,
        text=True,
    )
    return proc.returncode == 0 and proc.stdout.strip() == "true"


def verify_workmanager_patch_tree(repo_root: Path) -> bool:
    """Verify d.smali, .gitignore, and (when inside a git work tree) git ignore/tracking state.

    Returns True when git metadata checks ran, False when using the non-git fallback.
    """
    d_smali = repo_root / REL_D_SMALI
    if not d_smali.is_file():
        raise AssertionError(f"Missing WorkManager API-22 patch: {d_smali}")

    source = d_smali.read_text(encoding="utf-8")
    if COMPAT_CALL not in source:
        raise AssertionError(f"{d_smali} must call {COMPAT_CALL}")
    if RAW_API23_CALL in source:
        raise AssertionError(f"{d_smali} must not call API 23 {RAW_API23_CALL} directly")

    gitignore = repo_root / ".gitignore"
    bad_ignore_lines = _find_unanchored_work_ignore_lines(gitignore)
    if bad_ignore_lines:
        raise AssertionError(
            f"{gitignore} contains unanchored work ignore pattern(s) {bad_ignore_lines} "
            f"that would hide {REL_D_SMALI}; anchor as /work/ instead"
        )

    if not _is_git_work_tree(repo_root):
        return False

    ignore_proc = subprocess.run(
        ["git", "check-ignore", REL_D_SMALI],
        cwd=repo_root,
        capture_output=True,
        text=True,
    )
    if ignore_proc.returncode != 1:
        raise AssertionError(
            f"{REL_D_SMALI} must not be git-ignored "
            f"(rc={ignore_proc.returncode}, stdout={ignore_proc.stdout.strip()!r}, stderr={ignore_proc.stderr.strip()!r})"
        )

    tracked_proc = subprocess.run(
        ["git", "ls-files", "--error-unmatch", REL_D_SMALI],
        cwd=repo_root,
        capture_output=True,
        text=True,
    )
    if tracked_proc.returncode != 0:
        raise AssertionError(
            f"{REL_D_SMALI} must be tracked in git "
            f"(rc={tracked_proc.returncode}, stdout={tracked_proc.stdout.strip()!r}, stderr={tracked_proc.stderr.strip()!r})"
        )

    return True


class WorkManagerApi22PatchTest(unittest.TestCase):
    def test_workmanager_d_smali_exists_is_not_git_ignored_and_uses_compat_helper(self):
        verify_workmanager_patch_tree(REPO_ROOT)

    def test_non_git_directory_fallback_validates_d_smali_and_gitignore(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            target = root / REL_D_SMALI
            target.parent.mkdir(parents=True)
            target.write_text(D_SMALI.read_text(encoding="utf-8"), encoding="utf-8")

            # Anchored /work/ passes without .git
            (root / ".gitignore").write_text("backup/\n/work/\n*.apk\n", encoding="utf-8")
            self.assertFalse(verify_workmanager_patch_tree(root))

            # Unanchored work/ fails without .git
            (root / ".gitignore").write_text("backup/\nwork/\n*.apk\n", encoding="utf-8")
            with self.assertRaises(AssertionError) as ctx:
                verify_workmanager_patch_tree(root)
            self.assertIn("unanchored work ignore pattern", str(ctx.exception))

            # Missing .gitignore still passes when d.smali is intact
            (root / ".gitignore").unlink()
            self.assertFalse(verify_workmanager_patch_tree(root))


if __name__ == "__main__":
    unittest.main()
