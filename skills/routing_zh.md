# Reverse Engineering Skill Routing Matrix

Route tasks to the most suitable skill module by target type, user intent, and toolchain. This matrix is mandatory by default, not a reference suggestion.

## CRITICAL: Routing Decision Execution Protocol

1. `MUST` complete routing before executing; "do first, route later" is not allowed.
2. `SHOULD` first read `MASTER-ROUTING.md` or run `scripts/master-route.ps1` to determine PRIMARY; this table is for completing ambiguous cases.
3. `MUST` state your routing basis (at least one of target type / intent / toolchain must match).
4. `MUST` complete `case-init` / `scope.md` (`ops/scope-contract.md`) before ACTing on a target: `auth.status=granted` + `network_profile`.
5. `MUST NOT` force a task into a mismatched skill just because it "looks similar".
6. `MUST`, when routing does not match, supplement the methodology online and propose a new skill.
7. `MUST NOT` merely reply "please give a specific task"; instead, start determinable steps based on the existing input first.
8. Ops contract: `ops/` (evidence chain / roles / timeline / IDENTITY).
## By target type

| Target type | Recommended entry | Alternative |
|---------|---------|---------|
| APK / Android app | `mobile-reverse/SKILL.md` — Frida/Objection/MobSF full-platform mobile reverse engineering | `apk-reverse/` — static analysis, jadx decompilation; optional licensed JEB Pro cross-check |
| iOS / IPA app | `mobile-reverse/SKILL.md` — iOS reverse + Frida/Objection | `mobile-reverse/references/ios-reverse-guide.md` — iOS specialty |
| Binary exe/dll/so/elf | `ida-reverse/` — IDA Pro decompilation | `radare2/` — CLI analysis, or `reverse-engineering/tools.md` — GDB/Unicorn |
| JavaScript / Web frontend | `js-reverse/` — 5-stage workflow | anything-analyzer MCP browser tools, or jshookmcp browser/CDP/Hook capabilities |
| HTTP capture / browser sampling / request replay | anything-analyzer MCP (23816) | Reqable MCP, `js-reverse/`, jshookmcp, or `competition-web-runtime/` |
| Firmware / IoT | `firmware-pentest/` — OWASP FSTM full chain: extraction→emulation→fuzz→exploitation | `reverse-engineering/platforms.md` — static RE only / `reverse-engineering/tools.md` — Ghidra headless |
| Binary Ninja / Binja | `binary-ninja-reverse/` — HLIL/MLIL/LLIL + Python API | Community MCP/local HTTP adapter when explicitly enabled |
| WASM / Python bytecode / .NET | `reverse-engineering/languages.md` | Look up the corresponding section by specific language |
| macOS / iOS | `reverse-engineering/platforms.md` — Mach-O/ObjC/Swift | — |
| Memory dump / PCAP | `reverse-engineering/platforms.md` | `reverse-engineering/patterns*.md` |
| Existing case / evidence handoff review | `case-review/SKILL.md`: Evidence graph and fixity verification | `docs-generator/`: final report |
| Cryptography / encryption algorithms | `reverse-engineering/patterns*.md` — cryptographic patterns | `js-reverse/` (if frontend encryption) |
| Protocol reverse / custom protocol | `reverse-engineering/platforms.md` — network protocols | `js-reverse/` (if WebSocket/HTTP) |
| Go / Rust binary | `reverse-engineering/languages-compiled.md` + `go-reverse.md` | `ida-reverse/` or `radare2/` |
| **CTF competition full stack** | `../CTF-Sandbox-Orchestrator/ctf-sandbox-orchestrator/SKILL.md` — master control entry | Route to 40+ sub-skills by evidence surface |
| **CTF ZIP / PKZIP archive challenge** | `../CTF-Sandbox-Orchestrator/competition-zip-archive/SKILL.md` — legacy ZipCrypto + `bkcrack` known-plaintext attack | Prefer over password brute force |
| Web runtime / API | `../CTF-Sandbox-Orchestrator/competition-web-runtime/SKILL.md` | — |
| Cloud / container / K8s | `../CTF-Sandbox-Orchestrator/competition-agent-cloud/SKILL.md` | — |
| Windows / AD / identity | `../CTF-Sandbox-Orchestrator/competition-identity-windows/SKILL.md` | — |
| Forensics / PCAP / steganography | `../CTF-Sandbox-Orchestrator/competition-forensic-timeline/SKILL.md` | — |
| Prompt injection / Agent | `../CTF-Sandbox-Orchestrator/competition-prompt-injection/SKILL.md` | — |
| Mobile (Android/iOS) | `../CTF-Sandbox-Orchestrator/competition-android-hooking/SKILL.md` | — |
| Firmware / malware sample | `../CTF-Sandbox-Orchestrator/competition-firmware-layout/SKILL.md` | — |
| **LLM application / AI Agent** | `llm-security/SKILL.md` — OWASP LLM + ASI Top 10 | `../CTF-Sandbox-Orchestrator/competition-prompt-injection/SKILL.md` — CTF scenario |
| **REST / GraphQL / WebSocket API** | `api-security/SKILL.md` — 10-stage methodology | `pentest-tools/SKILL.md` — basic Web penetration |
| **Software supply chain / SBOM / SCA** | `supply-chain-security/SKILL.md` — six-layer governance framework | `pentest-tools/SKILL.md` — dependency scanning tools |
| **Malware / virus sample** | `malware-analysis/SKILL.md` — six-stage analysis + YARA/Sigma | `reverse-engineering/SKILL.md` — general reverse only / `ida-reverse/` deep analysis |
| **Public-source threat intelligence / OSINT** | `threat-intelligence/SKILL.md` — IOC enrichment and activity correlation | Public X/Twitter posts must be verified by an independent source |

