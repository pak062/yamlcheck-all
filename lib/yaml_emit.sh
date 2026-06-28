#!/usr/bin/env bash
# shellcheck shell=bash

yaml_json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

yaml_emit_text() {
  local item
  if ((${#YAML_ISSUES[@]} == 0)); then
    return 0
  fi
  for item in "${YAML_ISSUES[@]}"; do
    printf '%s\n' "$item"
  done
}

yaml_emit_json() {
  local item first=1
  printf '{"files":%d,"issues":[' "$YAML_FILE_COUNT"
  if ((${#YAML_ISSUES[@]} > 0)); then
    for item in "${YAML_ISSUES[@]}"; do
      if ((first)); then
        first=0
      else
        printf ','
      fi
      printf '"%s"' "$(yaml_json_escape "$item")"
    done
  fi
  printf '],"count":%d}\n' "$YAML_ISSUE_COUNT"
}

yaml_emit_summary() {
  local files="$1" issues="$2"
  if (( issues == 0 )); then
    printf 'ok: %d file(s) checked\n' "$files"
  else
    printf '%d issue(s) in %d file(s)\n' "$issues" "$files"
  fi
}
