#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CHECK="$ROOT/bin/yamlcheck"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fails=0
status=0

check_status() {
  local want="$1" got="$2" name="$3"
  if [[ $want == "$got" ]]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s (want %s, got %s)\n' "$name" "$want" "$got"
    fails=$((fails + 1))
  fi
}

check_text() {
  local needle="$1" haystack="$2" name="$3"
  if [[ $haystack == *"$needle"* ]]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s (missing %s)\n' "$name" "$needle"
    fails=$((fails + 1))
  fi
}

mkdir -p "$TMP/clean" "$TMP/tabbed" "$TMP/dupes" "$TMP/blank"

cat > "$TMP/clean/hosts.yml" <<'YAML'
defaults:
  user: deploy
  port: 22
hosts:
  - name: bastion
    port: 22
YAML

printf 'service:\n\tname: api\n' > "$TMP/tabbed/bad.yml"

cat > "$TMP/dupes/bad.yml" <<'YAML'
defaults:
  port: 22
  port: 2222
YAML

printf '' > "$TMP/blank/empty.yml"

out=$("$CHECK" "$TMP/clean" 2>&1) && status=0 || status=$?
check_status 0 "$status" "clean tree passes"
check_text "ok:" "$out" "clean tree summary"

out=$("$CHECK" "$TMP/dupes" 2>&1) && status=0 || status=$?
check_status 1 "$status" "repeated key fails"
check_text "repeated key" "$out" "repeated key reported"

out=$("$CHECK" "$TMP/tabbed" 2>&1) && status=0 || status=$?
check_status 1 "$status" "tab fails"
check_text "tab character" "$out" "tab reported"

out=$("$CHECK" "$TMP/blank" 2>&1) && status=0 || status=$?
check_text "file is empty" "$out" "empty file reported"

out=$("$CHECK" -f json "$TMP/clean" 2>&1) && status=0 || status=$?
check_text '"count":0' "$out" "json count reported"

out=$("$CHECK" "$TMP/missing" 2>&1) && status=0 || status=$?
check_status 2 "$status" "missing path is usage error"

out=$("$CHECK" "$ROOT/examples" 2>&1) && status=0 || status=$?
check_status 0 "$status" "example inventory is clean"

if ((fails > 0)); then
  printf '%d failing checks\n' "$fails"
  exit 1
fi
printf 'all checks passed\n'
