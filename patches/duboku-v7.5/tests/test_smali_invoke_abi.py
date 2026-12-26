#!/usr/bin/env python3
"""Build-time Smali-vs-APK DEX ABI verifier.

Parses all DEX files directly from the base APK using pure Python (struct + zipfile),
overlays all patched smali declarations under patches/duboku-v7.5/smali*/ (plus any
--extra-smali files), and audits every invoke-* and field (iget*/iput*/sget*/sput*)
instruction across patched and extra smali files for:
  1. invoke-interface targeting a non-interface class
  2. invoke-virtual / invoke-direct / invoke-super targeting an interface
  3. Missing (methodName, descriptor) on known APK/patched classes and their
     superclass/interface chains
  4. Missing (fieldName, fieldType), static-vs-instance mismatch, or field
     opcode/type-width mismatch on APK/patched classes and their hierarchy.
"""

import argparse
from collections import deque
import contextlib
from dataclasses import dataclass, field
import io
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
UPDATED_BASE_APK = ROOT_DIR / "apks/common/Updated独播库TV_v7.5.apk"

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
FIELD_OP_RE = re.compile(
    r"^\s*([is](?:get|put)(?:-(?:wide|object|boolean|byte|char|short))?)\s+"
    r"[^,]+,\s*(?:[^,]+,\s*)?(\S+)->([^\s:]+):([^\s#]+)"
)
CLASS_RE = re.compile(r"^\.class\s+(?:(.*)\s+)?(L[^;]+;)\s*$")
SUPER_RE = re.compile(r"^\.super\s+(L[^;]+;)\s*$")
IMPLEMENTS_RE = re.compile(r"^\.implements\s+(L[^;]+;)\s*$")
FIELD_RE = re.compile(r"^\.field\s+(?:([^:=]+?)\s+)?([^\s:=]+):([^\s=#]+)(?:\s*(?:=|#).*)?\s*$")
METHOD_RE = re.compile(r"^\.method\s+(?:(.*)\s+)?([^\s(]+)(\(\S*\)\S+)\s*$")

FIELD_OPCODE_TYPES = {
    "wide": ("J", "D"),
    "boolean": ("Z",),
    "byte": ("B",),
    "char": ("C",),
    "short": ("S",),
}


@dataclass
class ClassInfo:
    descriptor: str
    is_interface: bool = False
    superclass: str | None = None
    interfaces: list[str] = field(default_factory=list)
    static_methods: set[tuple[str, str]] = field(default_factory=set)
    instance_methods: set[tuple[str, str]] = field(default_factory=set)
    static_fields: set[tuple[str, str]] = field(default_factory=set)
    instance_fields: set[tuple[str, str]] = field(default_factory=set)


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
        field_ids_size, field_ids_off,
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

    field_cache: dict[int, tuple[str, str]] = {}

    def get_field_sig(idx: int) -> tuple[str, str]:
        sig = field_cache.get(idx)
        if sig is not None:
            return sig
        _c_idx, type_idx, name_idx = struct.unpack_from("<HHI", data, field_ids_off + idx * 8)
        sig = (get_str(name_idx), get_type(type_idx))
        field_cache[idx] = sig
        return sig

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
        static_fields: set[tuple[str, str]] = set()
        instance_fields: set[tuple[str, str]] = set()

        if class_data_off != 0:
            pos = class_data_off
            static_fields_sz, pos = _read_uleb128(data, pos)
            inst_fields_sz, pos = _read_uleb128(data, pos)
            direct_methods_sz, pos = _read_uleb128(data, pos)
            virtual_methods_sz, pos = _read_uleb128(data, pos)

            fidx = 0
            for _ in range(static_fields_sz):
                diff, pos = _read_uleb128(data, pos)
                fidx += diff
                fflags, pos = _read_uleb128(data, pos)
                sig = get_field_sig(fidx)
                if fflags & ACC_STATIC:
                    static_fields.add(sig)
                else:
                    instance_fields.add(sig)

            fidx = 0
            for _ in range(inst_fields_sz):
                diff, pos = _read_uleb128(data, pos)
                fidx += diff
                fflags, pos = _read_uleb128(data, pos)
                sig = get_field_sig(fidx)
                if fflags & ACC_STATIC:
                    static_fields.add(sig)
                else:
                    instance_fields.add(sig)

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
            static_fields=static_fields,
            instance_fields=instance_fields,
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


