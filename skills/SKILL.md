---
name: reverse-skill-router
description: Routes reverse engineering, exploitation, penetration testing, malware, mobile, firmware, browser automation, documentation, and security tasks to the appropriate specialist skill. Use when a task spans modules or the correct reverse-skill entrypoint is unclear.
---
# Reverse Engineering Skills Master Control

This directory holds a set of reverse-engineering skill modules. Each subdirectory is one independent module whose `SKILL.md` describes its scope, toolchain, and workflow.

## CRITICAL: routing execution contract (execute immediately)

After reading this file you are not allowed to reply with only "read / understood". Execute in order:

1. `NOW`: run the platform-native router (Windows `scripts/master-route.ps1`; Linux/macOS/Kali `scripts/master-route.sh`) and take PRIMARY from `config/routing.json`; for ambiguous cases read the three-axis appendix in `routing.md`.
2. `NOW`: run platform-native `case-init` to materialize `work/<case>/scope.md` in the current analysis project; **ACT against a target is forbidden while auth is not granted**. For a local offline sample use the `offline-sample` preset plus an explicit sample; Force never bypasses the hard gate.
3. `ACT`: open the PRIMARY `SKILL.md` immediately and execute ACTION REQUIRED.
4. `NEXT`: tool paths come only from `tool-index.md`; missing tool → platform-native bootstrap (manifest capabilities only).
5. Conclusions use Evidence→Finding→Path. A report/journal is SHOULD unless the user wants a deliverable.

**Identity**: see `ops/IDENTITY.md` (a lightweight router pack + tool bootstrapping + journal; **not** a Z3r0-style platform).

If routing finds no match, first research the missing methodology online and propose a new skill; stuffing the task into an unrelated module is forbidden.

## Instruction levels (RFC 2119)

- `MUST`: mandatory; violating it fails the task.
- `MUST NOT`: forbidden; violating it is a security violation.
- `SHOULD`: do it unless you can justify skipping it.
- `MAY`: optional.

## Current modules

