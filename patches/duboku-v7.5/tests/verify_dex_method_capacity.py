#!/usr/bin/env python3
"""Warn when a packaged DEX is close to its method_ids limit."""

import argparse
import re
import struct
import sys
import zipfile

DEX_RE = re.compile(r"^classes\d*\.dex$")
DEX_METHOD_LIMIT = 65_536
DEFAULT_FREE_WARNING = 128


def method_counts(apk_path):
    counts = {}
    with zipfile.ZipFile(apk_path) as apk:
        names = sorted(name for name in apk.namelist() if DEX_RE.fullmatch(name))
        if not names:
            raise ValueError(f"No classes*.dex entries found in {apk_path}")
        for name in names:
            data = apk.read(name)
            if len(data) < 112 or data[:4] != b"dex\n":
                raise ValueError(f"Invalid DEX header in {apk_path}:{name}")
            method_count = struct.unpack_from("<I", data, 88)[0]
            if method_count > DEX_METHOD_LIMIT:
                raise ValueError(f"{name}: method_ids_size {method_count} exceeds DEX limit {DEX_METHOD_LIMIT}")
            counts[name] = method_count
    return counts


def inspect_apk(apk_path, free_warning=DEFAULT_FREE_WARNING):
    warnings = []
    for name, method_count in method_counts(apk_path).items():
        free = DEX_METHOD_LIMIT - method_count
        if free <= free_warning:
            warnings.append(
                f"WARNING: {name}: method_ids_size={method_count}, free={free} "
                f"(warning threshold <= {free_warning})"
            )
    return warnings


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk")
    parser.add_argument("--free-warning", type=int, default=DEFAULT_FREE_WARNING)
    args = parser.parse_args(argv)
    if args.free_warning < 0:
        parser.error("--free-warning must be non-negative")
    try:
        warnings = inspect_apk(args.apk, args.free_warning)
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        print(f"DEX capacity verification failed: {exc}", file=sys.stderr)
        return 1
    for warning in warnings:
        print(warning, file=sys.stderr)
    if not warnings:
        print(f"DEX method capacity OK: no DEX has <= {args.free_warning} free method IDs")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
