# Modern web lab friction → skill hardening

> Date: 2026-07-18  
> Scenario: legitimate public lab (PortSwigger-style scanner-eval / OWASP Juice Shop demo)  
> Sanitization: no real business domain exploitation details

## Conclusion (for the next Agent)

**Not breaking through ≠ the package is useless.** You must still deliver: surface map, sink list, the reason the latch held, Evidence(observed|validated).  
Failures go into the timeline and feed back into the playbook.

## Pitfalls

| Pitfall | Symptom | Fix/discipline |
|----|------|-----------|
| case-init authorization polluted | After `-AuthGranted`, status becomes a strange string | Only allow pending/granted/denied/unknown; decide AuthStatus via `PSBoundParameters` |
| lab_only not ready | ready_for_act false when network=lab_only | lab_only + granted + assets → ready |
| Windows curl `[]` | `bad range in position` | **Must** use `curl.exe --globoff` |
| append-evidence special characters | RawExcerpt containing quotes/XML errors out | block indentation + strip control characters |
| Public demo 503 | Juice Shop Heroku down | Switch to local Docker or another legitimate lab; do not grind on it |
| DOM XSS false positive | Any innerHTML sink reported as validated | Exploit only with a 200 non-numeric body; otherwise observed |
| agent-browser ref stale | click fails | Re-snapshot after the page changes |

## Reusable patterns

1. Surface → Sink → Chain (see `pentest-tools/references/client-side-lab-playbook.md`)  
2. Inventory-style `innerHTML = fetchBody`: prove the sink first, then find a 200 non-numeric  
3. Dual proof: static rg for sinks + agent-browser eval  

## Toolchain

- case-init / case-guard / append-evidence / smoke  
- agent-browser (CDP)  
- curl --globoff  

## Environment

- Windows + PowerShell 5.1  
- Docker Desktop daemon may not be ready  