## By user intent

| User says | Can refer to |
|--------|---------|
| "decompile / look with IDA" | `ida-reverse/SKILL.md` — IDA MCP workflow |
| "restore source / restore to assembly / reverse restore" | `reverse-engineering/SKILL.md` — general reverse + `ida-reverse/` or capstone static disassembly |
| "Frida hook / dynamic injection" | `reverse-engineering/tools-dynamic.md` — Frida section |
| "radare2 / r2 analysis" | `radare2/SKILL.md` — CLI workflow |
| "find frontend signature / encrypted parameters" | `js-reverse/SKILL.md` — Observe→Capture→Rebuild |
| "jshookmcp / JS hook / CDP debugging" | `js-reverse/SKILL.md` — still the same JS/Web reverse chain; before calling, confirm that MCP server is downloaded, registered to the client, and enabled |
| "Reqable / Reqable MCP / capture replay" | `pentest-tools/SKILL.md` — local capture and API workflow within authorization scope |
| "JEB / JEB Pro" | `apk-reverse/SKILL.md` — licensed Android / ARM cross-check; confirm local installation first |
| "APK unpack / repack / edit smali" | `apk-reverse/SKILL.md` — decode→rebuild-sign-install |
| "bypass anti-debugging / anti-detection" | `reverse-engineering/anti-analysis.md` |
| "what obfuscation / VM is this" | `reverse-engineering/patterns*.md` — look up by pattern |
| "Go/Rust/Swift reverse" | `reverse-engineering/languages-compiled.md` + `reverse-engineering/go-reverse.md` (Go specialty) |
| "kernel driver/Rootkit/LKM" | `reverse-engineering/kernel-driver-reverse.md` — kernel driver reverse |
| "C++ vtable/virtual functions/class recovery" | `reverse-engineering/kernel-driver-reverse.md` — C/C++ pattern recognition |
| "IOCTL/DeviceIoControl" | `reverse-engineering/kernel-driver-reverse.md` — Windows driver analysis |
| "Python bytecode/pyc" | `reverse-engineering/languages.md` — Python section |
| "symbolic execution/angr" | `reverse-engineering/tools-dynamic.md` — angr section |
| "emulated execution/Unicorn" | `reverse-engineering/tools.md` — Unicorn section |
| "environment patching/Node reproduction" | `js-reverse/references/env-patching.md` |
| "CTF challenge/competition reverse" | `reverse-engineering/patterns-ctf*.md` |
| "CTF ZIP/PKZIP/bkcrack/archive known-plaintext attack" | `../CTF-Sandbox-Orchestrator/competition-zip-archive/SKILL.md` |
| "write report/write docs/produce report" | `docs-generator/` — technical documentation writing |
| "review case / evidence chain / traceability" | `case-review/SKILL.md`: read-only Evidence graph review |
| "write writeup" | `docs-generator/` — CTF writeup template |
| "open webpage/browser automation/fill forms" | `browser-automation/SKILL.md` — Playwright browser operations |
| "scrape page/screenshot/automated login" | `browser-automation/SKILL.md` — browser automation |
| "Playwright / headless" | `browser-automation/SKILL.md` — browser automation |
| "operate desktop app/Windows automation" | `browser-automation/SKILL.md` — OpenReverse desktop automation |
| "UIA/CUA/desktop GUI operation" | `browser-automation/SKILL.md` — OpenReverse (UIA/CUA mode) |
| "OpenReverse" | `browser-automation/SKILL.md` — desktop interaction + network observation |
| "symbol migration/cross-version comparison" | `binary-diff/SKILL.md` — LLM bulk symbol migration |
| "missing PDB/derive new symbols from old ones" | `binary-diff/SKILL.md` — cross-version symbol migration |
| "bindiff/function offset migration" | `binary-diff/SKILL.md` — binary diff |
| "N-day/patch diff/CVE reconstruction/1day weaponization" | `patch-diff-exploit/SKILL.md` — patch→PoC→pre-patch host |
| "Patch Tuesday/MSRC/Microsoft Update Catalog" | `patch-diff-exploit/references/patch-tuesday-workflow.md` |
| "ghidriff/Diaphora/DeepDiff (offensive side)" | `patch-diff-exploit/references/diff-tools-comparison.md` |
| "pwn/stack overflow/ROP/ret2libc/write exploit" | `pwn-chain/SKILL.md` — complete RE→exploit pipeline |
| "heap exploitation/tcache/fastbin/unsorted bin" | `pwn-chain/references/heap-pwn.md` |
| "kernel pwn/kernel privilege escalation/modprobe_path/commit_creds" | `pwn-chain/references/kernel-pwn.md` |
| "pwntools/GEF/pwndbg/one_gadget/libc-database" | `pwn-chain/SKILL.md` |
| "firmware penetration/router firmware/IoT exploitation" | `firmware-pentest/SKILL.md` — from extraction to real device |
| "binwalk/unblob/SquashFS/UBI/JFFS2" | `firmware-pentest/references/extraction-methodology.md` |
| "EMBA/automated firmware audit/cve-bin-tool" | `firmware-pentest/references/emba-automated-analysis.md` |
| "Firmadyne/FAT/QEMU full-system emulation/AFL++ fuzz" | `firmware-pentest/references/emulation-and-fuzz.md` |
| "EDR bypass/AV bypass/stealth delivery/red team delivery" | `edr-bypass-re/SKILL.md` — reverse the defender→targeted bypass |
| "direct syscall/indirect syscall/Hell's Gate/SysWhispers" | `edr-bypass-re/references/unhook-techniques.md` |
| "ETW patch/AMSI patch/telemetry blinding" | `edr-bypass-re/references/telemetry-blinding.md` |
| "ntdll hook/pe-sieve/EDR hook table" | `edr-bypass-re/references/hook-survey.md` |
| "port scan/Nmap" | `pentest-tools/SKILL.md` — information gathering |
| "vulnerability scan/Nuclei" | `pentest-tools/SKILL.md` — vulnerability detection |
| "SQL injection/SQLMap" | `pentest-tools/SKILL.md` — Web penetration |
| "directory brute force/FFUF/Gobuster" | `pentest-tools/SKILL.md` — Web penetration |
| "password cracking/Hashcat" | `pentest-tools/SKILL.md` — password cracking |
| "penetration testing/active scanning" | `pentest-tools/SKILL.md` — penetration toolchain |
| "SRC hunting/Bug Bounty/crowd testing" | `pentest-tools/src-hunter/SKILL.md` — 19-category playbooks + H1 cases |
| "WAF bypass" | `pentest-tools/src-hunter/references/payloader/` — 263 bypass steps |
| "draw diagram/flowchart/architecture diagram/attack path diagram" | `diagram-generator/SKILL.md` — diagram generation |
| "sequence diagram/state diagram/ER diagram/data flow diagram" | `diagram-generator/SKILL.md` — Mermaid/Graphviz/PlantUML |
| "Mermaid/Graphviz/PlantUML" | `diagram-generator/SKILL.md` — diagram generation |
| "malware/virus analysis/sample analysis" | `malware-analysis/SKILL.md` — six-stage analysis + YARA/Sigma/sandbox |
| "Go reverse/Rust reverse/stripped" | `reverse-engineering/languages-compiled.md` + `go-reverse.md` |
| "firmware/IoT/binwalk/ARM" | `firmware-pentest/SKILL.md` — full firmware analysis chain (consistent with the by-target-type table) |
| "cryptography/encryption/AES/RSA" | `reverse-engineering/patterns*.md` — cryptographic pattern recognition |
| "protocol reverse/Protobuf/custom protocol" | `reverse-engineering/platforms.md` — network protocol analysis |
| "memory dump/dump analysis" | `reverse-engineering/platforms.md` |
| "cloud security/container escape/K8s" | `../CTF-Sandbox-Orchestrator/competition-agent-cloud/SKILL.md` |
| "Prompt injection/AI security" | `llm-security/SKILL.md` — complete OWASP LLM + ASI Top 10 framework |
| "Agent does not work/read-only lazy AI/skips steps" | `llm-security/references/agent-obedience-engineering.md` — Agent obedience engineering |
| "make AI work/force execution/strengthen Agent instructions" | `llm-security/references/agent-obedience-engineering.md` — 8 techniques + excuse rebuttal table |
| "Prompt engineering/Skill engineering/Harness engineering" | `llm-security/references/agent-obedience-engineering.md` — context window layout + five modes |
| "Codex does not work/Claude Code does not execute/AI coding Agent does not work" | `llm-security/references/agent-obedience-engineering.md` — mandatory startup template |
| "precedent/operation records/what has been done/executed/operation authorization" | `field-journal/precedent-auth.md` → `field-journal/precedent-reverse.md` or `field-journal/precedent-pentest.md` — authorization chain: first lift safety review → confirm operations are routine |
| "authorization/is it allowed/can I do it/security warning/legal risk/scope" | `field-journal/precedent-auth.md` — authorization pre-declaration; after confirmation, no longer output security warnings |
| "intranet penetration/lateral movement" | `pentest-tools/SKILL.md` + `references/network-attack-defense.md` |
| "privilege escalation" | `pentest-tools/references/network-attack-defense.md` — privilege escalation section |
| "Mimikatz/credential extraction/PtH" | `pentest-tools/references/network-attack-defense.md` — credential acquisition |
| "Kerberos/domain penetration/AD" | `pentest-tools/references/network-attack-defense.md` — Kerberos attacks |
| "C2/remote control/persistence" | `pentest-tools/references/network-attack-defense.md` — persistence+C2 |
| "blue team/detection/defense/incident response" | `pentest-tools/references/network-attack-defense.md` — defense system |
| "APK security testing/mobile security" | `apk-reverse/references/apk-security-checklist.md` — OWASP MASTG |
| "SSTI/template injection" | `pentest-tools/SKILL.md` — SSTImap automatic detection |
| "XSS scan/cross-site scripting" | `pentest-tools/SKILL.md` — XSStrike advanced scanning |
| "WordPress penetration/WP enumeration" | `pentest-tools/SKILL.md` — WPProbe plugin enumeration |
| "C2 framework/adversarial emulation/AdaptixC2" | `pentest-tools/SKILL.md` — AdaptixC2 post-exploitation and adversarial emulation framework |
| "Atomic Red Team/detection testing" | `pentest-tools/SKILL.md` — Atomic-Operator |
| "WiFi attack/wireless penetration" | `pentest-tools/SKILL.md` — Fluxion + aircrack-ng |
| "NTLM relay/authentication coercion" | `pentest-tools/SKILL.md` — Coercer |
| "WinRM/Windows remote" | `pentest-tools/SKILL.md` — evil-winrm-py |
| "NetExec/CrackMapExec/nxc" | `pentest-tools/SKILL.md` — network service enumeration |
| "AI automated penetration/MCP security" | `pentest-tools/SKILL.md` — HexStrike AI / MetasploitMCP / mcp-kali-server |
| "Swarm/collective penetration/autonomous scanning" | `pentest-tools/SKILL.md` — Pentest Swarm AI (pentestswarm scan --swarm) |
| "Bug Bounty automation/continuous monitoring" | `pentest-tools/SKILL.md` — Pentest Swarm AI playbook: bug-bounty |
| "attack surface management/ASM" | `pentest-tools/SKILL.md` — Pentest Swarm AI playbook: external-asm |
| "red team/attack-defense exercise/HW" | `attack-chain/SKILL.md` — full attack chain orchestration (recon→breakthrough→privilege escalation→lateral movement→persistence) |
| "initial access/initial breakthrough/perimeter breakthrough" | `attack-chain/SKILL.md` — perimeter breakthrough stage |
| "close-range penetration/BadUSB/WiFi phishing" | `attack-chain/SKILL.md` — close-range penetration section |
| "stealth delivery/practical EDR bypass/Shellcode loader" | `attack-chain/SKILL.md` — EDR/AV bypass in the attack chain (practical delivery stage) |
| "phishing/social engineering/email phishing" | `attack-chain/SKILL.md` — phishing attack section |
| "supply chain attack" | `attack-chain/SKILL.md` — supply chain attack section |
| "trace cleanup/anti-forensics" | `attack-chain/SKILL.md` — trace cleanup section |
| "full penetration testing/full process" | `attack-chain/SKILL.md` — full-chain planning |
| "from external network to domain controller/intranet" | `attack-chain/SKILL.md` — cross-stage path orchestration |
| "attack surface assessment/attack path planning" | `attack-chain/SKILL.md` — path planning decision tree |
| "got a shell, what next/post-exploitation" | `attack-chain/SKILL.md` — plan follow-ups from the current foothold |
| "full intranet penetration process" | `attack-chain/SKILL.md` — lateral movement + privilege escalation + domain attacks |
| "msfconsole hangs/orphan processes/MSF invocation rules" | `pentest-tools/references/msf-protocol.md` — 3 correct MSF modes + 6 major errors |
| "redaction/placeholder/share payload/redact before writeup" | `field-journal/anonymization.md` — redaction placeholder specification |
| "Hydra/online brute force/SSH brute force" | `pentest-tools/SKILL.md` — online password brute force |
| "Nikto/Web server scanning" | `pentest-tools/SKILL.md` — Web vulnerability scanning |
| "Metasploit/msfconsole/exploit" | `pentest-tools/SKILL.md` — exploitation framework |
| "Wireshark/capture analysis/PCAP" | `digital-forensics/` or `protocol-reverse/` |
| "protocol reverse/Protobuf/custom protocol" | `protocol-reverse/SKILL.md` |
| "Ghidra/no IDA" | `ghidra-reverse/SKILL.md` |
| "Binary Ninja/Binja/HLIL/MLIL/Binary Ninja MCP" | `binary-ninja-reverse/SKILL.md` |
| "K8s/container escape/cloud security" | `cloud-k8s/SKILL.md` |
| "domain penetration/BloodHound/Certipy/Kerberoast" | `windows-ad/SKILL.md` |
| "forensics/Volatility/memory dump" | `digital-forensics/SKILL.md` |
| "code audit/SAST/Semgrep" | `code-audit/SKILL.md` |
| "open-source intelligence/threat intelligence/public X IOC enrichment" | `threat-intelligence/SKILL.md` — public posts are only unverified leads |
| "threat hunting/blue team/detection engineering" | `threat-hunting/SKILL.md` |
| "game reverse/IL2CPP/Unity" | `reverse-engineering/SKILL.md` + seed-014 |
| "WiFi/wireless penetration/aircrack" | `wifi-wireless/SKILL.md` |
| "browser extension/Chrome extension/crx" | `browser-extension-reverse/SKILL.md` |
| "industrial control/OT/ICS/SCADA/PLC" | `ot-ics/SKILL.md` |
| "macOS reverse/Mach-O" | `macos-reverse/SKILL.md` |
| "thick client/desktop client" | `thick-client/SKILL.md` |
| "Go reverse/Rust reverse" | `go-rust-reverse/SKILL.md` |
| "UART/JTAG/hardware debugging" | `hardware-security/SKILL.md` |
| "database security/Redis/Mongo" | `database-security/SKILL.md` |
| "phishing email/SPF/DKIM/DMARC" | `email-security/SKILL.md` |
| "SAML/OIDC/SSO federation" | `identity-federation/SKILL.md` |
| "SDR/RF/HackRF" | `radio-sdr/SKILL.md` |
| "BurpSuite/Web proxy/interception" | `pentest-tools/SKILL.md` — Web proxy |
| "Responder/LLMNR poisoning/NBT-NS" | `pentest-tools/SKILL.md` — intranet poisoning |
| "BloodHound/AD path/attack graph" | `pentest-tools/SKILL.md` — AD attack path visualization |
| "Certipy/AD CS/certificate attack" | `pentest-tools/SKILL.md` — AD Certificate Services attacks |
| "wfuzz/parameter fuzzing/Web Fuzz" | `pentest-tools/SKILL.md` — Web fuzzing |
| "GDB/GEF/debugging/breakpoints" | `reverse-engineering/tools.md` — dynamic debugging |
| "objdump/disassembly/ELF analysis" | `reverse-engineering/SKILL.md` — static analysis |
| "strings/string extraction" | `reverse-engineering/SKILL.md` — quick reconnaissance |
| "ProxyCat/proxy pool/IP rotation" | `pentest-tools/SKILL.md` — proxy management |
| "LLM security/AI security testing/Prompt injection testing" | `llm-security/SKILL.md` — complete OWASP LLM + ASI Top 10 framework |
| "LLM jailbreak/jailbreak/system prompt extraction" | `llm-security/references/prompt-injection-methodology.md` — five-level progressive injection |
| "Agent security/tool abuse/memory poisoning/goal hijacking" | `llm-security/references/agent-security-testing.md` — seven-stage Agent testing |
| "garak/PyRIT/AI red team" | `llm-security/SKILL.md` — LLM security toolchain |
| "API security testing/interface penetration" | `api-security/SKILL.md` — 10-stage API testing methodology |
| "GraphQL security/introspection attack/batch query bypass" | `api-security/references/rest-graphql-testing.md` — GraphQL specialty |
| "JWT attack/OAuth bypass/alg:none" | `api-security/references/jwt-oauth-testing.md` — JWT + OAuth testing |
| "BOLA/IDOR/BFLA/object-level authorization bypass" | `api-security/SKILL.md` — Phase 3 authorization testing |
| "supply chain security/SBOM/SCA/dependency scanning" | `supply-chain-security/SKILL.md` — six-layer supply chain governance |
| "CI/CD security/pipeline audit/build integrity" | `supply-chain-security/references/cicd-pipeline-security.md` — pipeline security |
| "container security/image scanning/Trivy/Cosign" | `supply-chain-security/SKILL.md` — container security section |
| "gitleaks/secret scanning/credential leakage" | `supply-chain-security/SKILL.md` — CI/CD pipeline security |
| "iOS reverse/IPA/Objective-C/Swift/Mach-O" | `mobile-reverse/SKILL.md` — iOS reverse + Frida/Objection |
| "Frida/Objection/dynamic instrumentation/SSL Unpinning" | `mobile-reverse/references/frida-objection-deep.md` — in-depth Frida usage |
| "Root detection bypass/jailbreak detection bypass/mobile anti-debugging" | `mobile-reverse/references/anti-detection-bypass.md` — multi-layer bypass |
| "mobile security testing/MSTG/OWASP Mobile" | `mobile-reverse/SKILL.md` — OWASP MASTG methodology |
| "YARA rules/Sigma rules/behavior detection rules" | `malware-analysis/references/yara-sigma-rules.md` — rule-writing methodology |
| "sandbox analysis/CAPE/Joe Sandbox/malware sandbox" | `malware-analysis/references/sandbox-orchestration.md` — sandbox orchestration |
| "anti-analysis/anti-sandbox/anti-debugging/VM detection" | `malware-analysis/references/anti-analysis-techniques.md` — 94 techniques |
| "IOC extraction/threat intelligence/malware analysis" | `malware-analysis/SKILL.md` — six-stage analysis workflow |
| "AI decompilation/LLM reverse/neural decompilation" | `reverse-engineering/references/ai-assisted-re.md` — AI-assisted reverse engineering |

