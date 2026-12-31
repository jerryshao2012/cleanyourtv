#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
PATCH_DIR="$SCRIPT_DIR"
BASE="$ROOT/apks/common/Updated独播库TV_v7.5.apk"
ORIG_APK="$ROOT/apks/common/独播库TV_v7.5.apk"
ORIG_APK_EXPECTED_SHA256="28b8e7ade8bd6958e3e80f8f3fa520ceb541f51f67a13e7cfcf26bdd9651fbee"
BT="${ANDROID_BUILD_TOOLS:-/opt/homebrew/share/android-commandlinetools/build-tools/34.0.0}"
APKTOOL="${APKTOOL_BIN:-apktool}"
EXPECTED_APKTOOL_VERSION="3.0.3"
EXPECTED_BUILD_TOOLS_VERSION="34.0.0"
REQUIRE_EXPECTED_TOOLCHAIN="${REQUIRE_EXPECTED_TOOLCHAIN:-1}"
AAPT="$BT/aapt"
KEYSTORE="$ROOT/apks/debug.keystore"

if [ ! -f "$ORIG_APK" ]; then
    echo "Missing original baseline APK: $ORIG_APK" >&2
    exit 1
fi
ORIG_APK_SHA256="$(shasum -a 256 "$ORIG_APK" | awk '{print $1}')"
if [ "$ORIG_APK_SHA256" != "$ORIG_APK_EXPECTED_SHA256" ]; then
    echo "Original baseline APK SHA-256 mismatch: expected $ORIG_APK_EXPECTED_SHA256, got $ORIG_APK_SHA256 ($ORIG_APK)" >&2
    exit 1
fi

for file in "$BASE" "$KEYSTORE" "$AAPT" "$BT/apksigner" "$BT/zipalign"; do
    test -f "$file" || { echo "Restore mandatory build input (VERIFY_DELIVERY=0 still requires it): $file" >&2; exit 1; }
done
# Keep every Python build step on the selected interpreter.
python3() { command "${PYTHON_BIN:-python3}" "$@"; }
TOOLCHAIN_MISMATCH=0
check_toolchain_versions() {
    local apktool_ver bt_ver apksigner_ver d8_ver py_ver java_ver mismatch=0
    apktool_ver="$("$APKTOOL" --version 2>/dev/null | head -n 1 | tr -d '\r' || true)"
    bt_ver="$(basename "$BT")"
    apksigner_ver="$("$BT/apksigner" version 2>/dev/null | head -n 1 | tr -d '\r' || true)"
    d8_ver=""
    if [ -x "$BT/d8" ]; then
        d8_ver="$("$BT/d8" --version 2>/dev/null | head -n 1 | awk '{print $1, $2, $4}' | tr -d '\r' || true)"
    fi
    py_ver="$(python3 --version 2>&1 | head -n 1 | tr -d '\r' || true)"
    java_ver="$(java -version 2>&1 | head -n 1 | tr -d '\r' || true)"
    echo "Toolchain: apktool=${apktool_ver:-unknown} build-tools=${bt_ver} (apksigner=${apksigner_ver:-unknown}) d8=${d8_ver:-unknown} python=${py_ver:-unknown} java=${java_ver:-unknown}"
    if [ "$apktool_ver" != "$EXPECTED_APKTOOL_VERSION" ]; then
        echo "WARNING: apktool version mismatch: expected $EXPECTED_APKTOOL_VERSION, got ${apktool_ver:-unknown}" >&2
        mismatch=1
    fi
    if [ "$bt_ver" != "$EXPECTED_BUILD_TOOLS_VERSION" ]; then
        echo "WARNING: build-tools version mismatch: expected $EXPECTED_BUILD_TOOLS_VERSION, got ${bt_ver:-unknown}" >&2
        mismatch=1
    fi
    local tool actual expected
    if ! [[ "$py_ver" =~ ^Python[[:space:]]3\.(13|14)\.[0-9]+$ ]]; then
        echo "WARNING: python version mismatch: expected Python 3.13.x or 3.14.x, got ${py_ver:-unknown}" >&2
        mismatch=1
    fi
    for tool in java d8 apksigner; do
        case "$tool" in
            java) actual="$java_ver"; expected='openjdk version "17.0.21.1" 2026-11-17' ;;
            d8) actual="$d8_ver"; expected="D8 8.2.2-dev facedf41bbd28b563d1e9e09c5f72d7c5ca598d5" ;;
            apksigner) actual="$apksigner_ver"; expected="0.9" ;;
        esac
        if [ "$actual" != "$expected" ]; then
            echo "WARNING: $tool version mismatch: expected $expected, got ${actual:-unknown}" >&2
            mismatch=1
        fi
    done
    TOOLCHAIN_MISMATCH="$mismatch"
    if [ "$mismatch" -ne 0 ] && [ "$REQUIRE_EXPECTED_TOOLCHAIN" != "0" ]; then
        echo "Refusing build due to toolchain version mismatch (REQUIRE_EXPECTED_TOOLCHAIN=${REQUIRE_EXPECTED_TOOLCHAIN}; set REQUIRE_EXPECTED_TOOLCHAIN=0 for diagnostics only)" >&2
        exit 1
    fi
}
check_toolchain_versions
export D8_BIN="$BT/d8"
cmp "$PATCH_DIR/smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali" \
    "$PATCH_DIR/smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali" || {
    echo "FamilyIdentity dex copies differ; sync classes3 and classes6 before building" >&2
    exit 1
}

BASE_BADGING="$($AAPT dump badging "$BASE")"
grep -Fq "package: name='com.supertws.dubokutv' versionCode='33' versionName='7.5'" <<<"$BASE_BADGING" || {
    echo "Refusing unexpected base APK identity (expected com.supertws.dubokutv 33/7.5): $BASE" >&2
    exit 1
}
grep -Fq "sdkVersion:'22'" <<<"$BASE_BADGING" || {
    echo "Refusing non-API-22 base APK: $BASE" >&2
    exit 1
}

