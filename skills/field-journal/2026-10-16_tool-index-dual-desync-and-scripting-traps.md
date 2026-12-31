---
name: tool-index-dual-desync-and-scripting-traps
description: The tool index's .md/.json pair must be kept in sync; PowerShell 5.1 rolls back the whole try when assigning to a nonexistent property; a trio of newline traps
metadata:
  type: project
---

# Tool index's two copies out of sync + four scripting-maintenance pitfalls

**Date**: 2026-10-16
**Scenario category**: Other (toolchain maintenance / index consistency)
**Target**: the local reverse-skill package's tool index

## Background

When registering "local tools not on PATH" (installed in a separate venv or dedicated directory) into the tool index,
an idempotent script was written that only modified the human-readable `.md`. A later check found: **the machine-readable `.json` was not synced**.

## Defect 1: `.md` and `.json` dual index out of sync (misleads JSON-reading clients)

| Tool | `tool-index.md` | `tool-index.json` |
|---|---|---|
| Local JDK | `yes` | `available: false` |
| Dynamic analysis tool in a separate venv | `yes` | `available: false` |

**Why it is dangerous**: some Agents read the **machine-readable** copy first ⇒ conclude "the tool is not installed" ⇒ a properly installed capability gets skipped.
**Fix**: the script that edits the index must **update both copies**, and end with a consistency check (compare each tool's `yes/no`
in the md against `available` in the json).

## Defect 2: PowerShell 5.1 assigning to a **nonexistent property** of a PSCustomObject → the whole try rolls back

For an object produced by `ConvertFrom-Json`, assigning a nonexistent property makes PS 5.1 **throw directly**
(`property cannot be found on this object…`), and inside a `try` ⇒ **the whole sync rolls back**.

**Highly misleading behavior**: in the same batch, A and B synced fine while C failed. The reason: **C is in both the `tools` and
`capabilities` arrays**, and `capabilities` uses different field names (`tool_available` / `ready`,
not `available`) ⇒ the assignment blew up.

**Fix**: probe for property existence before assigning (PS 5.1-safe form):

```powershell
foreach ($c in $o.capabilities) {
  if ($c.name -ne $Name) { continue }
  if ($c.PSObject.Properties['tool_available']) { $c.tool_available = $true }
  if ($c.PSObject.Properties['ready'])          { $c.ready = $true }
}
```

## Defect 3: a trio of newline traps (the same patch kept getting broken)

| # | Scenario | Symptom | Fix |
|---|------|------|------|
| 1 | Reading and rewriting a file with Python **text mode** | `git diff` becomes a **58 KB** giant patch (the whole file counts as changed) | **Binary read/write** (`open(p,'rb')` / `open(p,'wb')`), no newline conversion |
| 2 | Source files created with a file-writing tool are **CRLF**, while the project is all LF | Inconsistent with the rest of the project | Validate after writing and convert to LF |
| 3 | Global `core.autocrlf=true`; `git apply` converts the target file to CRLF | The whole file's newlines get changed after applying the patch | `git -c core.autocrlf=false apply <patch>`, or just **edit by hand** |

**Criterion**: if `git diff --stat` reports a line count wildly different from your actual change size (e.g. changed 5 lines but reports 550)
⇒ suspect newlines / BOM immediately, not the diff tool.

## Defect 4: the semantics trap of `find -size -1k` (false-positive statistics)

Counting "files smaller than 1KB" with `find ... -size -1k` returns **only 0-byte files** — because
`-size` counts in **blocks** and **rounds up**; a 146 B file counts as 1 block and does not satisfy `< 1`.

**Fix**: use byte units, `-size -1024c`.
(In this case that error led me to a wrong conclusion that "docs are generally thin", when actually it was "generally substantive, a few modules thin".)

## Reusable patterns

**Any index/manifest artifact with multiple formats must have a "consistency check" step** —
and the check must compare **item by item**, not merely "both files exist".

**Scripts that modify files should read and write in binary**, treating newlines as **data that must be explicitly preserved**, not a runtime detail.

## Improvement suggestions for this package

- If `tool-index` is to be read by both humans and machines, suggest **keeping only one copy as the single source of truth** (e.g. json),
  and generating the other with a script — dual writes inevitably drift.
- Suggest `refresh-tool-index` support an "extra search paths" parameter (e.g. `%USERPROFILE%\Tools\**`),
  so tools installed in dedicated directories / venvs do not need manual bridging.

## Evolution actions

- [x] Updated tool-index (both copies now consistent)
- [x] Added pitfalls entries
- [ ] Updated the routing matrix
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: Windows 10.0.22631
- Tool versions: PowerShell 5.1 / Node 26 / Git 2.45
- Target platform/version: local tool index (md + json pair)

---

<!-- [evolution stats] New patterns this time: 4 (dual-index drift / PS assignment / newlines / find semantics) | Toolchain issues fixed this time: 4 -->
