"""Validate tracked Duboku deliveries and record the variant just built."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess
import zipfile

PATCH = Path(__file__).resolve().parents[1]
ROOT = PATCH.parents[2]
VARIANT = "hisense-suzhou"
MANIFEST = "apks/duboku-v7.5.sha256"
PATHS = {
    "main": ("apks/common/Updated独播库TV_v7.5.apk",
             "devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk"),
    "hisense-suzhou": ("apks/common/Updated独播库TV_v7.5-china.apk",),
}


def check_markers(apk):
    with zipfile.ZipFile(apk) as archive:
        for dex, marker in (("classes3.dex", b"markCloudDirtyRevision"),
                            ("classes4.dex", b"acknowledgeDirtyRevision")):
            if marker + b"\0" not in archive.read(dex):
                raise ValueError(f"{apk}: stale {dex}, missing {marker.decode()}")


def source_revision(recorded=None):
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=PATCH, text=True).strip()

    head = git("rev-parse", "HEAD")
    # Sony shares main's patch tree. Documentation and test-only commits
    # don't require shipping new bytes.
    inputs = (".", ":(exclude)tests", ":(exclude)*.md")
    if git("status", "--porcelain", "--untracked-files=all", "--", *inputs):
        raise ValueError("Commit pending Duboku build inputs before publishing")
    if recorded and git("diff", "--name-only", recorded, head, "--", *inputs):
        raise ValueError(f"stale {VARIANT} APK: build inputs changed since {recorded} (HEAD {head})")
    return head


def render(root, revisions):
    lines = []
    for variant, paths in PATHS.items():
        lines.append(f"# cleanyourtv {variant} {revisions[variant]}\n")
        hashes = {path: hashlib.sha256((root / path).read_bytes()).hexdigest() for path in paths}
        if len(set(hashes.values())) != 1:
            raise ValueError(f"{variant} APK and USB copy differ")
        lines.extend(f"{digest}  {path}\n" for path, digest in hashes.items())
    return "".join(lines).encode()


def delivery(root, candidate=None):
    manifest = root / MANIFEST
    previous = manifest.read_bytes()
    revisions = dict(re.findall(r"^# cleanyourtv (\S+) ([0-9a-f]{40})$",
                                previous.decode(), re.MULTILINE))
    # Never attribute the other branch's existing binary to our HEAD.
    # Only the variant being rebuilt may change its hashes or revision.
    expected = render(root, revisions)
    if candidate is not None:
        check_markers(candidate)
        if candidate.read_bytes() != (root / PATHS[VARIANT][0]).read_bytes():
            raise ValueError("published APK differs from build candidate")
        def sibling(data):
            return [line for line in data.splitlines(keepends=True)
                    if not line.startswith(f"# cleanyourtv {VARIANT} ".encode())
                    and not any(line.endswith(f"  {path}\n".encode()) for path in PATHS[VARIANT])]
        if sibling(previous) != sibling(expected):
            raise ValueError("other variant checksum mismatch, restore its tracked delivery first")
        revisions[VARIANT] = source_revision()
        tmp = manifest.with_suffix(".sha256.tmp")
        tmp.write_bytes(render(root, revisions))
        tmp.replace(manifest)
    elif previous != expected:
        raise ValueError(f"{manifest}: checksum or format mismatch")
    check_markers(root / PATHS[VARIANT][0])
    source_revision(revisions[VARIANT])


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--candidate", type=Path)
    parser.add_argument("--publish", type=Path)
    args = parser.parse_args()
    try:
        if args.candidate:
            check_markers(args.candidate)
            source_revision()
        else:
            delivery(ROOT, args.publish)
    except (ValueError, OSError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        raise SystemExit(f"Delivery failed: {exc}. Restore tracked files or rebuild {VARIANT} "
                         "with VERIFY_DELIVERY=0 bash build_universal_apks.sh")
