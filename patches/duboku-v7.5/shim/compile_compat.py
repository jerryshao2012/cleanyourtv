#!/usr/bin/env python3
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PATCH_DIR = os.path.dirname(SCRIPT_DIR)
ROOT_DIR = os.path.abspath(os.path.join(PATCH_DIR, "..", "..", ".."))
JAVA_SRC = os.path.join(SCRIPT_DIR, "DubokuCompat.java")
SMALI_DEST = os.path.join(PATCH_DIR, "smali_classes3/com/supertws/dubokutv/DubokuCompat.smali")
ABI_SCRIPT = os.path.join(PATCH_DIR, "tests/test_smali_invoke_abi.py")
BASELINE_APKS = (
    os.path.join(ROOT_DIR, "apks/common/Updated独播库TV_v7.5.apk"),
    os.path.join(ROOT_DIR, "apks/common/独播库TV_v7.5.apk"),
)
DEFAULT_SDK_ROOTS = (
    Path.home() / "Library/Android/sdk",
    Path("/opt/homebrew/share/android-commandlinetools"),
)
DEFAULT_APKTOOL_PATH = Path("/opt/homebrew/bin/apktool")


def _env_sdk_roots() -> list[Path]:
    roots: list[Path] = []
    for var in ("ANDROID_HOME", "ANDROID_SDK_ROOT"):
        val = os.environ.get(var)
        if val:
            roots.append(Path(val).expanduser())
    return roots


def _android_api_sort_key(jar_path: Path) -> tuple[int, int, str]:
    name = jar_path.parent.name
    if name == "android-34":
        return (2, 34, name)
    match = re.fullmatch(r"android-(\d+)", name)
    if match:
        return (1, int(match.group(1)), name)
    return (0, 0, name)


def _find_android_jar_in_roots(sdk_roots: list[Path]) -> str | None:
    candidates: list[Path] = []
    seen: set[Path] = set()
    for root in sdk_roots:
        platforms = root / "platforms"
        if not platforms.is_dir():
            continue
        for jar in platforms.glob("android-*/android.jar"):
            if jar.is_file():
                resolved = jar.resolve()
                if resolved not in seen:
                    seen.add(resolved)
                    candidates.append(jar)
    if not candidates:
        return None
    candidates.sort(key=_android_api_sort_key, reverse=True)
    return str(candidates[0])


def resolve_android_jar() -> str:
    env_jar = os.environ.get("ANDROID_JAR")
    if env_jar:
        jar = Path(env_jar).expanduser()
        if jar.is_file():
            return str(jar)
        raise FileNotFoundError(f"ANDROID_JAR points to missing file: {jar}")

    found = _find_android_jar_in_roots(_env_sdk_roots())
    if found:
        return found

    found = _find_android_jar_in_roots(list(DEFAULT_SDK_ROOTS))
    if found:
        return found

    raise FileNotFoundError(
        "android.jar not found; set ANDROID_JAR or ANDROID_HOME/ANDROID_SDK_ROOT "
        "or install Android SDK platforms (e.g. platforms/android-34/android.jar)"
    )


def _version_sort_key(name: str) -> tuple[tuple[int, ...], str]:
    nums = tuple(int(part) for part in re.findall(r"\d+", name))
    return (nums, name)


def _find_d8_in_roots(sdk_roots: list[Path]) -> str | None:
    candidates: list[Path] = []
    seen: set[Path] = set()
    for root in sdk_roots:
        bt_dir = root / "build-tools"
        if not bt_dir.is_dir():
            continue
        for tool in bt_dir.glob("*/d8"):
            if tool.is_file():
                resolved = tool.resolve()
                if resolved not in seen:
                    seen.add(resolved)
                    candidates.append(tool)
    if not candidates:
        return None
    candidates.sort(key=lambda p: _version_sort_key(p.parent.name), reverse=True)
    return str(candidates[0])


