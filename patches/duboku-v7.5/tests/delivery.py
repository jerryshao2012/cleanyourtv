"""Validate tracked Duboku deliveries and record the variant just built."""
import argparse
import os
from contextlib import ExitStack
from tempfile import TemporaryDirectory
import hashlib
from pathlib import Path
import re
import struct
import subprocess
import zipfile

from test_smali_invoke_abi import _parse_dex_bytes, parse_smali_declaration
from verify_dex_method_capacity import DEFAULT_FREE_WARNING, DEX_METHOD_LIMIT, method_counts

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


CHINA_MARKERS = (b"cleanyourtv-img-proxy", b"wsrv.nl", b"119.29.29.29", b"executeImageRequest")
MAIN_FORBIDDEN = CHINA_MARKERS + (b"weserv.nl", b"resolveHost", b"isChinaEnvironment",
                                  b"rewriteChinaImageUrl", b"duboku_net_cache.properties")


def check_variant(apk, variant):
    with zipfile.ZipFile(apk) as archive:
        found = set()
        for name in archive.namelist():
            if re.fullmatch(r"classes[0-9]*\.dex", name):
                data = archive.read(name)
                for token in MAIN_FORBIDDEN + (b"Dbg$", b"192.168.87.39"):
                    if token in data:
                        found.add(token)
    if found.intersection((b"Dbg$", b"192.168.87.39")) or (
            found if variant == "main" else not found.issuperset(CHINA_MARKERS)):
        raise ValueError(f"{apk}: unexpected variant markers for {variant}: {sorted(found)}")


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


def validate_notes(root, revisions, notes, candidate=None):
    # Compare complete records, allowing either order and unrelated history.
    records = [line for line in notes.splitlines()
               if line.startswith("- 本次 APK SHA-256")]
    for variant, paths in PATHS.items():
        apk = candidate if candidate is not None and variant == VARIANT else root / paths[0]
        expected = release_line(apk, variant, revisions[variant])
        if records.count(expected) != 1:
            raise ValueError(f"{NOTES}: expected exactly one matching {variant} record: {expected}")
    if len(records) != len(PATHS):
        raise ValueError(f"{NOTES}: unexpected APK record")


def check_lan_layout(apk):
    counts = method_counts(apk)
    free = DEX_METHOD_LIMIT - counts["classes3.dex"]
    if free <= DEFAULT_FREE_WARNING:
        raise ValueError(f"{apk}: classes3.dex has {free} free method IDs, need more than {DEFAULT_FREE_WARNING}")

    package = "com/supertws/dubokutv"
    expected = {}
    for path in (PATCH / "smali_classes3" / package).glob("LanSyncManager*.smali"):
        info = parse_smali_declaration(path.read_text(), path)
        if info.descriptor in expected:
            raise ValueError(f"duplicate LAN definition: {info.descriptor}")
        expected[info.descriptor] = info
    if f"L{package}/LanSyncManager;" not in expected:
        raise ValueError("missing LanSyncManager source")
    with zipfile.ZipFile(apk) as archive:
        for dex in counts:
            classes = {}
            _parse_dex_bytes(archive.read(dex), classes)
            actual = {key: info for key, info in classes.items()
                      if key.startswith(f"L{package}/LanSyncManager")}
            if actual != (expected if dex == "classes4.dex" else {}):
                raise ValueError(f"{apk}: unexpected LanSyncManager definitions in {dex}")


def sync_sibling_notes(root):
    """Import only the sibling record from the shared, checksum-verified release."""
    revisions = read_manifest(root)
    if (root / MANIFEST).read_bytes() != render(root, revisions):
        raise ValueError("checksum or format mismatch")
    sibling = next(key for key in PATHS if key != VARIANT)
    apk = root / PATHS[sibling][0]
    check_variant(apk, sibling)
    check_markers(apk)
    check_lan_layout(apk)
    path = PATCH / NOTES
    line = release_line(apk, sibling, revisions[sibling])
    notes, count = re.subn(rf"^- 本次 APK SHA-256 为 .*构建源码：`cleanyourtv {re.escape(sibling)} .*$",
                           line, path.read_text(), flags=re.MULTILINE)
    if count != 1:
        raise ValueError("expected one sibling record")
    validate_notes(root, revisions, notes)
    path.write_text(notes)


BUILD_TOOLS = Path(os.environ.get("ANDROID_BUILD_TOOLS", "/opt/homebrew/share/android-commandlinetools/build-tools/34.0.0"))
SIGNER = "ab5e76e770923e99d6ee84686fa96ba159013941d674456ef2330a9829cbc7ae"
REQUIRED = {"AndroidManifest.xml", "resources.arsc", "classes.dex", *(f"classes{i}.dex" for i in range(2, 7))}
for abi in ("armeabi-v7a", "arm64-v8a", "x86", "x86_64"):
    for lib in ("dubokutv", "androidx.graphics.path", "datastore_shared_counter"):
        REQUIRED.add(f"lib/{abi}/lib{lib}.so")
    if abi.startswith("arm"):
        REQUIRED.add(f"lib/{abi}/libdubokushim.so")


