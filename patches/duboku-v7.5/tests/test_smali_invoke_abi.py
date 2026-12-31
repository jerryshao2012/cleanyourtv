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
import functools
import io
import os
from pathlib import Path
import re
import struct
import sys
import tempfile
import unittest
from unittest import mock
import zipfile

PATCH_DIR = Path(__file__).resolve().parents[1]
ROOT_DIR = PATCH_DIR.parents[2]
DEFAULT_BASE_APK = ROOT_DIR / "apks/common/独播库TV_v7.5.apk"
UPDATED_BASE_APK = ROOT_DIR / "apks/common/Updated独播库TV_v7.5.apk"

ACC_STATIC = 0x0008
ACC_INTERFACE = 0x0200
ACC_MODULE = 0x8000
NO_INDEX = 0xFFFFFFFF

_AUTO_ANDROID_JAR = object()

JVM_CP_SKIP = {
    3: 4,   # Integer
    4: 4,   # Float
    8: 2,   # String
    9: 4,   # Fieldref
    10: 4,  # Methodref
    11: 4,  # InterfaceMethodref
    12: 4,  # NameAndType
    15: 3,  # MethodHandle
    16: 2,  # MethodType
    17: 4,  # Dynamic
    18: 4,  # InvokeDynamic
    19: 2,  # Module
    20: 2,  # Package
}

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

ENUM_STATIC_METHODS = frozenset({
    ("valueOf", "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;"),
})

