#!/usr/bin/env python3
import subprocess, sys, tempfile, os, shutil, zipfile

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
ANDROID_JAR = os.environ.get("ANDROID_JAR", "/opt/homebrew/share/android-commandlinetools/platforms/android-34/android.jar")


def validate_generated_smali(gen_smali):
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
                "--require-android-jar",
                apk,
                PATCH_DIR,
                "--extra-smali",
                gen_smali,
            ],
            check=True,
        )


def build():
    with tempfile.TemporaryDirectory() as td:
        compat_bin = os.path.join(td, "compat_bin")
        os.makedirs(compat_bin)
        subprocess.run(
            ["javac", "-cp", ANDROID_JAR, "-source", "1.8", "-target", "1.8", "-d", compat_bin, JAVA_SRC],
            check=True,
        )

        dex_dir = os.path.join(td, "dex")
        os.makedirs(dex_dir)
        subprocess.run(
            [
                "d8",
                "--min-api",
                "22",
                "--lib",
                ANDROID_JAR,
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
        subprocess.run(["apktool", "d", apk_path, "-o", smali_out], check=True)
        gen_smali = os.path.join(smali_out, "smali/com/supertws/dubokutv/DubokuCompat.smali")
        validate_generated_smali(gen_smali)
        os.makedirs(os.path.dirname(SMALI_DEST), exist_ok=True)
        shutil.copyfile(gen_smali, SMALI_DEST)
        print(f"Successfully compiled {JAVA_SRC} -> {SMALI_DEST} ({os.path.getsize(SMALI_DEST)} bytes)")


if __name__ == "__main__":
    build()
