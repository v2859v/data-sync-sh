# shellcheck shell=bash
# shared helpers for the dataset sync entrypoint

yaml_get() {
  local file="$1" key="$2" line
  [ -f "$file" ] || return 0
  line="$(grep -E "^[[:space:]]*${key}:" "$file" | head -n 1 || true)"
  [ -n "$line" ] || return 0
  printf '%s\n' "${line#*:}" \
    | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
          -e 's/^"//' -e 's/"$//'
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'missing command: %s\n' "$1" >&2
    exit 127
  }
}

count_entries() {
  local manifest="$1"
  [ -f "$manifest" ] || { printf '0\n'; return 0; }
  grep -c '  ' "$manifest" || true
}

write_manifest() {
  local root="$1" manifest="$2" sum="$3" name
  name="$(basename "$manifest")"
  mkdir -p "$root"
  ( cd "$root" && find . -type f ! -name "$name" -print0 \
      | LC_ALL=C sort -z \
      | xargs -0 "$sum" > "$manifest" )
}

verify_manifest() {
  local root="$1" manifest="$2" sum="$3"
  if [ ! -f "$manifest" ]; then
    printf 'manifest not found: %s\n' "$manifest" >&2
    return 3
  fi
  ( cd "$root" && "$sum" -c --quiet "$(basename "$manifest")" )
}
