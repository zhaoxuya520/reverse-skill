#!/usr/bin/env bash
# Append one Evidence item under work/<case>/evidence/ (ops Evidence contract).
# Bash parity of skills/scripts/append-evidence.ps1 for Linux / macOS / Kali.
#
# Usage:
#   bash skills/scripts/append-evidence.sh --case-root work/my-case \
#     --id E-001 --title "Open clock API" --repro-command 'curl -sI https://example/' \
#     --severity info --status observed
#
# Record SHA-256 fixity for a case-local file:
#   bash skills/scripts/append-evidence.sh --case-root work/my-case \
#     --id E-002 --title "Sample hash" --repro-command 'sha256sum evidence/sample.bin' \
#     --artifact-path evidence/sample.bin
#
# Special characters / spaces / quotes in excerpts (recommended for any host):
#   bash skills/scripts/append-evidence.sh ... --raw-excerpt-file excerpt.txt
set -euo pipefail

CASE_ROOT=""
ID=""
TITLE=""
REPRO_COMMAND=""
REPRO_COMMAND_FILE=""
SEVERITY="info"
STATUS="observed"
SOURCE_TYPE="command"
RAW_EXCERPT=""
RAW_EXCERPT_FILE=""
LOCATION=""
NOTES=""
NOTES_FILE=""
ARTIFACT_PATH=""

usage() {
  sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
}

die() {
  echo "ERROR: $*" >&2
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -CaseRoot|--case-root) CASE_ROOT="${2:-}"; shift 2 ;;
    -Id|--id) ID="${2:-}"; shift 2 ;;
    -Title|--title) TITLE="${2:-}"; shift 2 ;;
    -ReproCommand|--repro-command) REPRO_COMMAND="${2:-}"; shift 2 ;;
    -ReproCommandFile|--repro-command-file) REPRO_COMMAND_FILE="${2:-}"; shift 2 ;;
    -Severity|--severity) SEVERITY="${2:-}"; shift 2 ;;
    -Status|--status) STATUS="${2:-}"; shift 2 ;;
    -SourceType|--source-type) SOURCE_TYPE="${2:-}"; shift 2 ;;
    -RawExcerpt|--raw-excerpt) RAW_EXCERPT="${2:-}"; shift 2 ;;
    -RawExcerptFile|--raw-excerpt-file) RAW_EXCERPT_FILE="${2:-}"; shift 2 ;;
    -Location|--location) LOCATION="${2:-}"; shift 2 ;;
    -Notes|--notes) NOTES="${2:-}"; shift 2 ;;
    -NotesFile|--notes-file) NOTES_FILE="${2:-}"; shift 2 ;;
    -ArtifactPath|--artifact-path) ARTIFACT_PATH="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: \"$1\"" >&2; exit 2 ;;
  esac
done

[[ -n "$CASE_ROOT" ]] || die "CaseRoot is required"
[[ -n "$ID" ]] || die "Id is required"
[[ -n "$TITLE" ]] || die "Title is required"
[[ -d "$CASE_ROOT" ]] || die "CaseRoot does not exist: $CASE_ROOT"

# ConvertTo-SingleLine parity: control chars -> space, collapse whitespace, trim.
single_line() {
  printf '%s' "$1" | tr '\000-\037' ' ' | tr -s '[:space:]' ' ' | sed -E 's/^ +//; s/ +$//'
}

# ConvertTo-YamlBlock parity: empty -> "    n/a"; strip control chars except tab/LF/CR;
# prefix every line with four spaces.
yaml_block() {
  local text="$1"
  if [[ -z "$text" ]]; then
    printf '    n/a\n'
    return
  fi
  local clean line
  clean="$(printf '%s' "$text" | tr -d '\000-\010\013\014\016-\037')"
  while IFS= read -r line || [[ -n "$line" ]]; do
    printf '    %s\n' "$line"
  done <<< "$clean"
}

read_optional_file() {
  local path="$1"
  if [[ -z "$path" ]]; then
    return 0
  fi
  [[ -f "$path" ]] || die "File not found: $path"
  cat "$path"
}

# File overrides beat inline strings (same precedence as append-evidence.ps1).
if [[ -n "$REPRO_COMMAND_FILE" ]]; then
  REPRO_COMMAND="$(read_optional_file "$REPRO_COMMAND_FILE")"
fi
if [[ -n "$RAW_EXCERPT_FILE" ]]; then
  RAW_EXCERPT="$(read_optional_file "$RAW_EXCERPT_FILE")"
fi
if [[ -n "$NOTES_FILE" ]]; then
  NOTES="$(read_optional_file "$NOTES_FILE")"
fi

