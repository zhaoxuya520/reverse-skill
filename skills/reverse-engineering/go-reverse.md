# Go Binary Reverse Engineering Guide

> Go-compiled binaries present unique challenges: static linking makes them huge, function counts run into the tens of thousands, the string format is special, and recovery after symbol stripping is hard.
> This document covers the toolchain, recovery techniques, and hands-on workflow.

---

## Identifying Go Binaries

Quickly determine whether a binary is Go-compiled:

```bash
# String signatures
strings binary | grep -E "runtime\.|go\.buildid|GOROOT"

# rabin2 recon
rabin2 -z binary | grep -i "runtime"

# Abnormally large file size (statically linked runtime)
# Typical Hello World: C ~20KB, Go ~2MB
```

Common signatures:
- Many functions with the `runtime.` prefix
- A `go.buildid` section
- `GOROOT`, `GOPATH` path strings
- Function counts of 5000-50000+ (including the whole runtime and standard library)

---

## Core Toolchain

### Symbol Recovery

| Tool | Purpose | Link |
|------|------|------|
| **GoReSym** | By Mandiant; parses Go symbol information (pclntab/moduledata) | https://github.com/mandiant/GoReSym |
| **GoResolver** | By Volexity; auto-deobfuscates Garble binaries via CFG similarity | https://github.com/volexity/GoResolver |
| **redress** | Analyzes stripped Go binaries; recovers types/interfaces/package structure | https://github.com/goretk/redress |
| **GoStringUngarbler** | By Google; specifically recovers Garble-obfuscated strings | https://github.com/mandiant/GoStringUngarbler |

### IDA Plugins

| Tool | Purpose | Link |
|------|------|------|
| **go_parser** | IDA plugin; parses moduledata/pclntab/type information | https://github.com/0xjiayu/go_parser |
| **IDAGolangHelper** | IDA script collection; parses Go type information | https://github.com/sibears/IDAGolangHelper |
| **AlphaGolang** | SentinelLabs' IDAPython script collection | https://github.com/SentineLabs/AlphaGolang |
| **Native IDA 9.2+ support** | Hex-Rays' official Go decompilation improvements | https://hex-rays.com/blog/stop-guessing-and-start-going |

### Ghidra Plugins

| Tool | Purpose | Link |
|------|------|------|
| **Ghidra + GoReSym output** | Export symbols with GoReSym, then import into Ghidra | Used together |
| **golang_loader_assist** | Ghidra Go loading helper | Community script |

### Standalone Analysis Tools

| Tool | Purpose | Link |
|------|------|------|
| **gore** | Go reverse engineering library (underlying redress) | https://github.com/goretk/gore |
| **garble** | Go obfuscation tool (know it to counter it) | https://github.com/burrowers/garble |

---

## Key Go Binary Structures

### pclntab (PC Line Table)

The most important structure in a Go binary; contains:
- All function names and address mappings
- Source file paths
- Line number information
- Stack frame sizes

Even after symbols are stripped, pclntab usually remains (the Go runtime depends on it).

```text
Locating:
1. Search for magic bytes: 0xFFFFFFF0 (Go 1.16+) or 0xFFFFFFFB (Go 1.18+)
2. Locate automatically with GoReSym
3. Parse automatically with the go_parser IDA plugin
```

### moduledata

Contains:
- pclntab pointer
- Type information tables
- itab (interface tables)
- Global variable information

### String Format

Go strings are not C-style null-terminated; they are a `(pointer, length)` structure:

```text
C string:  "hello\0"
Go string: struct { ptr *byte; len int } → ptr points to "hello" (no \0)
```

As a result, IDA/Ghidra's default string detection misses many Go strings.

**Solutions**:
- Use `go_parser` to recognize Go strings automatically
- Export the string list with GoReSym
- Manually: find `runtime.stringtable` or locate via cross-references

---

## Hands-On Workflow

### Scenario 1: Unstripped Go binary

