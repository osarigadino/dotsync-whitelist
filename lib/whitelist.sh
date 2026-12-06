#!/usr/bin/env bash
# Reads the JSON whitelist and prints "path<TAB>mode" records.

load_whitelist() {
  local file=$1
  [ -r "$file" ] || { warn "cannot read whitelist: $file"; return 1; }
  python3 - "$file" <<'PY'
import json
import sys

path = sys.argv[1]
try:
    with open(path, "r", encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError) as exc:
    print(f"dotsync: {exc}", file=sys.stderr)
    raise SystemExit(1)

files = data.get("files")
if not isinstance(files, list):
    print("dotsync: whitelist needs a files list", file=sys.stderr)
    raise SystemExit(1)

for item in files:
    if not isinstance(item, dict) or "path" not in item:
        print("dotsync: every entry needs a path", file=sys.stderr)
        raise SystemExit(1)
    mode = str(item.get("mode", "0644"))
    print(f"{item['path']}\t{mode}")
PY
}

list_entries() {
  local entries=$1
  printf '%s\n' "$entries" | while IFS="$(printf '\t')" read -r path _mode; do
    [ -n "$path" ] && printf '%s\n' "$path"
  done
}