ENUM_INSTANCE_METHODS = frozenset({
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

    lan_classes = set()
    for i in range(class_defs_size):
        (
            class_idx, access_flags, superclass_idx, interfaces_off,
            _src_idx, _ann_off, class_data_off, _static_val_off,
        ) = struct.unpack_from("<8I", data, class_defs_off + i * 32)

        desc = get_type(class_idx)
        if desc.startswith("Lcom/supertws/dubokutv/LanSyncManager"):
            if desc in lan_classes:
                raise ValueError(f"duplicate LAN definition: {desc}")
            lan_classes.add(desc)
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


def _builtin_jdk_types() -> dict[str, ClassInfo]:
    """Minimal exact JDK declarations used when android.jar is unavailable."""
    return {
        "Ljava/lang/Object;": ClassInfo(
            descriptor="Ljava/lang/Object;",
            is_interface=False,
            superclass=None,
            interfaces=[],
            instance_methods=set(OBJECT_METHODS),
        ),
        "Ljava/lang/Enum;": ClassInfo(
            descriptor="Ljava/lang/Enum;",
            is_interface=False,
            superclass="Ljava/lang/Object;",
            interfaces=["Ljava/io/Serializable;"],
            static_methods=set(ENUM_STATIC_METHODS),
            instance_methods=set(ENUM_INSTANCE_METHODS),
        ),
        "Ljava/lang/AutoCloseable;": ClassInfo(
            descriptor="Ljava/lang/AutoCloseable;",
            is_interface=True,
            superclass="Ljava/lang/Object;",
            interfaces=[],
            instance_methods={("close", "()V")},
        ),
        "Ljava/io/Closeable;": ClassInfo(
            descriptor="Ljava/io/Closeable;",
            is_interface=True,
            superclass="Ljava/lang/Object;",
            interfaces=["Ljava/lang/AutoCloseable;"],
            instance_methods={("close", "()V")},
        ),
        "Ljava/io/Serializable;": ClassInfo(
            descriptor="Ljava/io/Serializable;",
            is_interface=True,
            superclass="Ljava/lang/Object;",
            interfaces=[],
        ),
        "Ljava/lang/Runnable;": ClassInfo(
            descriptor="Ljava/lang/Runnable;",
            is_interface=True,
            superclass="Ljava/lang/Object;",
            interfaces=[],
            instance_methods={("run", "()V")},
        ),
        "Ljava/lang/Cloneable;": ClassInfo(
            descriptor="Ljava/lang/Cloneable;",
            is_interface=True,
            superclass="Ljava/lang/Object;",
            interfaces=[],
        ),
    }


def _android_api_sort_key(jar_path: Path) -> tuple[int, int, str]:
    name = jar_path.parent.name
    if name == "android-34":
        return (2, 34, name)
    m = re.fullmatch(r"android-(\d+)", name)
    if m:
        return (1, int(m.group(1)), name)
    return (0, 0, name)


def find_android_jar() -> Path | None:
    env_jar = os.environ.get("ANDROID_JAR")
    if env_jar:
        p = Path(env_jar).expanduser()
        if p.is_file():
            return p

    sdk_roots: list[Path] = []
    for var in ("ANDROID_HOME", "ANDROID_SDK_ROOT"):
        val = os.environ.get(var)
        if val:
            sdk_roots.append(Path(val).expanduser())
    sdk_roots.extend([
        Path.home() / "Library/Android/sdk",
        Path("/opt/homebrew/share/android-commandlinetools"),
    ])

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
    return candidates[0]


def _parse_jvm_class_bytes(data: bytes) -> ClassInfo | None:
    if len(data) < 10 or data[:4] != b"\xca\xfe\xba\xbe":
        return None
    cp_count = struct.unpack_from(">H", data, 8)[0]
    pos = 10
    utf8: dict[int, str] = {}
    cls_name_idx: dict[int, int] = {}
    i = 1
    while i < cp_count:
        tag = data[pos]
        pos += 1
        if tag == 1:
            n = struct.unpack_from(">H", data, pos)[0]
            pos += 2
            utf8[i] = data[pos:pos + n].decode("utf-8", errors="replace")
            pos += n
        elif tag == 7:
            cls_name_idx[i] = struct.unpack_from(">H", data, pos)[0]
            pos += 2
        elif tag in (5, 6):
            pos += 8
            i += 1
        else:
            skip = JVM_CP_SKIP.get(tag)
            if skip is None:
                raise ValueError(f"Unsupported JVM constant pool tag: {tag}")
            pos += skip
        i += 1

    access_flags, this_cls, super_cls, iface_cnt = struct.unpack_from(">4H", data, pos)
    pos += 8
    if access_flags & ACC_MODULE:
        return None

    def cls_desc(idx: int) -> str:
        name = utf8[cls_name_idx[idx]]
        return name if name.startswith("[") else f"L{name};"

    desc = cls_desc(this_cls)
    super_desc = None if super_cls == 0 else cls_desc(super_cls)
    ifaces = [cls_desc(x) for x in struct.unpack_from(f">{iface_cnt}H", data, pos)] if iface_cnt else []
    pos += iface_cnt * 2

    static_fields: set[tuple[str, str]] = set()
    instance_fields: set[tuple[str, str]] = set()
    static_methods: set[tuple[str, str]] = set()
    instance_methods: set[tuple[str, str]] = set()

    for is_method in (False, True):
        cnt = struct.unpack_from(">H", data, pos)[0]
        pos += 2
        for _ in range(cnt):
            fl, ni, di, ac = struct.unpack_from(">4H", data, pos)
            pos += 8
            for _ in range(ac):
                alen = struct.unpack_from(">I", data, pos + 2)[0]
                pos += 6 + alen
            sig = (utf8[ni], utf8[di])
            if is_method:
                (static_methods if fl & ACC_STATIC else instance_methods).add(sig)
            else:
                (static_fields if fl & ACC_STATIC else instance_fields).add(sig)

    return ClassInfo(
        descriptor=desc,
        is_interface=bool(access_flags & ACC_INTERFACE),
        superclass=super_desc,
        interfaces=ifaces,
        static_methods=static_methods,
        instance_methods=instance_methods,
        static_fields=static_fields,
        instance_fields=instance_fields,
    )


@functools.lru_cache(maxsize=4)
def _load_android_jar_types_cached(resolved_path: str) -> dict[str, ClassInfo]:
    classes: dict[str, ClassInfo] = {}
    with zipfile.ZipFile(resolved_path) as zf:
        for name in zf.namelist():
            if not name.endswith(".class") or name.endswith(("module-info.class", "package-info.class")):
                continue
            info = _parse_jvm_class_bytes(zf.read(name))
            if info is not None:
                classes[info.descriptor] = info
    return classes


def load_android_jar_types(jar_path: Path) -> dict[str, ClassInfo]:
    return dict(_load_android_jar_types_cached(str(jar_path.resolve())))


def load_apk_dex_types(
    apk_path: Path,
    android_jar: Path | None | object = _AUTO_ANDROID_JAR,
    require_android_jar: bool = False,
) -> dict[str, ClassInfo]:
    classes: dict[str, ClassInfo] = _builtin_jdk_types()
    resolved_jar = find_android_jar() if android_jar is _AUTO_ANDROID_JAR else android_jar
    if resolved_jar is not None:
        resolved_jar = Path(resolved_jar)
        if not resolved_jar.is_file():
            raise FileNotFoundError(f"android.jar not found: {resolved_jar}")
        classes.update(load_android_jar_types(resolved_jar))
    elif require_android_jar:
        raise FileNotFoundError(
            "android.jar not found (required by --require-android-jar); set ANDROID_JAR or ANDROID_HOME"
        )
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


def overlay_smali_types(classes: dict[str, ClassInfo], smali_files: list[Path]) -> dict[Path, str]:
    overlaid: dict[Path, str] = {}
    for path in smali_files:
        info = parse_smali_declaration(
            path.read_text(encoding="utf-8", errors="replace"),
            source=path,
        )
        classes[info.descriptor] = info
        overlaid[path] = info.descriptor
    return overlaid


def _resolve_method_in_hierarchy(
    target: str,
    sig: tuple[str, str],
    is_static: bool,
    classes: dict[str, ClassInfo],
) -> str:
    """Resolve (method_name, descriptor) on target + hierarchy.

    - Stops at the first (name, descriptor) match in the class/superclass chain
      so a closer wrong-kind method cannot be masked by a superclass, while
      overloads with different descriptors never false-positive.
    - Does not search superinterfaces for invoke-static on a concrete class
      (avoiding both illegal interface-static inheritance and unknown-external
      interface noise).
    Returns "ok", "wrong_kind", or "missing".
    """
    visited_classes: set[str] = set()
    collected_ifaces: list[str] = []
    saw_unknown_external = False

    cur: str | None = target
    while cur is not None and cur not in visited_classes:
        visited_classes.add(cur)
        info = classes.get(cur)

        if cur == "Ljava/lang/Object;":
            obj_inst = info.instance_methods if info else OBJECT_METHODS
            obj_stat = info.static_methods if info else frozenset()
            if sig in (obj_stat if is_static else obj_inst):
                return "ok"
            if sig in (obj_inst if is_static else obj_stat):
                return "wrong_kind"
            break

        if cur == "Ljava/lang/Enum;" and info is None:
            if sig in (ENUM_STATIC_METHODS if is_static else ENUM_INSTANCE_METHODS):
                return "ok"
            if sig in (ENUM_INSTANCE_METHODS if is_static else ENUM_STATIC_METHODS):
                return "wrong_kind"
            cur = "Ljava/lang/Object;"
            continue

        if info is None:
            saw_unknown_external = True
            break

        matching = info.static_methods if is_static else info.instance_methods
        opposite = info.instance_methods if is_static else info.static_methods
        if sig in matching:
            return "ok"
        if sig in opposite:
            return "wrong_kind"

        if is_static:
            if info.is_interface:
                break
            cur = info.superclass
        else:
            collected_ifaces.extend(info.interfaces)
            cur = info.superclass

    if not is_static and collected_ifaces:
        visited_ifaces: set[str] = set()
        queue: deque[str] = deque(collected_ifaces)
        while queue:
            iface = queue.popleft()
            if iface in visited_ifaces:
                continue
            visited_ifaces.add(iface)
            info = classes.get(iface)
            if iface == "Ljava/lang/Object;":
                obj_inst = info.instance_methods if info else OBJECT_METHODS
                obj_stat = info.static_methods if info else frozenset()
                if sig in obj_inst:
                    return "ok"
                if sig in obj_stat:
                    return "wrong_kind"
                continue
            if info is None:
                saw_unknown_external = True
                continue
            if sig in info.instance_methods:
                return "ok"
            for parent_iface in info.interfaces:
                queue.append(parent_iface)

    return "ok" if saw_unknown_external else "missing"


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
) -> tuple[str, str | None]:
    """Resolve (field_name, field_type) on target + hierarchy.

    - Stops at the first (name, type) match so a closer wrong-kind field cannot
      be masked by a matching field further up the hierarchy.
    - For instance fields (not is_static), interfaces can never declare instance
      fields, so unknown interfaces never set saw_unknown_external (known
      interfaces are still checked for static-field shadowing -> wrong_kind).
    - If no exact (name, type) match is found, a same-name field with a
      different type on any known class in the searched hierarchy is reported
      immediately instead of being masked by saw_unknown_external.
    Returns (status, detail) where status is "ok", "wrong_kind",
    "type_mismatch", or "missing".
    """
    visited: set[str] = set()
    saw_unknown_external = False
    same_name_mismatch: tuple[str, str] | None = None
    field_name, field_type = sig

    def search(cur: str, in_interface: bool = False) -> str | None:
        nonlocal saw_unknown_external, same_name_mismatch
        if cur in visited:
            return None
        visited.add(cur)

        if cur == "Ljava/lang/Object;":
            return None
        info = classes.get(cur)
        if cur == "Ljava/lang/Enum;" and info is None:
            return search("Ljava/lang/Object;", in_interface=False)

        if info is None:
            if is_static or not in_interface:
                saw_unknown_external = True
            return None

        if not is_static and in_interface:
            # Interfaces cannot declare instance fields, only static fields that
            # can shadow a superclass instance field with wrong_kind (ICCE).
            if sig in info.static_fields:
                return "wrong_kind"
            for iface in info.interfaces:
                res = search(iface, in_interface=True)
                if res is not None:
                    return res
            return None

        matching = info.static_fields if is_static else info.instance_fields
        opposite = info.instance_fields if is_static else info.static_fields
        if sig in matching:
            return "ok"
        if sig in opposite:
            return "wrong_kind"

        if same_name_mismatch is None:
            for fname, ftype in matching:
                if fname == field_name and ftype != field_type:
                    same_name_mismatch = (cur, ftype)
                    break
            if same_name_mismatch is None:
                for fname, ftype in opposite:
                    if fname == field_name and ftype != field_type:
                        same_name_mismatch = (cur, ftype)
                        break

        for iface in info.interfaces:
            res = search(iface, in_interface=True)
            if res is not None:
                return res
        if info.superclass:
            res = search(info.superclass, in_interface=False)
            if res is not None:
                return res
        return None

    res = search(target, in_interface=False)
    if res is not None:
        return res, None
    if same_name_mismatch is not None:
        decl_cls, actual_type = same_name_mismatch
        return "type_mismatch", f"found {field_name}:{actual_type} on {decl_cls}"
    return ("ok", None) if saw_unknown_external else ("missing", None)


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
                else:
                    status = _resolve_method_in_hierarchy(target, sig, False, classes)
                    if status == "wrong_kind":
                        errors.append(
                            f"{rel}:{lineno}: {opcode} requires instance method, found static method on {target}: {method_name}{proto}"
                        )
                    elif status == "missing":
                        errors.append(
                            f"{rel}:{lineno}: {opcode} method not found on {target}: {method_name}{proto}"
                        )
            elif base_op in ("invoke-virtual", "invoke-direct", "invoke-super"):
                if info.is_interface:
                    errors.append(
                        f"{rel}:{lineno}: {opcode} targets interface {target}->{method_name}{proto}"
                    )
                else:
                    status = _resolve_method_in_hierarchy(target, sig, False, classes)
                    if status == "wrong_kind":
                        errors.append(
                            f"{rel}:{lineno}: {opcode} requires instance method, found static method on {target}: {method_name}{proto}"
                        )
                    elif status == "missing":
                        errors.append(
                            f"{rel}:{lineno}: {opcode} method not found on {target}: {method_name}{proto}"
                        )
            elif base_op == "invoke-static":
                status = _resolve_method_in_hierarchy(target, sig, True, classes)
                if status == "wrong_kind":
                    errors.append(
                        f"{rel}:{lineno}: {opcode} requires static method, found instance method on {target}: {method_name}{proto}"
                    )
                elif status == "missing":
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

            status, detail = _resolve_field_in_hierarchy(target, sig, is_static, classes)
            if status == "wrong_kind":
                expected = "static" if is_static else "instance"
                actual = "instance" if is_static else "static"
                errors.append(
                    f"{rel}:{lineno}: {opcode} requires {expected} field, found {actual} field on {target}: {field_name}:{field_type}"
                )
            elif status == "type_mismatch":
                kind = "static " if is_static else ""
                errors.append(
                    f"{rel}:{lineno}: {opcode} {kind}field type mismatch on {target}: requested {field_name}:{field_type} ({detail})"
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
    android_jar: Path | None | object = _AUTO_ANDROID_JAR,
    require_android_jar: bool = False,
) -> tuple[int, int, list[str]]:
    classes = load_apk_dex_types(
        apk_path,
        android_jar=android_jar,
        require_android_jar=require_android_jar,
    )
    smali_files = collect_smali_files(smali_root)
    extra_files = collect_extra_smali_files(extra_smali)
    smali_descs = overlay_smali_types(classes, smali_files)
    extra_descs = overlay_smali_types(classes, extra_files)
    superseded_descs = set(extra_descs.values())
    audit_files: list[Path] = []
    seen: set[Path] = set()
    for path in smali_files:
        if smali_descs.get(path) in superseded_descs:
            continue
        resolved = path.resolve()
        if resolved not in seen:
            seen.add(resolved)
            audit_files.append(path)
    for path in extra_files:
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


    def test_gate_rejects_okhttp3_response_abi_mismatches_with_and_without_android_jar(self):
        bad_text = (
            ".class public LBadOkHttpCaller;\n"
            ".super Ljava/lang/Object;\n"
            ".method public static run(Lokhttp3/i0;)V\n"
            "    .locals 2\n"
            "    const-string v0, \"Location\"\n"
            "    invoke-virtual {p0, v0}, Lokhttp3/i0;->g(Ljava/lang/String;)Ljava/lang/String;\n"
            "    move-result-object v0\n"
            "    iget-object v1, p0, Lokhttp3/i0;->i:Lokhttp3/j0;\n"
            "    return-void\n"
            ".end method\n"
        )
        modes = [("fallback", load_apk_dex_types(self.base_apk, android_jar=None))]
        jar = find_android_jar()
        if jar is not None:
            modes.append(("android_jar", load_apk_dex_types(self.base_apk, android_jar=jar)))
        with tempfile.TemporaryDirectory() as tmp:
            bad_smali = Path(tmp) / "BadOkHttpCaller.smali"
            bad_smali.write_text(bad_text, encoding="utf-8")
            for mode_name, class_map in modes:
                with self.subTest(mode=mode_name):
                    errors = audit_smali_file(bad_smali, class_map)
                    self.assertEqual(len(errors), 2, f"{mode_name}: {errors}")
                    self.assertIn(
                        "method not found on Lokhttp3/i0;: g(Ljava/lang/String;)Ljava/lang/String;",
                        errors[0],
                    )
                    self.assertIn(
                        "field type mismatch on Lokhttp3/i0;: requested i:Lokhttp3/j0; (found i:Lokhttp3/l0; on Lokhttp3/i0;)",
                        errors[1],
                    )

    def test_unknown_external_interface_does_not_mask_missing_instance_field(self):
        with tempfile.TemporaryDirectory() as tmp:
            target_smali = Path(tmp) / "HasUnknownIface.smali"
            target_smali.write_text(
                ".class public Lfoo/HasUnknownIface;\n"
                ".super Ljava/lang/Object;\n"
                ".implements Lexternal/UnknownInterface;\n"
                ".field public realField:Ljava/lang/String;\n",
                encoding="utf-8",
            )
            caller_smali = Path(tmp) / "Caller.smali"
            caller_smali.write_text(
                ".class public Lfoo/Caller;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static read(Lfoo/HasUnknownIface;)V\n"
                "    .locals 1\n"
                "    iget-object v0, p0, Lfoo/HasUnknownIface;->missingField:Ljava/lang/String;\n"
                "    iget-object v0, p0, Lfoo/HasUnknownIface;->realField:Ljava/lang/Integer;\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = _builtin_jdk_types()
            overlay_smali_types(test_classes, [target_smali, caller_smali])
            errors = audit_smali_file(caller_smali, test_classes)
            self.assertEqual(len(errors), 2, errors)
            self.assertIn("field not found on Lfoo/HasUnknownIface;: missingField:Ljava/lang/String;", errors[0])
            self.assertIn(
                "field type mismatch on Lfoo/HasUnknownIface;: requested realField:Ljava/lang/Integer; (found realField:Ljava/lang/String; on Lfoo/HasUnknownIface;)",
                errors[1],
            )

    def test_gate_rejects_static_instance_method_kind_mismatches_and_subclass_shadowing(self):
        with tempfile.TemporaryDirectory() as tmp:
            base_smali = Path(tmp) / "Base.smali"
            base_smali.write_text(
                ".class public Lfoo/MBase;\n"
                ".super Ljava/lang/Object;\n"
                ".method public instMethod()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n"
                ".method public static statMethod()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            sub_smali = Path(tmp) / "Sub.smali"
            sub_smali.write_text(
                ".class public Lfoo/MSub;\n"
                ".super Lfoo/MBase;\n"
                ".implements Lexternal/UnknownInterface;\n"
                ".method public static instMethod()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n"
                ".method public statMethod()V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n"
                ".method public static instMethod(I)V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            sub_overload = Path(tmp) / "SubOverload.smali"
            sub_overload.write_text(
                ".class public Lfoo/MSubOverload;\n"
                ".super Lfoo/MBase;\n"
                ".method public static instMethod(I)V\n"
                "    .locals 0\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            valid_overload = Path(tmp) / "OverloadOk.smali"
            valid_overload.write_text(
                ".class public Lfoo/OverloadOk;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static call(Lfoo/MBase;Lfoo/MSubOverload;I)V\n"
                "    .locals 0\n"
                "    invoke-virtual {p0}, Lfoo/MBase;->instMethod()V\n"
                "    invoke-static {}, Lfoo/MBase;->statMethod()V\n"
                "    invoke-virtual {p1}, Lfoo/MSubOverload;->instMethod()V\n"
                "    invoke-static {p2}, Lfoo/MSubOverload;->instMethod(I)V\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            bad_caller = Path(tmp) / "BadMethodKinds.smali"
            bad_caller.write_text(
                ".class public Lfoo/BadMethodKinds;\n"
                ".super Ljava/lang/Object;\n"
                ".method public static run(Lfoo/MBase;Lfoo/MSub;)V\n"
                "    .locals 0\n"
                "    invoke-static {}, Lfoo/MBase;->instMethod()V\n"
                "    invoke-virtual {p0}, Lfoo/MBase;->statMethod()V\n"
                "    invoke-virtual {p1}, Lfoo/MSub;->instMethod()V\n"
                "    invoke-static {}, Lfoo/MSub;->statMethod()V\n"
                "    invoke-static {}, Lfoo/MSub;->missingStatic()V\n"
                "    return-void\n"
                ".end method\n",
                encoding="utf-8",
            )
            test_classes = _builtin_jdk_types()
            overlay_smali_types(test_classes, [base_smali, sub_smali, sub_overload, valid_overload, bad_caller])
            self.assertEqual(audit_smali_file(valid_overload, test_classes), [])
            errors = audit_smali_file(bad_caller, test_classes)
            self.assertEqual(len(errors), 5, errors)
            self.assertIn("requires static method, found instance method on Lfoo/MBase;: instMethod()V", errors[0])
            self.assertIn("requires instance method, found static method on Lfoo/MBase;: statMethod()V", errors[1])
            self.assertIn("requires instance method, found static method on Lfoo/MSub;: instMethod()V", errors[2])
            self.assertIn("requires static method, found instance method on Lfoo/MSub;: statMethod()V", errors[3])
            self.assertIn("static method not found on Lfoo/MSub;: missingStatic()V", errors[4])

    def test_require_android_jar_fails_nonzero_when_missing(self):
        with tempfile.TemporaryDirectory() as tmp:
            empty_root = Path(tmp) / "empty_patch"
            empty_root.mkdir()
            stderr = io.StringIO()
            with mock.patch.object(sys.modules[__name__], "find_android_jar", return_value=None):
                with contextlib.redirect_stderr(stderr):
                    rc = main([
                        "test_smali_invoke_abi.py",
                        "--check",
                        "--require-android-jar",
                        str(self.base_apk),
                        str(empty_root),
                    ])
            self.assertNotEqual(rc, 0)
            self.assertIn("android.jar", stderr.getvalue())


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[1] == "--check":
        parser = argparse.ArgumentParser(prog=f"{argv[0]} --check")
        parser.add_argument("apk", nargs="?", type=Path, default=DEFAULT_BASE_APK)
        parser.add_argument("smali_root", nargs="?", type=Path, default=PATCH_DIR)
        parser.add_argument("--extra-smali", action="append", type=Path, default=[])
        parser.add_argument("--android-jar", type=Path, default=None)
        parser.add_argument("--require-android-jar", action="store_true")
        args = parser.parse_args(argv[2:])
        android_jar = args.android_jar if args.android_jar is not None else _AUTO_ANDROID_JAR
        try:
            type_count, file_count, errors = verify_patch_tree(
                args.apk,
                args.smali_root,
                extra_smali=args.extra_smali,
                android_jar=android_jar,
                require_android_jar=args.require_android_jar,
            )
        except FileNotFoundError as exc:
            print(f"ABI GATE FAILED: {exc}", file=sys.stderr)
            return 1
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
