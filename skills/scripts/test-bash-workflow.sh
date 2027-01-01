#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT

echo "=== Testing Bash Workflow ==="

# Portable in-place rewrite: works with GNU sed and BSD sed (macOS).
# Avoids platform-specific `sed -i` / `sed -i ''` branching.
replace_in_file() {
    local expr="$1"
    local file="$2"
    local tmp
    tmp="$(mktemp "${file}.XXXXXX")"
    sed "$expr" "$file" > "$tmp"
    mv "$tmp" "$file"
}

# Test 1: case-init.sh creates proper structure
echo "[Test 1] case-init.sh basic execution"
bash "$SCRIPT_DIR/case-init.sh" \
  --hint "authorized web review" \
  --case-name "test-bash-01" \
  --package-root "$SCRATCH" \
  --auth-granted \
  --target-url "https://example.test/" \
  --network-profile "authorized_target_only" > /dev/null

if [ ! -f "$SCRATCH/work/test-bash-01/scope.md" ]; then
    echo "FAIL: scope.md not created"
    exit 1
fi

# Test 2: case-init.sh rejects unknown presets before writing artifacts
echo "[Test 2] case-init.sh rejects unknown preset"
invalid_preset_case="test-bash-invalid-preset"
if bash "$SCRIPT_DIR/case-init.sh" \
  --hint "invalid preset regression" \
  --case-name "$invalid_preset_case" \
  --project-root "$SCRATCH" \
  --preset "definitely-not-valid" > /dev/null 2>&1; then
    echo "FAIL: case-init accepted unknown preset"
    exit 1
fi

if [ -e "$SCRATCH/work/$invalid_preset_case" ]; then
    echo "FAIL: case-init wrote a partial case for unknown preset"
    exit 1
fi

# Test 3: case-guard.sh validates valid scope
echo "[Test 3] case-guard.sh accepts valid scope"
if ! bash "$SCRIPT_DIR/case-guard.sh" --case-root "$SCRATCH/work/test-bash-01" > /dev/null; then
    echo "FAIL: case-guard rejected valid scope"
    exit 1
fi

# Test 4: case-guard.sh rejects invalid network mode
echo "[Test 4] case-guard.sh rejects invalid network mode"
replace_in_file 's/mode: authorized_target_only/mode: invalid_mode/g' "$SCRATCH/work/test-bash-01/scope.md"
if bash "$SCRIPT_DIR/case-guard.sh" --case-root "$SCRATCH/work/test-bash-01" > /dev/null 2>&1; then
    echo "FAIL: case-guard accepted invalid network mode"
    exit 1
fi

# Test 5: case-guard.sh rejects ungranted auth
echo "[Test 5] case-guard.sh rejects ungranted auth"
replace_in_file 's/mode: invalid_mode/mode: authorized_target_only/g' "$SCRATCH/work/test-bash-01/scope.md"
replace_in_file 's/status: granted/status: pending/g' "$SCRATCH/work/test-bash-01/scope.md"
if bash "$SCRIPT_DIR/case-guard.sh" --case-root "$SCRATCH/work/test-bash-01" > /dev/null 2>&1; then
    echo "FAIL: case-guard accepted pending auth"
    exit 1
fi

# Test 6: reinitializing a case updates scope without erasing its work history.
echo "[Test 6] case-init.sh preserves existing progress"
case_root="$SCRATCH/work/test-bash-01"
printf '\n## Prior analysis\n- evidence_ids: [E-001]\n' >> "$case_root/timeline.md"
printf '\n| WI-002 | Retain completed analysis | cre | sample | binary | done | E-001 | |\n' >> "$case_root/workitems.md"
printf 'immutable evidence\n' > "$case_root/evidence/E-001.md"
cp "$case_root/timeline.md" "$SCRATCH/timeline-before.md"
cp "$case_root/workitems.md" "$SCRATCH/workitems-before.md"
bash "$SCRIPT_DIR/case-init.sh" --hint "authorized web review" \
  --case-name "test-bash-01" --project-root "$SCRATCH" \
  --auth-granted --target-url "https://changed.example.test/" \
  --network-profile "authorized_target_only" > /dev/null
if ! cmp -s "$case_root/workitems.md" "$SCRATCH/workitems-before.md"; then
    echo "FAIL: case-init replaced existing work items"
    exit 1
fi
old_bytes="$(wc -c < "$SCRATCH/timeline-before.md" | tr -d '[:space:]')"
head -c "$old_bytes" "$case_root/timeline.md" > "$SCRATCH/timeline-prefix.md"
if ! cmp -s "$SCRATCH/timeline-prefix.md" "$SCRATCH/timeline-before.md"; then
    echo "FAIL: case-init rewrote existing timeline bytes"
    exit 1
fi
if ! grep -Fq -- '- decision_delta: [scope_updated]' "$case_root/timeline.md"; then
    echo "FAIL: case-init did not append a scope update event"
    exit 1
fi
if ! grep -Fq 'https://changed.example.test/' "$case_root/scope.md" || \
   ! grep -Fxq 'immutable evidence' "$case_root/evidence/E-001.md"; then
    echo "FAIL: case-init did not update scope while retaining evidence"
    exit 1
fi

# Test 7: append-evidence.sh writes immutable Evidence with SHA-256 fixity
echo "[Test 7] append-evidence.sh contract"
ev_case="$SCRATCH/work/evidence-case"
mkdir -p "$ev_case/evidence"
printf 'sample bytes\n' > "$ev_case/evidence/sample.bin"
if command -v python3 > /dev/null 2>&1; then
    expected_sha="$(python3 -c 'import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],"rb").read()).hexdigest())' "$ev_case/evidence/sample.bin")"
else
    expected_sha="$(shasum -a 256 "$ev_case/evidence/sample.bin" | awk '{print $1}')"
fi
bash "$SCRIPT_DIR/append-evidence.sh" \
  --case-root "$ev_case" --id E-001 --title "Sample hash" \
  --repro-command "sha256sum evidence/sample.bin" \
  --artifact-path evidence/sample.bin --severity high --status observed > /dev/null
ev_file="$ev_case/evidence/E-001.md"
if [ ! -f "$ev_file" ]; then
    echo "FAIL: append-evidence.sh did not create E-001.md"
    exit 1
fi
if ! grep -Fq -- "- content_hash: sha256:${expected_sha}" "$ev_file"; then
    echo "FAIL: content_hash does not match artifact SHA-256"
    exit 1
fi
if ! grep -Fq -- "- artifact_path: evidence/sample.bin" "$ev_file"; then
    echo "FAIL: artifact_path missing from Evidence record"
    exit 1
fi
if ! grep -Fq -- "- E-001 | high | observed | Sample hash | E-001.md" "$ev_case/evidence/INDEX.md"; then
    echo "FAIL: INDEX.md row missing"
    exit 1
fi
if bash "$SCRIPT_DIR/append-evidence.sh" --case-root "$ev_case" --id E-001 --title "dup" --repro-command "echo dup" > /dev/null 2>&1; then
    echo "FAIL: duplicate Evidence ID accepted"
    exit 1
fi
if ! grep -Fq -- "- title: Sample hash" "$ev_file"; then
    echo "FAIL: duplicate append mutated existing Evidence"
    exit 1
fi
if bash "$SCRIPT_DIR/append-evidence.sh" --case-root "$ev_case" --id E-002 --title "bad" --repro-command "echo bad" --severity bogus > /dev/null 2>&1; then
    echo "FAIL: invalid severity accepted"
    exit 1
fi

echo "TOTAL=7 PASS=7 FAIL=0"
echo "=== All Bash Workflow Tests Passed ==="