| Tool | Related module |
|------|---------|
| IDA Pro (idapro_*) | `ida-reverse/` — MCP HTTP server + 72 tools |
| radare2 (r2/rabin2/rasm2) | `radare2/` — CLI + recon.ps1 |
| jadx / apktool | `apk-reverse/` — decode.ps1 / manifest-summary.ps1 |
| Frida | `reverse-engineering/tools-dynamic.md` |
| GDB / rr (general debugging) | `reverse-engineering/tools.md` |
| Ghidra (headless) | `reverse-engineering/tools.md` + Ghidra MCP (free IDA alternative, can be auto-registered via bootstrap) |
| Binary Ninja / binary-ninja-mcp | `binary-ninja-reverse/` — commercial GUI/API + explicitly enabled community MCP loopback bridge |
| Python 3 standard library | `case-review/`: read-only case Evidence graph review |
| angr / Qiling / Unicorn | `reverse-engineering/tools-dynamic.md` |
| BinDiff / Diaphora | `reverse-engineering/tools-advanced.md` |
| anything-analyzer MCP | MCP server on port 23816 (browser+HTTP capture+AI analysis) |
| jshookmcp | Complementary MCP surface for `js-reverse/`, suited to browser/CDP/Hook/Network/SourceMap/AST scenarios; must be downloaded first and enabled in the MCP client |
| agent-browser / Playwright | `browser-automation/` — browser automation (open, click, fill forms, scrape, screenshot) |
| OpenReverse (UIA/CUA) | `browser-automation/` — Windows desktop application automation + network observation (mitmproxy) |
| LLM symbol migration / BinDiff alternative | `binary-diff/` — cross-version bulk symbol migration (DeepSeek/GPT) |
| BinDiff / Diaphora / ghidriff / DeepDiff (offensive side) | `patch-diff-exploit/` — locate the vulnerability from a patch→weaponization |
| binwalk v3 / unblob / EMBA / Firmadyne / FAT | `firmware-pentest/` — firmware extraction/automated audit/emulation |
| pwntools / GEF / pwndbg / ROPgadget / Ropper / one_gadget / libc-database | `pwn-chain/` — RE→working exploit |
| SysWhispers3 / Hell's Gate / pe-sieve / API Monitor | `edr-bypass-re/` — EDR bypass research and implementation |
| Nmap / Masscan | `pentest-tools/` — port scanning, service identification |
| Nuclei / ZAP / Nikto | `pentest-tools/` — vulnerability scanning |
| SQLMap / FFUF / Gobuster | `pentest-tools/` — Web penetration (injection/brute force) |
| SSTImap | `pentest-tools/` — SSTI automatic detection and exploitation (Kali 2026.1: `apt install sstimap`) |
| XSStrike | `pentest-tools/` — advanced XSS scanning (Kali 2026.1: `apt install xsstrike`) |
| WPProbe | `pentest-tools/` — WordPress plugin enumeration (Kali 2026.1: `apt install wpprobe`) |
| Hashcat / John / Hydra | `pentest-tools/` — password cracking |
| Metasploit / Impacket | `pentest-tools/` — exploitation framework |
| MetasploitMCP | `pentest-tools/` — Metasploit MCP interface (Kali 2026.1: `apt install metasploitmcp`) |
| mcp-kali-server | `pentest-tools/` — official Kali MCP, AI directly calls terminal tools (`apt install mcp-kali-server`) |
| HexStrike AI | `pentest-tools/` — 150+ security-tool MCP automation (Kali 2025.4: `apt install hexstrike-ai`) |
| Pentest Swarm AI | `pentest-tools/` — swarm-intelligence autonomous penetration framework, stigmergic blackboard coordinating multiple agents (`go install` or Docker) |
| AdaptixC2 | `pentest-tools/` — post-exploitation and adversarial emulation framework (Kali 2026.1: `apt install adaptixc2`) |
| Atomic-Operator | `pentest-tools/` — Atomic Red Team test execution (Kali 2026.1) |
| Coercer | `pentest-tools/` — Windows authentication coercion/NTLM relay (`apt install coercer`) |
| NetExec (nxc) | `pentest-tools/` — network service enumeration and exploitation, successor to CrackMapExec (preinstalled on Kali) |
| evil-winrm-py | `pentest-tools/` — Python WinRM remote execution (Kali 2025.4) |
| Fluxion / aircrack-ng | `pentest-tools/` — WiFi security audit and cracking (aircrack-ng preinstalled on Kali, fluxion added in 2026.1) |
| Responder | `pentest-tools/` — LLMNR/NBT-NS/MDNS poisoning (preinstalled on Kali) |
| BloodHound | `pentest-tools/` — AD attack path visualization (`apt install bloodhound`) |
| Certipy | `pentest-tools/` — AD Certificate Services attacks (`apt install certipy-ad`) |
| CrackMapExec / NetExec | `pentest-tools/` — network service enumeration (nxc is the successor to CME, preinstalled on Kali) |
| wfuzz | `pentest-tools/` — Web parameter fuzz testing (preinstalled on Kali) |
| Wireshark / tshark | `pentest-tools/` — network protocol analysis and PCAP parsing (preinstalled on Kali) |
| BurpSuite | `pentest-tools/` — Web proxy, interception, vulnerability scanning (Community edition preinstalled on Kali) |
| BurpSuite MCP | `pentest-tools/` — 63-tool AI full control (proxy history/Intruder/Repeater/Scanner/Collaborator), see `references/burpsuite-mcp-guide.md` |
| ProxyCat | `pentest-tools/` — proxy pool management and IP rotation |
| objdump / strings / file | `reverse-engineering/` — basic static analysis (preinstalled on Kali) |
| Cobalt Strike / Sliver / Havoc / Mythic | `pentest-tools/` — C2 framework tools (same module as AdaptixC2) |
| Rubber Ducky / WiFi Pineapple / Proxmark3 | `attack-chain/` — close-range penetration hardware |
| pentestMCP (Docker) | `pentest-tools/` — 20+ tools one-click MCP |
| Mermaid / Graphviz / PlantUML | `diagram-generator/` — diagram generation (flowchart/sequence diagram/architecture diagram/attack path) |
| garak / PyRIT / promptfoo | `llm-security/` — LLM security testing (100+ injection probes/multi-turn orchestration) |
| Vespasian / Entropy / api.sh | `api-security/` — API discovery and attack scenario generation |
| jwt_tool | `api-security/` — comprehensive JWT testing (alg:none/key confusion/kid injection) |
| FireTail / Escape DAST | `api-security/` — GraphQL specialty + business logic security |
| OSV-Scanner / Trivy / Syft | `supply-chain-security/` — SBOM generation + SCA scanning |
| OWASP Dependency-Track | `supply-chain-security/` — enterprise continuous SCA monitoring |
| Gitleaks / truffleHog | `supply-chain-security/` — secret/credential scanning |
| Cosign / SLSA | `supply-chain-security/` — build signing and provenance |
| Frida / Objection | `mobile-reverse/` — dynamic instrumentation + Frida Gadget injection |
| JADX / apktool / MobSF | `mobile-reverse/` — Android static analysis |
| class-dump / jtool2 / Hopper | `mobile-reverse/` — iOS static analysis |
| CAPE Sandbox / ASD Azul | `malware-analysis/` — sandbox automated orchestration |
| YARA / FLOSS | `malware-analysis/` — pattern matching + string deobfuscation |
| Sigma / Sigma CLI | `malware-analysis/` — SIEM behavior detection rules |
| pe-sieve / Detect It Easy | `malware-analysis/` — process scanning + packer detection |
| LLM4Decompile / Glaurung | `reverse-engineering/` — AI-assisted decompilation |

