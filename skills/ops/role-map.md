# Expert Role → Skill Mapping (no multi-Agent server)

> Role codes are inspired by Z3r0's expert team; the **implementation** is reverse-skill routing and a handoff protocol, not process orchestration.

## Role Table

| Code | Name (localizable) | Responsibility | PRIMARY / tool skill |
|------|------------------|------|----------------------|
| **lead** | Lead / commander | Break down tasks, set scope, phase gating, aggregate report | `attack-chain/` or the current PRIMARY hub; finish → `docs-generator/` |
| **cie** | Intelligence collection | Asset discovery, exposure surface, relationships | `pentest-tools/` (recon); browser → `browser-automation/`; cloud → `cloud-k8s/` |
| **cpe** | Penetration validation | Scanning, exploit validation, impact confirmation | `pentest-tools/`; API → `api-security/`; AD → `windows-ad/`; wireless → `wifi-wireless/`; database → `database-security/`; SSO → `identity-federation/`; OT → `ot-ics/` |
| **cre** | Reverse analysis | Binary/firmware/mobile/frontend logic | `ida-reverse/` `ghidra-reverse/` `binary-ninja-reverse/` `radare2/` `apk-reverse/` `mobile-reverse/` `macos-reverse/` `js-reverse/` `browser-extension-reverse/` `dotnet-reverse/` `go-rust-reverse/` `firmware-pentest/` `hardware-security/` `malware-analysis/` `protocol-reverse/` `thick-client/` `reverse-engineering/` |
| **cae** | Code audit | Source/dependencies/supply chain | `code-audit/` + `supply-chain-security/` |
| **cbe** | Blue team/forensics | Hunting, detection, IR artifacts | `threat-hunting/` `digital-forensics/` |
| **cce** | Cryptography | Algorithm/protocol/key misuse | `reverse-engineering` pattern docs |
| **llm** | AI security | Prompt/Agent | `llm-security/` |
| **doc** | Documentation officer | Report/writeup/diagrams | `docs-generator/` + `diagram-generator/` |

## Mandatory Lead Protocol

```text
1. Output PRIMARY (master-route) + lead_role=lead
2. Write scope.md (ops/scope-contract)
3. Assign specialist_roles[] and handoff conditions
4. At the end of each phase: update timeline + workitems; decide continue/switch role/write report
5. Never skip scope and go straight to cpe scanning production
```

## Handoff Rules

| From → To | Trigger | Deliverable |
|---------|------|--------|
| lead → cie | Need asset surface | scope + known domains/IPs |
| cie → cpe | Live surface/service found | assets list + ports/URLs |
| cpe → cre | Need reverse validation/client logic | sample path + suspicious points |
| cre → cpe | Recovered protocol/key/checksum | algorithm notes + reproduction commands |
| any → doc | Phase or task complete | Evidence/Finding/Path draft |
| any → lead | Blocked/out of scope/path change | timeline note + blocked reason |

## How a single Agent uses this (differentiator)

No need to actually start 6 Agents:

```text
In the same session:
  [lead] plan
  [cie] execute recon skill
  [cpe] switch to pentest-tools
  …
Tag output with role prefixes for timeline searchability:
  [cpe] nuclei high findings → E-003
```

## Relationship with master-route

- `master-route` decides the **PRIMARY skill**  
- `role-map` decides **who owns the current phase** (may be written into scope.md)  
- For multi-phase tasks PRIMARY is often `attack-chain/`, and the lead re-dispatches from there  

## MUST NOT

- Do not assume a Z3r0 session API exists  
- Do not start extra scans against unauthorized targets for a role  