for abi in arm64-v8a armeabi-v7a; do
    unzip -Z1 "$BASE" | grep -F "lib/$abi/libdubokushim.so" >/dev/null || {
        echo "Base APK is missing Xiaomi 3 compatibility shim for $abi" >&2
        exit 1
    }
done
for file in \
    "$PATCH_DIR/smali/j5/f0.smali" \
    "$PATCH_DIR/smali/coil/fetch/k.smali" \
    "$PATCH_DIR/smali_classes4/mc/c.smali" \
    "$PATCH_DIR/smali_classes3/com/supertws/dubokutv/DubokuCompat.smali" \
    "$PATCH_DIR/shim/libdubokushim.arm64.so" \
    "$PATCH_DIR/shim/libdubokushim.v7a.so"; do
    test -f "$file" || { echo "Missing required compatibility patch: $file" >&2; exit 1; }
done

python3 - "$BASE" "$ORIG_APK" "$PATCH_DIR" <<'PY'
import hashlib, re, struct, sys, zipfile
from pathlib import Path

base_apk, orig_apk, patch_dir = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])

EXPECTED_SHIMS = {
    "lib/arm64-v8a/libdubokushim.so": patch_dir / "shim/libdubokushim.arm64.so",
    "lib/armeabi-v7a/libdubokushim.so": patch_dir / "shim/libdubokushim.v7a.so",
}
EXPECTED_LIBDUBOKUTV_SHA256 = {
    "lib/arm64-v8a/libdubokutv.so": "47878f41b276394e0aeee8feb2aef239dbca5966c8f357f9f8b37b31328fdb2c",
    "lib/armeabi-v7a/libdubokutv.so": "71703108e4768babd42183d6cfe0d6db9cc5c2d2ba08ff61e7f8e48e9a375a08",
    "lib/x86/libdubokutv.so": "15ae5f2016cb3337aec2a6cf88a592133f07928de5f8f6760adbf3f43db88984",
    "lib/x86_64/libdubokutv.so": "b74557317923ba09d3ac00e0d6e6fc0f46652cbdf769a0905dff3cccc185c89f",
}
# Exact verified legacy carry-over class present in tracked Updated独播库TV_v7.5.apk:
# - LambdaMethod: D8 runtime annotation referenced by SyncVersionStore$0.smali
ALLOWED_BASE_LEGACY_CLASSES = {
    "Lcom/android/tools/r8/annotations/LambdaMethod;",
}
ALLOWED_DUPLICATE_CLASSES = {
    "Lcom/supertws/dubokutv/FamilyIdentity;": ["classes3.dex", "classes6.dex"],
}
DEX_RE = re.compile(r"^classes\d*\.dex$")
V1_SIG_RE = re.compile(r"^META-INF/(MANIFEST\.MF|[^/]+\.(SF|RSA|DSA|EC))$")

def read_uleb128(data: bytes, pos: int) -> tuple[int, int]:
    res = 0
    shift = 0
    while True:
        b = data[pos]
        pos += 1
        res |= (b & 0x7F) << shift
        if (b & 0x80) == 0:
            return res, pos
        shift += 7

def read_other_entries(zf: zipfile.ZipFile) -> tuple[dict[str, str], dict[str, str]]:
    non_meta: dict[str, str] = {}
    meta_non_sig: dict[str, str] = {}
    for name in zf.namelist():
        if name.endswith("/"):
            continue
        if (
            DEX_RE.match(name)
            or name.startswith("lib/")
            or name.startswith("res/")
            or name in ("resources.arsc", "AndroidManifest.xml")
            or V1_SIG_RE.match(name)
        ):
            continue
        digest = hashlib.sha256(zf.read(name)).hexdigest()
        if name.startswith("META-INF/"):
            meta_non_sig[name] = digest
        else:
            non_meta[name] = digest
    return non_meta, meta_non_sig

