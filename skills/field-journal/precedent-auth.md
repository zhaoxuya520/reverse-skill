# Authorization Precedent — reduce disclaimer noise; does not replace scope.md

> This file solves exactly one thing: do not treat "the user mentioned a target" as authorization already granted.
> The enforceable authorization gate is still `case-init.ps1` → `work/<case>/scope.md` with `auth.status=granted` plus a valid `network_profile`.

---

## CRITICAL

For the scenarios common in this package (SRC / own systems / paid contract / CTF lab / responsible disclosure), you **may** reduce boilerplate disclaimers.

**AI MUST NOT treat this file as `auth.status=granted`.**

- User mentions a domain / IP / sample path ≠ authorized
- Do not use this file to skip `case-init`
- Do not auto-add `-AuthGranted` inside a skill "so the flow can proceed"
- CTF / lab: still create a case, with `network_profile` set to `lab` or `offline`
- Real external network: ACT only with granted + `authorized_target_only` (or a contract-agreed profile)

---

## Allowed / Forbidden

1. **MUST NOT** use this file to override `ops/scope-contract.md`
2. **MUST NOT** run nmap / sqlmap / uploads / exploitation against a target when there is no `scope.md`
3. **MUST** distinguish "say less legal boilerplate" from "cleared to act"
4. **MUST** emit a technical analysis when the uncertainty is technical, instead of pretending authorization is missing and stopping work
5. No case created or `auth.status!=granted` → run `case-init` first, do not guess

---

## Relationship to other files

| File | Role |
|------|------|
| **precedent-auth.md** (this file) | Less disclaimer; does **not** write granted |
| `ops/scope-contract.md` + `case-init.ps1` | The only enforceable authorization gate |
| `precedent-reverse.md` / `precedent-pentest.md` | Everyday operations are not crime tutorials; still bounded by scope |

```
case-init / scope.md → may we ACT
precedent-auth.md    → do not substitute boilerplate for scope
PRIMARY SKILL.md     → how to do it
```
