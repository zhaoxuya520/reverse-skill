---
name: ctf-sandbox
description: Thin PRIMARY for CTF / AWD / sandbox-arena multi-type orchestration. Hands off to the sidecar CTF-Sandbox-Orchestrator. Use when the user says CTF, AWD, sandbox arena, or competition challenge and no more specific pwn/APK/IDA route already won.
---

# CTF sandbox entry (sidecar, not a second router)

## ACTION REQUIRED (run immediately after reading)

1. `NOW`: run `../scripts/case-init.ps1`; no ACT against the real internet before `auth.status=granted`. For competitions/sandbox arenas use `-NetworkProfile lab` or `offline`.
2. `NOW`: open `../../CTF-Sandbox-Orchestrator/ctf-sandbox-orchestrator/SKILL.md` at the package root and continue under its sandbox assumptions.
3. `MUST NOT` write the 40+ `competition-*` sub-skills into `routing.json`. This entry is only a single PRIMARY gate.
4. `ACT`: let the orchestrator pick one downstream `competition-*`. When the challenge type is already clear (pwn/ROP, APK, IDA), an earlier rule in `routing.json` should already have won; do not take over.

## Why a separate layer

`CTF-Sandbox-Orchestrator/` is a **GPL side package**; authorization defaults to sandbox-internal. The core routing package remains MIT + `scope.md` gating. This skill only provides a keyword entry point and does not merge the competition tree into the core.

## Completion checklist (MUST pass before claiming done)

- [ ] Did I go through case-init / scope first, instead of treating "the user said CTF" as internet authorization?
- [ ] Did I open the sidecar orchestrator instead of treating the 40 sub-skills as PRIMARY?
- [ ] If the task is actually pwn/APK/IDA, did I let the more specific PRIMARY take over?
