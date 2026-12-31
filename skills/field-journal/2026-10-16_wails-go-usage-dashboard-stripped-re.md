# 2026-10-16 Full logic recovery of a Go+Wails usage dashboard desktop app (stripped, no symbols)

## Scenario category
Binary analysis / Go stripped PE symbol recovery + logic recovery (Wails v2 desktop app)

## Target overview
**Pure static black-box** recovery of an own Windows desktop "AI coding assistant usage dashboard" (`{target_app}`, Go + Wails v2, single exe ~15MB):
without reading the same project's source, recover all function symbols from the binary alone, and reconstruct data collection (3 data source types), SQLite storage, cost calculation, reporting, and the frontend interface surface.

## Scope summary (sanitized)
- auth_basis: user-owned program, explicitly authorized for static analysis (read-only, sample not executed)
- network_profile: offline (pure local static analysis, no external connections throughout)
- asset_types: [pe_go_stripped, wails_v2_desktop, sqlite_schema]

## Roles
- lead_role: lead
- specialists: []

## Full execution chain

1. Baseline forensics: sha256 / PE structure / BuildInfo / full strings (41k entries) → confirm Go 1.24.4, `-trimpath -s -w`, Wails v2.11.0, CGO_ENABLED=1
2. Symbol recovery step one: GoReSym v1.7.1 → **`failed to locate pclntab`** (incompatible with the newer Go layout) → abandon it, go self-built
3. Manual pclntab parse: scan `.gopclntab` magic `0xFFFFFFF1` to locate pcHeader (file_off=10,155,296), read nfunc=15,684 / nfiles=1,062 / subtable offsets
4. functab location: pclntab+72 is zero-filled (expected failure); switch to "enumerate candidate offsets + entryoff/funcoff structural validation" brute-force location (file_off=12,921,688), fully export `va/entryoff/name`
5. Disassembly merging: capstone x86-64 per-function disassembly; look up `call rel32` targets in the functab table to get function names (with `+offset` inline annotations); three string resolution strategies: `[E]` exact LEA+length-immediate pairing, `[V]` descriptor (ptr,len), `[R]` printable-window fallback → 208 project functions, 2,418 lines of pseudocode
6. Logic reconstruction: group the 208 functions into 9 modules by call graph + strings (startup lifecycle/config/store/report/claude/cursor/pricing/netx/frontend interface); triangulate runtime behavior with "time constants + string constants + call chains" (e.g. 5h=18e12 ns blocks, 20s timeout, 1.5s retry)
7. Byte-level re-check of key chains: write `probe_func.py` single-function probes (header constants/error text/lengths all pinned), e.g. `User-Agent: token-meter/1.0` (len=15 confirmed by `mov [rax+8],0xf`)
8. Data model: extract 5 business table DDLs (entries/raw_lines/sessions/files/kv) + indexes from `CREATE TABLE` strings; confirm incremental scanning (files.offset position), idempotent upsert, WAL pragma
9. Delivery: mermaid architecture diagram + 30+ key function pseudocodes (VA/line-number traceable) + full report; case-review `--strict --verify-hashes` → **0 error / 0 warning PASS**

## Evidence chain summary (sanitized)
| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-001 | n/a | observed | command | `sha256sum <target>.exe` + BuildInfo extraction | F-001 |
| E-002 | n/a | validated | script | `python scripts/pclntab_parse.py <exe>` (magic scan) | F-002 |
| E-003 | n/a | validated | script | `python scripts/pclntab_find_ftab.py <exe>` (structural-validation brute-force location) | F-002 |

## Finding / Path summary
- top_finding: for a newer stripped Go PE where GoReSym fails, "magic scan + functab structural-validation brute-force location + capstone call-rel32 lookup" fully recovers function names; with exact string-length pairing (LEA+mov len), header constants/error text can be recovered to the byte
- path_type: solve
- path_one_liner: magic locates pclntab → brute-force locate functab → full disassembly + string merging → group by call graph → single-function probe byte-level verification → architecture diagram/pseudocode/report delivery

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| GoReSym `failed to locate pclntab` | Insufficient tool compatibility with the newer Go (1.24.x) layout | Self-built Python parser (magic 0xFFFFFFF1 scan + header field parse) | 1h |
| functab is not at pclntab+72 | That region is zero-filled; the post-header layout differs from assumptions | Enumerate candidate offsets + dual validation "entryoff monotonic + funcoff resolves a known function name" for brute-force location | 0.5h |
| Temporary script used flat `va-0x400000+0x1c00` mapping and got garbled strings | Only valid for .text; fails across sections (.rdata/.data) | Uniformly go through pefile section mapping (va_to_off) | 0.3h |
| `probe_func.py` truncated FetchLimits to 0x400 bytes | Assumed the jsonl has off/size fields (actually only va/entry_off/name) | Binary-search the next function entry by sorted VA; use the difference as the function size | 0.3h |
| Bash pipeline output containing CJK marked `[Binary output]` | Terminal encoding (GBK) issue | Always write to a file + read with the Read tool; never pipe directly | 0.2h |
| 9 evidence records mistakenly written into the same E-001.md | Did not follow the "one record per file + title matches filename" contract | Split into separate E-001..E-009 files (the review_case contract is emphasized in the template, still needs care) | 0.3h |
| String extraction heavily polluted with standard library noise | Go stores all constants centrally | Keep only `[E]`-class strings from "function-adjacent window + exact length match" for conclusions | 0.5h |

