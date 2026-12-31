# 2026-09-20 iJiami hardening shell dyncryptor RC4 variant + zlib decryption chain recovery

## Scenario category

APK reverse (recovering a commercial hardening shell's custom decryption chain)

## Target overview

Offline static reverse of an owner-authorized Android APK in the bazi chart category ({target_package}, sha256 {sample_sha256}): determine whether the Java business layer is recoverable, recover the hardening shell's custom decryption pipeline, and collect the UI contract for the authorizer's native rebuild. Fully offline, single sample, never touching production.

## Scope summary (sanitized)

- auth_basis: owner-authorized sample + authorized rebuild context; offline static analysis only
- network_profile: offline
- asset_types: [Android APK (~89 MB), native .so (arm32/x64), DEX overlay encrypted region, encrypted blob, asset dataset]

## Roles

- lead_role: lead (case management, evidence registration, report closeout)
- specialists: [cre (static reverse), doc (closeout docs)]

## Full execution chain

1. case-init + scope (offline / anonymize / low), set three goals and red lines.
2. apktool baseline decode (E-001): Application=`s.h.e.l.l.S`, 124 activities, no business Java; libjgdtc / libijmDataEncryption{,_x64}.so → preliminary shell identification.
3. Pick up the iJiami metadata blob left over from the first round (E-002, 208 B marker prefix).
4. x64 loader r2 recon (E-003/E-004/E-007): stripped PIE, NX partial-RELRO, zlib/dlopen imports, no network imports; 6-byte indirect thunk `fcn.00002de0: jmp qword [0x3ff48]` → VMP indications (F-004 candidate).
5. Real-device UI capture (E-016): dumpLayout pins the launch Activity and root node contract.
6. arm32 chain (E-005/E-006/E-012): overlay magic xrefs locate the JNI chain fcn.00012e60 → KSA fcn.00012788 → PRGA fcn.00012834; identify a computed-jump opcode dispatch interpreter (VMP-style).
7. Manual overlay parse (E-008): after stub_end 0x3a70 a 21,499,724 B overlay with 3 records (r1 2,420,690 B @0x4020 entropy 7.999927; r2 19,037,852 B; r3 39,708 B), magic `71680001`, shared prefix `632337b8`.
8. **Full dyncryptor decryption (E-009/E-010/E-011)**: RC4-variant KSA (i=3, j=5, i+=2, j+=state[i]+1) + KEY {key_hex} + zlib to EOF; arm32 678,676 B → 1,260,533 B, x64 926,149 B → 2,257,585 B, independently verified on both architectures (F-003 validated/high).
9. Dead end 1: assets/bttets (698 files) initially judged to be an algorithm dataset; after full hash fingerprint screening, all confirmed to be 1-byte 0x20 placeholders (E-013) → conclusion that the Java layer is unrecoverable (F-002 / F-005).
10. Dead end 2: unidbg dynamic confirmation (E-017) captured 0 bytes and predated the source mtime → truthfully recorded as INCOMPLETE (F-007 candidate/low); the static conclusion stands on its own.
11. Closeout: 17 evidence items immutably registered (append-evidence.ps1), 7 findings + 2 paths, timeline of 10 entries, a 5-section English report, and this journal.

## Evidence chain summary (sanitized)

| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|---|---|---|---|---|---|
| E-009 | info | observed | command | Self-written unpack script runs RC4-variant decryption + zlib to EOF on the blob; output sha256 recorded as evidence | F-003 |
| E-011 | info | observed | command | After r2 `-A`, `pdf @ KSA function` extracts the stepping (i+=2 / j+=state[i]+1 / initial 3,5) | F-003 |
| E-013 | info | observed | command | Full sha256/crc32 histogram screening identifies the placeholder dataset (698 × same hash → 0x20 placeholder) | F-005 |

> Contract alignment: all 17 evidence items were immutably registered via `append-evidence.ps1` (severity=info / status=observed / source_type=command; substantive severity is carried by findings); this table lists only the 3 most critical items in the decryption chain; see the case's `evidence/INDEX.md` for the full set.

## Finding / Path summary

- top_finding: F-003 — the dyncryptor pipeline (RC4-variant KSA/PRGA + zlib) fully recovered, validated / high
- path_type: solve
- path_one_liner: manual overlay parse locates the encrypted blob → statically read the KSA-variant stepping and KEY → self-written script reproduces the dual-architecture decryption offline (P-002)

## Pitfall log

| Problem | Cause | Fix | Time spent |
|---|---|---|---|
| bttets misjudged as a bazi algorithm dataset | All 698 files are same-size 1-byte 0x20 placeholders; single-file spot checks are unreliable | Full sha256/crc32 histogram + payload_hex full-set comparison; placeholders confirmed | ~0.5h |
| unidbg captured 0 bytes | Capture timestamp predates the harness source mtime; the run aborted without producing observable output | Truthfully record INCOMPLETE (F-007); do not block the static conclusion. Lesson: validate capture files for non-empty + mtime before trusting them | ~1h |
| apktool stops before the iJiami overlay and cannot continue | The custom overlay layout is not a standard zip/dex structure | Self-written parse script splits manually by magic + record header (offset/size) | ~1h |

## Toolchain findings

- radare2 6.2.2 is stable on an 89 MB APK + 21 MB overlay; `recon.ps1` batch output can go straight into evidence.
- apktool does not parse the iJiami overlay: baseline decode (manifest/res) is still valid, but the encrypted region must be handled manually.
- `append-evidence.ps1` immutable registration + `review_case.py` contract validation make the evidence chain machine-auditable; worth keeping.
- unidbg's default filesystem parsing of the iJiami shell easily fails silently — no output ≠ success.

## Key code/commands

(Recognition signature illustration, not runnable; authoritative implementation in case evidence E-008..E-011 and the report)

```python
# iJiami dyncryptor RC4-variant recognition signature (arm32 KSA fcn.00012788, x64 isomorphic)
i, j = 3, 5                          # non-standard initial values (textbook RC4 is 0, 0)
while i < 256:
    j = (j + state[i] + 1) & 0xFF    # non-standard stepping (textbook RC4 is j + state[i])
    i += 2                           # non-standard step
    state[i], state[j] = state[j], state[i]
# KEY is 10 bytes hardcoded {key_hex}
# the keystream is then zlib-inflated to EOF
# Dual-architecture verification: arm32 blob@0x44514 678,676 B → 1,260,533 B; x64 blob@0x343b0 926,149 B → 2,257,585 B
```

## Improvement suggestions for this package

1. `append-evidence.ps1` should validate the repro_command's evidence-relative path prefix (in this case the repro of E-003..E-006 lacked the `evidence\` prefix, and once registered it is immutable and cannot be corrected).
2. Dynamic-type tools such as unidbg should get a "capture validity must-check" item in pitfalls: output non-empty + capture mtime later than source mtime.
3. The workitems coverage statement should use neutral wording (e.g. "Report via docs-generator" → "Report authored per closeout contract") to avoid checkboxes contradicting the facts.

## Reusable patterns/script snippets

1. **Hardening shell overlay manual parse pattern**: when apktool stops at the encrypted region, read the offset at the end of the DEX stub (stub_end) → scan for magic → split by record header (offset/size) → confirm encryption via entropy. In this case stub_end=0x3a70, magic=0x71680001.
2. **RC4-variant recognition signal**: i+=2, j+=state[i]+1, initial values i=3/j=5 in KSA/PRGA mean a variant — rewrite per the actual instructions; do not apply the textbook implementation.
3. **Placeholder dataset hash-fingerprint screening**: for huge numbers of small files, first build a full sha256 histogram; same hash × N means placeholder, saving per-file manual analysis.

## Evolution actions

- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [ ] Added pitfalls entries
- [x] No update needed

## Environment info

- OS: Windows + PowerShell 5.1
- Tool versions: radare2 6.2.2 (commit ad27058…), apktool, Python 3 (self-written parse/unpack scripts), unidbg (tentative use)
- Target platform/version: Android APK; iJiami commercial hardening shell; UI capture on a real Android device (API 26)

## Sanitization requirements

This file has been sanitized per [`anonymization.md`](anonymization.md):

- Placeholders: {target_package} / {sample_sha256} / {key_hex}
- Excluded: device model/serial, real package name/bundleName, full KEY, plaintext blob sha256 values, any real user data
- Retained: tool names + versions, function names/offsets, magic/structural characteristics, pattern-level conclusions (public technical information)

## Index sync

- [x] New entry under "by scenario category → APK / Android reverse"
- [x] New "Android hardening shell custom decryption chain" subsection under "high-frequency success patterns"
- [x] New "iJiami hardened APK" subsection under "entity inverted index"
- [x] Updated "cumulative stats" (real projects 22 / total entries 39 / last updated 2026-09-20)

---

<!-- [evolution stats] Projects completed in this package: 22 | New patterns this time: 1 | Toolchain issues fixed this time: 0 -->