def parse_smali_declaration(smali_text: str, source: str | Path | None = None) -> ClassInfo:
    desc = None
    is_interface = False
    superclass = None
    interfaces: list[str] = []
    static_methods: set[tuple[str, str]] = set()
    instance_methods: set[tuple[str, str]] = set()
    static_fields: set[tuple[str, str]] = set()
    instance_fields: set[tuple[str, str]] = set()

    for line in smali_text.splitlines():
        if line.startswith(".class "):
            m = CLASS_RE.match(line)
            if m:
                flags = (m.group(1) or "").split()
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
        elif line.startswith(".field "):
            m = FIELD_RE.match(line)
            if m:
                flags = (m.group(1) or "").split()
                sig = (m.group(2), m.group(3))
                if "static" in flags:
                    static_fields.add(sig)
                else:
                    instance_fields.add(sig)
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
        loc = f" in {source}" if source is not None else ""
        raise ValueError(f"Missing or unparseable .class declaration{loc}")
    return ClassInfo(
        descriptor=desc,
        is_interface=is_interface,
        superclass=superclass,
        interfaces=interfaces,
        static_methods=static_methods,
        instance_methods=instance_methods,
        static_fields=static_fields,
        instance_fields=instance_fields,
    )


def collect_smali_files(smali_root: Path) -> list[Path]:
    files: list[Path] = []
    for d in sorted(smali_root.glob("smali*")):
        if d.is_dir():
            files.extend(sorted(d.rglob("*.smali")))
    return files


def collect_extra_smali_files(extra_paths: list[Path] | tuple[Path, ...]) -> list[Path]:
    files: list[Path] = []
    for path in extra_paths:
        if path.is_file():
            files.append(path)
        elif path.is_dir():
            files.extend(sorted(path.rglob("*.smali")))
        else:
            raise FileNotFoundError(f"Extra smali path not found: {path}")
    return files


def overlay_smali_types(classes: dict[str, ClassInfo], smali_files: list[Path]) -> None:
    for path in smali_files:
        info = parse_smali_declaration(
            path.read_text(encoding="utf-8", errors="replace"),
            source=path,
        )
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


def _field_opcode_matches_type(opcode: str, field_type: str) -> bool:
    if "-" not in opcode:
        return field_type in ("I", "F")
    suffix = opcode.split("-", 1)[1]
    if suffix == "object":
        return (field_type.startswith("L") and field_type.endswith(";")) or field_type.startswith("[")
    return field_type in FIELD_OPCODE_TYPES[suffix]


def _resolve_field_in_hierarchy(
    target: str,
    sig: tuple[str, str],
    is_static: bool,
    classes: dict[str, ClassInfo],
) -> str:
    """Resolve (field_name, field_type) on target + superinterfaces + superclasses.

    Stops at the first (name, type) match so a closer wrong-kind field cannot be
    masked by a matching field further up the hierarchy.
    Returns "ok", "wrong_kind", or "missing".
    """
    visited: set[str] = set()
    saw_unknown_external = False

    def search(cur: str) -> str | None:
        nonlocal saw_unknown_external
        if cur in visited:
            return None
        visited.add(cur)

        if cur == "Ljava/lang/Object;":
            return None
        if cur == "Ljava/lang/Enum;":
            return search("Ljava/lang/Object;")

        info = classes.get(cur)
        if info is None:
            saw_unknown_external = True
            return None

        matching = info.static_fields if is_static else info.instance_fields
        opposite = info.instance_fields if is_static else info.static_fields
        if sig in matching:
            return "ok"
        if sig in opposite:
            return "wrong_kind"

        for iface in info.interfaces:
            res = search(iface)
            if res is not None:
                return res
        if info.superclass:
            res = search(info.superclass)
            if res is not None:
                return res
        return None

    res = search(target)
    if res is not None:
        return res
    return "ok" if saw_unknown_external else "missing"