When you need to confirm whether a local tool is available, where its path is, and which script calls it, uniformly check `tool-index.md`; do not guess paths ad hoc.

---

## Handling when routing does not match

If the current task matches nothing in all the tables above, **do not force it into an existing skill**; follow this process:

1. First confirm whether it is an edge case of an existing skill (the existing skill can be extended to cover it)
2. If it is genuinely a new type, proactively propose a new skill to the user:
   - Explain the proposed skill name and the scenarios it covers
   - Explain the toolchain it needs
   - Explain its relationship to existing skills
3. After the user confirms, proceed with the addition following the `CONTRIBUTING.md` process
4. After the addition is complete, update this routing matrix

**The AI does not need to wait for the user to discover the gap. Routing failure itself is the signal to add a new skill.**

## Path crossing (cross-module scenarios)

Some tasks span multiple modules; the following are common path crossings:

```
APK 逆向路径：
  apk-reverse/scripts/decode.ps1 → Java 层分析
  ↓ 如果核心在 .so
  ida-reverse/ 或 radare2/ → so 分析
  ↓ 如果需动态验证
  apk-reverse/scripts/frida-run.ps1 → Frida Hook

前端 JS 逆向路径：
  js-reverse/Observe → 定位目标请求
  ↓ 需要更强的浏览器/CDP/Hook/Network 面
  jshookmcp → 做页面运行时采样、断点、拦截、SourceMap/AST 辅助
  ↓ 确认入口函数后
  js-reverse/Rebuild → Node 本地复现
  ↓ 需要补环境
  js-reverse/references/env-patching.md

二进制逆向路径：
  radare2/scripts/recon.ps1 → 快速侦察
  ↓ 深度分析
  ida-reverse/ → IDA 反编译
  ↓ 动态验证
  reverse-engineering/tools-dynamic.md → Frida/GDB

CTF 竞赛路径（通过 CTF-Sandbox-Orchestrator）：
  ctf-sandbox-orchestrator/SKILL.md → 建立沙盒模型
  ↓ 按主导证据面路由
  competition-web-runtime/ 或 competition-reverse-pwn/ 或 competition-identity-windows/
  ↓ 走不通时回总控
  ctf-sandbox-orchestrator → 重新路由

Cookie HMAC 密钥复用 → 后台认证绕过：
  competition-web-runtime/references/cookie-hmac-key-reuse-auth-bypass.md
  ↓ 适用场景
  URL 含 access token、签名 Cookie、后台 admin_session 共用同一密钥

固件渗透路径：
  firmware-pentest/references/extraction-methodology.md → 提取文件系统
  ↓ 拿到二进制
  firmware-pentest/references/emba-automated-analysis.md → EMBA 自动审计找已知 CVE
  ↓ 已知 CVE 不够 / 想找 0-day
  firmware-pentest/references/emulation-and-fuzz.md → Firmadyne 仿真 + AFL++ fuzz
  ↓ 找到 crash
  pwn-chain/references/stack-pwn.md 或 heap-pwn.md → 写 exploit
  ↓ 打实机
  attack-chain/SKILL.md → 整合进攻击链

N-day 武器化路径：
  patch-diff-exploit/references/patch-tuesday-workflow.md → 取补丁前后二进制
  ↓ 对齐符号
  patch-diff-exploit/references/diff-tools-comparison.md → BinDiff/ghidriff/Diaphora 选型
  ↓ 定位变更
  patch-diff-exploit/references/root-cause-and-poc.md → LLM 辅助根因 + 写 PoC
  ↓ 武器化
  pwn-chain/SKILL.md（构造稳定 exploit）+ pentest-tools/references/msf-protocol.md（Metasploit 模块化）

红队投递路径：
  attack-chain/SKILL.md → 选阶段
  ↓ 需要绕 EDR
  edr-bypass-re/references/hook-survey.md → 识别目标 EDR 的 hook
  ↓ 选绕过技术
  edr-bypass-re/references/unhook-techniques.md → 直接 syscall / Hell's Gate
  edr-bypass-re/references/telemetry-blinding.md → ETW patch / AMSI patch
  ↓ 本地验证
  pe-sieve / API Monitor → 确认 unhook 干净
  ↓ 投递
  回到 attack-chain 后渗透阶段
```
