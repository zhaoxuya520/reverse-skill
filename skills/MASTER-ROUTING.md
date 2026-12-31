# reverse-skill PRIMARY fast path

> `scripts/master-route.ps1` and `scripts/master-route.sh` MUST keep the same routing contract; the platform only changes the execution entry, never the routing semantics.

## Execution contract

```text
1. Route before you act
2. Print the PRIMARY path + a one-line rationale
3. case-init / scope.md (ops/scope-contract) — ACT against a target is forbidden while auth is not granted
4. Assign lead + specialist roles (ops/role-map)
5. Open the PRIMARY SKILL.md immediately → ACTION REQUIRED
6. Tool paths come only from tool-index; missing → bootstrap (manifest capabilities only)
7. Append to timeline / workitems as you go; conclusions follow Evidence→Finding→Path
8. No match → read the full routing.md table or propose a new skill
```

### Windows

```powershell
powershell -File skills\scripts\master-route.ps1 -Hint "<user task>"
# Writes work/master-route-<ts>/route-scope.md under the current project by default; pass the project root explicitly when calling from elsewhere
powershell -File skills\scripts\master-route.ps1 -Hint "<user task>" -ProjectRoot "C:\path\to\analysis-project"
powershell -File skills\scripts\case-init.ps1 -Hint "<user task>" -CaseName "my-case"
# Cases default to work/<case>/ under the current project; -PackageRoot stays compatible, -ProjectRoot wins
powershell -File skills\scripts\case-init.ps1 -Hint "<user task>" -CaseName "my-case" -ProjectRoot "C:\path\to\analysis-project"
# One shot that can ACT (authorization + target + network profile):
powershell -File skills\scripts\case-init.ps1 -Hint "<task>" -CaseName "my-case" -AuthGranted -TargetUrl "https://target/" -NetworkProfile authorized_target_only
# Local offline sample:
powershell -File skills\scripts\case-init.ps1 -Hint "offline apk" -CaseName "my-sample" -Preset offline-sample -Sample ".\app.apk"
# Smoke: verify + script parse + route matrix (includes Chinese hints)
powershell -File skills\scripts\smoke.ps1
# Lightweight scope gate before ACT (exit 2 when not ready; -Force is a compatibility parameter and never bypasses the hard gate)
powershell -File skills\scripts\case-guard.ps1 -CaseRoot work\my-case
# Append evidence
powershell -File skills\scripts\append-evidence.ps1 -CaseRoot work\my-case -Id E-001 -Title "..." -ReproCommand "..."
python3 skills/case-review/scripts/review_case.py work/<case> --verify-hashes --strict
```

### Linux / macOS / Kali

PowerShell is not required for the core route/case flow:

```bash
bash skills/scripts/master-route.sh --hint "<user task>"
bash skills/scripts/master-route.sh --hint "<user task>" --project-root "/path/to/analysis-project"
bash skills/scripts/case-init.sh --hint "<user task>" --case-name "my-case"
bash skills/scripts/case-init.sh --hint "<user task>" --case-name "my-case" --project-root "/path/to/analysis-project"
# Local offline sample:
bash skills/scripts/case-init.sh --hint "offline apk" --case-name "my-sample" --preset offline-sample --sample ./app.apk
# Lightweight scope gate before ACT (--force is a compatibility parameter and never bypasses the hard gate):
bash skills/scripts/case-guard.sh --case-root work/my-sample
# Routing parity:
bash skills/scripts/test-routing.sh
bash skills/scripts/test-bootstrap-manifest.sh
python3 skills/case-review/scripts/review_case.py work/<case> --verify-hashes --strict
```

## Ops contracts

| Document | Purpose |
|----------|---------|
| `ops/IDENTITY.md` | We are a router pack, not a Z3r0 platform |
| `ops/scope-contract.md` | Startup gate |
| `ops/evidence-finding-path.md` | Evidence chain |
| `case-review/SKILL.md` | Evidence graph review and report handoff |
| `ops/role-map.md` | Roles → skills |
| `ops/timeline-workitem.md` | Timeline and coverage |
| `ops/sandbox-profile.md` | Tool cross-reference |
| `ops/skill-supply-chain.md` | Security gate for installing external skills/MCP servers |
| `references/community-security-skills.md` | Community skill ecosystem (borrow, do not merge) |
| `reverse-engineering/references/re-agent-workflow.md` | RE: triage→static→dynamic→synthesis |
| `pentest-tools/references/recon-pipeline.md` | Authorized recon pipeline + evidence gate |