```text
1. GoReSym -t -d -p binary > symbols.json
   → export all function names, types, source file paths
2. Load into IDA/Ghidra
3. Import GoReSym's symbol information
4. Filter out runtime.* and standard library functions, focus on user code
5. Start analysis from main.main
```

### Scenario 2: Stripped Go binary

```text
1. GoReSym -t -d -p binary > symbols.json
   → even when stripped, pclntab usually remains
2. If GoReSym fails → use redress
   redress -src binary    # recover source file paths
   redress -pkg binary    # recover package structure
   redress -type binary   # recover type information
3. Load into IDA + the go_parser plugin
4. Run go_parser to recover automatically
5. Start from the recovered main.main
```

### Scenario 3: Garble-obfuscated Go binary

```text
Garble will:
- Randomize function names (main.main → main.a3f2b1c)
- Encrypt strings
- Remove file path information
- Obfuscate package names

Countermeasures:
1. GoResolver (CFG signature matching)
   → recover standard library function names via control-flow graph similarity
2. GoStringUngarbler (string decryption)
   → automatically recognize Garble's string encryption pattern and decrypt
3. Dynamic analysis (Frida/dlv)
   → hook runtime functions and observe actual behavior
4. Comparative analysis
   → compile a Hello World with the same Go version and binary-diff the runtime portion
```

### Scenario 4: CGo mixed compilation

```text
1. Identify the CGo boundary (_cgo_* functions)
2. Recover the Go portion with go_parser
3. Analyze the C portion with regular IDA
4. Watch bridge functions such as _cgo_topofstack and crosscall2
```

---

## Common Commands Quick Reference

```bash
# GoReSym: export symbols
GoReSym -t -d -p binary > symbols.json
GoReSym -t -d -p binary -o ida_script.py  # generate an IDA script

# redress: analyze a stripped binary
redress -src binary          # source file paths
redress -pkg binary          # package structure
redress -type binary         # type information
redress -interface binary    # interface information
redress -filepath binary     # full file path

# GoResolver: deobfuscate Garble
GoResolver -binary binary -output resolved.json

# GoStringUngarbler: decrypt Garble strings
GoStringUngarbler -i binary -o deobfuscated_binary

# Quickly determine the Go version
strings binary | grep "go1\."
GoReSym -p binary | grep "Version"
```

---

## Go Analysis Flow in IDA

```text
1. Load the binary (choose the correct architecture)
2. Wait for auto-analysis to finish
3. Run the go_parser plugin:
   - File → Script File → go_parser.py
   - Or Edit → Plugins → Go Parser
4. The plugin will automatically:
   - Parse pclntab
   - Recover function names
   - Mark Go strings
   - Parse type information
5. Filter the view:
   - Hide runtime.* functions
   - Focus on main.* and third-party packages
6. Start reversing from main.main
```

---

## Common Pitfalls

| Pitfall | Description | Solution |
|------|------|------|
| Too many functions to review | Go static linking produces 5000-50000 functions | Filter by package name; look only at main.* and business packages |
| Incomplete string detection | Go strings are not null-terminated | Recover with go_parser or GoReSym |
| Hard-to-read decompilation | Go's defer/goroutine/interface complicate pseudocode | IDA 9.2+ has improvements; or use dynamic analysis as an aid |
| Garble obfuscation | Function names/strings all randomized | GoResolver + GoStringUngarbler |
| Version differences | pclntab format differs across Go versions | GoReSym supports Go 1.2-1.23+ |
| CGo boundary | Go and C code mixed | Identify _cgo_* functions as the dividing line |

---

## Working with Other Skills

| Need | Use |
|------|--------|
| Deep IDA analysis of a Go binary | `ida-reverse/` + go_parser plugin |
| Ghidra analysis (free) | Ghidra + GoReSym symbol import |
| Quick recon | `radare2/` — `rabin2 -z` for strings |
| Dynamic hooking | Frida (hook runtime functions) or dlv (native Go debugger) |
| Cross-version comparison | `binary-diff/` — migrate symbols from an old version to a new one |
| Garble deobfuscation | GoResolver + GoStringUngarbler |