content_hash="n/a"
artifact_ref="n/a"
if [[ -n "$ARTIFACT_PATH" ]]; then
  case_root_abs="$(cd "$CASE_ROOT" && pwd -P)"
  artifact_candidate="$ARTIFACT_PATH"
  if [[ "$ARTIFACT_PATH" != /* ]]; then
    if [[ -f "$CASE_ROOT/$ARTIFACT_PATH" ]]; then
      artifact_candidate="$CASE_ROOT/$ARTIFACT_PATH"
    fi
  fi
  [[ -f "$artifact_candidate" ]] || die "ArtifactPath must point to a file inside CaseRoot: $ARTIFACT_PATH"
  artifact_dir_abs="$(cd "$(dirname "$artifact_candidate")" && pwd -P)"
  artifact_abs="${artifact_dir_abs}/$(basename "$artifact_candidate")"
  case "$artifact_abs" in
    "$case_root_abs"/*) ;;
    *) die "ArtifactPath must point inside CaseRoot: $ARTIFACT_PATH" ;;
  esac
  artifact_ref="${artifact_abs#"$case_root_abs"/}"
  if command -v sha256sum >/dev/null 2>&1; then
    hash_hex="$(sha256sum "$artifact_abs" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    hash_hex="$(shasum -a 256 "$artifact_abs" | awk '{print $1}')"
  elif command -v openssl >/dev/null 2>&1; then
    hash_hex="$(openssl dgst -sha256 "$artifact_abs" | awk '{print $NF}')"
  elif command -v python3 >/dev/null 2>&1; then
    hash_hex="$(python3 -c 'import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],"rb").read()).hexdigest())' "$artifact_abs")"
  else
    die "No SHA-256 tool available (need sha256sum, shasum, openssl, or python3)"
  fi
  content_hash="sha256:$(printf '%s' "$hash_hex" | tr '[:upper:]' '[:lower:]')"
fi

ev_dir="$CASE_ROOT/evidence"
mkdir -p "$ev_dir"

id_safe="$(printf '%s' "$ID" | sed -E 's/[^A-Za-z0-9_-]+/-/g; s/^-+//; s/-+$//')"
if [[ "$id_safe" != E-* ]]; then
  id_safe="E-${id_safe}"
fi
file_name="${id_safe}.md"
path="$ev_dir/$file_name"

observed="$(date -Iseconds 2>/dev/null || date +%Y-%m-%dT%H:%M:%S%z)"
title_line="$(single_line "$TITLE")"
sev="$(single_line "$SEVERITY" | tr '[:upper:]' '[:lower:]')"
case "$sev" in
  critical|high|medium|low|info|n/a|n/a_re) ;;
  *) die "Invalid -Severity '$SEVERITY' (allowed: critical, high, medium, low, info, n/a, n/a_re)" ;;
esac
st="$(single_line "$STATUS" | tr '[:upper:]' '[:lower:]')"
case "$st" in
  observed|candidate|validated|false_positive|accepted_risk) ;;
  *) die "Invalid -Status '$STATUS' (allowed: observed, candidate, validated, false_positive, accepted_risk)" ;;
esac
src="$(single_line "$SOURCE_TYPE")"
loc="$(single_line "${LOCATION:-n/a}")"
[[ -n "$loc" ]] || loc="n/a"
if [[ -z "$(single_line "$REPRO_COMMAND")" ]]; then
  die "-ReproCommand (or -ReproCommandFile) is required and must be non-empty"
fi
repro_block="$(yaml_block "$REPRO_COMMAND")"
excerpt_block="$(yaml_block "${RAW_EXCERPT:-n/a}")"
notes_block="$(yaml_block "${NOTES:-n/a}")"

body="### ${id_safe}
- title: ${title_line}
- observed_at: ${observed}
- source_type: ${src}
- source_ref: append-evidence.sh
- content_hash: ${content_hash}
- artifact_path: ${artifact_ref}
- severity: ${sev}
- status: ${st}
- location: ${loc}
- repro_command: |
${repro_block}
- raw_excerpt: |
${excerpt_block}
- linked_workitem: n/a
- supersedes: none
- notes: |
${notes_block}
"

# Evidence records are immutable: create exclusively, never overwrite.
if ! (set -C; printf '%s' "$body" > "$path") 2>/dev/null; then
  if [[ -e "$path" ]]; then
    die "Evidence record already exists and is immutable: ${file_name}. Use a new -Id."
  fi
  die "Cannot write Evidence record: ${path}"
fi

index="$ev_dir/INDEX.md"
line="- ${id_safe} | ${sev} | ${st} | ${title_line} | ${file_name}"
if [[ ! -f "$index" ]]; then
  printf '# Evidence index\n\n| id | severity | status | title | file |\n|----|----------|--------|-------|------|\n\n' > "$index"
fi
printf '%s\n' "$line" >> "$index"

echo "EVIDENCE -> ${path}"
echo "ID: ${id_safe} | ${sev} | ${st}"
exit 0
