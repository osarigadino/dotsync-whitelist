#!/usr/bin/env bash
# Smoke tests for dotsync, run with: bash tests/run_tests.sh
set -eu

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

failures=0
checks=0

check() {
  local label=$1 expected=$2 actual=$3
  checks=$((checks + 1))
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

mkdir -p "$TMP/src/.config/git" "$TMP/dst"
printf 'alias ll="ls -l"\n' > "$TMP/src/.bashrc"
printf '*.log\n' > "$TMP/src/.config/git/ignore"

cat > "$TMP/whitelist.json" <<'JSON'
{
  "version": 1,
  "files": [
    {"path": ".bashrc", "mode": "0644"},
    {"path": ".config/git/ignore", "mode": "0644"}
  ]
}
JSON

run() { "$REPO_ROOT/bin/dotsync" --whitelist "$TMP/whitelist.json" --source "$TMP/src" --target "$TMP/dst" "$@"; }

check "list prints first path" ".bashrc" "$(run list | head -n 1)"
check "list prints two paths" "2" "$(run list | wc -l | tr -d ' ')"

plan_out=$(run plan)
check "plan reports copy" "2" "$(printf '%s\n' "$plan_out" | grep -c '^copy ')"
check "plan leaves target empty" "0" "$(find "$TMP/dst" -type f | wc -l | tr -d ' ')"

run apply >/dev/null
check "apply copies bashrc" 'alias ll="ls -l"' "$(cat "$TMP/dst/.bashrc")"
check "apply nests directories" "*.log" "$(cat "$TMP/dst/.config/git/ignore")"

second=$(run apply)
check "second apply copies nothing" "0" "$(printf '%s\n' "$second" | grep -c '^copy ')"
check "second apply skips identical" "2" "$(printf '%s\n' "$second" | grep -c '^same ')"

if run --bogus >/dev/null 2>&1; then
  check "unknown flag exits non-zero" "1" "0"
else
  check "unknown flag exits non-zero" "1" "1"
fi

if [ "$failures" -gt 0 ]; then
  printf '\n%d of %d checks failed\n' "$failures" "$checks" >&2
  exit 1
fi
printf '\nall %d checks passed\n' "$checks"
