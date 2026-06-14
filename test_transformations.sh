#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TMP_INPUT="$(mktemp "${TMPDIR:-/tmp}/luapp_transform_XXXXXX.luapp")"
TMP_OUTPUT="$(mktemp "${TMPDIR:-/tmp}/luapp_transform_XXXXXX.lua")"

cleanup() {
  rm -f "$TMP_INPUT" "$TMP_OUTPUT"
}
trap cleanup EXIT

cat > "$TMP_INPUT" <<'EOF'
local x = 10
local s = "hi"
local t = { v = 3 }

x += 2
x -= 1
x *= 5
x /= 2
x //= 3
x %= 4
x ^= 2
x **= 3
s ..= "!"
t.v += 7
EOF

"$ROOT_DIR/luapp" print "$TMP_INPUT" > "$TMP_OUTPUT"

assert_contains() {
  local expected="$1"
  if ! grep -Fq "$expected" "$TMP_OUTPUT"; then
    echo "FAIL: expected transformation not found:" >&2
    echo "  $expected" >&2
    echo "" >&2
    echo "Generated output:" >&2
    cat "$TMP_OUTPUT" >&2
    exit 1
  fi
}

assert_contains "x = x + (2)"
assert_contains "x = x - (1)"
assert_contains "x = x * (5)"
assert_contains "x = x / (2)"
assert_contains "x = x // (3)"
assert_contains "x = x % (4)"
assert_contains "x = x ^ (2)"
assert_contains "x = x ^ (3)"
assert_contains "s = s .. (\"!\")"
assert_contains "t.v = t.v + (7)"

echo "PASS: all operator transformations are correct."