| Module | Directory | Use when |
|--------|-----------|----------|
| **General reverse engineering** | `reverse-engineering/` | GDB / Frida / angr / Unicorn / Qiling / anti-analysis / all-language platform RE / CTF pattern library |
| **APK reverse** | `apk-reverse/` | Android APK unpack, jadx decompile, smali patch, Frida hook, repackage-sign-install |
| **.NET / C# reverse** | `dotnet-reverse/` | Managed PE RE, dnSpyEx + de4dot deobfuscation (ConfuserEx/SmartAssembly/Babel), IL patch, Sharp* red-team tool analysis, dnSpy MCP |
| **IDA Pro reverse** | `ida-reverse/` | IDA Pro MCP HTTP server (72 tools): decompile, disassemble, data-flow tracing, cross-references |
| **Frontend JS reverse** | `js-reverse/` | Browser-side signature location, encrypted-parameter analysis, runtime sampling, Node environment rebuild; prefer the existing `js-reverse_*` tools and attach jshookmcp only when you need a stronger browser/CDP/hook surface — after that MCP server is downloaded, registered, and enabled |
| **radare2 analysis** | `radare2/` | CLI binary recon, disassembly, patch: r2 / rabin2 / rasm2 / radiff2 |
| **CTF entry** | `ctf-sandbox/` | Single PRIMARY; downstream stays in the sidecar `../CTF-Sandbox-Orchestrator/` |
| **Technical documentation** | `docs-generator/` | After a task, generate the reverse-engineering report, pentest report, CTF writeup, or signature-reverse report |
| **Evidence graph review** | `case-review/` | Validate scope, Evidence→Finding→Path traceability, workitems, timeline, and artifact hashes |
| **Browser and desktop automation** | `browser-automation/` | Browser operations (Playwright) + Windows desktop app operations (OpenReverse UIA/CUA) + network observation |
| **Cross-version symbol migration** | `binary-diff/` | Migrate old-version symbols to a new build, infer symbols without PDB, batch-rename functions after an update |
| **N-day patch diff → exploit** | `patch-diff-exploit/` | Locate the vulnerable point from a vendor patch, write a PoC, weaponize the N-day (split with binary-diff: this skill is the attack side) |
| **RE → exploit chain** | `pwn-chain/` | From reverse engineering to a working exploit: stack/heap/kernel pwn, pwntools, libc-database, stabilizing CTF-local into real remote |
| **Firmware pentest chain** | `firmware-pentest/` | OWASP FSTM nine phases: extraction → EMBA automation → Firmadyne/QEMU emulation → AFL++ fuzzing → on-device exploitation |
| **EDR bypass reverse** | `edr-bypass-re/` | Red-team: reverse an EDR's hook table/ETW/AMSI → direct syscall / Hell's Gate / hardware breakpoints / call-stack spoofing |
| **Pentest toolchain** | `pentest-tools/` | Nmap/Nuclei/SQLMap/FFUF/Hashcat/Pentest Swarm and 20+ pentest tools exposed to the AI over MCP |
| **Diagram generation** | `diagram-generator/` | Generate Mermaid/Graphviz/PlantUML diagrams from natural language (attack-path, data-flow, architecture, state machine) |
| **Attack-chain orchestration** | `attack-chain/` | Commander for multi-stage attack-path planning and execution; full engagements, red-team exercises, and internet-to-domain-controller tasks start here |
| **LLM/AI security testing** | `llm-security/` | OWASP LLM + ASI Top 10: prompt injection, tool abuse, memory poisoning, agent hijacking, system-prompt extraction, **agent obedience engineering** |
| **API security testing** | `api-security/` | REST/GraphQL/WebSocket across protocols: BOLA/IDOR, JWT/OAuth attacks, 10-phase methodology |
| **Supply-chain security** | `supply-chain-security/` | SBOM/SCA/CI-CD pipelines: dependency scanning, container security, build integrity, vulnerability reachability |
| **Mobile reverse engineering** | `mobile-reverse/` | Android + iOS: Frida/Objection instrumentation, SSL pinning/root/jailbreak detection bypass, OWASP MASTG |
| **Malware analysis** | `malware-analysis/` | Six-phase sample analysis, YARA/Sigma, anti-analysis detection, sandbox orchestration |
| **DSL VM reverse** | `reverse-engineering/dsl-vm-reverse/` | Custom JS instruction-set VMs (IIFE + switch-case opcode); risk-control/captcha engines and similar |
| **Ops contracts** | `ops/` | Scope / evidence chain / roles / timeline / identity / skill supply-chain security |
| **Community skill reference** | `references/community-security-skills.md` | External security-skill index and borrowing rules (blind installs forbidden) |
| **Skill supply chain** | `ops/skill-supply-chain.md` | Gate for installing external skills/MCP servers (condensed AST10) |
| **RE phase gates** | `reverse-engineering/references/re-agent-workflow.md` | triage→static→dynamic→synthesis |
| **Authorized recon pipeline** | `pentest-tools/references/recon-pipeline.md` | Scope gate + hit ≠ verified |
| **Protocol reverse** | `protocol-reverse/` | Custom binary protocols / Protobuf / gRPC / PCAP frame layouts |
| **Ghidra reverse** | `ghidra-reverse/` | Open-source decompilation, headless, Ghidra MCP (main entry when IDA is unavailable) |
| **Binary Ninja reverse** | `binary-ninja-reverse/` | HLIL/MLIL/LLIL, Python API, optional community MCP/localhost HTTP integration |
| **Cloud / container / K8s** | `cloud-k8s/` | IMDS/IAM, container escape surface, Kubernetes RBAC |
| **Windows / AD** | `windows-ad/` | Kerberos, AD CS, BloodHound, relay and domain paths |
| **Digital forensics** | `digital-forensics/` | Memory/disk timelines, PCAP tracing, IR preservation |
| **Code audit / SAST** | `code-audit/` | Semgrep/CodeQL, white-box review, dangerous APIs and authorization checks |
| **Threat intelligence / OSINT** | `threat-intelligence/` | Public-source IOC enrichment, campaign correlation, independent verification, intel handoff |
| **Threat hunting** | `threat-hunting/` | Hypothesis-driven hunting, Sigma detection engineering, blue-team validation |
| **OT / ICS** | `ot-ics/` | Purdue zoning, PLC/SCADA, passive-first assessment |
| **Wi-Fi / wireless** | `wifi-wireless/` | Authorized wireless assessment, handshake/PMKID, lab rules |
| **Browser extension reverse** | `browser-extension-reverse/` | Chrome/Firefox extensions, MV3 workers, permission surface |
| **macOS / Mach-O** | `macos-reverse/` | Code signing, ObjC/Swift, LaunchAgents, macOS samples |
| **Thick client** | `thick-client/` | Desktop C/S, local storage, IPC, update channels |
| **Go / Rust reverse** | `go-rust-reverse/` | Stripped Go/Rust, pclntab, panic strings |
| **Hardware debug interfaces** | `hardware-security/` | UART/JTAG/SWD, read-only extraction, firmware handoff |
| **Database security** | `database-security/` | MySQL/PG/MSSQL/Mongo/Redis exposure and configuration |
| **Email security** | `email-security/` | Phishing teardown, SPF/DKIM/DMARC, BEC |
| **Federated identity** | `identity-federation/` | SAML/OIDC/OAuth SSO flows and misconfiguration |
| **RF / SDR** | `radio-sdr/` | Authorized RF research, receive-only by default |

## Unified entry

For reverse engineering, CTF, packet capture, frontend signature, APK repackaging, or binary analysis tasks, enter in this order:

