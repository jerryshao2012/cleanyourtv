#!/usr/bin/env python3
"""Build-time Smali-vs-APK DEX ABI verifier.

Parses all DEX files directly from the base APK using pure Python (struct + zipfile),
overlays all patched smali declarations under patches/duboku-v7.5/smali*/, and audits
every invoke-* instruction across patched smali files for:
  1. invoke-interface targeting a non-interface class
  2. invoke-virtual / invoke-direct / invoke-super targeting an interface
  3. Missing (methodName, descriptor) on known APK/patched classes and their
     superclass/interface chains.
"""

from collections import deque
from dataclasses import dataclass, field
from pathlib import Path
import re
import struct
import sys
import tempfile
import unittest
import zipfile

PATCH_DIR = Path(__file__).resolve().parents[1]
ROOT_DIR = PATCH_DIR.parents[2]
DEFAULT_BASE_APK = ROOT_DIR / "apks/common/独播库TV_v7.5.apk"

ACC_STATIC = 0x0008
ACC_INTERFACE = 0x0200
NO_INDEX = 0xFFFFFFFF

OBJECT_METHODS = frozenset({
    ("<init>", "()V"),
    ("getClass", "()Ljava/lang/Class;"),
    ("hashCode", "()I"),
    ("equals", "(Ljava/lang/Object;)Z"),
    ("clone", "()Ljava/lang/Object;"),
    ("toString", "()Ljava/lang/String;"),
    ("notify", "()V"),
    ("notifyAll", "()V"),
    ("wait", "()V"),
    ("wait", "(J)V"),
    ("wait", "(JI)V"),
    ("finalize", "()V"),
})

ENUM_METHODS = frozenset({
    ("<init>", "(Ljava/lang/String;I)V"),
    ("name", "()Ljava/lang/String;"),
    ("ordinal", "()I"),
    ("toString", "()Ljava/lang/String;"),
    ("equals", "(Ljava/lang/Object;)Z"),
    ("hashCode", "()I"),
    ("clone", "()Ljava/lang/Object;"),
    ("compareTo", "(Ljava/lang/Enum;)I"),
    ("compareTo", "(Ljava/lang/Object;)I"),
    ("getDeclaringClass", "()Ljava/lang/Class;"),
    ("valueOf", "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;"),
    ("finalize", "()V"),
})

INVOKE_RE = re.compile(
    r"^\s*(invoke-(?:interface|virtual|direct|super|static)(?:/range)?)\s+"
    r"\{[^}]*\},\s*(\S+)->([^\s(]+)(\(\S*\)\S+)"
)
CLASS_RE = re.compile(r"^\.class\s+(.*)\s+(L[^;]+;)\s*$")
SUPER_RE = re.compile(r"^\.super\s+(L[^;]+;)\s*$")
IMPLEMENTS_RE = re.compile(r"^\.implements\s+(L[^;]+;)\s*$")
METHOD_RE = re.compile(r"^\.method\s+(?:(.*)\s+)?([^\s(]+)(\(\S*\)\S+)\s*$")


@dataclass
class ClassInfo:
    descriptor: str
    is_interface: bool = False
    superclass: str | None = None
    interfaces: list[str] = field(default_factory=list)
    static_methods: set[tuple[str, str]] = field(default_factory=set)
    instance_methods: set[tuple[str, str]] = field(default_factory=set)


def _read_uleb128(data: bytes, pos: int) -> tuple[int, int]:
    b = data[pos]
    if b < 0x80:
        return b, pos + 1
    result = b & 0x7F
    shift = 7
    pos += 1
    while True:
        b = data[pos]
        pos += 1
        result |= (b & 0x7F) << shift
        if b < 0x80:
            return result, pos
        shift += 7


