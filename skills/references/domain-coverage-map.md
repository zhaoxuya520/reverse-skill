# Domain Coverage Map for This Package (Depth First)

> Compared with community packs of "hundreds of micro skills": we cover the main battleground with **a few deep skills + routing + ops**.  
> Date: 2026-07-18

## Domain → Entry Point in This Package

| Domain | PRIMARY / module | Notes |
|----|----------------|------|
| Mobile Android | `apk-reverse/` `mobile-reverse/` | |
| Mobile iOS | `mobile-reverse/` | |
| Binary deep dive | `ida-reverse/` `radare2/` `ghidra-reverse/` | Ghidra = primary open-source path |
| General RE / anti-debugging / OLLVM | `reverse-engineering/` | |
| .NET | `dotnet-reverse/` | |
| Frontend JS / signing | `js-reverse/` | |
| Browser extensions | `browser-extension-reverse/` | |
| DSL/risk-control VM | `reverse-engineering/dsl-vm-reverse/` | |
| Protocol / PCAP protocol | `protocol-reverse/` | |
| Firmware IoT | `firmware-pentest/` | |
| Malware samples | `malware-analysis/` | |
| Digital forensics / IR | `digital-forensics/` | |
| Threat hunting / blue team | `threat-hunting/` | |
| Pentest tools | `pentest-tools/` (+ src-hunter) | |
| Windows / AD | `windows-ad/` | |
| Cloud / containers / K8s | `cloud-k8s/` | |
| Code audit / SAST | `code-audit/` | |
| Wi-Fi / wireless | `wifi-wireless/` | |
| OT / ICS | `ot-ics/` | Passive first; register writes forbidden by default |
| macOS | `macos-reverse/` | iOS still goes through mobile-reverse |
| Binary Ninja | `binary-ninja-reverse/` | Commercial GUI/Python API; community MCP only when explicitly enabled, bound to loopback by default |
| Thick client | `thick-client/` | |
| Go / Rust binaries | `go-rust-reverse/` | |
| Hardware debug ports | `hardware-security/` | Hands off to firmware-pentest |
| Databases | `database-security/` | |
| Email / phishing | `email-security/` | |
| Federated identity SSO | `identity-federation/` | Complements api-security JWT |
| RF / SDR | `radio-sdr/` | Receive-only by default; not Wi-Fi |
| Multi-stage attacks | `attack-chain/` | |
| Pwn | `pwn-chain/` | |
| N-day patches | `patch-diff-exploit/` | |
| EDR research | `edr-bypass-re/` | |
| API | `api-security/` | |
| Supply chain SBOM | `supply-chain-security/` | |
| LLM/Agent | `llm-security/` | + `ops/skill-supply-chain.md` |
| Browser automation | `browser-automation/` | |
| Reports/diagrams | `docs-generator/` `diagram-generator/` | |
| Symbol migration | `binary-diff/` | |
| Operational contract | `ops/` | **Distinctive** |
| CTF orchestration | `CTF-Sandbox-Orchestrator/` | |
| Crypto pattern recognition | `reverse-engineering` pattern docs | Shared with reverse tasks; no separate extension package maintained |

## Domains Explicitly Not Vendored Wholesale (strategy when routing misses)

| Domain | Strategy |
|----|------|
| Pure game-cheat development | Not a product direction; Unity samples can still go through `reverse-engineering` + seed-014 |
| Deep automotive/aviation certification grade | Link out; this package only has entry-level RF/OT coverage |
| Pure GRC/compliance long-form | Does not replace dedicated GRC tooling; can be cited by report templates |
| 800+ ATT&CK micro skills | Use this table + optional ATT&CK tags (Finding field) |

## Relation to MITRE ATT&CK (optional)

The Finding template permits `optional_attack: Txxxx` (see `ops/evidence-finding-path.md`); a full ATT&CK engine is **not mandatory**.
