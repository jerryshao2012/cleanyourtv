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
    test -f "$file" || { echo "Missing build input: $file" >&2; exit 1; }
done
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

python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$BASE" "$PATCH_DIR"
if [ ! "$ORIG_APK" -ef "$BASE" ]; then
    python3 "$PATCH_DIR/tests/test_smali_invoke_abi.py" --check --require-android-jar "$ORIG_APK" "$PATCH_DIR"
fi

for test_file in "$PATCH_DIR"/tests/test_*.py; do
    python3 "$test_file"
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/duboku-universal.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
SRC="$WORK/source"
"$APKTOOL" d -f "$BASE" -o "$SRC"
FAMILY_PANEL_CLASSES="$SRC/smali_classes5/com/supertws/dubokutv"
mkdir -p "$FAMILY_PANEL_CLASSES"
find "$FAMILY_PANEL_CLASSES" -maxdepth 1 -type f \
    \( -name 'FamilySyncPanel.smali' -o -name 'FamilySyncPanel$*.smali' \) -delete
find "$SRC" -type f -path '*/com/supertws/dubokutv/Dbg$*.smali' -delete
rm -f "$SRC/smali_classes3/com/supertws/dubokutv/LanSyncManager"*.smali \
      "$SRC/smali_classes3/com/supertws/dubokutv/ProgressSyncJobService"*.smali \
      "$SRC/smali_classes3/com/supertws/dubokutv/FamilySyncActivity"*.smali \
      "$SRC/smali_classes4/com/supertws/dubokutv/CloudSyncClient"*.smali \
      "$SRC/smali_classes4/com/supertws/dubokutv/FamilySyncActivity"*.smali
for part in smali smali_classes3 smali_classes4; do
    cp -R "$PATCH_DIR/$part/." "$SRC/$part/"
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
"$BT/zipalign" -p -f 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
    --out "$WORK/release.apk" "$WORK/aligned.apk"
"$BT/zipalign" -c -p 4 "$WORK/release.apk"

RELEASE_BADGING="$($AAPT dump badging "$WORK/release.apk")"
grep -Fq "package: name='com.supertws.dubokutv' versionCode='33' versionName='7.5'" <<<"$RELEASE_BADGING"
grep -Fq "sdkVersion:'22'" <<<"$RELEASE_BADGING"
SIGNER="$($BT/apksigner verify --print-certs "$WORK/release.apk")"
grep -Fq "ab5e76e770923e99d6ee84686fa96ba159013941d674456ef2330a9829cbc7ae" <<<"$SIGNER"

python3 - "$WORK/release.apk" \
    "$PATCH_DIR/smali_classes3/com/supertws/dubokutv/DubokuCompat.smali" <<'PY'
import re, struct, sys, zipfile

apk_path, compat_smali_path = sys.argv[1:3]
compat_smali = open(compat_smali_path, encoding="utf-8").read()
defined_compat_methods = set(
    re.findall(r"^\.method\s+(?:[^\n]*\s+)?([^\s(]+)(\(\S*\)\S+)\s*$", compat_smali, re.M)
)
if not defined_compat_methods:
    raise SystemExit(f"No methods parsed from {compat_smali_path}")

dangling = []
with zipfile.ZipFile(apk_path) as zf:
    for name in sorted(n for n in zf.namelist() if n.endswith(".dex")):
        data = zf.read(name)
        if b"Dbg$" in data:
            raise SystemExit(f"Forbidden Dbg$ class descriptor found in {name}")
        if b"192.168.87.39" in data:
            raise SystemExit(f"Forbidden debug beacon string 192.168.87.39 found in {name}")
        if len(data) < 112 or data[:4] != b"dex\n":
            raise SystemExit(f"Invalid DEX header in {name}")
        (
            s_sz, s_off,
            t_sz, t_off,
            p_sz, p_off,
            _f_sz, _f_off,
            m_sz, m_off,
            _c_sz, _c_off,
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

if dangling:
    raise SystemExit("Dangling DubokuCompat method reference(s) found in built APK:\n  " + "\n  ".join(dangling))
PY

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

OUT_APK="$ROOT/apks/common/Updated独播库TV_v7.5-china.apk"
cp "$WORK/release.apk" "$OUT_APK"
shasum -a 256 "$OUT_APK"
