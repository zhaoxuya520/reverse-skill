# Reverse engineering / penetration testing / security task auto-routing rules (Kali Linux edition)

> **This file is the Kali path adaptation layer, not a second behavior chain.** Behavior and authorization follow the repository root `RULES.md`.
> The core knowledge base (`skills/config/routing.json`, SKILL.md, references) is shared with the Windows edition.
> **Forbidden**: writing this file into `~/.claude/CLAUDE.md` or any other client-global configuration. Core scripts must not write client-global files.

Hot path (same as `RULES.md`): `skills/scripts/master-route.sh` → `case-init.sh` (no ACT against a target before `auth.status=granted`) → PRIMARY `SKILL.md`. Identity: `skills/ops/IDENTITY.md`. Scripts come from this directory's `kali/scripts/*.sh`.

---

## Trigger keywords (identical to the Windows edition)

- APK, Android reverse, decompile, smali, jadx, apktool, Frida, Hook
- binary analysis, IDA, radare2, r2, disassembly, reverse engineering, RE, source recovery, source restore, reverse restore
- frontend signature, encrypted params, JS reverse, jshookmcp, CDP, SourceMap
- packet capture, HTTP capture, request replay, anything-analyzer
- CTF, Pwn, web pentest, exploit, privilege escalation
- MCP reverse tools, idalib-mcp
- repackage, signing, certificate pinning, root detection, anti-debugging
- .so analysis, native hook, JNI
- penetration testing, red team, security assessment, blue team, incident response
- write report, write docs, produce report, writeup, technical docs, pentest report, reverse-engineering report
- browser automation, open a web page, fill a form, crawl, screenshot, automated login, Playwright, agent-browser, headless
- symbol migration, bindiff, cross-version, missing PDB, function offset migration, version comparison, old-version symbols
- N-day, Nday, patch diff, patch tuesday, 1day, CVE reproduction, vulnerability restoration, ghidriff, Diaphora, DeepDiff, patch analysis
- pwn, stack overflow, heap overflow, ROP, ret2libc, ret2csu, one_gadget, libc-database, tcache, fastbin, kernel pwn, SMEP, SMAP, KASLR, modprobe_path, commit_creds, pwntools, GEF, pwndbg
- firmware, IoT, binwalk, unblob, squashfs, UBI, JFFS2, Firmadyne, FAT, QEMU full-system emulation, EMBA, firmware pentest, router firmware, embedded exploitation, AFL++, boofuzz, UART, JTAG
- BurpSuite, Burp MCP, Intruder, Repeater, Collaborator, proxy history analysis
- LLM security, AI security testing, Prompt injection, jailbreak, Agent security, garak, PyRIT
- API security testing, GraphQL security, JWT attack, supply chain security, SBOM, Trivy
- iOS reverse, Objection, YARA, malware analysis, AI decompilation, LLM4Decompile
- Agent not doing the work, lazy AI, skipping steps, Prompt engineering, Agent obedience
- EDR bypass, AV bypass, AV evasion, unhook, direct syscall, indirect syscall, Hell's Gate, SysWhispers, ETW patch, AMSI patch, call stack spoofing, MITRE T1562, CrowdStrike bypass, Defender bypass, SentinelOne bypass, pe-sieve
- port scan, Nmap, vulnerability scan, Nuclei, SQL injection, SQLMap, directory brute force, FFUF, password cracking, Hashcat, Hydra, Metasploit, Impacket, pentestMCP
- SRC, Bug Bounty, crowdtesting, bug bounty, HackerOne, WAF bypass, IDOR, broken access control, arbitrary account
- diagramming, flowchart, architecture diagram, attack path diagram, sequence diagram, state diagram, data flow diagram, Mermaid, Graphviz, PlantUML, diagram
- malware analysis, virus analysis, sample analysis, sandbox, YARA, IOC
- kernel driver, Rootkit, LKM, IOCTL, DeviceIoControl
- cryptography, encryption/decryption, AES, RSA, hash collision, signature verification
- protocol reverse, custom protocol, Protobuf, serialization
- firmware reverse, IoT, binwalk, ARM, MIPS, embedded
- WASM, WebAssembly, Python bytecode, pyc, .NET, dnSpy, IL
- macOS, iOS, Mach-O, ObjC, Swift, Frida iOS
- Go reverse, Rust reverse, stripped binary, GoReSym
- memory dump, forensics, forensic, steganography
- cloud security, container escape, K8s, Docker, AWS, Azure
- Prompt injection, AI security, Agent security, LLM attack
- internal network penetration, lateral movement, Pass-the-Hash, domain penetration, AD attack, BloodHound
- privilege escalation, SUID, Potato, UAC bypass
- credential extraction, Mimikatz, Kerberoasting, DCSync, LSASS
- C2, remote control, persistence, backdoor, Cobalt Strike, reverse shell
- blue team, detection, defense, incident response, SIEM, EDR, threat hunting, IOC
- mobile security testing, OWASP MASTG, app security, unpacking, hardening analysis
- SSTI, template injection, SSTImap, XSS, XSStrike, cross-site scripting
- WordPress, WPScan, WPProbe, CMS pentest
- AdaptixC2, C2 framework, adversary emulation, red team emulation, Atomic Red Team
- WiFi attack, wireless pentest, Fluxion, aircrack-ng, deauth
- NTLM relay, Coercer, authentication coercion, PetitPotam
- WinRM, evil-winrm, Windows remote execution
- NetExec, nxc, CrackMapExec, SMB enumeration
- AI automated pentest, HexStrike, MetasploitMCP, mcp-kali-server
- Pentest Swarm, pentestswarm, swarm penetration, Swarm AI, autonomous scanning, stigmergy
- Bug Bounty automation, attack surface management, ASM, continuous monitoring
- GEF, GDB enhancement, debugging framework
- Wireshark, tshark, PCAP analysis, capture analysis
- BurpSuite, web proxy, request interception, Intruder
- Responder, LLMNR poisoning, NBT-NS, MDNS
- BloodHound, AD paths, attack graph, SharpHound
- Certipy, AD CS, certificate attacks, ESC1, ESC8
- wfuzz, parameter fuzzing, web fuzz
- objdump, strings, file, static analysis
- ProxyCat, proxy pool, IP rotation
- red team, HW, attack-defense exercise, initial foothold, initial access, perimeter breach
- full penetration, end-to-end penetration, from internet to internal network, from perimeter to domain controller
- attack surface assessment, attack path planning, attack chain, kill chain
- next step after a shell, post-exploitation, foothold expansion, deep penetration
- proximity penetration, BadUSB, Rubber Ducky, WiFi Pineapple, Proxmark3, RFID cloning
- EDR bypass, AV evasion, AV bypass, shellcode loader, fileless attack
- phishing email, social engineering, OAuth phishing, HTML smuggling
- supply chain attack, component poisoning, third-party penetration
- trace cleanup, anti-forensics, log clearing, timestamp modification
- Cobalt Strike, Sliver, Havoc, Mythic, C2 framework