def verify_apk(apk):
    with zipfile.ZipFile(apk) as archive:
        entries = archive.infolist()
        if len(entries) != len(set(archive.namelist())):
            raise ValueError("duplicate APK entries")
        missing = REQUIRED - {item.filename for item in entries if item.file_size}
        if missing:
            raise ValueError(f"missing required APK entries: {sorted(missing)}")
    certs = subprocess.check_output([BUILD_TOOLS / "apksigner", "verify", "--print-certs", apk], text=True)
    if re.findall(r"^Signer #\d+ certificate SHA-256 digest: (\w+)$", certs, re.M) != [SIGNER]:
        raise ValueError("unexpected APK signer")
    package = subprocess.check_output([BUILD_TOOLS / "aapt", "dump", "badging", apk], text=True)
    if not package.startswith("package: name='com.supertws.dubokutv' versionCode='33' versionName='7.5' "):
        raise ValueError("wrong package or version")


def verify_build_inputs(root, candidate, revision):
    # Standalone bytes carry no trusted provenance. Rebuild independently from
    # the clean committed inputs and compare the complete signed artifact.
    with TemporaryDirectory() as folder:
        rebuilt = Path(folder) / "rebuilt.apk"
        env = dict(os.environ, BUILD_ONLY_CANDIDATE=str(rebuilt), VERIFY_DELIVERY="0")
        subprocess.run(["bash", str(PATCH / "build_universal_apks.sh")], env=env, check=True)
        if source_revision(revision) != revision:
            raise ValueError("build input revision changed during candidate verification")
        if candidate.read_bytes() != rebuilt.read_bytes():
            raise ValueError("candidate does not reproduce from committed build inputs")


def preflight(root, candidate):
    data = candidate.read_bytes()
    with TemporaryDirectory() as folder:
        snapshot = Path(folder) / "candidate.apk"
        snapshot.write_bytes(data)
        snapshot.chmod(0o400)
        revisions, notes = validate_snapshot(root, snapshot)
    return revisions, notes, data


def validate_snapshot(root, candidate):
    for path in (MANIFEST, PATHS[VARIANT][0], *(f for key in PATHS if key != VARIANT for f in PATHS[key])):
        if not (root / path).is_file():
            raise ValueError(f"restore mandatory input before rebuilding: {path}")
    revisions = read_manifest(root, rebuilding=True)
    verify_apk(candidate)
    check_markers(candidate)
    check_lan_layout(candidate)
    check_variant(candidate, VARIANT)
    revisions[VARIANT] = source_revision()
    verify_build_inputs(root, candidate, revisions[VARIANT])
    notes = release_notes(candidate, revisions[VARIANT])
    validate_notes(root, revisions, notes, candidate)
    return revisions, notes


def delivery(root, candidate=None):
    manifest = root / MANIFEST
    if candidate is None:
        revisions = read_manifest(root)
        if manifest.read_bytes() != render(root, revisions):
            raise ValueError(f"{manifest}: checksum or format mismatch")
        # render already verified that each USB copy matches its primary APK.
        for variant, paths in PATHS.items():
            apk = root / paths[0]
            try:
                check_markers(apk)
                check_lan_layout(apk)
                check_variant(apk, variant)
            except (ValueError, OSError, KeyError, IndexError, struct.error, zipfile.BadZipFile) as exc:
                raise ValueError(f"{variant} ({apk}): {exc}") from exc
        source_revision(revisions[VARIANT])
        validate_notes(root, revisions, (PATCH / NOTES).read_text())
        return

    revisions, notes, data = preflight(root, candidate)
    changes = {root / path: data for path in PATHS[VARIANT]}
    changes[manifest] = render(root, revisions, data)
    changes[PATCH / NOTES] = notes.encode()
    # Stage on each destination filesystem. Keep the originals until every
    # replacement succeeds so a late write failure cannot split a release.
    if source_revision(revisions[VARIANT]) != revisions[VARIANT]:
        raise ValueError("build input revision changed before publication")
    with ExitStack() as staging, ExitStack() as rollback:
        pending = []
        for target, content in changes.items():
            folder = Path(staging.enter_context(TemporaryDirectory(dir=target.parent)))
            new, old = folder / "new", folder / "old"
            new.write_bytes(content)
            if target in (root / path for path in PATHS[VARIANT][1:]) and not target.exists():
                old = None
            else:
                old.hardlink_to(target)
            pending.append((target, new, old))
        for target, new, old in pending:
            new.replace(target)
            if old is None:
                rollback.callback(target.unlink)
            else:
                rollback.callback(old.replace, target)
        rollback.pop_all()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    options = parser.add_mutually_exclusive_group()
    options.add_argument("--sync-sibling-notes", action="store_true")
    options.add_argument("--candidate", type=Path)
    options.add_argument("--publish", type=Path)
    args = parser.parse_args()
    try:
        if args.sync_sibling_notes:
            sync_sibling_notes(ROOT)
        elif args.candidate:
            preflight(ROOT, args.candidate)
        else:
            delivery(ROOT, args.publish)
    except (ValueError, OSError, KeyError, IndexError, struct.error, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        raise SystemExit(f"Delivery failed: {exc}. Restore the primary APK, original, manifest and sibling files first. Rebuild "
                         "with VERIFY_DELIVERY=0 bash build_universal_apks.sh")
