#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/verify.sh
. "$ROOT/lib/verify.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

set +e
verify_manifest "$tmp" "$tmp/nope.sha256" sha256sum
status=$?
set -e

if [ "$status" -ne 3 ]; then
  printf 'expected exit 3 for a missing manifest, got %s\n' "$status" >&2
  exit 1
fi
printf 'missing manifest exits 3\n'
