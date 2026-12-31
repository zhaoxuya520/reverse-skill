# 2026-09-29 Static triage of a symbol-stripped Go EXE + rustc native DLL

## Scenario category
Binary analysis (Go / Rust reverse, language-runtime identification + symbol/metadata recovery)

## Target overview
Pure static triage of a symbol-stripped Go application EXE and the rustc-compiled native licensing runtime DLL it ships:
recover the Go function-name table, identify the native DLL and its exports, export key decompilations, and do not touch the encrypted program semantics.

## Scope summary (sanitized)
- auth_basis: own_system (owner's own local samples)
- network_profile: offline
- asset_types: [pe-exe, pe-dll]

## Roles
- lead_role: lead
- specialists: []

## Full execution chain

1. Routing: `master-route.ps1 -Hint "... go rust binary ..."` → PRIMARY R33 (go-rust-reverse), secondary R22 (ghidra-reverse).
2. case-init (`offline-sample` preset) → `auth.status=granted`, `network_profile=offline`, `ready_for_act=true`; case-guard OK.
3. Sample hashing and type confirmation; the `rabin2` index path is stale (see pitfalls), so switch to a script that parses PE.
4. `go version -m <exe>` → toolchain/modules/deps/build flags/local replace paths (`-trimpath -tags=release` still present).
5. `go tool nm <exe>` → `no symbols`; `go tool buildid <exe>` → empty (confirms stripping).
6. String scan recovers the Go function names in `runtime.pclntab` (no GoReSym needed).
7. String scan of the native DLL → rustc commit hash + 9 C ABI exports.
8. Script parses the PE export table → exact RVA/VA; Ghidra 12.1.4 headless auto-analysis + export decompilation.

## Evidence chain summary (sanitized)

| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-002 | info | validated | command | `go version -m <exe>` | F-001 |
| E-003 | info | validated | command | `python3 scripts/extract_strings.py <exe> gofunc` | F-002 |
| E-006 | info | validated | command | `analyzeHeadless ... -postScript ExportDecomp.java` | F-002 |

## Finding / Path summary
- top_finding: the symbol-stripped Go EXE still fully exposes the vendor protection surface (at function-name granularity) through the retained `runtime.pclntab`,
  complementary to the native rustc DLL's clean C ABI exports; the licensing call path can be reconstructed without dynamic analysis.
- path_type: callflow
- path_one_liner: `go version -m` → pclntab function names → native DLL exports → Ghidra decompile the exported functions.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| `rabin2`/`r2` not found | The path in `tool-index.md` exists but the install `bin` only has `r2sdb`, and it is not on PATH | Use the `pe_exports.py` script to parse PE; do not guess paths | small |
| Ghidra postScript reports "class could not be found" | Actually a `javac` type error: `getExternalEntryPointIterator()` returns `AddressIterator`, not `SymbolIterator` | Read the real compile error at the top of the headless log; fix the type | small |
| Ghidra has no system java | `JAVA_HOME` not set | Point it at Ghidra's bundled JDK directory | small |

## Toolchain findings
- The Go toolchain itself (`go version -m` / `go tool nm` / `go tool buildid`) suffices for Go metadata and "is it stripped" determination; GoReSym is not required.
- GoReSym-class results (thousands of function names) can be reproduced by pclntab string scanning, suitable for environments without GoReSym.
- Ghidra 12.1.4 headless is stable on Windows; Java postScript is a reliable way to batch-decompile.
- The radare2 index may lag; always confirm the executable actually exists.

## Key code/commands

```
go version -m <exe>
go tool nm <exe>          # expect no symbols
go tool buildid <exe>     # expect empty
python extract_strings.py <exe> gofunc
python extract_strings.py <dll> rust
python pe_exports.py <dll>
$env:JAVA_HOME="<ghidra>\jdk-21..."; $env:KOTIK_GHIDRA_OUT="<out>"
analyzeHeadless.bat <projdir> Proj -import <dll> -scriptPath . -postScript ExportDecomp.java -deleteProject
```

## Improvement suggestions for this package
- `tool-index.md` refresh should verify executability, not merely record that a path exists.
- go-rust-reverse should add a "pclntab triage without GoReSym" subsection and scripts (contributed this time).
- The skill could hint at the Ghidra postScript type trap and how to locate it in logs.

## Reusable patterns/script snippets
- `scripts/extract_strings.py`: Go pclntab names / Rust string filtering, pure Python with no dependencies.
- `scripts/pe_exports.py`: dependency-free PE section table + export table parser (outputs exact RVA/VA).
- `references/ExportDecomp.java`: Ghidra headless decompilation of exported entry points + panic anchors.

## Evolution actions
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [x] Updated sub-skill docs (go-rust-reverse SKILL.md)
- [x] Added pitfalls entries (tool-index lag, Ghidra postScript type error)
- [ ] No update needed

## Environment info
- OS: Windows 10.0.26100
- Tool versions: Go 1.27.0 (target), Ghidra 12.1.4 + JDK 21, Python 3.13
- Target platform/version: windows/amd64 (Go app + rustc native DLL)

## Sanitization requirements
Sanitized: no real domains/IPs/tokens; the samples are owner-owned local files.
