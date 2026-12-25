---
name: ghidra-reverse
description: Use for free/open reverse engineering with Ghidra (headless or GUI), including decompile, cross-refs, and optional Ghidra MCP workflows when IDA is unavailable.
---

# Ghidra Reverse Engineering

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md`
2. `NOW`: confirm **Ghidra** is needed (no IDA / open-source preference / batch headless)
3. `NEXT`: read `../tool-index.md` for ghidra / ghidra-mcp paths
4. `NEXT`: tool missing → bootstrap `ghidra-mcp` (if the manifest supports it) or install Ghidra per manual steps
5. `ACT`: import sample → auto analysis → export decompilation of key functions

## When to Use

- Primary RE entry when there is no IDA license
- Batch headless analysis / decompilation in CI
- Ghidra script automation (Java/Python Jython/PyGhidra)
- ghidriff workflows with `binary-diff` / `patch-diff-exploit`

## Division of Labor with IDA

| Need | Prefer |
|------|------|
| Deep work with an existing IDA MCP | `ida-reverse/` |
| Open-source / batch / teaching | **this skill** |
| CLI-only quick reconnaissance | `radare2/` |

## Workflow

### 1. Project and Auto Analysis

```text
□ New Project → Import file → Analyze (default analyzers)
□ Record language/compiler identification results and base address
□ Mark entry points, export table, string xrefs
```

### 2. Key Functions

```text
□ Pivot from strings / imported APIs
□ Recover algorithms in the Decompile window
□ Rename functions/variables; write Plate comments
□ Hand off to Frida/GDB when dynamic work is needed (reverse-engineering dynamic chapter)
```

### 3. Headless (Batch)

```bash
# Example: analyzeHeadless path varies by install; MUST take it from tool-index
analyzeHeadless /path/to/project Proj -import sample.bin -postScript ExportDecomp.py
```

### 4. MCP (if configured)

```text
□ Confirm the ghidra MCP port (commonly 8765, defer to tool-index)
□ Pull decompilation / xrefs through MCP tools; never guess the port
```

## Toolchain

| Tool | Purpose | Bootstrap |
|------|------|------|
| Ghidra | Primary decompiler | Manual release / package manager |
| ghidra-mcp | AI bridge | bootstrap capability name `ghidra-mcp` |
| ghidriff | Patch diffing | See `patch-diff-exploit` |

## References

- `references/ghidra-cheatsheet.md`
- `../ida-reverse/` `../radare2/` `../binary-diff/`

## Routing Context

**Upstream**: MASTER R22  
**Downstream**: dynamic validation → Frida/GDB; exploitation → `pwn-chain`  
**Siblings**: `ida-reverse` (commercial deep work)

## Task Completion Self-Check

- [ ] Was work based on real Ghidra/tool-index paths?
- [ ] Are function addresses and renames annotated?
- [ ] Are there reproducible steps?
- [ ] Checklist / journal?