"""Validate tracked Duboku deliveries and record the variant just built."""
import argparse
import hashlib
from pathlib import Path
import re
import struct
import subprocess
import zipfile

from test_smali_invoke_abi import _parse_dex_bytes
from verify_dex_method_capacity import DEX_METHOD_LIMIT, method_counts

NOTES = "duboku-v7.5-patch-notes.md"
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
        classes = {}
        _parse_dex_bytes(archive.read("classes4.dex"), classes)
        cloud = classes.get("Lcom/supertws/dubokutv/CloudSyncClient;")
        for name, descriptor in (("markCloudDirtyRevision", "(Landroid/content/Context;)J"),
                                 ("acknowledgeDirtyRevision", "(Landroid/content/Context;J)V")):
            if not cloud or (name, descriptor) not in cloud.static_methods:
                raise ValueError(f"{apk}: stale classes4.dex, missing static CloudSyncClient.{name}{descriptor}")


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


def read_manifest(root, rebuilding=False):
    # Require the complete canonical layout, even when replacing our own hashes.
    lines = iter((root / MANIFEST).read_bytes().decode().splitlines(keepends=True))
    revisions = {}
    for variant, paths in PATHS.items():
        header = re.fullmatch(rf"# cleanyourtv {re.escape(variant)} ([0-9a-f]{{40}})\n", next(lines, ""))
        if not header:
            raise ValueError(f"invalid checksum header for {variant}")
        revisions[variant] = header[1]
        for path in paths:
            match = re.fullmatch(rf"([0-9a-f]{{64}})  {re.escape(path)}\n", next(lines, ""))
            if not match:
                raise ValueError(f"invalid checksum line for {path}")
            if rebuilding and variant != VARIANT:
                if match[1] != hashlib.sha256((root / path).read_bytes()).hexdigest():
                    raise ValueError(f"other variant checksum mismatch for {path}")
    if next(lines, None) is not None:
        raise ValueError("unexpected checksum manifest entries")
    return revisions


def release_notes(candidate, revision):
    counts = method_counts(candidate)
    names = ("classes.dex", "classes3.dex")
    used = " / ".join(str(counts[name]) for name in names)
    free = " / ".join(str(DEX_METHOD_LIMIT - counts[name]) for name in names)
    digest = hashlib.sha256(candidate.read_bytes()).hexdigest()
    line = (f"- 本次 APK SHA-256 为 `{digest}`。classes.dex / classes3.dex 剩余方法 ID 为 {free}。"
            f"已用方法 ID 为 {used}。构建源码：`cleanyourtv {VARIANT} {revision}`。")
    notes, replacements = re.subn(r"^- 本次 APK SHA-256 为 .*?$", line,
                                  (PATCH / NOTES).read_text(), flags=re.MULTILINE)
    if replacements != 1:
        raise ValueError("expected one current APK entry in patch notes")
    return notes


def check_variants(root, candidate=None):
    # render() enforces byte identity of the USB copy with the primary APK.
    for variant, paths in PATHS.items():
        apk = candidate if candidate is not None and variant == VARIANT else root / paths[0]
        check_markers(apk)


def preflight(root, candidate):
    revisions = read_manifest(root, rebuilding=True)
    check_variants(root, candidate)
    revisions[VARIANT] = source_revision()
    return revisions, release_notes(candidate, revisions[VARIANT])


def delivery(root, candidate=None):
    manifest = root / MANIFEST
    tracked = root / PATHS[VARIANT][0]
    if candidate is None:
        revisions = read_manifest(root)
        if manifest.read_bytes() != render(root, revisions):
            raise ValueError(f"{manifest}: checksum or format mismatch")
        check_variants(root)
        source_revision(revisions[VARIANT])
        return

    revisions, notes = preflight(root, candidate)
    if candidate.read_bytes() != tracked.read_bytes():
        raise ValueError("published APK differs from build candidate")
    expected = render(root, revisions)
    tmp = manifest.with_suffix(".sha256.tmp")
    tmp.write_bytes(expected)
    tmp.replace(manifest)
    notes_path = PATCH / NOTES
    tmp = notes_path.with_suffix(".md.tmp")
    tmp.write_text(notes)
    tmp.replace(notes_path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--candidate", type=Path)
    parser.add_argument("--publish", type=Path)
    args = parser.parse_args()
    try:
        if args.candidate:
            preflight(ROOT, args.candidate)
        else:
            delivery(ROOT, args.publish)
    except (ValueError, OSError, KeyError, IndexError, struct.error, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        raise SystemExit(f"Delivery failed: {exc}. Restore tracked files or rebuild the affected variant "
                         "with VERIFY_DELIVERY=0 bash build_universal_apks.sh")
