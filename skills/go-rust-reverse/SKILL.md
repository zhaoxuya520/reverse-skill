---
name: go-rust-reverse
description: Use for reverse engineering stripped Go and Rust binaries including runtime recognition, pclntab/moduel data recovery, panic strings, and idiomatic decompilation recovery.
---

# Go / Rust Binary Reverse Engineering

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md`
2. `NOW`: confirm the sample is a Go/Rust build artifact (`file`/strings/runtime features)
3. `NEXT`: check whether GoReSym / relevant plugins are available
4. `ACT`: runtime identification → symbol/metadata recovery → business logic

## When to Use

- Stripped Go malware/tools
- Rust release binaries, panic-string-driven analysis
- Language-specific methods that complement generic ida/ghidra

## Workflow

### Go

```text
□ Identify go.buildid, residual runtime symbols, pclntab
□ GoReSym / redress / IDA Go plugins to recover function names
□ Watch how interface, slice, string structures appear in decompilation
□ Network/crypto library paths: crypto/* net/http
```

### Rust

```text
□ panic strings, rust_begin_unwind, crate path hints
□ Code bloat from generic instantiation; locate string xrefs first
□ Async/tokio state machines need cross-reference correlation
```

### Dynamic

```text
□ Frida still works; mind Go stacks and scheduling
□ Prefer log and configuration strings to drive breakpoints
```

## Toolchain

| Tool | Purpose |
|------|------|
| GoReSym | Go metadata |
| IDA/Ghidra + Go/Rust plugins | Decompilation |
| radare2 | Fast string triage |
| strings / rabin2 | Triage |
| `go version -m` / `go tool buildid` / `go tool nm` | Go built-in metadata (no GoReSym needed) |
| `scripts/extract_strings.py` / `scripts/pe_exports.py` | Go pclntab names, Rust strings, PE export table (pure Python, no dependencies) |
| `references/ExportDecomp.java` | Ghidra headless postScript: export decompilation of exported functions |

## pclntab Recovery Without GoReSym (verified)

Even with `-ldflags=-s -w -buildid=` and `go tool nm` reporting `no symbols`,
a Go binary still keeps every function name in `runtime.pclntab`. Minimal flow:

```text
□ go version -m <exe>              # toolchain, modules, dependencies, build flags, local replace paths
□ go tool nm <exe>                 # expect no symbols (confirm stripping)
□ go tool buildid <exe>            # empty = cleared
□ python scripts/extract_strings.py <exe> gofunc   # recover main.* / vendor package function names
□ python scripts/pe_exports.py <dll>               # exact export RVA/VA of a native companion DLL
□ Ghidra headless (see references/ExportDecomp.java) to decompile native exports
```

**Note**: recovering function names is metadata restoration, not bypassing protection; the conclusion must state that boundary explicitly.
Paths in `tool-index.md` may be stale; confirm the executable really exists before running (a case was seen where
`rabin2` was indexed but only `r2sdb` remained in the install directory).

## References

- `references/go-rust-notes.md`
- `references/ExportDecomp.java` (Ghidra headless export decompilation)
- `scripts/extract_strings.py` `scripts/pe_exports.py`
- `../reverse-engineering/go-reverse.md` `../ida-reverse/` `../ghidra-reverse/`
- seed: `field-journal/seed-002_go-malware-stripped.md`
- journal: `field-journal/2026-09-29_stripped-go-pclntab-rust-dll-triage.md`

## Routing Context

**Upstream**: MASTER R33  
**Downstream**: malware sample flow `malware-analysis`; generic RE `reverse-engineering`

## Task Completion Self-Check

- [ ] Were key function names or equivalent mappings recovered?
- [ ] Is the language runtime evidence annotated?
- [ ] Checklist?