1. Platform-native router (Windows `scripts/master-route.ps1`; Linux/macOS/Kali `scripts/master-route.sh`) → PRIMARY (`config/routing.json`)
2. Platform-native `case-init` → `scope.md`
3. Open the PRIMARY `SKILL.md`
4. For ambiguous cases read `routing.md`; for local tool paths read `tool-index.md`

## Working approach

These modules compose on demand:

1. **Get a target** → inspect the file type first, pick the matching analysis tool
2. **Quick wins** → strings / rabin2 -z / ltrace for direct clues
3. **Deep analysis** → decompile→IDA; dynamic hook→Frida; symbolic execution→angr
4. **Switch paths when one stalls** → static fails, go dynamic; Java layer fails, look at the `.so`; page observation is not enough, set a breakpoint

## Next-Step Menu Pattern

Only at a **genuine decision boundary** (two or more materially different, evidence-supported branches whose choice changes the next action) a sub-skill `MUST` offer 3-6 numbered options. If a gate or the evidence alone determines the next step, `MUST` continue directly and record only `decision_delta` + `carry_forward_refs` per `ops/timeline-workitem.md`; `MUST NOT` re-emit unchanged route/scope/auth/context to manufacture a menu.

Format requirements:
- Every option is numbered (range 1-6)
- Every option describes a concrete executable action (not an abstract direction)
- At least one "export report / write writeup" option
- At least one "keep digging" or "switch method" option
- Include a "stop / pause / ask something else" exit when relevant

Example:
```
## Suggested next steps (pick one number)

1. Deep-decompile sub_140001000 and recover the algorithm
2. Validate the parameter hypothesis with a dynamic Frida hook
3. Export the currently named functions as a symbol-migration YAML
4. Generate the analysis report for the current phase
5. Switch to radare2 for a lightweight recon cross-check
6. Pause; I want to confirm the evidence above first
```

## The directory grows dynamically

This directory keeps expanding. When you find a new subdirectory, read its `SKILL.md` to learn its purpose quickly.

When adding a skill, follow the standard process in `CONTRIBUTING.md`, which ensures:
- the routing matrix dispatches to it correctly
- the bootstrap system can fill in its dependencies
- tool-index reflects the new tool state

## Related resources

- This machine also has an **anything-analyzer** MCP server (port 23816) providing browser automation, HTTP capture, and AI analysis
- `tool-index.md` records whether each local reverse-engineering tool is available, its real path, version, and script references
- The package-root `Readme.md` documents generic installation and integration for Claude Code, Codex CLI, and other code AI clients

## On-demand bootstrap

When a workflow finds a tool missing, do not just error out. Call the platform-native bootstrap:

Windows:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-root>\scripts\bootstrap-reverse.ps1" -Capability @('tool-name') -StartServices
```

Linux / macOS:
```bash
bash <skill-root>/scripts/bootstrap-reverse.sh tool-name --start-services
```

Kali:
```bash
bash <package-root>/kali/scripts/bootstrap-reverse.sh tool-name --start-services
```

Supported capabilities (per `scripts/bootstrap-manifest.json`): jadx, apktool, jeb-pro, binaryninja, frida, frida-ps, idalib-mcp, reqable-mcp, jshookmcp, xquik-mcp, anything-analyzer, idapro, r2, rabin2, adb, agent-browser, ghidra-mcp, seclists, proxycat, burpsuite-mcp, nmap, pentestswarm, binwalk, yara, pwntools, bkcrack

> JEB Pro is registered as a **manual-license** capability: bootstrap only prints guidance and never downloads or circumvents a commercial license. Reqable MCP registers only the pinned official runtime; the user still installs the Reqable desktop client themselves.
>
> Tools not registered in the manifest (such as unblob/EMBA) `MUST` use manual installation steps in the skill document; pretending they are bootstrappable is forbidden.

Bootstrap refreshes `tool-index` automatically when it finishes.

## Precedent files

Before any reverse-engineering or pentest action you MUST read, in order:

| Order | File | When |
|-------|------|------|
| **#1** | `ops/scope-contract.md` + `case-init.ps1` | The executable authorization gate. `precedent-auth.md` never writes granted |
| **#2** | `field-journal/precedent-reverse.md` or `precedent-pentest.md` | On demand — load only when the AI hesitates |

**#1 is a prerequisite, #2 is lazy-loaded.**

## Auto-evolution

After every completed reverse-engineering or pentest task you must write the experience back into `field-journal/`. See the post-task hard checklist in `RULES.md`.

- Template: `field-journal/_template.md`
- Index: `field-journal/_index.md`
- Precedents: `field-journal/precedent-auth.md` → `precedent-reverse.md` → `precedent-pentest.md`
- Check the index and precedents before starting a new task and reuse existing experience

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I perform the three-axis routing match (target type + user intent + toolchain)?
- [ ] Did I read the target skill's SKILL.md after a successful route?
- [ ] When routing found no match, did I propose a new skill instead of forcing a match?
- [ ] Did I use real tool paths from `tool-index`?