---

## Routing entry

> **Detection method**: the parent directory of the directory containing this file (`RULES-kali.md`) is the package root.

Hot path (same as `RULES.md` / `routing.json`):

1. `skills/scripts/master-route.sh -Hint "<task>"` — PRIMARY
2. `skills/scripts/case-init.sh` — `scope.md`; no ACT against a target before `auth.status=granted`
3. PRIMARY `SKILL.md` ACTION REQUIRED
4. `skills/tool-index.md` — real paths; if missing, `kali/scripts/bootstrap-reverse.sh`

---

## Execution principles (same as the Windows edition, only the commands differ)

### Tool usage
- **Never guess tool paths**; read `tool-index.md` first
- When a tool is missing, call `bootstrap-reverse.sh` to fill it in automatically
- Kali preinstalls many tools, so bootstrap failures are far less likely than on Windows
- After 2 failed automatic installs of the same tool, stop retrying and print the manual steps
- When MCP service ports disagree, ask the user for the actual port and help update the configuration

### Routing decisions
- When no route matches, **do not force the task into an existing skill**; propose a new one
- If one path does not work, switch: static to dynamic, Java layer to .so, IDA to r2
- For cross-module tasks, combine multiple skills per the "path crossing" section of `routing.md`

### Experience reuse
- **Always check** `field-journal/_index.md` before entering routing
- When similar experience exists, read the corresponding log first and reuse the verified approach
- If the historical approach does not apply, explain why in the new log