def _parse_dex_bytes(data: bytes, classes: dict[str, ClassInfo]) -> None:
    if len(data) < 112 or data[:4] != b"dex\n":
        raise ValueError("Invalid DEX header")

    (
        string_ids_size, string_ids_off,
        type_ids_size, type_ids_off,
        proto_ids_size, proto_ids_off,
        _field_ids_size, _field_ids_off,
        method_ids_size, method_ids_off,
        class_defs_size, class_defs_off,
    ) = struct.unpack_from("<12I", data, 56)

    # Lazily resolve only needed strings for speed, or batch-unpack offsets.
    string_offs = struct.unpack_from(f"<{string_ids_size}I", data, string_ids_off)
    str_cache: dict[int, str] = {}

    def get_str(idx: int) -> str:
        s = str_cache.get(idx)
        if s is not None:
            return s
        off = string_offs[idx]
        # Skip ULEB128 utf16_size
        _, start = _read_uleb128(data, off)
        end = data.index(0, start)
        s = data[start:end].decode("utf-8", errors="replace")
        str_cache[idx] = s
        return s

    type_desc_idxs = struct.unpack_from(f"<{type_ids_size}I", data, type_ids_off)

    def get_type(idx: int) -> str:
        return get_str(type_desc_idxs[idx])

    proto_cache: dict[int, str] = {}

    def get_proto(idx: int) -> str:
        p = proto_cache.get(idx)
        if p is not None:
            return p
        _shorty, ret_idx, params_off = struct.unpack_from("<III", data, proto_ids_off + idx * 12)
        if params_off == 0:
            params_str = ""
        else:
            p_size = struct.unpack_from("<I", data, params_off)[0]
            p_types = struct.unpack_from(f"<{p_size}H", data, params_off + 4)
            params_str = "".join(get_type(ti) for ti in p_types)
        p = f"({params_str}){get_type(ret_idx)}"
        proto_cache[idx] = p
        return p

    method_cache: dict[int, tuple[str, str]] = {}

    def get_method_sig(idx: int) -> tuple[str, str]:
        sig = method_cache.get(idx)
        if sig is not None:
            return sig
        _c_idx, proto_idx, name_idx = struct.unpack_from("<HHI", data, method_ids_off + idx * 8)
        sig = (get_str(name_idx), get_proto(proto_idx))
        method_cache[idx] = sig
        return sig

    for i in range(class_defs_size):
        (
            class_idx, access_flags, superclass_idx, interfaces_off,
            _src_idx, _ann_off, class_data_off, _static_val_off,
        ) = struct.unpack_from("<8I", data, class_defs_off + i * 32)

        desc = get_type(class_idx)
        super_desc = None if superclass_idx == NO_INDEX else get_type(superclass_idx)
        ifaces: list[str] = []
        if interfaces_off != 0:
            i_size = struct.unpack_from("<I", data, interfaces_off)[0]
            i_types = struct.unpack_from(f"<{i_size}H", data, interfaces_off + 4)
            ifaces = [get_type(ti) for ti in i_types]

        static_methods: set[tuple[str, str]] = set()
        instance_methods: set[tuple[str, str]] = set()

        if class_data_off != 0:
            pos = class_data_off
            static_fields_sz, pos = _read_uleb128(data, pos)
            inst_fields_sz, pos = _read_uleb128(data, pos)
            direct_methods_sz, pos = _read_uleb128(data, pos)
            virtual_methods_sz, pos = _read_uleb128(data, pos)

            # Skip encoded_field entries (2 ULEB128s each)
            for _ in range(static_fields_sz + inst_fields_sz):
                _, pos = _read_uleb128(data, pos)
                _, pos = _read_uleb128(data, pos)

            midx = 0
            for _ in range(direct_methods_sz):
                diff, pos = _read_uleb128(data, pos)
                midx += diff
                mflags, pos = _read_uleb128(data, pos)
                _, pos = _read_uleb128(data, pos)
                sig = get_method_sig(midx)
                if mflags & ACC_STATIC:
                    static_methods.add(sig)
                else:
                    instance_methods.add(sig)

            midx = 0
            for _ in range(virtual_methods_sz):
                diff, pos = _read_uleb128(data, pos)
                midx += diff
                mflags, pos = _read_uleb128(data, pos)
                _, pos = _read_uleb128(data, pos)
                sig = get_method_sig(midx)
                if mflags & ACC_STATIC:
                    static_methods.add(sig)
                else:
                    instance_methods.add(sig)

        classes[desc] = ClassInfo(
            descriptor=desc,
            is_interface=bool(access_flags & ACC_INTERFACE),
            superclass=super_desc,
            interfaces=ifaces,
            static_methods=static_methods,
            instance_methods=instance_methods,
        )


def load_apk_dex_types(apk_path: Path) -> dict[str, ClassInfo]:
    classes: dict[str, ClassInfo] = {}
    with zipfile.ZipFile(apk_path) as zf:
        dex_names = sorted(n for n in zf.namelist() if re.fullmatch(r"classes\d*\.dex", n))
        if not dex_names:
            raise ValueError(f"No DEX files found in {apk_path}")
        for name in dex_names:
            _parse_dex_bytes(zf.read(name), classes)
    return classes


