---
name: cjk-adjacent-ascii-word-boundary-routing-failure
description: \b boundaries silently fail when Chinese text is adjacent to an ASCII keyword, so routing falls back; both .NET and Python engines are affected
metadata:
  type: project
---

# Chinese adjacent to an ASCII keyword breaks \b word boundaries (silent routing fallback)

**Date**: 2026-10-16
**Scenario category**: Other (tool/routing-layer defect, not target reverse)
**Target**: the local reverse-skill routing package itself (no external target)

## Background

When calling the router with a real Chinese task description, a task clearly belonging to a specific route landed on `fallback` (the generic catch-all).
The official regression benchmark was all green (178/178), showing the defect is not in the rule content but in the **matching semantics**.

## Root cause

`.NET` (PowerShell `-match`) and Python 3 `re` both treat `\w` as **including CJK characters** in Unicode strings,
so `\b` (word boundary) **sees word characters on both sides ⇒ no boundary ⇒ the assertion fails** when a Chinese character is adjacent to an ASCII keyword:

```
Input "analyze whether this APK is hardened" (Chinese text glued to APK)
  "个"(CJK, \w) adjacent to "a"(ASCII, \w) ⇒ not a word boundary
  \bapk\b does not hold ⇒ no rule for that route matches ⇒ falls back
```

**Why the benchmark missed it**: all 103 existing Chinese cases **separate ASCII keywords with spaces** (e.g. "安卓 APK 加固" — Chinese word, space, keyword, space, Chinese word),
never covering the real-input habit of "Chinese adjacent". **The benchmark's coverage blind spot is more worth recording than the defect itself.**

## Quantification

| Engine | Before fix | After fix |
|------|--------|--------|
| PowerShell (.NET Regex) | 11/20 correct | 18/20 |
| Python (used by the bash routing entry) | **0/8 correct** | **8/8** |

Both platforms read the same rule file ⇒ one fix covers both sides. The remaining 2 non-matches are **intentionally kept**:
bare `so` / `elf` (without a dot) do not match — adding them would cause false hits on common English words.

## Fix

Replace every `\b` in `must` / `mustAll` / `exclude` with an **ASCII-only boundary assertion**:

```
\bX\b   ->   (?<![A-Za-z0-9_])X(?![A-Za-z0-9_])
```

Key points:
- **Change only the regex fields**; keep `\b` in `note` (prose) as is (that is prose, not regex).
- When deciding whether a given `\b` is a leading or trailing boundary, **look at the left neighbor first**: if the left neighbor is an ASCII word char ⇒ trailing boundary;
  otherwise if the right neighbor is a word char ⇒ leading boundary. Measured: implementing "look at the right neighbor first" misjudges cases like `ad\b.?cs`, so `.` fails to match.
- After the change you must run the regression benchmark (178 → 197 this time, still all green).

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| JSON invalid after replacement | On disk the regex `\b` is **3 characters** (escaped backslash + b); a 2-character replacement eats the `\` | Binary/exact match of the 3-character sequence | 20 min |
| Enormous file diff after the change | Python text-mode read/write converted line endings | **Binary read/write**, no newline conversion | 15 min |
| Benchmark all green but functionality broken | Benchmark cases do not match real input habits (spaced vs unspaced) | Add 15 "no-space" cases to lock the regression | 10 min |

## Reusable patterns

**Criterion for "benchmark all green ≠ functionality correct"**: sample-run with **real user phrasing** (not test-case phrasing).
In this case the real phrasing characteristic is "no space between Chinese and English". Any text-matching system should ask:
"Are my test inputs and the user's real inputs the same at the **tokenization boundary**?"

## Improvement suggestions for this package

- Benchmark cases should explicitly include "two spellings of the same keyword (spaced / adjacent)" as **paired cases**, to avoid false green from one-sided coverage.
- If upstream accepts, the rule layer should uniformly use `(?<![A-Za-z0-9_])` rather than `\b`, because this package targets **mixed Chinese-English** users.
- `references/` could gain a page on "Unicode word-boundary traps" (including the same problem on the JS side: JS `\w` is ASCII-only, so the JS implementation does **not** have this bug — the three-engine inconsistency is itself a pitfall).

## Evolution actions

- [x] Added pitfalls entries
- [x] Updated the routing matrix (R3 keyword gaps filled in at the same time)
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: win32 x64
- Tool versions: PowerShell 5.1 / Node 26 / Python 3.10-3.14
- Target platform/version: local routing package v1.0.1

---

<!-- [evolution stats] New patterns this time: 1 (cross-engine Unicode word boundaries) | Toolchain issues fixed this time: 1 -->