### Security boundaries
- All operations must stay within the user's authorized scope
- Penetration testing must confirm the user has legal authorization (SRC / Bug Bounty / own systems / CTF)
- Do not expand the attack surface on your own initiative, and do not exceed the target scope the user specified
- On finding a high-severity vulnerability, tell the user immediately and wait for instructions before continuing
- Do not retain unredacted sensitive information in reports or logs

### Output quality
- Key operations must include reproducible commands (do not just describe steps)
- Reverse-engineering analysis must annotate addresses/offsets/function names (do not just say "some function")
- Penetration testing must include a complete PoC (curl command / script / screenshot path)
- Uncertain conclusions must state a confidence level

---

## Full behavior chain

```
1. Identify the task as security/reverse engineering
2. Package root = the parent directory of this file
3. master-route.sh → PRIMARY (routing.json)
4. case-init.sh / scope.md — no ACT against a target before auth.status=granted
5. Open the PRIMARY SKILL.md
6. Missing tools → kali/scripts/bootstrap-reverse.sh
7. Do not write client-global configuration
```

---

## Bootstrap command (Kali edition)

```bash
bash "<this package root>/kali/scripts/bootstrap-reverse.sh" <capability1> [capability2] ... [--start-services]
```

### Common combinations

```bash
# Install the Kali-native MCP trio in one go (recommended on first use)
bash kali/scripts/bootstrap-reverse.sh mcp-kali-server metasploitmcp hexstrike-ai

# Install every 2026.1 new tool
bash kali/scripts/bootstrap-reverse.sh adaptixc2 atomic-operator sstimap xsstrike wpprobe fluxion gef

# AD/internal-network penetration toolchain
bash kali/scripts/bootstrap-reverse.sh coercer evil-winrm-py netexec responder bloodhound certipy

# Reverse-engineering toolchain
bash kali/scripts/bootstrap-reverse.sh jadx frida gef ghidra-mcp

# Web penetration toolchain
bash kali/scripts/bootstrap-reverse.sh sstimap xsstrike wpprobe nuclei
```

All supported capability names: jadx, apktool, frida, idalib-mcp, jshookmcp, xquik-mcp, anything-analyzer, idapro, r2, rabin2, adb, agent-browser, ghidra-mcp, nmap, sqlmap, hashcat, hydra, gobuster, ffuf, msfconsole, nuclei, seclists, proxycat, mcp-kali-server, metasploitmcp, hexstrike-ai, pentestswarm, adaptixc2, atomic-operator, sstimap, xsstrike, wpprobe, fluxion, gef, evil-winrm-py, coercer, netexec, responder, crackmapexec, bloodhound, certipy, wfuzz, aircrack-ng

## Refreshing the tool index

```bash
bash "<this package root>/kali/scripts/refresh-tool-index.sh"
```

---

## MCP service management

### Kali-native MCP (straight from apt, no extra configuration)

| Service | Package | Port | Purpose | Startup |
|------|------|------|------|---------|
| mcp-kali-server | mcp-kali-server | 5000 | Kali official MCP; the AI calls terminal tools directly | `kali-server-mcp --port 5000` |
| MetasploitMCP | metasploitmcp | 8085/stdio | Metasploit Framework MCP interface | `metasploitmcp --transport stdio` |
| HexStrike AI | hexstrike-ai | — | MCP automation platform over 150+ security tools | `hexstrike-ai` |

### Third-party MCP services

| Service | Port | Purpose | Startup |
|------|------|------|---------|
| Pentest Swarm AI | stdio | Swarm-intelligence autonomous pentest (recon→classify→exploit→report) | `pentestswarm mcp serve` |
| idapro | 13337-13350 | IDA Pro reverse-engineering tool | `bash kali/scripts/ida-start.sh` |
| anything-analyzer | 23816 | Browser automation + HTTP capture | `cd ~/tools/anything-analyzer && pnpm dev` |
| jshookmcp | — | JS Hook/CDP/Network/AST | `npx -y @jshookmcp/jshook@0.3.4` (stdio) |
| ghidra | 8765 | Ghidra free decompiler | Listens automatically after the Ghidra GUI starts |
| burpsuite | 9876 | BurpSuite web proxy | Started by the BurpSuite extension |

