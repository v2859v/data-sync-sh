#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/verify.sh
. "$ROOT/lib/verify.sh"

fails=0
ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'fail %s\n' "$1"; fails=$((fails + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

REMOTE="$(yaml_get "$ROOT/config/sync.yaml" remote)"
if [ -n "$REMOTE" ]; then
  ok "yaml remote parsed"
else
  bad "yaml remote parsed"
fi

mkdir -p "$tmp/data/sub"
printf 'alpha\n' > "$tmp/data/a.txt"
printf 'beta\n' > "$tmp/data/sub/b.txt"
write_manifest "$tmp/data" "$tmp/data/.data-sync.sha256" sha256sum
if verify_manifest "$tmp/data" "$tmp/data/.data-sync.sha256" sha256sum; then
  ok "manifest round trip"
else
  bad "manifest round trip"
fi

if [ "$(count_entries "$tmp/data/.data-sync.sha256")" = "2" ]; then
  ok "entry count is two"
else
  bad "entry count is two"
fi

printf 'tampered\n' > "$tmp/data/a.txt"
if verify_manifest "$tmp/data" "$tmp/data/.data-sync.sha256" sha256sum >/dev/null 2>&1; then
  bad "tamper detected"
else
  ok "tamper detected"
fi

out="$("$ROOT/bin/data-sync" --config "$ROOT/config/sync.yaml" --dry-run)"
case "$out" in
  rsync*) ok "dry run prints a command" ;;
  *) bad "dry run prints a command" ;;
esac

python3 - "$ROOT/config/sync.yaml" <<'PY'
import re
import sys

path = sys.argv[1]
pattern = re.compile(r"^[a-z_]+:\s*\S.*$")
count = 0
with open(path, encoding="utf-8") as handle:
    for line in handle:
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if not pattern.match(line):
            raise SystemExit("bad config line: %s" % line)
        count += 1
if count < 3:
    raise SystemExit("config looks empty")
PY

if [ "$fails" -ne 0 ]; then
  printf '%d test(s) failed\n' "$fails" >&2
  exit 1
fi
printf 'all tests passed\n'