def audit_smali_file(
    smali_path: Path,
    classes: dict[str, ClassInfo],
    display_root: Path | None = None,
) -> list[str]:
    errors: list[str] = []
    if display_root:
        try:
            rel = str(smali_path.relative_to(display_root))
        except ValueError:
            rel = str(smali_path)
    else:
        rel = str(smali_path)
    for lineno, line in enumerate(smali_path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        stripped = line.lstrip()
        if stripped.startswith("invoke-"):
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
        elif stripped.startswith(("iget", "iput", "sget", "sput")):
            m = FIELD_OP_RE.match(line)
            if not m:
                continue
            opcode, target, field_name, field_type = m.groups()
            if target.startswith("["):
                continue

            if not _field_opcode_matches_type(opcode, field_type):
                errors.append(
                    f"{rel}:{lineno}: {opcode} opcode incompatible with field type {field_type} on {target}->{field_name}:{field_type}"
                )

            info = classes.get(target)
            if info is None:
                continue

            is_static = opcode.startswith("s")
            sig = (field_name, field_type)
            if not is_static and info.is_interface:
                errors.append(
                    f"{rel}:{lineno}: {opcode} instance field op targets interface {target}->{field_name}:{field_type}"
                )
                continue

            status = _resolve_field_in_hierarchy(target, sig, is_static, classes)
            if status == "wrong_kind":
                expected = "static" if is_static else "instance"
                actual = "instance" if is_static else "static"
                errors.append(
                    f"{rel}:{lineno}: {opcode} requires {expected} field, found {actual} field on {target}: {field_name}:{field_type}"
                )
            elif status == "missing":
                kind = "static " if is_static else ""
                errors.append(
                    f"{rel}:{lineno}: {opcode} {kind}field not found on {target}: {field_name}:{field_type}"
                )

    return errors


def verify_patch_tree(
    apk_path: Path = DEFAULT_BASE_APK,
    smali_root: Path = PATCH_DIR,
    extra_smali: list[Path] | tuple[Path, ...] = (),
) -> tuple[int, int, list[str]]:
    classes = load_apk_dex_types(apk_path)
    smali_files = collect_smali_files(smali_root)
    extra_files = collect_extra_smali_files(extra_smali)
    overlay_smali_types(classes, smali_files)
    overlay_smali_types(classes, extra_files)
    audit_files: list[Path] = []
    seen: set[Path] = set()
    for path in (*smali_files, *extra_files):
        resolved = path.resolve()
        if resolved not in seen:
            seen.add(resolved)
            audit_files.append(path)
    errors: list[str] = []
    for path in audit_files:
        errors.extend(audit_smali_file(path, classes, display_root=smali_root))
    return len(classes), len(audit_files), errors


class SmaliInvokeAbiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        for candidate in (DEFAULT_BASE_APK, UPDATED_BASE_APK):
            if candidate.is_file():
                cls.base_apk = candidate
                break
        else:
            raise unittest.SkipTest(f"Base APK not found: {DEFAULT_BASE_APK} or {UPDATED_BASE_APK}")
        cls.classes = load_apk_dex_types(cls.base_apk)
        cls.smali_files = collect_smali_files(PATCH_DIR)
        overlay_smali_types(cls.classes, cls.smali_files)

    def test_all_patched_smali_invokes_match_apk_dex_abi(self):
        if not DEFAULT_BASE_APK.is_file():
            self.skipTest(f"Base APK not found: {DEFAULT_BASE_APK}")
        _types, _files, errors = verify_patch_tree(DEFAULT_BASE_APK, PATCH_DIR)
        self.assertEqual(
            errors,
            [],
            f"Smali-vs-APK ABI mismatches against {DEFAULT_BASE_APK.name}:\n" + "\n".join(errors),
        )

    def test_all_patched_smali_matches_updated_apk_dex_abi(self):
        if not UPDATED_BASE_APK.is_file():
            self.skipTest(f"Updated APK not found: {UPDATED_BASE_APK}")
        _types, _files, errors = verify_patch_tree(UPDATED_BASE_APK, PATCH_DIR)
        self.assertEqual(
            errors,
            [],
            f"Smali-vs-APK ABI mismatches against {UPDATED_BASE_APK.name}:\n" + "\n".join(errors),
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

    def test_extra_smali_flag_catches_bad_invoke(self):
        with tempfile.TemporaryDirectory() as tmp:
            empty_root = Path(tmp) / "empty_patch"
            empty_root.mkdir()
            bad_extra = Path(tmp) / "GeneratedBad.smali"
            bad_extra.write_text(
                ".class public LGeneratedBad;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Landroidx/media3/exoplayer/h0;)V\n"
                "    .locals 0\n"
                "    invoke-interface {p0}, Landroidx/media3/exoplayer/h0;->S()Z\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            stderr = io.StringIO()
            with contextlib.redirect_stderr(stderr):
                rc = main([
                    "test_smali_invoke_abi.py",
                    "--check",
                    str(self.base_apk),
                    str(empty_root),
                    "--extra-smali",
                    str(bad_extra),
                ])
            self.assertEqual(rc, 1)
            self.assertIn(
                "invoke-interface targets non-interface class Landroidx/media3/exoplayer/h0;->S()Z",
                stderr.getvalue(),
            )

    def test_gate_rejects_missing_field_and_static_instance_mismatch(self):
        with tempfile.TemporaryDirectory() as tmp:
            target_smali = Path(tmp) / "FieldTarget.smali"
            target_smali.write_text(
                ".class public LFieldTarget;\n"
                ".super Ljava/lang/Object;\n"
                ".field public static sCount:I\n"
                ".field public instLabel:Ljava/lang/String;\n",
                encoding="utf-8",
            )
            bad_fields = Path(tmp) / "BadFields.smali"
            bad_fields.write_text(
                ".class public LBadFields;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(LFieldTarget;Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;)V\n"
                "    .locals 2\n"
                "    iget-object v0, p1, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->noSuchField:Ljava/lang/Object;\n"
                "    sget-object v0, Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;->y:Landroidx/media3/exoplayer/ExoPlayer;\n"
                "    iget v1, p0, LFieldTarget;->sCount:I\n"
                "    sput-object v0, LFieldTarget;->instLabel:Ljava/lang/String;\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = dict(self.classes)
            overlay_smali_types(test_classes, [target_smali, bad_fields])
            errors = audit_smali_file(bad_fields, test_classes)
            self.assertEqual(len(errors), 4, errors)
            self.assertIn("field not found on Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;: noSuchField:Ljava/lang/Object;", errors[0])
            self.assertIn("requires static field, found instance field on Lcom/supertws/dubokutv/presentation/screens/videoPlayer/n0;: y:Landroidx/media3/exoplayer/ExoPlayer;", errors[1])
            self.assertIn("requires instance field, found static field on LFieldTarget;: sCount:I", errors[2])
            self.assertIn("requires static field, found instance field on LFieldTarget;: instLabel:Ljava/lang/String;", errors[3])

    def test_no_access_flag_class_is_overlaid_and_audited(self):
        with tempfile.TemporaryDirectory() as tmp:
            inner_smali = Path(tmp) / "Bar$1.smali"
            inner_smali.write_text(
                ".class Lfoo/Bar$1;\n"
                ".super Ljava/lang/Object;\n"
                ".field count:I\n"
                ".method run()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            valid_caller = Path(tmp) / "ValidCaller.smali"
            valid_caller.write_text(
                ".class public Lfoo/ValidCaller;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static call(Lfoo/Bar$1;)I\n"
                "    .locals 1\n"
                "    invoke-virtual {p0}, Lfoo/Bar$1;->run()V\n"
                "    iget v0, p0, Lfoo/Bar$1;->count:I\n"
                "    return v0\n"
                ".end method\n",
                encoding="utf-8",
            )
            broken_caller = Path(tmp) / "BrokenCaller.smali"
            broken_caller.write_text(
                ".class public Lfoo/BrokenCaller;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static call(Lfoo/Bar$1;)I\n"
                "    .locals 1\n"
                "    invoke-virtual {p0}, Lfoo/Bar$1;->missing()V\n"
                "    iget v0, p0, Lfoo/Bar$1;->missingField:I\n"
                "    return v0\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = dict(self.classes)
            overlay_smali_types(test_classes, [inner_smali, valid_caller, broken_caller])
            self.assertIn("Lfoo/Bar$1;", test_classes)
            self.assertEqual(audit_smali_file(valid_caller, test_classes), [])
            errors = audit_smali_file(broken_caller, test_classes)
            self.assertEqual(len(errors), 2, errors)
            self.assertIn("method not found on Lfoo/Bar$1;: missing()V", errors[0])
            self.assertIn("field not found on Lfoo/Bar$1;: missingField:I", errors[1])

    def test_malformed_smali_missing_class_raises_value_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            bad_smali = Path(tmp) / "MissingClass.smali"
            bad_smali.write_text(
                ".super Ljava/lang/Object;\n"
                ".method public run()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            with self.assertRaises(ValueError):
                overlay_smali_types({}, [bad_smali])

    def test_wrong_kind_field_in_subclass_or_interface_not_masked_by_superclass(self):
        with tempfile.TemporaryDirectory() as tmp:
            base_smali = Path(tmp) / "Base.smali"
            base_smali.write_text(
                ".class public Lfoo/Base;\n"
                ".super Ljava/lang/Object;\n"
                ".field public value:I\n",
                encoding="utf-8",
            )
            sub_smali = Path(tmp) / "Sub.smali"
            sub_smali.write_text(
                ".class public Lfoo/Sub;\n"
                ".super Lfoo/Base;\n"
                ".field public static value:I\n",
                encoding="utf-8",
            )
            iface_smali = Path(tmp) / "Iface.smali"
            iface_smali.write_text(
                ".class public interface abstract Lfoo/Iface;\n"
                ".super Ljava/lang/Object;\n"
                ".field public static final value:I = 0x1\n",
                encoding="utf-8",
            )
            impl_smali = Path(tmp) / "Impl.smali"
            impl_smali.write_text(
                ".class public Lfoo/Impl;\n"
                ".super Lfoo/Base;\n"
                ".implements Lfoo/Iface;\n",
                encoding="utf-8",
            )
            caller_smali = Path(tmp) / "Caller.smali"
            caller_smali.write_text(
                ".class public Lfoo/Caller;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static read(Lfoo/Sub;Lfoo/Impl;)I\n"
                "    .locals 2\n"
                "    iget v0, p0, Lfoo/Sub;->value:I\n"
                "    iget v1, p1, Lfoo/Impl;->value:I\n"
                "    return v0\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = dict(self.classes)
            overlay_smali_types(test_classes, [base_smali, sub_smali, iface_smali, impl_smali, caller_smali])
            errors = audit_smali_file(caller_smali, test_classes)
            self.assertEqual(len(errors), 2, errors)
            self.assertIn("requires instance field, found static field on Lfoo/Sub;: value:I", errors[0])
            self.assertIn("requires instance field, found static field on Lfoo/Impl;: value:I", errors[1])

    def test_gate_rejects_field_opcode_type_width_mismatches(self):
        with tempfile.TemporaryDirectory() as tmp:
            holder_smali = Path(tmp) / "Holder.smali"
            holder_smali.write_text(
                ".class public Lfoo/Holder;\n"
                ".super Ljava/lang/Object;\n"
                ".field public intVal:I\n"
                ".field public longVal:J\n"
                ".field public boolVal:Z\n"
                ".field public objVal:Ljava/lang/String;\n"
                ".field public arrVal:[I\n",
                encoding="utf-8",
            )
            good_ops = Path(tmp) / "GoodOps.smali"
            good_ops.write_text(
                ".class public Lfoo/GoodOps;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Lfoo/Holder;)V\n"
                "    .locals 2\n"
                "    iget v0, p0, Lfoo/Holder;->intVal:I\n"
                "    iget-wide v0, p0, Lfoo/Holder;->longVal:J\n"
                "    iget-boolean v0, p0, Lfoo/Holder;->boolVal:Z\n"
                "    iget-object v0, p0, Lfoo/Holder;->objVal:Ljava/lang/String;\n"
                "    iget-object v0, p0, Lfoo/Holder;->arrVal:[I\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            bad_ops = Path(tmp) / "BadOps.smali"
            bad_ops.write_text(
                ".class public Lfoo/BadOps;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Lfoo/Holder;)V\n"
                "    .locals 2\n"
                "    iget-object v0, p0, Lfoo/Holder;->intVal:I\n"
                "    iget-wide v0, p0, Lfoo/Holder;->intVal:I\n"
                "    iget v0, p0, Lfoo/Holder;->boolVal:Z\n"
                "    iget v0, p0, Lfoo/Holder;->objVal:Ljava/lang/String;\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = dict(self.classes)
            overlay_smali_types(test_classes, [holder_smali, good_ops, bad_ops])
            self.assertEqual(audit_smali_file(good_ops, test_classes), [])
            errors = audit_smali_file(bad_ops, test_classes)
            self.assertEqual(len(errors), 4, errors)
            self.assertIn("iget-object opcode incompatible with field type I", errors[0])
            self.assertIn("iget-wide opcode incompatible with field type I", errors[1])
            self.assertIn("iget opcode incompatible with field type Z", errors[2])
            self.assertIn("iget opcode incompatible with field type Ljava/lang/String;", errors[3])


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[1] == "--check":
        parser = argparse.ArgumentParser(prog=f"{argv[0]} --check")
        parser.add_argument("apk", nargs="?", type=Path, default=DEFAULT_BASE_APK)
        parser.add_argument("smali_root", nargs="?", type=Path, default=PATCH_DIR)
        parser.add_argument("--extra-smali", action="append", type=Path, default=[])
        args = parser.parse_args(argv[2:])
        type_count, file_count, errors = verify_patch_tree(
            args.apk, args.smali_root, extra_smali=args.extra_smali
        )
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