def resolve_d8() -> str:
    env_d8 = os.environ.get("D8_BIN")
    if env_d8:
        expanded = Path(env_d8).expanduser()
        if expanded.is_file():
            return str(expanded)
        which = shutil.which(env_d8)
        if which:
            return which
        raise FileNotFoundError(f"D8_BIN points to missing executable: {env_d8}")

    found = _find_d8_in_roots(_env_sdk_roots())
    if found:
        return found

    found = _find_d8_in_roots(list(DEFAULT_SDK_ROOTS))
    if found:
        return found

    which = shutil.which("d8")
    if which:
        return which

    raise FileNotFoundError(
        "d8 not found; set D8_BIN, install Android SDK build-tools under "
        "ANDROID_HOME/ANDROID_SDK_ROOT, or add d8 to PATH"
    )


def resolve_apktool() -> str:
    env_apktool = os.environ.get("APKTOOL_BIN")
    if env_apktool:
        expanded = Path(env_apktool).expanduser()
        if expanded.is_file():
            return str(expanded)
        which = shutil.which(env_apktool)
        if which:
            return which
        raise FileNotFoundError(f"APKTOOL_BIN points to missing executable: {env_apktool}")

    which = shutil.which("apktool")
    if which:
        return which

    if DEFAULT_APKTOOL_PATH.is_file():
        return str(DEFAULT_APKTOOL_PATH)

    raise FileNotFoundError(
        f"apktool not found; set APKTOOL_BIN, add apktool to PATH, or install at {DEFAULT_APKTOOL_PATH}"
    )


def validate_generated_smali(gen_smali: str, android_jar: str) -> None:
    apks = []
    for candidate in BASELINE_APKS:
        if os.path.isfile(candidate) and not any(os.path.samefile(candidate, existing) for existing in apks):
            apks.append(candidate)
    if not apks:
        raise RuntimeError(f"No baseline APK found for ABI validation: {BASELINE_APKS}")
    for apk in apks:
        subprocess.run(
            [
                sys.executable,
                ABI_SCRIPT,
                "--check",
                "--android-jar",
                android_jar,
                "--require-android-jar",
                apk,
                PATCH_DIR,
                "--extra-smali",
                gen_smali,
            ],
            check=True,
        )


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Compile DubokuCompat.java into checked-in smali via javac + d8 + apktool + ABI gate."
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Compile into a temp directory and fail without modifying files if DubokuCompat.smali differs.",
    )
    parser.add_argument(
        "--smali-dest",
        default=SMALI_DEST,
        help="Target DubokuCompat.smali path to write or compare against.",
    )
    return parser.parse_args(argv)


def _tool_version(cmd: list[str]) -> str:
    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    for stream in (proc.stdout, proc.stderr):
        for line in stream.splitlines():
            line = line.strip()
            if line:
                return line
    return "unknown"