## Priority (high → low)

> The order MUST match the `priority` array in `config/routing.json`. Change routing in the JSON only, then update this table. `verify-routing-coherence.ps1` parses this table.

| ID | Condition | PRIMARY |
|----|-----------|---------|
| **R4** | DSL VM / fireye / custom opcode VM | `reverse-engineering/dsl-vm-reverse/` |
| **R1** | APK / smali / jadx / apktool | `apk-reverse/` |
| **R2** | IPA / iOS / Objection / MobSF / mobile | `mobile-reverse/` |
| **R3** | JS signature / frontend encryption / jshook / CDP | `js-reverse/` |
| **R30** | Browser extension reverse | `browser-extension-reverse/` |
| **R31** | macOS / Mach-O | `macos-reverse/` |
| **R33** | Go / Rust binaries | `go-rust-reverse/` |
| **R5** | .NET / dnSpy / de4dot / ConfuserEx | `dotnet-reverse/` |
| **R9** | Malicious samples / YARA / sandbox | `malware-analysis/` |
| **R21** | Protocols / Protobuf / PCAP protocol | `protocol-reverse/` |
| **R22** | Ghidra / open-source decompiler | `ghidra-reverse/` |
| **R45** | Binary Ninja / Binja / HLIL / MLIL / Binary Ninja MCP | `binary-ninja-reverse/` |
| **R6** | IDA / decompile / disassembly deep dive | `ida-reverse/` |
| **R7** | radare2 / r2 | `radare2/` |
| **R8** | Firmware / binwalk / IoT / EMBA | `firmware-pentest/` |
| **R34** | Hardware debug port / UART/JTAG | `hardware-security/` |
| **R28** | OT / ICS / industrial control | `ot-ics/` |
| **R17** | pwn / ROP / stack-heap exploitation | `pwn-chain/` |
| **R16** | N-day / patch diff | `patch-diff-exploit/` |
| **R18** | EDR / AV bypass / syscall | `edr-bypass-re/` |
| **R24** | Windows / AD / Kerberos / AD CS | `windows-ad/` |
| **R37** | Federated identity SAML/OIDC | `identity-federation/` |
| **R23** | Cloud / container / K8s | `cloud-k8s/` |
| **R35** | Database security | `database-security/` |
| **R25** | Forensics / memory dump / timeline | `digital-forensics/` |
| **R44** | OSINT / threat intel / public X IOC enrichment | `threat-intelligence/` |
| **R36** | Email / phishing analysis | `email-security/` |
| **R29** | Wi-Fi / wireless pentest | `wifi-wireless/` |
| **R38** | RF / SDR research | `radio-sdr/` |
| **R32** | Thick-client security | `thick-client/` |
| **R26** | Code audit / SAST / Semgrep | `code-audit/` |
| **R27** | Threat hunting / detection engineering / blue team | `threat-hunting/` |
| **R10** | Attack chain / red team / lateral movement / full engagement | `attack-chain/` |
| **R11** | Nmap / Nuclei / SQLMap / SRC / pentest tools | `pentest-tools/` |
| **R12** | API / GraphQL / BOLA / JWT attacks | `api-security/` |
| **R13** | SBOM / Trivy / supply chain | `supply-chain-security/` |
| **R14** | LLM / prompt injection / agent security | `llm-security/` |
| **R15** | bindiff / symbol migration / PDB | `binary-diff/` |
| **R19** | Browser/desktop automation | `browser-automation/` |
| **R40** | Case / Evidence graph review | `case-review/` |
| **R20** | Report / writeup | `docs-generator/` |
| **R39** | Diagram / Mermaid / Graphviz / PlantUML / architecture | `diagram-generator/` |
| **R41** | CTF / AWD / range (single entry, does not expand the 40 sub-skills) | `ctf-sandbox/` |
| **R0** | General RE / anti-debug / OLLVM / unknown binary | `reverse-engineering/` |

No strong keyword matched → PRIMARY=`R0`, and prompt the user to open `routing.md` (ambiguity appendix, not a second router).

## Boundaries

| Task | Handling |
|------|----------|
| Pure CTF multi-type orchestration | PRIMARY `ctf-sandbox/` → sidecar `../CTF-Sandbox-Orchestrator/` |

## Reading order

```text
RULES.md → MASTER-ROUTING.md → PRIMARY SKILL.md
  → (optional) routing.md three axes / field-journal
  → tool-index.md → bootstrap → ACT
```