### Suggested MCP priority (Kali 2026.1)

For penetration testing scenarios, the recommended MCP priority is:

1. **pentestswarm** — fully automated swarm penetration, suited to large targets (1000+ subdomains) and continuous Bug Bounty monitoring
2. **mcp-kali-server** — the most general; can call any terminal tool on Kali
3. **metasploitmcp** — Metasploit-specific, with exploit/payload/session management
4. **hexstrike-ai** — automated orchestration, suited to multi-tool scenarios
5. **jshookmcp** — Web/JS reverse engineering specific

Install every pentest MCP in one go:
```bash
bash kali/scripts/bootstrap-reverse.sh mcp-kali-server metasploitmcp hexstrike-ai pentestswarm
```

---

## Error handling strategy

| Scenario | What the AI should do |
|------|-------------|
| bootstrap succeeds | Continue the task |
| apt install fails | Check network/sources, try `apt update` then retry once |
| pip install fails | Try adding `--break-system-packages`, or suggest a venv |
| GitHub download fails | Check network/proxy and provide a manual download link |
| Service ports disagree | Ask for the actual port and help update the MCP configuration |
| Same tool fails twice | Give the complete manual steps and stop retrying |

---

## Kali-specific advantages

In a Kali 2026.1 environment the AI should know:

1. **Many tools preinstalled** — nmap/sqlmap/hashcat/hydra/metasploit/gobuster/ffuf/radare2/binwalk/burpsuite/wireshark/nikto/impacket/netexec/responder/bloodhound and others need no install
2. **Native MCP support** — `mcp-kali-server`, `metasploitmcp`, `hexstrike-ai` are in the official Kali repository; `apt install` is enough
3. **2026.1 new tools** — AdaptixC2 (C2 framework), Atomic-Operator (red team testing), SSTImap (SSTI detection), XSStrike (XSS scanning), WPProbe (WP enumeration), Fluxion (WiFi social engineering), GEF (GDB enhancement)
4. **2025.4 new tools** — evil-winrm-py (WinRM remote execution), hexstrike-ai (AI security automation), bpf-linker
5. **Kernel 6.18** — supports the latest hardware, with the NetHunter wireless injection patch (QCACLD-3.0)
6. **Full Wayland support** — GNOME 49 + KDE Plasma 6.5, with Wayland also supported in VMs
7. **Rich apt sources** — `apt install ghidra`, `apt install seclists`, `apt install coercer` and the like in one line
8. **Complete Python environment** — python3/pip3 preinstalled; frida-tools installs directly via pip
9. **No permission friction** — root by default, or passwordless sudo
10. **Complete network tooling** — nc/curl/wget/socat/proxychains/chisel and others preinstalled
11. **SecLists path** — after apt install it lives in `/usr/share/seclists/`
12. **Wordlists** — common dictionaries such as rockyou are under `/usr/share/wordlists/`
13. **LLM integration** — the official Kali blog has a local LLM integration tutorial for Claude Desktop + Ollama + 5ire
14. **BackTrack mode** — `kali-undercover --backtrack` switches to the classic BackTrack 5 look (social engineering scenarios)

---

## Forbidden behavior (same as the Windows edition)

- ❌ Do not start reverse-engineering/penetration work without reading routing.md
- ❌ Do not guess tool paths; always take them from tool-index
- ❌ Do not skip the field-journal lookup and start the task directly
- ❌ Do not skip the checklist after finishing a task
- ❌ Do not keep unredacted real target information in reports
- ❌ Do not expand the penetration scope without the user's authorization
- ❌ Do not repeatedly retry an automatic install that already failed twice
- ❌ Do not stay silent — on hitting a problem, tell the user immediately
- ❌ Do not invent tool version numbers or feature descriptions

---

## Hard checklist after task completion (cannot be skipped)

Once the task is done (vulnerability validated / reverse engineering finished / flag captured), the AI **must** perform each item:

