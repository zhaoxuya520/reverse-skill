# Penetration / attack-chain lifecycle checklist

> Cross-referenced against community pentest skill packs (e.g. the Orizon claude-code-pentest six phases) and this package's `attack-chain` + `ops`.
> Inspiration: public Claude pentest lifecycle skills (retrieved 2026-07); **commands and authorization follow this package's scope**.
> Date: 2026-07-17

## Before you start

- [ ] `case-init` complete, `auth.status=granted`
- [ ] `network_profile` correct — never point `unrestricted` at production by mistake
- [ ] `lead` has assigned specialist_roles (`ops/role-map.md`)

## Phase gates

| Phase | Role | Skill in this package | Done when |
|-------|------|-----------------------|-----------|
| 0 Scope | lead | ops/scope-contract | ready_for_act |
| 1 Recon | cie | pentest-tools | assets list + timeline |
| 2 Enum/Vuln | cpe | pentest-tools / api-security | draft F-* candidates |
| 3 Validate | cpe | pentest-tools | E-* + validated Finding |
| 4 Post-ex (if authorized) | cpe/lead | attack-chain, second half | stays inside out_of_scope boundaries |
| 5 RE support | cre | ida/apk/js/… | only when client/binary work is needed |
| 6 Report | doc | docs-generator | Evidence→Finding→Path |
| 7 Journal | lead | field-journal | anonymized |

## How this differs from "point it at a domain and let it rip" packs

| Common in external automation packs | reverse-skill |
|-------------------------------------|---------------|
| Scans the domain indiscriminately by default | Requires a scoped asset list |
| Writes a report on weak evidence | Enforces the E/F/P chain |
| One session, no roles | role-map handoffs |
| No tool index | tool-index + bootstrap |

## Every phase needs at least one timeline entry

Format: `ops/timeline-workitem.md`.