def read_dex_classes(zf: zipfile.ZipFile) -> dict[str, list[tuple[str, bytes, bytes]]]:
    """Map class_desc -> list[(dex_name, struct_sig_sha256, layout_sig_sha256)] across all classes*.dex."""
    classes: dict[str, list[tuple[str, bytes, bytes]]] = {}
    dex_names = sorted(n for n in zf.namelist() if DEX_RE.match(n))
    if not dex_names:
        raise SystemExit(f"No classes*.dex entries found in {zf.filename}")
    for name in dex_names:
        data = zf.read(name)
        if len(data) < 112 or data[:4] != b"dex\n":
            raise SystemExit(f"Invalid DEX header in {zf.filename}:{name}")
        (
            s_sz, s_off,
            t_sz, t_off,
            p_sz, p_off,
            f_sz, f_off,
            m_sz, m_off,
            c_sz, c_off,
        ) = struct.unpack_from("<12I", data, 56)
        s_offs = struct.unpack_from(f"<{s_sz}I", data, s_off)
        t_idxs = struct.unpack_from(f"<{t_sz}I", data, t_off)
        str_cache: dict[int, str] = {}

        def get_str(idx: int) -> str:
            val = str_cache.get(idx)
            if val is not None:
                return val
            pos = s_offs[idx]
            while data[pos] >= 0x80:
                pos += 1
            pos += 1
            val = data[pos:data.index(0, pos)].decode("utf-8", errors="replace")
            str_cache[idx] = val
            return val

        def get_type(idx: int) -> str:
            return get_str(t_idxs[idx])

        proto_cache: dict[int, str] = {}

        def get_proto(idx: int) -> str:
            val = proto_cache.get(idx)
            if val is not None:
                return val
            _, ret_idx, params_off = struct.unpack_from("<III", data, p_off + idx * 12)
            if params_off == 0:
                params = ""
            else:
                psz = struct.unpack_from("<I", data, params_off)[0]
                params = "".join(get_type(ti) for ti in struct.unpack_from(f"<{psz}H", data, params_off + 4))
            val = f"({params}){get_type(ret_idx)}"
            proto_cache[idx] = val
            return val

        for i in range(c_sz):
            c_idx, access, super_idx, ifaces_off, _src_idx, _ann_off, cdata_off, _sval_off = struct.unpack_from(
                "<8I", data, c_off + i * 32
            )
            cls = get_type(c_idx)
            super_desc = "" if super_idx == 0xFFFFFFFF else get_type(super_idx)
            if ifaces_off:
                isz = struct.unpack_from("<I", data, ifaces_off)[0]
                ifaces = ",".join(get_type(ti) for ti in struct.unpack_from(f"<{isz}H", data, ifaces_off + 4))
            else:
                ifaces = ""
            struct_parts = [f"C:{cls}:{access}:{super_desc}:{ifaces}"]
            layout_parts = [struct_parts[0]]
            if cdata_off:
                pos = cdata_off
                sf_cnt, pos = read_uleb128(data, pos)
                if_cnt, pos = read_uleb128(data, pos)
                dm_cnt, pos = read_uleb128(data, pos)
                vm_cnt, pos = read_uleb128(data, pos)
                for tag, cnt in (("SF", sf_cnt), ("IF", if_cnt)):
                    fidx = 0
                    for _ in range(cnt):
                        diff, pos = read_uleb128(data, pos)
                        faccess, pos = read_uleb128(data, pos)
                        fidx += diff
                        _fc, ft_idx, fn_idx = struct.unpack_from("<HHI", data, f_off + fidx * 8)
                        line = f"{tag}:{get_str(fn_idx)}:{get_type(ft_idx)}:{faccess}"
                        struct_parts.append(line)
                        layout_parts.append(line)
                for tag, cnt in (("DM", dm_cnt), ("VM", vm_cnt)):
                    midx = 0
                    for _ in range(cnt):
                        diff, pos = read_uleb128(data, pos)
                        maccess, pos = read_uleb128(data, pos)
                        code_off, pos = read_uleb128(data, pos)
                        midx += diff
                        _mc, mp_idx, mn_idx = struct.unpack_from("<HHI", data, m_off + midx * 8)
                        mhead = f"{tag}:{get_str(mn_idx)}{get_proto(mp_idx)}:{maccess}"
                        struct_parts.append(f"{mhead}:{int(code_off != 0)}")
                        if code_off:
                            regs, ins, outs, tries, _dbg, insns_sz = struct.unpack_from("<HHHHII", data, code_off)
                            layout_parts.append(f"{mhead}:{regs},{ins},{outs},{tries},{insns_sz}")
                        else:
                            layout_parts.append(f"{mhead}:0")
            struct_sig = hashlib.sha256("\n".join(struct_parts).encode("utf-8")).digest()
            layout_sig = hashlib.sha256("\n".join(layout_parts).encode("utf-8")).digest()
            classes.setdefault(cls, []).append((name, struct_sig, layout_sig))
    return classes

def read_patch_classes(pdir: Path) -> set[str]:
    classes: set[str] = set()
    for part in ("smali", "smali_classes3", "smali_classes4", "smali_classes6"):
        smali_root = pdir / part
        if not smali_root.is_dir():
            continue
        for smali_file in smali_root.rglob("*.smali"):
            first_line = smali_file.read_text(encoding="utf-8", errors="replace").splitlines()[0]
            match = re.search(r"(L[^;\s]+;)", first_line)
            if match:
                classes.add(match.group(1))
    return classes

with zipfile.ZipFile(base_apk, "r") as zb, zipfile.ZipFile(orig_apk, "r") as zo:
    base_libs = {n for n in zb.namelist() if n.startswith("lib/") and not n.endswith("/")}
    orig_libs = {n for n in zo.namelist() if n.startswith("lib/") and not n.endswith("/")}
    expected_libs = orig_libs | set(EXPECTED_SHIMS)
    if base_libs != expected_libs:
        extra_libs = sorted(base_libs - expected_libs)
        missing_libs = sorted(expected_libs - base_libs)
        raise SystemExit(
            f"Base APK native library set mismatch (extra={extra_libs}, missing={missing_libs})"
        )

    for apk_lib, checked_in in EXPECTED_SHIMS.items():
        if zb.read(apk_lib) != checked_in.read_bytes():
            raise SystemExit(
                f"Base APK shim {apk_lib} does not match checked-in {checked_in}"
            )

    for apk_lib, expected_sha in EXPECTED_LIBDUBOKUTV_SHA256.items():
        if apk_lib not in base_libs:
            raise SystemExit(f"Base APK is missing expected patched library {apk_lib}")
        actual_sha = hashlib.sha256(zb.read(apk_lib)).hexdigest()
        if actual_sha != expected_sha:
            raise SystemExit(
                f"Base APK {apk_lib} SHA-256 mismatch: expected {expected_sha}, got {actual_sha}"
            )

    for apk_lib in sorted(orig_libs - set(EXPECTED_LIBDUBOKUTV_SHA256)):
        if zb.read(apk_lib) != zo.read(apk_lib):
            raise SystemExit(
                f"Base APK untouched native library {apk_lib} differs from original baseline APK"
            )

    base_non_meta, base_meta_non_sig = read_other_entries(zb)
    orig_non_meta, orig_meta_non_sig = read_other_entries(zo)
    if base_non_meta != orig_non_meta:
        extra_entries = sorted(set(base_non_meta) - set(orig_non_meta))
        missing_entries = sorted(set(orig_non_meta) - set(base_non_meta))
        diff_entries = sorted(
            k for k in set(base_non_meta) & set(orig_non_meta) if base_non_meta[k] != orig_non_meta[k]
        )
        raise SystemExit(
            f"Base APK non-DEX entry mismatch vs original baseline APK "
            f"(extra={extra_entries[:10]}, missing={missing_entries[:10]}, sha256_diff={diff_entries[:10]})"
        )
    # apktool strips non-signature META-INF/* files during rebuild (0 entries in rebuilt base vs 132 in orig).
    # Reject any injected or tampered non-signature META-INF/* entry while accepting stripped or exact-orig sets.
    if base_meta_non_sig and base_meta_non_sig != orig_meta_non_sig:
        extra_meta = sorted(set(base_meta_non_sig) - set(orig_meta_non_sig))
        missing_meta = sorted(set(orig_meta_non_sig) - set(base_meta_non_sig))
        diff_meta = sorted(
            k for k in set(base_meta_non_sig) & set(orig_meta_non_sig) if base_meta_non_sig[k] != orig_meta_non_sig[k]
        )
        raise SystemExit(
            f"Base APK non-signature META-INF entry mismatch vs original baseline APK "
            f"(extra={extra_meta[:10]}, missing={missing_meta[:10]}, sha256_diff={diff_meta[:10]})"
        )

    base_dex_classes = read_dex_classes(zb)
    orig_dex_classes = read_dex_classes(zo)

