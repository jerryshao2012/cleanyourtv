from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile

PATCH = Path(__file__).resolve().parents[1]
ROOT = PATCH.parents[2]
LLVM_BIN = Path("/opt/homebrew/opt/llvm/bin")

if str(PATCH) not in sys.path:
    sys.path.insert(0, str(PATCH))

import wire_shim


def build_synthetic_hash_elf(names, is64=True):
    esize = 24 if is64 else 16
    dynstr_bytes = bytearray(b"\x00")
    dynsym_bytes = bytearray(b"\x00" * esize)  # STN_UNDEF
    for nm in names:
        if nm:
            off = len(dynstr_bytes)
            dynstr_bytes += nm + b"\x00"
        else:
            off = 0
        entry = bytearray(esize)
        struct.pack_into("<I", entry, 0, off)
        dynsym_bytes += entry

    nsyms = 1 + len(names)
    nbucket = 7
    buckets = [0] * nbucket
    chains = [0] * nsyms
    last = [0] * nbucket
    for i, nm in enumerate(names, start=1):
        if not nm:
            continue
        b = wire_shim.elf_hash(nm) % nbucket
        if buckets[b] == 0:
            buckets[b] = i
        else:
            chains[last[b]] = i
        last[b] = i

    hash_bytes = struct.pack("<II", nbucket, nsyms)
    hash_bytes += struct.pack(f"<{nbucket}I", *buckets)
    hash_bytes += struct.pack(f"<{nsyms}I", *chains)

    dynsym_off = 0
    dynstr_off = len(dynsym_bytes)
    hash_off = dynstr_off + len(dynstr_bytes)
    data = bytearray(dynsym_bytes + dynstr_bytes + hash_bytes)
    dynsym = {"offset": dynsym_off, "size": len(dynsym_bytes)}
    dynstr = {"offset": dynstr_off, "size": len(dynstr_bytes)}
    return data, dynsym, dynstr, hash_off, len(hash_bytes), nbucket, nsyms