def build(check: bool = False, smali_dest: str = SMALI_DEST) -> None:
    android_jar = resolve_android_jar()
    d8_bin = resolve_d8()
    apktool_bin = resolve_apktool()
    d8_ver = _tool_version([d8_bin, "--version"])
    apktool_ver = _tool_version([apktool_bin, "--version"])
    print(f"Toolchain: d8={d8_ver} ({d8_bin}) | apktool={apktool_ver} ({apktool_bin}) | android.jar={android_jar}")

    with tempfile.TemporaryDirectory() as td:
        src_dir = os.path.join(td, "src")

        def write_src(pkg, cls, code):
            p = os.path.join(src_dir, *pkg.split("."))
            os.makedirs(p, exist_ok=True)
            with open(os.path.join(p, cls + ".java"), "w") as f:
                f.write(f"package {pkg};\n{code}\n")

        write_src("okhttp3", "i", "public interface i extends Cloneable {}")
        write_src("okhttp3", "l0", "public abstract class l0 implements java.io.Closeable { public void close() {} }")
        write_src("okhttp3", "s", "public final class s { public final String a(String name) { return null; } }")
        write_src(
            "okhttp3",
            "i0",
            "public final class i0 implements java.io.Closeable { public final int d; public final s g; public final l0 i; "
            "public i0() { this.d = 0; this.g = null; this.i = null; } "
            "public final boolean i() { return false; } "
            "public final void close() {} "
            "public static String g(String name, i0 resp) { return null; } }",
        )
        write_src("okhttp3", "b0", "public final class b0 { public final void f(String s) {} public final c0 b() { return null; } }")
        write_src("okhttp3", "c0", "public final class c0 { public final b0 b() { return null; } }")
        write_src("okhttp3.internal.connection", "i", "public final class i implements okhttp3.i {}")
        write_src("okhttp3", "z", "public final class z implements Cloneable { public final okhttp3.internal.connection.i a(c0 c) { return null; } }")
        write_src("com.google.firebase.perf.network", "FirebasePerfOkHttpClient", "public class FirebasePerfOkHttpClient { public static okhttp3.i0 execute(okhttp3.i i) throws java.io.IOException { return null; } }")

        java_files = []
        for root, _, files in os.walk(src_dir):
            for f in files:
                if f.endswith(".java"):
                    java_files.append(os.path.join(root, f))

        stub_bin = os.path.join(td, "stub_bin")
        os.makedirs(stub_bin)
        subprocess.run(["javac", "-source", "1.8", "-target", "1.8", "-d", stub_bin] + java_files, check=True)
        subprocess.run(["jar", "cf", td + "/stubs.jar", "-C", stub_bin, "."], check=True)

        compat_bin = os.path.join(td, "compat_bin")
        os.makedirs(compat_bin)
        subprocess.run(
            ["javac", "-cp", f"{android_jar}:{td}/stubs.jar", "-source", "1.8", "-target", "1.8", "-d", compat_bin, JAVA_SRC],
            check=True,
        )

        dex_dir = os.path.join(td, "dex")
        os.makedirs(dex_dir)
        subprocess.run(
            [
                d8_bin,
                "--min-api",
                "22",
                "--lib",
                android_jar,
                "--classpath",
                td + "/stubs.jar",
                "--output",
                dex_dir,
                os.path.join(compat_bin, "com/supertws/dubokutv/DubokuCompat.class"),
            ],
            check=True,
        )

        apk_path = os.path.join(td, "dummy.apk")
        with zipfile.ZipFile(apk_path, "w") as z:
            z.write(os.path.join(dex_dir, "classes.dex"), "classes.dex")

        smali_out = os.path.join(td, "smali_out")
        subprocess.run([apktool_bin, "d", apk_path, "-o", smali_out], check=True)
        gen_smali = os.path.join(smali_out, "smali/com/supertws/dubokutv/DubokuCompat.smali")
        validate_generated_smali(gen_smali, android_jar)
        if check:
            gen_bytes = Path(gen_smali).read_bytes()
            dest_path = Path(smali_dest)
            if not dest_path.is_file():
                raise SystemExit(
                    f"DubokuCompat.smali drift: checked-in file missing at {dest_path}; "
                    "run compile_compat.py to regenerate."
                )
            dest_bytes = dest_path.read_bytes()
            if gen_bytes != dest_bytes:
                raise SystemExit(
                    f"DubokuCompat.smali drift: {dest_path} ({len(dest_bytes)} bytes) does not match "
                    f"recompiled {JAVA_SRC} ({len(gen_bytes)} bytes); run compile_compat.py to regenerate."
                )
            print(f"OK: {dest_path} matches {JAVA_SRC} ({len(gen_bytes)} bytes)")
            return

        os.makedirs(os.path.dirname(smali_dest), exist_ok=True)
        shutil.copyfile(gen_smali, smali_dest)
        print(f"Successfully compiled {JAVA_SRC} -> {smali_dest} ({os.path.getsize(smali_dest)} bytes)")


if __name__ == "__main__":
    args = parse_args()
    build(check=args.check, smali_dest=args.smali_dest)
