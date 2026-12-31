---
name: cdp-session-profile-and-port-pitfalls
description: Two operational pitfalls of CDP debugging sessions: a temp-dir profile cleaned up by the system loses the login state; a LISTENING port is not necessarily CDP
metadata:
  type: project
---

# Two operational pitfalls of CDP debugging sessions

**Date**: 2026-10-16
**Scenario category**: Other (browser forensics environment operations)

## Background

Working on "post-login features" depended on a Chrome instance with a debugging port. CDP dropped mid-way, and the investigation exposed two pitfalls,
neither a code problem but both **environment-criteria** problems.

## Pitfall 1: debug Chrome's profile in the system temp directory → gets cleaned up, login state vanishes

The project's original launch logic used `path.join(os.tmpdir(), "rea-chrome-cdp")`.
**Once the system cleans the temp directory, that profile is gone** — and with it **the user's login state in that window**.

**Symptom**: CDP port disappears → relaunch → page redirects to login → `me_status: 401`.

**Fix**:
- Debug profiles that need **long-lived login state** must not live in `%TEMP%`; use a **stable directory** (e.g. `data/` in the project or `%LOCALAPPDATA%`).
- If a temp profile is unavoidable, accept that "every restart requires logging in again", and **explicitly confirm the login state** before starting work.

**Criterion**: before starting, `GET /api/me` (or the equivalent identity endpoint) — `401` means the login state is gone; do not dig further.

## Pitfall 2: a LISTENING port does **not** mean it is a CDP endpoint

Observed: **9222 was LISTENING**, so it was misjudged as "a debug port is already running" and reused directly —
but `/json/version` **returned empty**, and the CDP call failed with `Unexpected end of JSON input`.

**Cause**: 9222 was held by the **daily-use Chrome main process** (which does not expose a debugging interface).

**Criteria (both must hold)**:
```bash
# ① the port is listening
netstat -ano | grep ":9222.*LISTENING"
# ② and it really is CDP — check for a Browser field
curl -s http://127.0.0.1:9222/json/version     # expected: {"Browser":"Chrome/...","Protocol-Version":"1.3",...}
```
**Checking only ① causes a misjudgment**. If ② returns empty / non-JSON ⇒ it is not CDP.

**Why not just switch ports**: do not rely on the default port alone — when the debug port is taken, Chrome **increments** (9222→9223…),
so the correct approach is to **scan a range for the one that actually answers CDP**, not to fixate on 9222.

## Appendix: the correct way to launch debug Chrome with a login state

```bash
chrome.exe --remote-debugging-port=<port> \
           --user-data-dir=<stable directory, not %TEMP%> \
           --no-first-run --no-default-browser-check \
           --new-window <target URL>
```
- **A separate `--user-data-dir` is mandatory**: an already-running Chrome swallows the debug flags and the port never takes effect.
- **Launching from the Windows command line** use `cmd /c start "" "chrome.exe" ...`; using some shells' `Start-Process`
  or commands containing backticks easily goes wrong on paths/arguments (observed shell syntax errors).

## Collaboration discipline (observation while working with the user)

"Open the window first, then ask the person to act": the observation window is **live**, operations that already happened cannot be captured.
So you must **open the window first**, and in the same reply tell the user "starting now, please act within this same tab",
then read the results in one pass after the user replies. The reverse order (tell first, open later) makes the user's actions land outside the window and wastes a round.

## Evolution actions

- [x] Added pitfalls entries

## Environment info

- OS: win32 x64 ｜ Browser: Chrome 155

---

<!-- [evolution stats] New patterns this time: 2 (profile persistence criterion / dual CDP port criterion) | Toolchain issues fixed this time: 2 -->
