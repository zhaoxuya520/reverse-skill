---
name: cdp-tooling-timing-and-option-traps
description: Six classes of silent failure in CDP forensics tooling: navigation resets the Debugger domain, too few scripts raises no alarm, options are missed on some subcommands
metadata:
  type: project
---

# Six classes of silent failure in CDP forensics tooling (all exposed in one end-to-end drill)

**Date**: 2026-10-16
**Scenario category**: Other (quality problems in an in-house toolchain)
**Target**: local CDP direct-connect forensics script (no external target)

## Background

An "end-to-end drill" of an in-house CDP tool — not a formality, but running it against a real site for every capability it claims.
One drill exposed **6 defects**, of which **3 are "silent failures"**: no error, no crash, just quietly wrong or incomplete results.

## The six defects

### 🔴 High severity (silent failures)

**1. No alarm when the script count is too low → wrong conclusion**
When the page sat on a sub-route (`/notifications`, a 404 route), the SPA loaded only **10 scripts**, whereas a full load is **42**.
The search still returned "**0 hits**" — looking like "this site does not have it", when actually the scripts were never fully loaded.
**Fix**: explicitly warn when the number of collected http(s) scripts is low (<20), and suggest "go back to the site home page before searching".

**2. A full-page navigation resets the Debugger domain → you get the old page's data**
When `Debugger.enable` and collection started **before** navigation, you get the **old page's** scripts; the new page's `scriptParsed` events are never received.
The observed symptom is highly misleading: the page **did navigate successfully** (`location` correct, `readyState=complete`, DOM normal),
yet the script count is still the old page's 10, **and no error is raised**.
**Fix**: the order must be "navigate first → wait for `Page.loadEventFired` → then enable + collect", exposed as a `--navigate <URL>` option.

### 🟡 Medium severity

**3-4. Session capability wired "command by command" → guaranteed to be missed**
`--then` (in-window trigger) was only wired to 4 subcommands, missing `search_in_sources`;
`--navigate` was only added in the shared collection function, while `list_scripts` is a separate implementation that does not go through that path.
**Symptom**: the option is accepted but **silently has no effect** (parameter passed, behavior unchanged).
**Fix (structural)**: do not wire command by command; move it to **unified preprocessing in the `main` flow** —
any subcommand (including future ones) gets the capability automatically. This single change also eliminated problems 3 and 4.

**5. Forgot to register a value-taking CLI option in `VALUE_OPTS`**
Symptom: the log shows "navigate to **true**" — the option degraded to a boolean and its value was dropped as a positional argument.
**The same pitfall has been hit three times in this project** (`--host` / `--group` / `--navigate`).
**Fix**: write "which options take values" as a data-driven set, with a hard comment above it saying "add here when you add an option".

### 🟢 Low severity (self-inflicted)

**6. Called an undefined helper function** (`sleep` exists in another file, but not in this one).

## Reusable patterns

**"Silent failure" is far more dangerous than a crash**: a crash makes you stop and investigate immediately;
a silent failure lets you **keep going on a wrong result**, and the more "normal-looking" the conclusion, the more readily it is believed.
**Self-check criterion**: any "collection-type" operation should have a **sanity check on quantity** (do the script count, entry count, and byte count fall in the expected range? warn on deviation).

**"Wiring command by command" is a design defect, not an oversight**: adding capabilities per command is guaranteed to miss some as commands grow.
Any "cross-cutting capability every subcommand should have" (logging, timeouts, navigation, triggering, auth) belongs in a unified entry point.

## Improvement suggestions for this package

- If any tool in the package does "collect + search", the output should **always include the collection size** (e.g. `searching in N scripts…`),
  so downstream can see at a glance whether N is absurd.
- Drills (end-to-end) should be a routine step in tool delivery: **passing a smoke run is an illusion; only running against real data exposes problems**.

## Evolution actions

- [x] Added pitfalls entries
- [ ] Updated the routing matrix / tool-index / bootstrap-manifest / sub-skill docs

## Environment info

- OS: win32 x64 ｜ Tool versions: Chrome 155 / Node 26 (native WebSocket)
- Target platform/version: modern SPA (bundled build, no source maps)

---

<!-- [evolution stats] New patterns this time: 2 (silent-failure criterion / unified wiring of cross-cutting capabilities) | Toolchain issues fixed this time: 6 -->