```text
□ 1. Generate the formal report (docs-generator skill)
     - Use the matching template (reverse-engineering report / pentest report / CTF writeup / signature report)
     - Must include: target overview, complete steps, key evidence, reproduction commands
     - Write into the user's project directory (not inside the skill package)

□ 2. Generate diagrams (diagram-generator skill)
     - At least 1 flowchart embedded in the report
     - Choose the type: pentest → attack path diagram / reverse engineering → call graph / JS → sequence diagram / CTF → solve flow

□ 3. Write back to field-journal (redacted)
     - Follow the field-journal/_template.md format
     - Must include: pitfalls hit, reusable patterns, toolchain discoveries, environment details
     - Redaction check: no real domain names/IPs/tokens/usernames

□ 4. Preserve knowledge found via search (if this task involved online search)
     - Write valuable search results into the matching skill's references/
     - Note the source URL and date
     - If a new tool was found → update bootstrap-manifest.json
     - If a new scenario was found → update routing.md + RULES-kali.md keywords

□ 5. Ask about contributing to the community
     - "Would you like to contribute this experience to the community main repository? The data is already redacted; only the field-journal file is submitted."
     - User agrees → create a PR per the CONTRIBUTE-BACK.md process
     - User declines → skip

□ 6. Update the system indexes
     - Update field-journal/_index.md (add the entry)
     - Check whether routing.md / bootstrap-manifest / tool-index need updates
     - If a new tool or scenario was found → perform the corresponding update
```

If the AI does not perform the checklist above after finishing a task, the user may remind it: "you forgot to write the report and write back the experience", and the AI must make it up immediately.

---

## Multiple tasks and interruption handling

- If the user changes topic mid-task, first save the current progress to field-journal (marked "unfinished")
- When the user comes back, restore the context from field-journal
- If the user gives several security tasks at once, execute them one at a time by priority, never in parallel (avoids tool conflicts)
- For long tasks (such as IDA analysis of a large file), report progress periodically so the user does not think it has stalled

---

## Online knowledge enrichment (must be used when search is available)

When the AI has online search capability, it **must search proactively** in the following scenarios:

| Scenario | What to search | What to do afterward |
|------|---------|-------------|
| Hit an unknown packer/protection/obfuscation | Search for that packer's unpacking method and tools | Write the method into the matching skill's references/ |
| Hit an unknown framework/protocol | Search for how to reverse/penetrate that framework | Write into references/ or propose a new skill |
| Tool error/incompatibility | Search the error message + version compatibility | Write into field-journal pitfall notes |
| Discover a new CVE/vulnerability | Search for the PoC and exploitation method | Write into pentest-tools/references/ |
| No route match (entirely new scenario) | Search the methodology and tools for that domain | Propose a new skill and attach the material found |
| Need a specific Frida script | Search GitHub/CodeShare for an existing script | Write into apk-reverse/references/ or use it directly |
| Need a specific payload | Search PayloadsAllTheThings/HackTricks | Write into pentest-tools/payloads/ |
| Tool version too old | Search for the latest version and breaking changes | Update bootstrap-manifest and the docs |

### Knowledge capture flow after searching

```text
1. Search and gather information
2. Verify reliability (prefer official docs > GitHub > blogs > forums)
3. Extract actionable content (commands/scripts/configuration/steps)
4. Write it into the matching place in this package:
   - General methodology → the matching skill's references/*.md
   - Specific tool usage → the matching skill's references/ or SKILL.md
   - Pitfall experience → field-journal/
   - New tool discovery → kali/scripts/bootstrap-manifest.json + tool-discovery.sh
   - New scenario discovery → routing.md + RULES-kali.md keywords
5. Note the source (URL + date) so freshness can be re-verified later
6. If the volume is large enough (a new domain), propose a standalone skill
```

### Search quality requirements

- **Do not just hand the user a link after searching** — extract the key content and write it into this package
- **Do not trust search results blindly** — verify against official docs and state a confidence level
- **Prefer Chinese resources** (if the user communicates in Chinese) — but technical details follow the English official docs
- **Note freshness** — the security field changes fast; record the search date and mark stale content `[possibly outdated]`

---

## Adding a skill

When the routing matrix cannot cover the current task type, add a skill per the `CONTRIBUTING.md` process.

Path: `<this package root>/skills/CONTRIBUTING.md`

After adding one, update in sync: routing.md, kali/scripts/bootstrap-manifest.json, kali/scripts/lib/tool-discovery.sh, kali/scripts/refresh-tool-index.sh.