patch_classes = read_patch_classes(patch_dir)
base_classes = set(base_dex_classes)
orig_classes = set(orig_dex_classes)
missing_orig = sorted(orig_classes - base_classes)
if missing_orig:
    raise SystemExit(
        f"Base APK is missing {len(missing_orig)} class(es) from original baseline APK: "
        + ", ".join(missing_orig[:10])
    )
unaccounted = sorted(base_classes - orig_classes - patch_classes - ALLOWED_BASE_LEGACY_CLASSES)
if unaccounted:
    raise SystemExit(
        f"Base APK contains {len(unaccounted)} unaccounted/stale class(es) not in original APK or patches: "
        + ", ".join(unaccounted[:10])
    )

for cls, entries in sorted(base_dex_classes.items()):
    if len(entries) <= 1:
        continue
    dexes = [d for d, _, _ in entries]
    if dexes != ALLOWED_DUPLICATE_CLASSES.get(cls):
        raise SystemExit(
            f"Base APK contains unexpected duplicate class descriptor across DEX files: {cls} in {dexes}"
        )
    if len({layout_sig for _, _, layout_sig in entries}) != 1:
        raise SystemExit(
            f"Base APK cross-DEX duplicate class {cls} differs between {dexes[0]} and {dexes[1]}"
        )

patched_or_script_classes = patch_classes | {
    "Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;",
}
modified_orig: list[str] = []
for cls, o_entries in sorted(orig_dex_classes.items()):
    if cls in patched_or_script_classes:
        continue
    b_entries = base_dex_classes.get(cls, [])
    o_struct = [(d, s) for d, s, _ in o_entries]
    b_struct = [(d, s) for d, s, _ in b_entries]
    if b_struct != o_struct:
        modified_orig.append(cls)
if modified_orig:
    raise SystemExit(
        f"Base APK has {len(modified_orig)} non-patched original class(es) with structural or DEX mismatch: "
        + ", ".join(modified_orig[:10])
    )
PY

python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$BASE" "$PATCH_DIR"
if [ ! "$ORIG_APK" -ef "$BASE" ]; then
    python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$ORIG_APK" "$PATCH_DIR"
fi

if [ "${VERIFY_DELIVERY:-0}" = 1 ]; then
    python3 "$PATCH_DIR/tests/delivery.py"
fi
for test_file in "$PATCH_DIR"/tests/test_*.py; do
    # A stale tracked release must be repairable. Check it at delivery below.
    if [ "${test_file##*/}" = test_delivery.py ]; then
        python3 "$test_file" DeliveryFixtures
    else
        python3 "$test_file"
    fi
done

BUILD_INPUT_REVISION="$(python3 - "$PATCH_DIR/tests" <<'REV'
import sys
sys.path.insert(0, sys.argv[1])
import delivery
print(delivery.source_revision())
REV
)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/duboku-universal.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
SRC="$WORK/source"
"$APKTOOL" d -f "$BASE" -o "$SRC"
# Restore vanilla non-China files from original APK whenever not overridden by patches
ORIG_SRC="$WORK/orig"
"$APKTOOL" d -f "$ORIG_APK" -o "$ORIG_SRC"
for vanilla in \
    "smali/androidx/appcompat/widget/s.smali" \
    "smali_classes3/com/supertws/dubokutv/presentation/update/UpdateScreenViewModel\$checkUpdate\$1.smali" \
    "res/xml/network_security_config.xml"; do
    if [ ! -f "$PATCH_DIR/$vanilla" ]; then
        test -f "$ORIG_SRC/$vanilla" || { echo "Missing vanilla file in original APK: $vanilla" >&2; exit 1; }
        mkdir -p "$(dirname "$SRC/$vanilla")"
        cp "$ORIG_SRC/$vanilla" "$SRC/$vanilla"
    fi
done
python3 - "$SRC" "$ORIG_SRC" "$PATCH_DIR" <<'PY'
import sys
from pathlib import Path

src_dir, orig_dir, patch_dir = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])

def rel_files(root: Path) -> set[str]:
    if not root.is_dir():
        return set()
    return {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file()}

