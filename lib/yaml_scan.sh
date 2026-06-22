#!/usr/bin/env bash
# shellcheck shell=bash

YAML_ISSUES=()
YAML_FILE_COUNT=0
YAML_ISSUE_COUNT=0

yaml_issue() {
  YAML_ISSUES+=("$1:$2: $3")
  YAML_ISSUE_COUNT=$((YAML_ISSUE_COUNT + 1))
}

yaml_collect() {
  local root="$1"
  find "$root" -type f \( -name '*.yml' -o -name '*.yaml' \) \
    -not -path '*/.git/*' -print 2>/dev/null | LC_ALL=C sort
}

yaml_scan_file() {
  local file="$1"
  local line body bare indent key n=0 is_list k
  local -A seen=()

  if [[ ! -s $file ]]; then
    yaml_issue "$file" 0 "file is empty"
    return 0
  fi

  while IFS= read -r line || [[ -n $line ]]; do
    n=$((n + 1))

    if [[ $line == *$'\r' ]]; then
      yaml_issue "$file" "$n" "CRLF line ending"
      line="${line%$'\r'}"
    fi

    if [[ $line =~ [[:space:]]$ ]]; then
      yaml_issue "$file" "$n" "trailing whitespace"
    fi

    if [[ $line == *$'\t'* ]]; then
      yaml_issue "$file" "$n" "tab character in line"
      line="${line//$'\t'/  }"
    fi

    body="${line#"${line%%[![:space:]]*}"}"
    if [[ -z $body || $body == '#'* || $body == '---' || $body == '...' ]]; then
      continue
    fi

    indent=$(( ${#line} - ${#body} ))
    if (( indent % 2 != 0 )); then
      yaml_issue "$file" "$n" "indentation is not a multiple of two"
    fi

    bare="${body//\"/}"
    if (( (${#body} - ${#bare}) % 2 != 0 )); then
      yaml_issue "$file" "$n" "unbalanced double quote"
    fi

    is_list=0
    if [[ $body == '- '* || $body == '-' ]]; then
      is_list=1
      body="${body#-}"
      body="${body# }"
      if [[ -z $body ]]; then
        continue
      fi
    fi

    if ((${#seen[@]} > 0)); then
      for k in "${!seen[@]}"; do
        if (( ${k%%:*} > indent )); then
          unset "seen[$k]"
        fi
      done
    fi

    if [[ $body == *:* ]]; then
      key="${body%%:*}"
      key="${key%"${key##*[![:space:]]}"}"
      if [[ -z $key || $is_list -eq 1 ]]; then
        continue
      fi
      if [[ -n ${seen["$indent:$key"]+set} ]]; then
        yaml_issue "$file" "$n" "repeated key '$key' at indent $indent"
      else
        seen["$indent:$key"]=1
      fi
    elif (( is_list == 0 )); then
      yaml_issue "$file" "$n" "mapping line without ':'"
    fi
  done < "$file"

  return 0
}