class V75FollowupFixesTest(unittest.TestCase):
    def test_shim2_kill_tgkill_errno_and_abort_sigabrt(self):
        c_src = (PATCH / "shim/shim2.c").read_text()
        self.assertIn("extern int *__errno(void);", c_src)
        self.assertIn("ret < 0 && ret >= -4095L", c_src)
        self.assertIn("*__errno() = (int)(-ret);", c_src)
        self.assertIn("__NR_rt_sigprocmask", c_src)
        self.assertIn("raw_unblock_sigabrt();", c_src)
        self.assertIn("reset_sigabrt_default();", c_src)
        self.assertIn("raw_tgkill(pid, tid, SIGABRT_);", c_src)
        self.assertIn("__builtin_trap();", c_src)

        # Verify syscall_result boundary semantics with a tiny host C check.
        host_cc = shutil.which("clang") or shutil.which("cc")
        if host_cc:
            with tempfile.TemporaryDirectory() as td:
                harness = Path(td) / "errno_check.c"
                exe = Path(td) / "errno_check"
                harness.write_text(
                    "#include <assert.h>\n"
                    "static int fake_errno = 99;\n"
                    "static int *__errno(void) { return &fake_errno; }\n"
                    "static int syscall_result(long ret) {\n"
                    "    if (ret < 0 && ret >= -4095L) { *__errno() = (int)(-ret); return -1; }\n"
                    "    return (int)ret;\n"
                    "}\n"
                    "int main(void) {\n"
                    "    assert(syscall_result(0) == 0 && fake_errno == 99);\n"
                    "    assert(syscall_result(-1) == -1 && fake_errno == 1);\n"
                    "    assert(syscall_result(-3) == -1 && fake_errno == 3);\n"
                    "    assert(syscall_result(-4095) == -1 && fake_errno == 4095);\n"
                    "    fake_errno = 7;\n"
                    "    assert(syscall_result(-4096) == -4096 && fake_errno == 7);\n"
                    "    return 0;\n"
                    "}\n"
                )
                subprocess.run([host_cc, "-Wall", "-Werror", str(harness), "-o", str(exe)], check=True)
                subprocess.run([str(exe)], check=True)

        readelf = str(LLVM_BIN / "llvm-readelf") if (LLVM_BIN / "llvm-readelf").exists() else shutil.which("readelf")
        if readelf:
            for name in ("libdubokushim.arm64.so", "libdubokushim.v7a.so"):
                out = subprocess.run(
                    [readelf, "-d", "--dyn-syms", str(PATCH / "shim" / name)],
                    capture_output=True, text=True, check=True,
                ).stdout
                self.assertIn("__errno", out)
                self.assertIn("kill", out)
                self.assertIn("tgkill", out)
                self.assertIn("abort", out)
                self.assertIn("(HASH)", out)
                self.assertNotIn("memset", out)
                self.assertNotIn("__aeabi_", out)

    def test_wire_shim_verify_dt_hash_full_table_and_corruption_detection(self):
        names = [
            b"Java_com_supertws_dubokutv_data_util_TTHp_gS",
            b"mbsnrtowcs",
            b"wcsnrtombs",
            b"__register_atfork",
            b"mbsrtowcs",
            b"dup_symbol",
            b"dup_symbol",
            b"",
            b"extra_symbol_a",
            b"extra_symbol_b",
        ]
        for is64 in (True, False):
            data, dynsym, dynstr, hash_off, hash_size, nbucket, nsyms = build_synthetic_hash_elf(names, is64=is64)
            checked = wire_shim.verify_dt_hash(
                data, is64, dynsym, dynstr, hash_off, hash_size,
                required_names=(b"mbsnrtowcs", b"__register_atfork", b"dup_symbol"),
            )
            self.assertEqual(checked, sum(1 for n in names if n))

            # 1) Corrupted bucket (zeroed out) must fail
            bad_bucket = bytearray(data)
            b_idx = wire_shim.elf_hash(b"extra_symbol_a") % nbucket
            struct.pack_into("<I", bad_bucket, hash_off + 8 + 4 * b_idx, 0)
            with self.assertRaises(AssertionError):
                wire_shim.verify_dt_hash(bad_bucket, is64, dynsym, dynstr, hash_off, hash_size)

            # 2) Truncated chain (dropping second duplicate symbol) must fail
            bad_chain = bytearray(data)
            first_dup_symidx = 6  # 1-based index of first b"dup_symbol"
            struct.pack_into("<I", bad_chain, hash_off + 8 + 4 * (nbucket + first_dup_symidx), 0)
            with self.assertRaises(AssertionError):
                wire_shim.verify_dt_hash(bad_chain, is64, dynsym, dynstr, hash_off, hash_size)

            # 3) Chain cycle must fail cleanly without infinite loop
            cyclic = bytearray(data)
            struct.pack_into("<I", cyclic, hash_off + 8 + 4 * (nbucket + first_dup_symidx), first_dup_symidx)
            with self.assertRaises(AssertionError):
                wire_shim.verify_dt_hash(cyclic, is64, dynsym, dynstr, hash_off, hash_size)

            # 4) Out-of-range chain index must fail
            oob = bytearray(data)
            struct.pack_into("<I", oob, hash_off + 8 + 4 * (nbucket + first_dup_symidx), nsyms + 5)
            with self.assertRaises(AssertionError):
                wire_shim.verify_dt_hash(oob, is64, dynsym, dynstr, hash_off, hash_size)

            # 5) Missing required symbol must fail
            with self.assertRaises(AssertionError):
                wire_shim.verify_dt_hash(data, is64, dynsym, dynstr, hash_off, hash_size, required_names=(b"not_present",))

    def test_wire_shim_full_pipeline_on_tmp_baseline_libs(self):
        base_apk = ROOT / "apks/common/独播库TV_v7.5.apk"
        if not base_apk.is_file():
            self.skipTest(f"Baseline APK not present: {base_apk}")
        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            arm64_so = td_path / "arm64_libdubokutv.so"
            v7a_so = td_path / "v7a_libdubokutv.so"
            with zipfile.ZipFile(base_apk) as zf:
                arm64_so.write_bytes(zf.read("lib/arm64-v8a/libdubokutv.so"))
                v7a_so.write_bytes(zf.read("lib/armeabi-v7a/libdubokutv.so"))

            for script in ("patch_dubokutv_so.py", "add_dt_hash.py", "wire_shim.py"):
                res = subprocess.run(
                    [sys.executable, str(PATCH / script), str(arm64_so), str(v7a_so)],
                    capture_output=True, text=True,
                )
                self.assertEqual(res.returncode, 0, f"{script} failed:\n{res.stdout}\n{res.stderr}")
            self.assertIn("checked=", res.stdout)
            self.assertIn("WIRE OK", res.stdout)

    def test_add_dt_hash_standalone_full_serialized_verify(self):
        src = (PATCH / "add_dt_hash.py").read_text()
        self.assertIn("from wire_shim import verify_dt_hash", src)
        self.assertIn("Java_com_supertws_dubokutv_data_util_TTHp_gT", src)

        base_apk = ROOT / "apks/common/独播库TV_v7.5.apk"
        if not base_apk.is_file():
            self.skipTest(f"Baseline APK not present: {base_apk}")
        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            arm64_so = td_path / "arm64_libdubokutv.so"
            v7a_so = td_path / "v7a_libdubokutv.so"
            with zipfile.ZipFile(base_apk) as zf:
                arm64_so.write_bytes(zf.read("lib/arm64-v8a/libdubokutv.so"))
                v7a_so.write_bytes(zf.read("lib/armeabi-v7a/libdubokutv.so"))

            # Run standalone from an unrelated CWD to verify sys.path bootstrap
            res = subprocess.run(
                [sys.executable, str(PATCH / "add_dt_hash.py"), str(arm64_so), str(v7a_so)],
                cwd=str(td_path),
                capture_output=True, text=True,
            )
            self.assertEqual(res.returncode, 0, f"add_dt_hash.py failed:\n{res.stdout}\n{res.stderr}")
            self.assertIn("checked=", res.stdout)
            self.assertIn("ALL PASS", res.stdout)
            for so_path in (arm64_so, v7a_so):
                data, is64, _abi, dynsym, dynstr, gnuhash, _dyn_off = wire_shim.load(str(so_path))
                checked = wire_shim.verify_dt_hash(
                    data, is64, dynsym, dynstr, gnuhash["offset"], gnuhash["size"],
                    required_names=(b"Java_com_supertws_dubokutv_data_util_TTHp_gT",),
                )
                self.assertGreater(checked, 0)


if __name__ == "__main__":
    unittest.main()
