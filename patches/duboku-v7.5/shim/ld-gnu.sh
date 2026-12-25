#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"

find_in_rustc() {
  rustc_bin="$1"
  sysroot="$("$rustc_bin" --print sysroot 2>/dev/null || true)"
  host="$("$rustc_bin" -vV 2>/dev/null | awk '/^host:/{print $2; exit}' || true)"
  if [ -n "$sysroot" ] && [ -n "$host" ] && [ -x "$sysroot/lib/rustlib/$host/bin/rust-lld" ]; then
    printf '%s\n' "$sysroot/lib/rustlib/$host/bin/rust-lld"
    return 0
  fi
  if [ -n "$sysroot" ]; then
    found="$(find "$sysroot" -name rust-lld -type f 2>/dev/null | head -n 1 || true)"
    if [ -n "$found" ] && [ -x "$found" ]; then
      printf '%s\n' "$found"
      return 0
    fi
  fi
  return 1
}

RUSTLLD=""
if [ -n "${RUST_LLD:-}" ]; then
  if [ -x "$RUST_LLD" ]; then
    RUSTLLD="$RUST_LLD"
  else
    printf 'ld-gnu.sh: RUST_LLD is not executable: %s\n' "$RUST_LLD" >&2
    exit 1
  fi
elif [ -x "$SCRIPT_DIR/rust-lld" ]; then
  RUSTLLD="$SCRIPT_DIR/rust-lld"
elif command -v rust-lld >/dev/null 2>&1; then
  RUSTLLD="$(command -v rust-lld)"
elif [ -n "${RUSTC:-}" ] && RUSTLLD="$(find_in_rustc "$RUSTC")"; then
  :
elif command -v rustc >/dev/null 2>&1 && RUSTLLD="$(find_in_rustc rustc)"; then
  :
elif command -v rustup >/dev/null 2>&1; then
  rustup_rustc="$(rustup which rustc 2>/dev/null || true)"
  if [ -n "$rustup_rustc" ]; then
    RUSTLLD="$(find_in_rustc "$rustup_rustc" || true)"
  fi
fi

if [ -z "$RUSTLLD" ] || [ ! -x "$RUSTLLD" ]; then
  printf 'ld-gnu.sh: rust-lld not found; set RUST_LLD, add rust-lld to PATH, or install a rustup toolchain\n' >&2
  exit 1
fi

set -f
first=1
for a in "$@"; do
  if [ "$first" -eq 1 ]; then
    set --
    first=0
  fi
  case "$a" in
    -Wl,*)
      OLD_IFS="$IFS"
      IFS=','
      for part in ${a#-Wl,}; do
        if [ -n "$part" ]; then
          set -- "$@" "$part"
        fi
      done
      IFS="$OLD_IFS"
      ;;
    -nodefaultlibs|-nostdlib|-march=*) ;;
    *) set -- "$@" "$a" ;;
  esac
done
if [ "$first" -eq 1 ]; then
  set --
fi
set +f

exec "$RUSTLLD" -flavor gnu "$@"