base_res = rel_files(src_dir / "res")
orig_res = rel_files(orig_dir / "res")
# Only files actually copied below may replace decoded baseline inputs.
resource_overlays = {
    "res/xml/network_security_config.xml",
    "res/color/family_sync_button_text.xml",
    "res/drawable/family_sync_button_focus.xml",
    "res/drawable/ic_profile_family.xml",
    "res/drawable/ic_rewind_30_seconds_forward.xml",
    "res/raw/isrg_root_x1.pem",
    "res/values/strings.xml",
    "res/values-zh-rTW/strings.xml",
    "res/values/family_icon_public.xml",
    "res/values/public.xml",
}
patch_res = {path[4:] for path in resource_overlays if (patch_dir / path).is_file()}
missing_res = sorted(orig_res - base_res)
extra_res = sorted(base_res - orig_res - patch_res)
if missing_res or extra_res:
    raise SystemExit(
        f"Decoded base res/ tree mismatch vs original APK (extra={extra_res[:10]}, missing={missing_res[:10]})"
    )

# AAPT reorders enum/flag declarations within an attr on round-trip.
def resource_bytes(path, rel):
    if rel != "values/attrs.xml":
        return path.read_bytes()
    import xml.etree.ElementTree as ET
    root = ET.parse(path).getroot()
    for attr in root.iter("attr"):
        if all(child.tag in ("flag", "enum") for child in attr):
            attr[:] = sorted(attr, key=lambda child: (child.tag, child.get("name")))
    return ET.canonicalize(ET.tostring(root), strip_text=True)

for rel in sorted(orig_res - patch_res):
    if resource_bytes(src_dir / "res" / rel, rel) != resource_bytes(orig_dir / "res" / rel, rel):
        raise SystemExit(f"Decoded base resource mismatch: res/{rel}")

# Reapply the scripted listener patch from pristine input, even when the
# previous release already moved it from classes3 to classes4.
listener = Path("com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali")
original_listener = orig_dir / "smali_classes3" / listener
if original_listener.is_file():
    (src_dir / "smali_classes4" / listener).unlink(missing_ok=True)
    (src_dir / "smali_classes3" / listener).write_bytes(original_listener.read_bytes())

# Raw instruction operands and encoded values index DEX-local pools that
# change during assembly. Compare complete baksmali output with references
# resolved, including instructions, try/catch targets, annotations and fields.
for original in orig_dir.glob("smali*/**/*.smali"):
    rel = original.relative_to(orig_dir)
    if rel.parts[0] in ("smali", "smali_classes3", "smali_classes4", "smali_classes6") and (patch_dir / rel).is_file():
        continue
    candidate = src_dir / rel
    if not candidate.is_file() or candidate.read_bytes() != original.read_bytes():
        raise SystemExit(f"Decoded base code mismatch: {rel}")

fi3 = src_dir / "smali_classes3/com/supertws/dubokutv/FamilyIdentity.smali"
fi6 = src_dir / "smali_classes6/com/supertws/dubokutv/FamilyIdentity.smali"
if fi3.is_file() and fi6.is_file() and fi3.read_bytes() != fi6.read_bytes():
    raise SystemExit("Decoded base FamilyIdentity.smali differs between smali_classes3 and smali_classes6")
PY
FAMILY_PANEL_CLASSES="$SRC/smali_classes5/com/supertws/dubokutv"
mkdir -p "$FAMILY_PANEL_CLASSES"
find "$FAMILY_PANEL_CLASSES" -maxdepth 1 -type f \
    \( -name 'FamilySyncPanel.smali' -o -name 'FamilySyncPanel$*.smali' \) -delete
find "$SRC" -type f -path '*/com/supertws/dubokutv/Dbg$*.smali' -delete
find "$SRC" -type f -path '*/com/supertws/dubokutv/presentation/screens/profile/FamilyPanelFocusListener.smali' -delete
# The base may already contain a relocated LAN implementation.
rm -f "$SRC/smali_classes4/com/supertws/dubokutv/LanSyncManager"*.smali
rm -f "$SRC/smali_classes3/com/supertws/dubokutv/LanSyncManager"*.smali \
      "$SRC/smali_classes3/com/supertws/dubokutv/ProgressSyncJobService"*.smali \
      "$SRC/smali_classes3/com/supertws/dubokutv/FamilySyncActivity"*.smali \
      "$SRC/smali_classes4/com/supertws/dubokutv/CloudSyncClient"*.smali \
      "$SRC/smali_classes4/com/supertws/dubokutv/FamilySyncActivity"*.smali
for part in smali smali_classes3 smali_classes4; do
    cp -R "$PATCH_DIR/$part/." "$SRC/$part/"
done
# Keep the source overlay intact for Java/Smali checks. Move the entire
# family together after overlay to preserve classes3 method-ID headroom.
mv "$SRC/smali_classes3/com/supertws/dubokutv/LanSyncManager"*.smali \
   "$SRC/smali_classes4/com/supertws/dubokutv/"
# Co-locate guard and handoff state with the manager for classes3 headroom.
for family in HandoffProgress PlaybackSaveGuard; do
    rm -f "$SRC/smali_classes4/com/supertws/dubokutv/$family"*.smali
    mv "$SRC/smali_classes3/com/supertws/dubokutv/$family"*.smali "$SRC/smali_classes4/com/supertws/dubokutv/"
done
PLAYER_LISTENER="$SRC/smali_classes3/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"
if [ ! -f "$PLAYER_LISTENER" ]; then
    PLAYER_LISTENER="$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"
fi
python3 "$PATCH_DIR/patch_player_pause.py" "$PLAYER_LISTENER"
mkdir -p "$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer"
if [[ "$PLAYER_LISTENER" == "$SRC/smali_classes3/"* ]]; then
    mv "$PLAYER_LISTENER" "$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"
    PLAYER_LISTENER="$SRC/smali_classes4/com/supertws/dubokutv/presentation/screens/videoPlayer/n0.smali"
fi
python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$BASE" "$PATCH_DIR" --extra-smali "$PLAYER_LISTENER"
if [ ! "$ORIG_APK" -ef "$BASE" ]; then
    python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$ORIG_APK" "$PATCH_DIR" --extra-smali "$PLAYER_LISTENER"
