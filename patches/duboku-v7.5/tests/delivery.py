"""Validate tracked Duboku deliveries and record the variant just built."""
import argparse
from contextlib import ExitStack
from tempfile import TemporaryDirectory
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


def render(root, revisions, candidate=None):
    lines = []
    for variant, paths in PATHS.items():
        lines.append(f"# cleanyourtv {variant} {revisions[variant]}\n")
        hashes = {}
        for path in paths:
            data = candidate if variant == VARIANT and candidate is not None else (root / path).read_bytes()
            hashes[path] = hashlib.sha256(data).hexdigest()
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


def release_line(candidate, variant, revision):
    counts = method_counts(candidate)
    names = ("classes.dex", "classes3.dex")
    used = " / ".join(str(counts[name]) for name in names)
    free = " / ".join(str(DEX_METHOD_LIMIT - counts[name]) for name in names)
    digest = hashlib.sha256(candidate.read_bytes()).hexdigest()
    return (f"- 本次 APK SHA-256 为 `{digest}`。classes.dex / classes3.dex 剩余方法 ID 为 {free}。"
            f"已用方法 ID 为 {used}。构建源码：`cleanyourtv {variant} {revision}`。")


def release_notes(candidate, revision):
    line = release_line(candidate, VARIANT, revision)
    notes, replacements = re.subn(rf"^- 本次 APK SHA-256 为 .*构建源码：`cleanyourtv {re.escape(VARIANT)} .*$", line,
                                  (PATCH / NOTES).read_text(), flags=re.MULTILINE)
    if replacements != 1:
        raise ValueError("expected one current APK entry in patch notes")
    return notes


def preflight(root, candidate):
    revisions = read_manifest(root, rebuilding=True)
    check_markers(candidate)
    revisions[VARIANT] = source_revision()
    return revisions, release_notes(candidate, revisions[VARIANT])


def delivery(root, candidate=None):
    manifest = root / MANIFEST
    if candidate is None:
        revisions = read_manifest(root)
        if manifest.read_bytes() != render(root, revisions):
            raise ValueError(f"{manifest}: checksum or format mismatch")
        for paths in PATHS.values():
            check_markers(root / paths[0])
        source_revision(revisions[VARIANT])
        # Compare complete records, allowing either order and unrelated history.
        records = [line for line in (PATCH / NOTES).read_text().splitlines()
                   if line.startswith("- 本次 APK SHA-256")]
        for variant, paths in PATHS.items():
            expected = release_line(root / paths[0], variant, revisions[variant])
            if records.count(expected) != 1:
                raise ValueError(f"{NOTES}: expected exactly one matching {variant} record: {expected}")
        if len(records) != len(PATHS):
            raise ValueError(f"{NOTES}: unexpected APK record")
        return

    revisions, notes = preflight(root, candidate)
    data = candidate.read_bytes()
    changes = {root / path: data for path in PATHS[VARIANT]}
    changes[manifest] = render(root, revisions, data)
    changes[PATCH / NOTES] = notes.encode()
    # Stage on each destination filesystem. Keep the originals until every
    # replacement succeeds so a late write failure cannot split a release.
    with ExitStack() as staging, ExitStack() as rollback:
        pending = []
        for target, content in changes.items():
            folder = Path(staging.enter_context(TemporaryDirectory(dir=target.parent)))
            new, old = folder / "new", folder / "old"
            new.write_bytes(content)
            old.hardlink_to(target)
            pending.append((target, new, old))
        for target, new, old in pending:
            new.replace(target)
            rollback.callback(old.replace, target)
        rollback.pop_all()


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