def parse_smali_declaration(smali_text: str) -> ClassInfo | None:
    desc = None
    is_interface = False
    superclass = None
    interfaces: list[str] = []
    static_methods: set[tuple[str, str]] = set()
    instance_methods: set[tuple[str, str]] = set()

    for line in smali_text.splitlines():
        if line.startswith(".class "):
            m = CLASS_RE.match(line)
            if m:
                flags = m.group(1).split()
                is_interface = "interface" in flags
                desc = m.group(2)
        elif line.startswith(".super "):
            m = SUPER_RE.match(line)
            if m:
                superclass = m.group(1)
        elif line.startswith(".implements "):
            m = IMPLEMENTS_RE.match(line)
            if m:
                interfaces.append(m.group(1))
        elif line.startswith(".method "):
            m = METHOD_RE.match(line)
            if m:
                flags = (m.group(1) or "").split()
                sig = (m.group(2), m.group(3))
                if "static" in flags:
                    static_methods.add(sig)
                else:
                    instance_methods.add(sig)

    if desc is None:
        return None
    return ClassInfo(
        descriptor=desc,
        is_interface=is_interface,
        superclass=superclass,
        interfaces=interfaces,
        static_methods=static_methods,
        instance_methods=instance_methods,
    )


def collect_smali_files(smali_root: Path) -> list[Path]:
    files: list[Path] = []
    for d in sorted(smali_root.glob("smali*")):
        if d.is_dir():
            files.extend(sorted(d.rglob("*.smali")))
    return files


def overlay_smali_types(classes: dict[str, ClassInfo], smali_files: list[Path]) -> None:
    for path in smali_files:
        info = parse_smali_declaration(path.read_text(encoding="utf-8", errors="replace"))
        if info is not None:
            classes[info.descriptor] = info


def _method_exists_in_hierarchy(
    target: str,
    sig: tuple[str, str],
    is_static: bool,
    classes: dict[str, ClassInfo],
) -> bool:
    """Walk target class + superclasses + interfaces.

    Returns True if sig is found or if a non-Object/non-Enum external framework
    ancestor is reached (since framework jars are outside the APK DEX).
    """
    visited: set[str] = set()
    queue: deque[str] = deque([target])
    saw_unknown_external = False

    while queue:
        cur = queue.popleft()
        if cur in visited:
            continue
        visited.add(cur)

        if cur == "Ljava/lang/Object;":
            if not is_static and sig in OBJECT_METHODS:
                return True
            continue
        if cur == "Ljava/lang/Enum;":
            if sig in ENUM_METHODS:
                return True
            queue.append("Ljava/lang/Object;")
            continue

        info = classes.get(cur)
        if info is None:
            saw_unknown_external = True
            continue

        if is_static:
            if sig in info.static_methods:
                return True
        else:
            if sig in info.instance_methods:
                return True

        if info.superclass:
            queue.append(info.superclass)
        for iface in info.interfaces:
            queue.append(iface)

    return saw_unknown_external