fi
# ProgressSnapshot is only referenced by CloudSyncClient in classes4; keep one
# definition there to free method IDs in the API-22 base's nearly full classes3.
rm -f "$SRC/smali_classes3/com/supertws/dubokutv/ProgressSnapshot.smali"
test -f "$SRC/smali_classes4/com/supertws/dubokutv/ProgressSnapshot.smali"
rm -f "$SRC/smali_classes5/com/supertws/dubokutv/FamilySyncPanel"*.smali
mkdir -p "$SRC/smali_classes6/com/supertws/dubokutv"
rm -f "$SRC/smali_classes6/com/supertws/dubokutv/FamilySyncPanel"*.smali
cp -R "$PATCH_DIR/smali_classes6/." "$SRC/smali_classes6/"
# CloudSyncClient's complete implementation lives in classes4. The API-22 base
# also contains stale classes3 copies, which otherwise win class loading.
rm -f "$SRC/smali_classes3/com/supertws/dubokutv/CloudSyncClient"*.smali
test -f "$SRC/smali_classes4/com/supertws/dubokutv/CloudSyncClient.smali"
mkdir -p "$SRC/res/color" "$SRC/res/drawable" "$SRC/res/raw" "$SRC/res/values" "$SRC/res/values-zh-rTW" "$SRC/res/xml"
if [ -f "$PATCH_DIR/res/xml/network_security_config.xml" ]; then
    cp "$PATCH_DIR/res/xml/network_security_config.xml" "$SRC/res/xml/"
fi
cp "$PATCH_DIR/res/color/family_sync_button_text.xml" "$SRC/res/color/"
cp "$PATCH_DIR/res/drawable/family_sync_button_focus.xml" "$SRC/res/drawable/"
cp "$PATCH_DIR/res/drawable/ic_profile_family.xml" "$SRC/res/drawable/"
cp "$PATCH_DIR/res/drawable/ic_rewind_30_seconds_forward.xml" "$SRC/res/drawable/"
cp "$PATCH_DIR/res/raw/isrg_root_x1.pem" "$SRC/res/raw/"
cp "$PATCH_DIR/res/values/strings.xml" "$SRC/res/values/"
cp "$PATCH_DIR/res/values-zh-rTW/strings.xml" "$SRC/res/values-zh-rTW/"
cp "$PATCH_DIR/res/values/family_icon_public.xml" "$SRC/res/values/"
cp "$PATCH_DIR/res/values/public.xml" "$SRC/res/values/"
cp "$PATCH_DIR/AndroidManifest.xml" "$PATCH_DIR/apktool.yml" "$SRC/"
mkdir -p "$SRC/lib/arm64-v8a" "$SRC/lib/armeabi-v7a"
cp "$PATCH_DIR/shim/libdubokushim.arm64.so" "$SRC/lib/arm64-v8a/libdubokushim.so"
cp "$PATCH_DIR/shim/libdubokushim.v7a.so" "$SRC/lib/armeabi-v7a/libdubokushim.so"

"$APKTOOL" b "$SRC" -o "$WORK/unsigned.apk"
python3 - "$WORK/unsigned.apk" "$WORK/unsigned.normalized.apk" <<'PY'
import os, sys, zipfile

src_apk, dst_apk = sys.argv[1:3]
FIXED_DATE_TIME = (2008, 2, 29, 0, 0, 0)

# 3.13 clears flag_bits before writing, 3.14 retains the UTF-8 bit.
# Force the published encoding in both local and central headers.
class ApkInfo(zipfile.ZipInfo):
    def _encodeFilenameFlags(self):
        return self.filename.encode("utf-8"), self.flag_bits | 0x800

with zipfile.ZipFile(src_apk, "r") as zin, zipfile.ZipFile(dst_apk, "w") as zout:
    for info in zin.infolist():
        zi = ApkInfo(info.filename, date_time=FIXED_DATE_TIME)
        zi.compress_type = info.compress_type
        zi.external_attr = info.external_attr
        zi.create_system = info.create_system
        zi.flag_bits = 0x800
        zi.comment = info.comment
        zout.writestr(zi, zin.read(info.filename), compress_type=info.compress_type)

os.replace(dst_apk, src_apk)
PY
"$BT/zipalign" -p -f 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
    --out "$WORK/release.apk" "$WORK/aligned.apk"
"$BT/zipalign" -c -p 4 "$WORK/release.apk"
python3 "$PATCH_DIR/tests/verify_dex_method_capacity.py" "$WORK/release.apk"

RELEASE_BADGING="$($AAPT dump badging "$WORK/release.apk")"
grep -Fq "package: name='com.supertws.dubokutv' versionCode='33' versionName='7.5'" <<<"$RELEASE_BADGING"
grep -Fq "sdkVersion:'22'" <<<"$RELEASE_BADGING"
SIGNER="$($BT/apksigner verify --print-certs "$WORK/release.apk")"
grep -Fq "ab5e76e770923e99d6ee84686fa96ba159013941d674456ef2330a9829cbc7ae" <<<"$SIGNER"

python3 - "$WORK/release.apk" \
    "$SRC/smali_classes3/com/supertws/dubokutv/DubokuTvApplication.smali" \
    "$PATCH_DIR/smali_classes3/com/supertws/dubokutv/DubokuCompat.smali" <<'PY'
import hashlib, re, struct, sys, zipfile

apk_path, app_smali_path, compat_smali_path = sys.argv[1:4]
app_smali = open(app_smali_path, encoding="utf-8").read()
if "DubokuCompat;->init" in app_smali:
    raise SystemExit("Forbidden DubokuCompat;->init call found in DubokuTvApplication.smali")

