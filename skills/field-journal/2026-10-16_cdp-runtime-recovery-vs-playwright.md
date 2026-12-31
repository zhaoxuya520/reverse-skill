---
name: cdp-runtime-recovery-vs-playwright
description: Playwright scenarios cannot get request initiator call stacks; native CDP can. Includes 3 pitfalls, e.g. breakpoints on minified scripts must supply columnNumber
metadata:
  type: project
---

# Using CDP to recover runtime evidence Playwright cannot get

**Date**: 2026-10-16
**Scenario category**: JS reverse / packet capture analysis
**Target**: `{target_domain}` (SPA, logged-in page)

## Background

The existing capture capability is based on Playwright scenario-driven browser snapshots. Its **output itself states an honest boundary**:

> *Playwright scenario events **do not expose request initiator stacks**;
> receipt order does not prove causality.*

In other words: **you cannot get "which piece of page code sent this request"**. And that is exactly the core need of
stage one of JS reverse engineering (tracing the call source).

## Core finding: switch to the native CDP domain

The `Network.requestWillBeSent` event **carries** `initiator.stack.callFrames`,
including `functionName` / `url` / `lineNumber` / `columnNumber`. In one measurement it produced a **14-frame call stack**,
with function names matching the source facade layer by layer (`<request wrapper> → <method alias> → <facade method> → … → <framework entry>`).

**This is not a "more advanced trick", it is "the wrong observation channel"** — Playwright does not expose it ≠ the browser does not provide it.

## Two other kinds of evidence only CDP can get

1. **Read function arguments/return values at a breakpoint**: set a breakpoint at the `fetch(` call inside the request wrapper function,
   and when paused read `scopeChain[0]` (local) to see the three arguments `method` / `path` / `opts` directly —
   the most direct answer to "how were the parameters generated".
2. **Source search and pinpointing in minified scripts**: fetch the full source with `Debugger.getScriptSource` and regex-search locally,
   far faster than hunting by eye in DevTools.

## Three mandatory pitfalls (all measured)

### Pitfall 1: XHR breakpoints are **ineffective against fetch architectures**

`DOMDebugger.setXHRBreakpoint` **only works for `XMLHttpRequest`**. Modern SPAs generally use `fetch`
⇒ the breakpoint is set, requests still go out, **0 pauses** (and no error — most easily misread as "this page makes no requests").

**Countermeasure**: for fetch sites, switch to "set a breakpoint by text inside the request wrapper function" (see pitfall 2).
Also, CDP **has no** `beforeXHR` instrumentation value (`Debugger.setInstrumentationBreakpoint`
only has the `beforeScriptExecution` family); copying it verbatim fails silently.

### Pitfall 2: breakpoints in bundled scripts must supply **both lineNumber and columnNumber**

A bundle may be **only 8 lines total, with hundreds of thousands of characters per line**. Giving only `lineNumber` puts the breakpoint at the **start of the line**
(measured: it landed inside a Chinese string literal), and the variables read are entirely unrelated to the target.

```js
// Compute the in-line column from the text match position
const line = src.slice(0, idx).split('\n').length - 1;
const lineStart = src.lastIndexOf('\n', idx) + 1;
const column = idx - lineStart;                              // ★ required
await call('Debugger.setBreakpointByUrl', { url, lineNumber: line, columnNumber: column });
```

Read back `result.locations` to judge whether CDP actually accepted the position: **`locations.length === 0`
= no executable statement at that position** (most likely the match landed inside a string); use a more distinctive text.

### Pitfall 3: `Debugger.enable` must be called **after registering the `scriptParsed` listener**

Enabling first makes Chrome **replay all existing scripts' `scriptParsed` at once**, before any listener exists
⇒ you receive **0 scripts** ⇒ it reports "text not found in 0 scripts". Calling `enable` again later **does not replay** (already enabled).
Criterion: the collected script count is 0.

## Reusable patterns

**"Live window + in-window trigger" must go into a single command**. CDP capture is live; requests completed before the window starts can never be captured;
and "ask the user to act during the window" cannot be guaranteed by a script (agreeing but then acting outside the window = a wasted round; this project has been there).
Approach: give window-type commands `--then <expression file> --then-after <seconds>`, executing the trigger expression on **the same CDP connection** N seconds after the window starts (commonly `location.reload()`, which brings a full-page init request chain).

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| XHR breakpoint pauses 0 times | Target uses fetch; XHR breakpoints do not cover it | Set a breakpoint by text inside the request wrapper function instead | 30 min |
| Breakpoint reads unrelated variables | Minified script has 400k chars per line; line number alone lands at line start | Add `columnNumber` + read back `locations` to validate | 35 min |
| Reports "text not found in 0 scripts" | `enable` preceded listener registration; replay was lost | Register `scriptParsed` before `enable` | 25 min |

## Improvement suggestions for this package

- If the `js-reverse` module's execution surface depends on some external MCP, the docs should **also give a CDP direct-connect option**,
  so the whole route is not unusable when that MCP is not ready.
- The module's `references/` is thin (12 files averaging ~271 B); the three pitfalls here are **mandatory-level**;
  suggest extracting them into a one-page reference.

## Evolution actions

- [x] Added pitfalls entries
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: win32 x64
- Tool versions: Chrome 155 / Node 26 (native WebSocket)
- Target platform/version: modern SPA (bundled build, no source maps)

---

<!-- [evolution stats] New patterns this time: 2 (runtime call-stack recovery / reading arguments at a breakpoint) | Toolchain issues fixed this time: 3 -->