def audit_smali_file(
    smali_path: Path,
    classes: dict[str, ClassInfo],
    display_root: Path | None = None,
) -> list[str]:
    errors: list[str] = []
    rel = str(smali_path.relative_to(display_root)) if display_root else str(smali_path)
    for lineno, line in enumerate(smali_path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        if "invoke-" not in line:
            continue
        m = INVOKE_RE.match(line)
        if not m:
            continue
        opcode, target, method_name, proto = m.groups()
        # Array types (e.g. [I->clone()Ljava/lang/Object;) inherit java.lang.Object
        if target.startswith("["):
            continue

        info = classes.get(target)
        if info is None:
            continue

        base_op = opcode.split("/", 1)[0]
        sig = (method_name, proto)

        if base_op == "invoke-interface":
            if not info.is_interface:
                errors.append(
                    f"{rel}:{lineno}: {opcode} targets non-interface class {target}->{method_name}{proto}"
                )
            elif not _method_exists_in_hierarchy(target, sig, False, classes):
                errors.append(
                    f"{rel}:{lineno}: {opcode} method not found on {target}: {method_name}{proto}"
                )
        elif base_op in ("invoke-virtual", "invoke-direct", "invoke-super"):
            if info.is_interface:
                errors.append(
                    f"{rel}:{lineno}: {opcode} targets interface {target}->{method_name}{proto}"
                )
            elif not _method_exists_in_hierarchy(target, sig, False, classes):
                errors.append(
                    f"{rel}:{lineno}: {opcode} method not found on {target}: {method_name}{proto}"
                )
        elif base_op == "invoke-static":
            if not _method_exists_in_hierarchy(target, sig, True, classes):
                errors.append(
                    f"{rel}:{lineno}: {opcode} static method not found on {target}: {method_name}{proto}"
                )

    return errors


def verify_patch_tree(apk_path: Path = DEFAULT_BASE_APK, smali_root: Path = PATCH_DIR) -> tuple[int, int, list[str]]:
    classes = load_apk_dex_types(apk_path)
    smali_files = collect_smali_files(smali_root)
    overlay_smali_types(classes, smali_files)
    errors: list[str] = []
    for path in smali_files:
        errors.extend(audit_smali_file(path, classes, display_root=smali_root))
    return len(classes), len(smali_files), errors


class SmaliInvokeAbiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not DEFAULT_BASE_APK.is_file():
            raise unittest.SkipTest(f"Base APK not found: {DEFAULT_BASE_APK}")
        cls.classes = load_apk_dex_types(DEFAULT_BASE_APK)
        cls.smali_files = collect_smali_files(PATCH_DIR)
        overlay_smali_types(cls.classes, cls.smali_files)

    def test_all_patched_smali_invokes_match_apk_dex_abi(self):
        errors: list[str] = []
        for path in self.smali_files:
            errors.extend(audit_smali_file(path, self.classes, display_root=PATCH_DIR))
        self.assertEqual(
            errors,
            [],
            "Smali-vs-APK ABI mismatches detected:\n" + "\n".join(errors),
        )

    def test_gate_rejects_invoke_interface_on_concrete_class(self):
        with tempfile.TemporaryDirectory() as tmp:
            bad_smali = Path(tmp) / "BadCaller.smali"
            bad_smali.write_text(
                ".class public LBadCaller;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Landroidx/media3/exoplayer/h0;)J\n"
                "    .locals 2\n"
                "    invoke-interface {p0}, Landroidx/media3/exoplayer/h0;->R()J\n"
                "    move-result-wide v0\n"
                "    return-wide v0\n"
                ".end method\n",
                encoding="utf-8",
            )
            errors = audit_smali_file(bad_smali, self.classes)
            self.assertEqual(len(errors), 1)
            self.assertIn("invoke-interface targets non-interface class Landroidx/media3/exoplayer/h0;->R()J", errors[0])

    def test_gate_rejects_invoke_virtual_on_interface_and_missing_method(self):
        with tempfile.TemporaryDirectory() as tmp:
            bad_smali = Path(tmp) / "BadVirtual.smali"
            bad_smali.write_text(
                ".class public LBadVirtual;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Lrb/k;Landroidx/media3/exoplayer/h0;)V\n"
                "    .locals 1\n"
                "    invoke-virtual {p0, p1}, Lrb/k;->invoke(Ljava/lang/Object;)Ljava/lang/Object;\n"
                "    invoke-virtual {p1}, Landroidx/media3/exoplayer/h0;->noSuchMethod()V\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            errors = audit_smali_file(bad_smali, self.classes)
            self.assertEqual(len(errors), 2)
            self.assertIn("invoke-virtual targets interface Lrb/k;->invoke", errors[0])
            self.assertIn("method not found on Landroidx/media3/exoplayer/h0;: noSuchMethod()V", errors[1])


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[1] == "--check":
        apk = Path(argv[2]) if len(argv) >= 3 else DEFAULT_BASE_APK
        smali_root = Path(argv[3]) if len(argv) >= 4 else PATCH_DIR
        type_count, file_count, errors = verify_patch_tree(apk, smali_root)
        if errors:
            print(f"ABI GATE FAILED: {len(errors)} mismatch(es) across {file_count} smali files ({type_count} DEX/smali types):", file=sys.stderr)
            for err in errors:
                print(f"  - {err}", file=sys.stderr)
            return 1
        print(f"ABI GATE OK: 0 mismatches across {file_count} smali files ({type_count} DEX/smali types)")
        return 0
    unittest.main(argv=argv)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
