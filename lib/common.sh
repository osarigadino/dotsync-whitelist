#!/usr/bin/env bash
# Small helpers shared by the dotsync entry point and sync modules.

die() {
  printf 'dotsync: %s\n' "$*" >&2
  exit 1
}

warn() {
  printf 'dotsync: warning: %s\n' "$*" >&2
}

log() {
  printf '%s\n' "$*"
}

# Reject absolute paths, parent segments and empty names before touching disk.
sanitize_rel() {
  local path=$1
  case "$path" in
    "" | /*) return 1 ;;
  esac
  case "$path" in
    *..* | *//* | */) return 1 ;;
  esac
  printf '%s\n' "$path"
}

join_path() {
  local base=${1%/}
  local leaf=$2
  printf '%s/%s\n' "$base" "$leaf"
}

same_file() {
  local left=$1 right=$2
  [ -f "$left" ] && [ -f "$right" ] || return 1
  cmp -s -- "$left" "$right"
}

ensure_parent() {
  local target=$1
  mkdir -p -- "$(dirname -- "$target")"
}

copy_entry() {
  local src=$1 dst=$2 mode=$3
  ensure_parent "$dst"
  cp -- "$src" "$dst"
  chmod "$mode" "$dst"
}

require_tools() {
  local tool
  for tool in python3 cmp mkdir cp chmod dirname; do
    command -v "$tool" >/dev/null 2>&1 || die "missing required tool: $tool"
  done
}
