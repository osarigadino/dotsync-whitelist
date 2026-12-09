#!/usr/bin/env bash
# Planning and copy logic for dotsync.

# shellcheck source=./common.sh
. "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

classify_entry() {
  local rel=$1 source=$2 target=$3
  local src dst
  src=$(join_path "$source" "$rel")
  dst=$(join_path "$target" "$rel")
  if [ ! -f "$src" ]; then
    printf 'missing %s\n' "$rel"
    return 0
  fi
  if same_file "$src" "$dst"; then
    printf 'same %s\n' "$rel"
    return 0
  fi
  printf 'copy %s\n' "$rel"
}

plan_sync() {
  local entries=$1 source=$2 target=$3
  local path mode
  printf '%s\n' "$entries" | while IFS="$(printf '\t')" read -r path mode; do
    [ -n "$path" ] || continue
    sanitize_rel "$path" >/dev/null || { warn "skipping unsafe path: $path"; continue; }
    classify_entry "$path" "$source" "$target"
  done
}

apply_sync() {
  local entries=$1 source=$2 target=$3
  local path mode src dst
  printf '%s\n' "$entries" | while IFS="$(printf '\t')" read -r path mode; do
    [ -n "$path" ] || continue
    sanitize_rel "$path" >/dev/null || { warn "skipping unsafe path: $path"; continue; }
    src=$(join_path "$source" "$path")
    dst=$(join_path "$target" "$path")
    if [ ! -f "$src" ]; then
      printf 'missing %s\n' "$path"
      continue
    fi
    if same_file "$src" "$dst"; then
      printf 'same %s\n' "$path"
      continue
    fi
    copy_entry "$src" "$dst" "$mode"
    printf 'copy %s\n' "$path"
  done
}