## Toolchain findings
- **GoReSym v1.7.1**: fails to locate pclntab on a Go 1.24.4 + `-trimpath -s -w` sample → this scenario needs manual parsing
- **capstone** (Python): stable x86-64 disassembly; `call rel32` → look up the target VA in the function table to name calls (including inline offsets)
- **pefile**: section mapping (VA→file offset) is a prerequisite for string/data parsing
- Self-built trio reusable: pclntab parse / functab brute-force location / function-level disassembly + string merging (see script patterns below)

## Key code/commands

```
# 1) pclntab location: scan magic 0xFFFFFFF1 (little-endian bytes F1 FF FF FF)
#    parse pcHeader: magic, pad, minLC, ptrSize, nfunc, nfiles, textStart, funcnameOff, cuOff, filetabOff, pctabOff, pclnOff
python scripts/pclntab_parse.py <target>.exe

# 2) functab brute-force location: read the {entryoff u32, funcoff u32} array at candidate offsets
#    validation: entryoff strictly increasing; funcoff points into the funcnameOff region and funcnameOff resolves a "runtime." prefix
python scripts/pclntab_find_ftab.py <target>.exe

# 3) Full disassembly + string merging ([E] exact LEA+len pairing / [V] descriptor / [R] raw window)
python scripts/disasm_funcs.py <target>.exe evidence/funcs_all.jsonl evidence/pseudocode_raw2.txt

# 4) Single-function byte-level probe (header constants / error text / immediate lengths)
python scripts/probe_func.py <target>.exe evidence/funcs_all.jsonl "<pkg>.<Func>" out.txt

# 5) Consistency re-check (evidence/workitems/timeline/report cross-linked)
python skills/case-review/scripts/review_case.py work/<case> --verify-hashes --strict
```

## Improvement suggestions for this package
- `seed-002_go-malware-stripped` could add a "manual pclntab/functab recovery after GoReSym fails" branch, including the functab structural-validation brute-force location idea
- In tool-index, GoReSym should note known version limits (1.7.1 fails `failed to locate pclntab` on some Go ≥1.24 samples)
- Could add reusable script entries: `pclntab_parse.py` / `pclntab_find_ftab.py` / `disasm_funcs.py` (proven in this case)
- The evidence contract "one file per record, title = filename" is very useful but easy to trip on (the template hints at it; consider putting a fix example directly in the case-review error message)

## Reusable patterns/script snippets
- **Stripped Go PE full symbol recovery in three steps**: magic scan → (if +72 fails) functab structural-validation brute-force location → call rel32 lookup naming
- **Byte-level string recovery**: Go string constants have a `MOV reg, len` immediate right after the LEA instruction → exact (pointer, length) pairing; an order of magnitude more trustworthy than raw window scanning
- **Runtime constant triangulation**: cross-check `time` constants (ns bignum) + string constants + call graph; behavior parameters (timeout/retry/block size) can be recovered with high confidence without dynamic execution
- **Windows credential chain recognition**: `Local State → os_crypt.encrypted_key → base64 → DPAPI → AES-GCM("v10")` is the generic fingerprint of Chromium-family apps; importing `CryptUnprotectData` is enough to predict it

## Evolution actions
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [x] Added pitfalls entries (the pitfall table in this file)
- [ ] No update needed

## Environment info
- OS: Windows 10.0.26300 (x64, Git Bash)
- Tool versions: GoReSym v1.7.1 (abandoned), capstone(pip), pefile, Python3
- Target platform/version: PE32+ x86-64, Go 1.24.4, Wails v2.11.0, strip+trimpath

## Sanitization requirements
Processed per anonymization.md: no real username paths, no token/credential values, no private domains; the target is referred to as `{target_app}`.

---
<!-- [evolution stats] Projects completed in this package: 22 | New patterns this time: 4 | Toolchain issues fixed this time: 0 -->
<!-- [community contribution] After finishing, ask the user whether to PR this to the main repo. Process in CONTRIBUTE-BACK.md -->
