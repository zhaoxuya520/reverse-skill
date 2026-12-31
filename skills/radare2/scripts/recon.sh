#!/usr/bin/env bash
# recon.sh — radare2 quick recon (binary basics, sections, imports/exports, strings)
# Equivalent to the Windows-side recon.ps1
#
# Usage:
#   bash recon.sh <target_file> [--strings-limit 40] [--imports-limit 80] [--analyze]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KALI_BOOTSTRAP="$(cd "$SCRIPT_DIR/../../../kali/scripts" 2>/dev/null && pwd)/bootstrap-reverse.sh"

# ─── Arguments ───────────────────────────────────────────────────────────────────

TARGET=""
STRINGS_LIMIT=40
IMPORTS_LIMIT=80
RUN_ANALYSIS=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --strings-limit) STRINGS_LIMIT="$2"; shift 2 ;;
        --imports-limit) IMPORTS_LIMIT="$2"; shift 2 ;;
        --analyze) RUN_ANALYSIS=true; shift ;;
        -*) echo "Unknown option: $1"; exit 1 ;;
        *) TARGET="$1"; shift ;;
    esac
done

if [[ -z "$TARGET" ]]; then
    echo "Usage: $0 <target_file> [--strings-limit N] [--imports-limit N] [--analyze]"
    exit 1
fi

# `sed -n "1,Np"` (used below to avoid the SIGPIPE issue) does not reject an
# invalid N: N=0 still prints one line and a non-numeric N can produce garbage
# with exit 0. Validate before any tool runs.
if [[ ! "$IMPORTS_LIMIT" =~ ^[1-9][0-9]*$ || ! "$STRINGS_LIMIT" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERR: --imports-limit / --strings-limit 必须是正整数" >&2
    exit 1
fi

if [[ ! -f "$TARGET" ]]; then
    echo "ERR: file not found: $TARGET"
    exit 1
fi

# ─── Tool detection ──────────────────────────────────────────────────────────────

ensure_tool() {
    local name="$1"
    if command -v "$name" &>/dev/null; then
        return 0
    fi
    echo "INFO: $name not found; attempting install..."
    if [[ -x "$KALI_BOOTSTRAP" ]]; then
        bash "$KALI_BOOTSTRAP" r2 --skip-refresh 2>/dev/null || true
    fi
    if ! command -v "$name" &>/dev/null; then
        echo "ERR: $name unavailable. Install: apt install radare2"
        exit 1
    fi
}

ensure_tool "rabin2"
[[ "$RUN_ANALYSIS" == "true" ]] && ensure_tool "r2"

# ─── Absolute path ───────────────────────────────────────────────────────────────

TARGET="$(realpath "$TARGET")"
echo "Target file: $TARGET"

# ─── Recon ───────────────────────────────────────────────────────────────────────

echo ""
echo "=== Basic info ==="
rabin2 -I -- "$TARGET"

echo ""
echo "=== Sections ==="
rabin2 -S -- "$TARGET"

# `head` closes the pipe after N lines. With `set -o pipefail`, a large binary
# makes rabin2 die of SIGPIPE (exit 141) and aborts the whole recon before the
# exports/strings/analysis sections run. `sed` consumes the full stream but
# still limits output, and keeps genuine rabin2 failures visible.
echo ""
echo "=== Imports ==="
rabin2 -i -- "$TARGET" | sed -n "1,${IMPORTS_LIMIT}p"

echo ""
echo "=== Exports ==="
rabin2 -E -- "$TARGET"

echo ""
echo "=== Strings ==="
rabin2 -zz -- "$TARGET" | sed -n "1,${STRINGS_LIMIT}p"

if [[ "$RUN_ANALYSIS" == "true" ]]; then
    echo ""
    echo "=== Function and entry analysis ==="
    r2 -A -q -c 's entry0;afl;iz;ii;q' -- "$TARGET"
fi