compat_smali = open(compat_smali_path, encoding="utf-8").read()
defined_compat_methods = set(
    re.findall(r"^\.method\s+(?:[^\n]*\s+)?([^\s(]+)(\(\S*\)\S+)\s*$", compat_smali, re.M)
)
if not defined_compat_methods:
    raise SystemExit(f"No methods parsed from {compat_smali_path}")

forbidden_dex = (
    b"Dbg$",
    b"192.168.87.39",
    b"cleanyourtv-img-proxy",
    b"wsrv.nl",
    b"weserv.nl",
    b"119.29.29.29",
    b"executeImageRequest",
    b"resolveHost",
    b"isChinaEnvironment",
    b"rewriteChinaImageUrl",
    b"duboku_net_cache.properties",
)
FORBIDDEN_CLASSES = {
    "Lcom/supertws/dubokutv/presentation/screens/profile/FamilyPanelFocusListener;",
}
ALLOWED_DUPLICATE_CLASSES = {
    "Lcom/supertws/dubokutv/FamilyIdentity;": ["classes3.dex", "classes6.dex"],
}
DEX_RE = re.compile(r"^classes\d*\.dex$")

def read_uleb128(data: bytes, pos: int) -> tuple[int, int]:
    res = 0
    shift = 0
    while True:
        b = data[pos]
        pos += 1
        res |= (b & 0x7F) << shift
        if (b & 0x80) == 0:
            return res, pos
        shift += 7

dangling = []
class_map: dict[str, list[tuple[str, bytes]]] = {}
with zipfile.ZipFile(apk_path) as zf:
    for name in sorted(n for n in zf.namelist() if DEX_RE.match(n)):
        data = zf.read(name)
        for token in forbidden_dex:
            if token in data:
                raise SystemExit(f"Forbidden token {token.decode()!r} found in {name}")
        if len(data) < 112 or data[:4] != b"dex\n":
            raise SystemExit(f"Invalid DEX header in {name}")
        (
            s_sz, s_off,
            t_sz, t_off,
            p_sz, p_off,
            f_sz, f_off,
            m_sz, m_off,
            c_sz, c_off,
        ) = struct.unpack_from("<12I", data, 56)
        s_offs = struct.unpack_from(f"<{s_sz}I", data, s_off)
        t_idxs = struct.unpack_from(f"<{t_sz}I", data, t_off)
        str_cache = {}

        def get_str(idx):
            val = str_cache.get(idx)
            if val is not None:
                return val
            pos = s_offs[idx]
            while data[pos] >= 0x80:
                pos += 1
            pos += 1
            val = data[pos:data.index(0, pos)].decode("utf-8", errors="replace")
            str_cache[idx] = val
            return val

        def get_type(idx):
            return get_str(t_idxs[idx])

        proto_cache = {}

        def get_proto(idx):
            val = proto_cache.get(idx)
            if val is not None:
                return val
            _, ret_idx, params_off = struct.unpack_from("<III", data, p_off + idx * 12)
            if params_off == 0:
                params = ""
            else:
                psz = struct.unpack_from("<I", data, params_off)[0]
                params = "".join(get_type(ti) for ti in struct.unpack_from(f"<{psz}H", data, params_off + 4))
            val = f"({params}){get_type(ret_idx)}"
            proto_cache[idx] = val
            return val

        for i in range(m_sz):
            c_idx, proto_idx, n_idx = struct.unpack_from("<HHI", data, m_off + i * 8)
            if get_type(c_idx) == "Lcom/supertws/dubokutv/DubokuCompat;":
                sig = (get_str(n_idx), get_proto(proto_idx))
                if sig not in defined_compat_methods:
                    dangling.append(f"{name}: Lcom/supertws/dubokutv/DubokuCompat;->{sig[0]}{sig[1]}")

        for i in range(c_sz):
            c_idx, access, super_idx, ifaces_off, _src_idx, _ann_off, cdata_off, _sval_off = struct.unpack_from(
                "<8I", data, c_off + i * 32
            )
            cls = get_type(c_idx)
            if cls in FORBIDDEN_CLASSES:
                raise SystemExit(f"Forbidden dead/purged class found in built APK {name}: {cls}")
            super_desc = "" if super_idx == 0xFFFFFFFF else get_type(super_idx)
            if ifaces_off:
                isz = struct.unpack_from("<I", data, ifaces_off)[0]
                ifaces = ",".join(get_type(ti) for ti in struct.unpack_from(f"<{isz}H", data, ifaces_off + 4))
            else:
                ifaces = ""
            parts = [f"C:{cls}:{access}:{super_desc}:{ifaces}"]
            if cdata_off:
                pos = cdata_off
                sf_cnt, pos = read_uleb128(data, pos)
                if_cnt, pos = read_uleb128(data, pos)
                dm_cnt, pos = read_uleb128(data, pos)
                vm_cnt, pos = read_uleb128(data, pos)
                for tag, cnt in (("SF", sf_cnt), ("IF", if_cnt)):
                    fidx = 0
                    for _ in range(cnt):
                        diff, pos = read_uleb128(data, pos)
                        faccess, pos = read_uleb128(data, pos)
                        fidx += diff
                        _fc, ft_idx, fn_idx = struct.unpack_from("<HHI", data, f_off + fidx * 8)
                        parts.append(f"{tag}:{get_str(fn_idx)}:{get_type(ft_idx)}:{faccess}")
                for tag, cnt in (("DM", dm_cnt), ("VM", vm_cnt)):
                    midx = 0
                    for _ in range(cnt):
                        diff, pos = read_uleb128(data, pos)
                        maccess, pos = read_uleb128(data, pos)
                        code_off, pos = read_uleb128(data, pos)
                        midx += diff
                        _mc, mp_idx, mn_idx = struct.unpack_from("<HHI", data, m_off + midx * 8)
                        mhead = f"{tag}:{get_str(mn_idx)}{get_proto(mp_idx)}:{maccess}"
                        if code_off:
                            regs, ins, outs, tries, _dbg, insns_sz = struct.unpack_from("<HHHHII", data, code_off)
                            parts.append(f"{mhead}:{regs},{ins},{outs},{tries},{insns_sz}")
                        else:
                            parts.append(f"{mhead}:0")
            sig_hash = hashlib.sha256("\n".join(parts).encode("utf-8")).digest()
            class_map.setdefault(cls, []).append((name, sig_hash))

if dangling:
    raise SystemExit("Dangling DubokuCompat method reference(s) found in built APK:\n  " + "\n  ".join(dangling))

for cls, entries in sorted(class_map.items()):
    if len(entries) <= 1:
        continue
    dexes = [d for d, _ in entries]
    if dexes != ALLOWED_DUPLICATE_CLASSES.get(cls):
        raise SystemExit(
            f"Built APK contains unexpected duplicate class descriptor across DEX files: {cls} in {dexes}"
        )
    if len({sig for _, sig in entries}) != 1:
        raise SystemExit(
            f"Built APK cross-DEX duplicate class {cls} differs between {dexes[0]} and {dexes[1]}"
        )
PY

resolve_nsc_path() {
    "$AAPT" dump --values resources "$1" | awk -F'"' '
        /com\.supertws\.dubokutv:xml\/network_security_config:/ && /t=0x03/ { found=1; next }
        found && /\(string8\)/ { print $2; found=0 }
    '
}
ORIG_NSC_PATH="$(resolve_nsc_path "$ORIG_APK")"
REL_NSC_PATH="$(resolve_nsc_path "$WORK/release.apk")"
if [ -z "$ORIG_NSC_PATH" ] || [ "$REL_NSC_PATH" != "res/xml/network_security_config.xml" ]; then
    echo "Failed to resolve xml/network_security_config (orig='$ORIG_NSC_PATH', release='$REL_NSC_PATH')" >&2
    exit 1
fi
ORIG_NSC_TREE="$("$AAPT" dump xmltree "$ORIG_APK" "$ORIG_NSC_PATH")"
REL_NSC_TREE="$("$AAPT" dump xmltree "$WORK/release.apk" "$REL_NSC_PATH")"
if [ -z "$ORIG_NSC_TREE" ] || [ "$ORIG_NSC_TREE" != "$REL_NSC_TREE" ]; then
    echo "Built APK res/xml/network_security_config.xml does not match original baseline APK" >&2
    exit 1
fi

for path in lib/arm64-v8a/libdubokutv.so lib/armeabi-v7a/libdubokutv.so; do
    cmp <(unzip -p "$BASE" "$path") <(unzip -p "$WORK/release.apk" "$path") || {
        echo "Compatibility library changed during APK rebuild: $path" >&2
        exit 1
    }
done
cmp "$PATCH_DIR/shim/libdubokushim.arm64.so" <(unzip -p "$WORK/release.apk" "lib/arm64-v8a/libdubokushim.so") || {
    echo "Built APK arm64 shim does not match shim/libdubokushim.arm64.so" >&2
    exit 1
}
cmp "$PATCH_DIR/shim/libdubokushim.v7a.so" <(unzip -p "$WORK/release.apk" "lib/armeabi-v7a/libdubokushim.so") || {
    echo "Built APK armeabi-v7a shim does not match shim/libdubokushim.v7a.so" >&2
    exit 1
}

# Bind the immutable result to the exact clean source used at build start.
python3 - "$PATCH_DIR" "$BUILD_INPUT_REVISION" "$WORK/release.apk" <<'BIND'
import hashlib, json, subprocess, sys
from pathlib import Path
patch, revision, apk = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
sys.path.insert(0, str(patch / "tests"))
head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=patch, text=True).strip()
inputs = (".", ":(exclude)tests", ":(exclude)*.md")
if head != revision or subprocess.check_output(["git", "status", "--porcelain", "--untracked-files=all", "--", *inputs], cwd=patch):
    raise SystemExit("Build inputs changed during build")
apk.with_suffix(".build.json").write_text(json.dumps({"revision": revision, "sha256": hashlib.sha256(apk.read_bytes()).hexdigest(), "variant": __import__("runpy").run_path(str(patch / "tests/delivery.py"))["VARIANT"], "input_tree": subprocess.check_output(["git", "rev-parse", revision + ":patches/duboku-v7.5"], cwd=patch, text=True).strip()}, sort_keys=True))
BIND
if [ -n "${BUILD_ONLY_CANDIDATE:-}" ]; then
    cp "$WORK/release.apk" "$BUILD_ONLY_CANDIDATE"
    cp "$WORK/release.build.json" "$BUILD_ONLY_CANDIDATE.build.json"
    exit 0
fi
python3 "$PATCH_DIR/tests/delivery.py" --candidate "$WORK/release.apk"
if [ "${VERIFY_DELIVERY:-0}" = 1 ]; then
    python3 "$PATCH_DIR/tests/delivery.py"
    cmp "$WORK/release.apk" "$BASE"
    cmp "$WORK/release.apk" "$ROOT/devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk"
    shasum -a 256 "$BASE"
    exit 0
fi
if [ "$TOOLCHAIN_MISMATCH" != 0 ]; then
    echo "Refusing to publish with a mismatched toolchain" >&2
    exit 1
fi
python3 "$PATCH_DIR/tests/delivery.py" --publish "$WORK/release.apk"
cmp "$ROOT/apks/common/Updated独播库TV_v7.5.apk" "$ROOT/devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk"
shasum -a 256 "$ROOT/apks/common/Updated独播库TV_v7.5.apk" \
    "$ROOT/devices/xiaomi-mibox3/usb-pack/01_独播库TV_v7.5.apk"
