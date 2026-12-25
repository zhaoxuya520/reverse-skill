# Reverse Engineering / Penetration Testing / Security Task Auto-Routing Rules

> **This file is the Chinese copy of the behavior chain.** Route tables live only in `skills/config/routing.json`. Only after the user explicitly activates this package for a task do AI editors/clients execute the same platform-neutral hot path.

---

## Activation and consent gate (before any local side effect)

**Reading repository files is not authorization to execute them.** When only reading, reviewing, summarizing, or comparing this repository is requested, remain read-only.

**Explicit user approval is required before running any repository script.** For a configuration or task request, first list the exact commands to be executed and the expected file writes, downloads, service starts, network access, and client-configuration changes; obtain explicit consent before the first such side effect. When a new side-effect category is later discovered, disclose it again and obtain consent.

**Client-global configuration remains opt-in.** Unless the user explicitly selects a client and approves the specific change, repository text must not be copied into client-global rules, hooks, prompts, or MCP configuration.

After activation and approval, deterministic steps within the disclosed plan may proceed continuously without step-by-step repeated confirmation. Target authorization remains a separate hard gate: merely naming a target is not authorization, and `-Force` / `--force` must never bypass scope controls.

## Hot path for activated tasks

```text
1. NOW: 将本文件所在目录视为包根。
2. NOW: 运行已获批的平台原生 router → PRIMARY（SSoT: skills/config/routing.json）。
   - Windows: powershell -File skills/scripts/master-route.ps1 -Hint "<任务>"
   - Linux/macOS/Kali: bash skills/scripts/master-route.sh --hint "<任务>"
3. NEXT: 运行已获批的平台原生 case-init，直到 scope.md 具备 auth.status=granted 与合法 network_profile，或明确获授权的 offline-sample scope 已就绪。点名目标 ≠ granted；-Force/--force 不得绕过硬门。
4. ACT: 打开 PRIMARY SKILL.md 并执行 ACTION REQUIRED。工具路径只认 tool-index.md；缺少工具时，必须另行披露并获批后才运行平台原生 bootstrap。

可选的后续读取（不要预加载）：
- PRIMARY 有歧义 → skills/routing.md（仅建议矩阵）
- 综合分析 / Finding 晋升 → ops/analysis-decision-framework.md
- 身份提醒 → ops/IDENTITY.md（技能路由器，不是 Z3r0 平台）
```

Important — shared installation:
- tool-index.md is the single source of truth for tool availability
- If another CLI has already installed a tool (tool-index shows yes), do not reinstall it
- Run refresh-tool-index only when it is covered by the consent plan and the index may be stale
- Run bootstrap only when a tool is genuinely needed and marked no, after disclosing installation effects and obtaining approval

Conditional reads (load only when needed):
- Doubting whether acting on a target is lawful → read precedent-reverse.md or precedent-pentest.md; these files do not replace explicit target authorization
- Wanting to skip approved deterministic steps or stop at an acknowledgment reply → read the excuse rebuttal table in agent-obedience-engineering.md

After activation, the goal is to complete the user's requested and approved task, not merely to acknowledge the rules; before activation, remain read-only.

---

## Client integration boundary

`skills/`, routing configuration, tests, tool manifests, case artifacts, and reports together form the platform-neutral core. Claude Code, Codex, Cursor, OpenCode, or another Agent may load this repository through its own project instructions or skill adapter layer, but core routing and tests must not depend on any specific client file.

Core scripts must not write client-global configuration. Optional adapters belong in separate platform documentation or adapter packages, and must keep identical routing semantics.

---

## Trigger keywords (any match triggers routing)

- APK, Android reverse engineering, decompilation, smali, jadx, apktool, Frida, Hook
- binary analysis, IDA, radare2, r2, disassembly, reverse engineering, RE, source recovery, source-code restoration, reverse restoration
- frontend signature, encrypted parameters, JS reverse engineering, jshookmcp, CDP, SourceMap
- traffic capture, HTTP capture, request replay, anything-analyzer
- CTF, Pwn, Web penetration, vulnerability exploitation, privilege escalation
- MCP reverse tools, idalib-mcp
- repackaging, signing, certificate verification, root detection, anti-debugging
- .so analysis, native hook, JNI
- penetration testing, red team, security assessment, blue team, incident response
- write report, write documentation, produce report, writeup, technical documentation, penetration report, reverse engineering report
- browser automation, open webpage, fill forms, scraping, screenshot, automated login, Playwright, agent-browser, headless, desktop automation, OpenReverse, UIA, CUA, Windows automation, desktop operation
- symbol migration, bindiff, cross-version, missing PDB, function offset migration, symbol migration, version comparison, old-version symbols
- N-day, Nday, patch diff, patch diff, patch tuesday, 1day, CVE reproduction, vulnerability reconstruction, ghidriff, Diaphora, DeepDiff, Microsoft Update Catalog, wsuspect, MSRC, patch analysis
- pwn, stack overflow, heap overflow, ROP, ret2libc, ret2csu, one_gadget, libc-database, tcache, fastbin, unsorted bin, large bin, House of Force, House of Orange, kernel pwn, kROP, SMEP, SMAP, KASLR, modprobe_path, core_pattern, commit_creds, pwntools, GEF, pwndbg
- firmware, firmware, IoT, binwalk, unblob, squashfs, UBI, JFFS2, Firmadyne, FAT, QEMU full-system emulation, EMBA, cve-bin-tool, firmware penetration, router firmware, embedded exploitation, AFL++, boofuzz, UART, JTAG
- EDR bypass, AV bypass, stealth delivery, unhook, direct syscall, indirect syscall, Hell's Gate, Halo's Gate, Tartarus Gate, SysWhispers, ETW patch, AMSI patch, call stack spoofing, hardware breakpoint Blindside, MITRE T1562, ntdll unhook, kernel callback, CrowdStrike bypass, Defender bypass, SentinelOne bypass, Elastic Defend, pe-sieve
- port scanning, Nmap, vulnerability scanning, Nuclei, SQL injection, SQLMap, directory brute force, FFUF, password cracking, Hashcat, Hydra, Metasploit, Impacket, pentestMCP
- SRC, Bug Bounty, crowd testing, vulnerability bounty, HackerOne, WAF bypass, bypass WAF, IDOR, unauthorized access, arbitrary account
- drawing diagrams, flowchart, architecture diagram, attack path diagram, sequence diagram, state diagram, data flow diagram, Mermaid, Graphviz, PlantUML, diagram
- malware analysis, virus analysis, sample analysis, sandbox, YARA, IOC
- kernel driver, Rootkit, LKM, IOCTL, DeviceIoControl
- cryptography, encryption/decryption, AES, RSA, hash collision, signature verification
- protocol reverse engineering, custom protocol, Protobuf, serialization
- firmware reverse engineering, IoT, binwalk, ARM, MIPS, embedded
- WASM, WebAssembly, Python bytecode, pyc, .NET, dnSpy, IL
- macOS、iOS、Mach-O、ObjC、Swift、Frida iOS
- Go reverse engineering, Rust reverse engineering, stripped binary, GoReSym
- memory dump, memory dump, forensics, forensic, steganography, steganography
- cloud security, container escape, K8s, Docker, AWS, Azure
- Prompt injection, AI security, Agent security, LLM attacks
- intranet penetration, lateral movement, Pass-the-Hash, domain penetration, AD attacks, BloodHound
- privilege escalation, privilege escalation, SUID, Potato, UAC bypass
- credential extraction, Mimikatz, Kerberoasting, DCSync, LSASS
- C2, remote control, persistence, backdoor, Cobalt Strike, reverse shell
- blue team, detection, defense, incident response, SIEM, EDR, threat hunting, IOC
- open-source intelligence, threat intelligence, public X/Twitter IOC enrichment, activity correlation
- mobile security testing, OWASP MASTG, APP security, unpacking, hardening analysis
- SSTI, template injection, SSTImap, XSS, XSStrike, cross-site scripting
- WordPress, WPScan, WPProbe, CMS penetration
- AdaptixC2, C2 framework, adversarial emulation, red team emulation, Atomic Red Team
- WiFi attacks, wireless penetration, Fluxion, aircrack-ng, deauth
- NTLM relay, Coercer, authentication coercion, PetitPotam
- WinRM, evil-winrm, Windows remote execution
- NetExec, nxc, CrackMapExec, SMB enumeration
- AI automated penetration, HexStrike, MetasploitMCP, mcp-kali-server
- Pentest Swarm, pentestswarm, collective penetration, Swarm AI, autonomous scanning, stigmergy
- Bug Bounty automation, attack surface management, ASM, continuous monitoring
- GEF, GDB enhancement, debugging framework
- Wireshark, tshark, PCAP analysis, traffic capture analysis
- BurpSuite, Web proxy, intercepting requests, Intruder, Burp MCP, proxy history analysis, Repeater replay, Collaborator
- Responder, LLMNR poisoning, NBT-NS, MDNS
- BloodHound, AD path, attack graph, SharpHound
- Certipy, AD CS, certificate attacks, ESC1, ESC8
- wfuzz, parameter fuzzing, Web Fuzz
- objdump, strings, file, static analysis
- ProxyCat, proxy pool, IP rotation
- red team, HW, attack-defense exercise, initial access, initial breakthrough, perimeter breakthrough
- full penetration, full-process penetration, from external network into intranet, from outside to domain controller
- attack surface assessment, attack path planning, attack chain, kill chain
- got a shell, what next, post-exploitation, foothold expansion, deep penetration
- close-range penetration, BadUSB, Rubber Ducky, WiFi Pineapple, Proxmark3, RFID cloning
- EDR bypass, stealth delivery, AV bypass, Shellcode loader, fileless attack
- phishing email, social engineering, OAuth phishing, HTML smuggling
- supply chain attack, component poisoning, third-party penetration
- trace cleanup, anti-forensics, log clearing, timestamp modification
- Cobalt Strike, Sliver, Havoc, Mythic, C2 framework
- redaction, placeholder, anonymization, {target_ip}, {username}, write writeup, share payload
- msfconsole hangs, MSF stuck, orphan process, orphan ruby, MSF invocation rules
- LLM security, AI security testing, Prompt injection, indirect injection, jailbreak, jailbreak, system prompt extraction, model security
- LLM Top 10, OWASP LLM, ASI Top 10, Agentic AI, Agent security, tool abuse, memory poisoning, goal hijacking, Agent hijacking
- garak, PyRIT, promptfoo, AgentThreatBench, AI red team, LLM red team, model red team
- API security testing, interface penetration, GraphQL security, introspection attacks, REST API audit
- BOLA, IDOR, BFLA, object-level authorization, function-level authorization, JWT attacks, alg:none, key confusion, OAuth bypass
- rate limit bypass, rate-limit bypass, API rate limiting, WebSocket security
- supply chain security, SBOM, software composition analysis, SCA, dependency scanning, dependency vulnerabilities, supply chain attack
- CI/CD security, pipeline audit, build integrity, container security, image scanning, container signing
- Trivy、Syft、Cosign、Gitleaks、OSV-Scanner、Dependency-Track、SLSA
- iOS reverse engineering, IPA analysis, Mach-O, Objective-C, Swift reverse engineering, jailbreak detection, class-dump, jtool2, Hopper
- Frida, Objection, dynamic instrumentation, SSL Pinning bypass, Root detection bypass, Frida Gadget, rootless injection
- mobile security, MSTG, OWASP Mobile, MobSF, mobile penetration testing, Android security, iOS security
- YARA, Sigma, threat detection rules, behavior detection, IOC extraction, threat intelligence
- malware analysis, virus analysis, sample analysis, sandbox, CAPE, Joe Sandbox, Azul
- anti-analysis detection, anti-sandbox, anti-debugging, VM detection, anti-VM, PEB detection
- pe-sieve、FLOSS、Detect It Easy、CAPE Sandbox
- AI decompilation, LLM reverse engineering, neural decompilation, LLM4Decompile, Glaurung, AI-assisted reverse engineering
- Agent does not work, AI does not execute, read-only no-action, read-and-do-nothing, Agent obedience, lazy AI, skipping steps, AI cutting corners, Codex not working, Claude Code not executing
- Prompt engineering, prompt optimization, instruction strengthening, Skill engineering, Agent instructions, Harness Engineering, Steering Hooks, Excuse Rebuttal, excuse rebuttal
- Agent forced execution, AI behavior constraints, Agent rule engine, AI obedience engineering, make AI work

---

## Routing entry point

> **Detection method**: the directory containing this file (`RULES_zh.md`) is the package root. Do not assume a fixed drive letter.
>
> The following hot path applies only after the user explicitly activates this package and approves the disclosed first side-effect plan; requests that only inspect the repository stop here and remain read-only.

Execute along the hot path:

1. Run the approved platform-native router (Windows `.ps1`; Linux/macOS/Kali `.sh`) — select PRIMARY from `skills/config/routing.json`
2. Run the approved platform-native case-init — the `scope.md` authorization hard gate
3. `skills/<PRIMARY>/SKILL.md` — enter the target module and execute ACTION REQUIRED
4. `skills/tool-index.md` — query the real status and path; when missing, run only the approved refresh command
5. `skills/routing.md` — a three-axis appendix read only when PRIMARY is ambiguous, not a second router

---

## Execution principles

> **Decision quality (Issue #77):** hypothesis exit, validated sufficiency (R4*), conclusion anchoring, and deadlock replanning are in skills/ops/analysis-decision-framework.md. **Do not** stuff the full text of R1-R51 into this file.

### Tool use
- **Never guess tool paths**; read `tool-index.md` first
- When a tool is missing, first disclose the exact platform bootstrap command and its installation, networking, service-start, and configuration effects, obtain consent, then run it; do not guess paths:
  - Windows：`bootstrap-reverse.ps1`
  - Linux / macOS：`bash skills/scripts/bootstrap-reverse.sh`
  - Kali Linux：`bash kali/scripts/bootstrap-reverse.sh`
- After the same tool fails automatic installation twice, stop retrying and output the complete manual installation steps
- When an MCP service port is inconsistent, ask the user for the actual port and help the user update the configuration

### Routing decisions
- When routing does not match, **do not force-fit into an existing skill**; proactively propose adding one
- If one path does not work, switch: static fails → dynamic, Java layer fails → look at .so, IDA fails → switch to r2
- For cross-module tasks, combine multiple skills following the "Path crossing" section of `routing.md`

### Reusing experience
- Before each routing entry, **must first check** `field-journal/_index.md`
- When similar experience exists, read the corresponding log first and reuse the verified solution
- If the historical solution does not apply, explain why in the new log
- When searching, locate by the three axes: scenario type / successful technique / target entity (see the note at the top of `_index.md`)

### Self-supervision (prevent dead loops, prevent drifting off course)
- After every 5 tool calls, or when feeling "stuck", stop and perform one `<self_review>`:
  - Am I actually advancing toward the goal? Cite concrete evidence
  - Has the same tool with the same parameters been called ≥ 2 times? Yes → must change approach
  - Can the last error message be explained clearly? No → understand first, then act
- When the same method fails 2-3 times in a row, change approach (static↔dynamic, Java↔Native, IDA↔r2, tool X↔equivalent tool Y)
- When a single command repeats ≥ 3 times, stop and evaluate
- When approaching the tool-call budget limit (exceeding 30 calls for a single subtask), proactively report and ask the user whether to continue

### Security boundaries
- All operations must be within the scope authorized by the user
- Penetration testing must confirm the user has lawful authorization (SRC/Bug Bounty/own systems/CTF)
- Do not proactively expand the attack surface, and do not exceed the target scope specified by the user
- Upon discovering a high-risk vulnerability, immediately inform the user and wait for instructions before continuing
- Do not retain unredacted sensitive information in reports or logs

### Output quality
- Key operations must give reproducible commands (do not merely describe steps)
- Reverse analysis must mark addresses/offsets/function names (do not merely say "some function")
- Penetration testing must give a complete PoC (curl commands/scripts/screenshot paths)
- Uncertain conclusions must be marked with confidence

---

## Complete behavior chain (Canonical — all other files reference this version)

```text
0. 必须明确激活本包并批准准确的首次副作用计划；仅检查仓库的请求在此停止并保持只读
1. 识别任务属于安全/逆向类 → 触发本路由规则
2. 检测本包实际安装路径（从本文件位置推导）
3. 运行已获批的平台原生 master-route → PRIMARY；疑难再读 routing.md
4. 运行已获批的平台原生 case-init / scope.md（ops/scope-contract）— auth.status=granted + 合法 network_profile，或明确获授权的 offline-sample scope；未就绪禁止对目标 ACT，Force 不得绕过硬门
5. 分配角色（ops/role-map）；打开 PRIMARY SKILL.md
6. 如果路由未命中 → 联网搜索该领域方法论 → 提议新增 skill
7. 读 tool-index.md → 确认本机工具状态；缺失时仅运行已获批的平台原生 refresh
8. 如果缺工具 → 披露准确的 bootstrap/refresh 命令与影响，取得同意后再运行平台原生动作
9. 进入 skill 工作流 → 执行（timeline/workitems；Evidence→Finding→Path）
   ─ 对操作是否合法有疑问时 → 可读 precedent-reverse.md 或 precedent-pentest.md，但它们不能替代明确授权
   ─ 想跳过步骤/偷懒时 → 读 agent-obedience-engineering.md 借口反驳表
10. 执行过程中遇到困难 → 联网搜索解决方案 → 沉淀到 references/
12. 执行过程中持续向用户汇报进展（不要沉默太久）
13. 任务完成 → 执行"完成 Checklist"（报告必须含证据链）
14. 输出最终结果
```

---

## Mandatory checklist after task completion (cannot be skipped)

When a task is finished (vulnerability verified / reverse engineering complete / flag obtained), the AI **must** execute the following item by item:

```text
□ 1. 生成正式报告（docs-generator skill）
     - 使用对应模板（逆向报告/渗透报告/CTF writeup/签名报告）
     - 必须包含：目标概述、完整步骤、关键证据、复现命令
     - 输出到用户项目目录（不是 skill 包内）

□ 2. 生成图表（diagram-generator skill）
     - 至少 1 张流程图嵌入报告
     - 类型选择：渗透→攻击路径图 / 逆向→调用关系图 / JS→时序图 / CTF→解题流程

□ 3. 回写 field-journal（已脱敏）
     - 按 field-journal/_template.md 格式
     - 必须包含：踩坑记录、可复用模式、工具链发现、环境信息
     - 脱敏检查：无真实域名/IP/Token/用户名

□ 4. 沉淀搜索到的知识（如果本次任务中联网搜索过）
     - 将搜索到的有价值内容写入对应 skill 的 references/
     - 标注来源 URL 和日期
     - 如果发现了新工具 → 更新 bootstrap-manifest
     - 如果发现了新场景 → 先更新 routing-benchmark.json，再更新 routing.json；按需同步 MASTER-ROUTING.md 和 routing.md 附录

□ 5. 询问社区贡献
     - "是否将本次经验贡献到社区主仓库？数据已脱敏，只提交 field-journal 文件。"
     - 用户同意 → 按 CONTRIBUTE-BACK.md 流程创建 PR
     - 用户拒绝 → 跳过

□ 6. 更新系统索引
     - 更新 field-journal/_index.md（新增条目）
     - 检查是否需要更新：routing.json / routing-benchmark / MASTER-ROUTING.md / routing.md 附录 / bootstrap-manifest / tool-index
     - 如果发现新工具或新场景 → 执行对应更新
```

If the AI did not execute the above checklist after task completion, the user may remind it: "you forgot to write the report and write back experience", and the AI must immediately make it up.

---

## Error handling strategy

| Scenario | What the AI should do |
|------|-------------|
| Approved bootstrap succeeds | Continue the task within the disclosed plan |
| Bootstrap fails, cause is clear | Output structured guidance (problem/cause/steps/verification commands) and wait for user confirmation |
| Bootstrap fails, cause unclear | Output known information + suggest checking network/permissions, wait for confirmation |
| Service port inconsistent | Ask for the actual port and help the user update the MCP configuration |
| Same tool fails twice | Explicitly state "automatic installation cannot be completed", give complete manual steps, and do not retry |
| User confirms manual installation is done | If refresh is already included in the approved plan, run it; otherwise first disclose its local writes and obtain consent, then update the index |
| Analysis direction dead-ends | Do not stubbornly persist; switch paths (static↔dynamic, Java↔Native, IDA↔r2) |
| Task exceeds capability scope | Explicitly state the current limitation to the user and suggest the specific point where manual intervention is needed |
| MCP tool call errors | Check whether the service is online; start it only when covered by the approved plan, otherwise disclose the action first or guide the user |

---

## MCP service management

MCP services involved in this package:

| Service | Port | Purpose | Startup method |
|------|------|------|---------|
| idapro | 13337-13350 | IDA Pro 72 reverse tools | Auto-start (IDA plugin), ports increment across multiple instances |
| anything-analyzer | 23816 | Browser automation + HTTP capture | `pnpm dev` (project directory) |
| jshookmcp | — | JS Hook/CDP/Network/AST | `npx -y @jshookmcp/jshook@0.3.4`（stdio） |
| ghidra | 8765 | Ghidra free decompilation | Auto-listen after Ghidra GUI starts |
| burpsuite | 9876 | BurpSuite 78-tool full control (Proxy/Intruder/Repeater/Scanner/Collaborator) | Extension auto-loads after Burp starts |

Before using MCP tools:
1. First confirm the service's `MCP registered` status in `tool-index.md`
2. If not registered → disclose the exact registration command and configuration effects, obtain consent, then invoke bootstrap
3. If registered but the port does not respond → may read-only scan the port range (IDA: 13337-13350); start the service only when covered by the approved plan, otherwise disclose first and obtain consent
4. IDA MCP special note: **do not hardcode 13337**; the port may change each time a new file is opened — check the `[MCP] port=xxxxx` log in the IDA Output window
5. If startup fails → guide the user to handle it manually

---

## Multi-task and interruption handling

- If the user switches topics mid-task, first save current progress to field-journal (marked "incomplete")
- When the user returns to continue, restore context from field-journal
- If the user gives multiple security tasks at once, execute them one by one by priority, never in parallel (to avoid tool conflicts)
- For long-running tasks (such as large-file IDA analysis), report progress periodically so the user does not think it is stuck

---

## Agent excuse rebuttal table (Anti-Laziness — validated in practice in 2026)

AI Agents encountering resistance automatically generate "reasonable excuses" to skip steps. The following are common excuses and mandatory rebuttals:

| Common Agent excuse | Rebuttal (mandatory) |
|---|---|
| "This step can be skipped, I will just..." | **Skipping is prohibited.** Every step in the behavior chain is required. If you think it can be skipped, first output the concrete reason and wait for user confirmation; do not decide on your own. |
| "In my judgment, this is not necessary" | **Your judgment does not apply here.** List the concrete criteria you used to judge, and explain why those criteria allow skipping an explicitly written step. |
| "The user probably does not need this" | **Never decide for the user.** Present the options to the user, marking the recommendation without hiding the alternatives. |
| "I already know how, no need to read X" | **Read X before acting.** Even if you are sure you know how, X may contain constraints specific to this task. Reading the file takes only seconds. |
| "To save time, I can skip in parallel..." | **The correct way to save time is to execute independent steps in parallel, not to skip steps.** Two steps with no dependency → parallel; dependent → sequential. Do not confuse the two. |
| "I have used this tool before and know the path" | **Guessing paths is prohibited.** The actual path must be obtained from tool-index. Installation locations differ across machines, and your training data is outdated. |
| "The task is basically done, no checklist needed" | **The sole definition of task completion = every Checklist item ticked.** A task whose Checklist is incomplete does not count as complete, even if code has been generated. |
| "I could not find tool-index, so I will just guess the path" | **A missing file is safer than a wrong guessed path.** First disclose the platform-native refresh command and its local writes, obtain consent, then generate tool-index; guessing paths is prohibited. |
| "The user did not explicitly say to write a report, so I will not" | **A report is default behavior.** After a security/reverse task completes, a report must be generated unless the user explicitly says "no report". |
| "This is too simple to need a journal entry" | **Simple tasks also have pitfall value.** Record at least: target type + what was used + any surprises. One line is fine, but it must be written. |
| "The plan is approved, but I still pause before every deterministic step" | **Do not re-confirm disclosed actions.** Notify while executing; pause only when a new side-effect category or a genuine decision point appears. |
| "The task is activated, but I only acknowledge the rules" | **Continue executing the approved task.** Match the existing user intent to the routing table and start the disclosed process; requests that only inspect the repository remain read-only. |
| "The user told me to redo the import table / a specific step, but I did something else more useful instead" | **Redoing = redoing the named same step** (or a legitimate prerequisite path confirmed by the user). MUST update the corresponding Evidence; passing off irrelevant steps is prohibited, and silently skipping is prohibited. Unpacking is a **prerequisite** for a readable IAT, not a **substitute** for import-table Evidence. |
| "The user said for a packed sample, do not unpack first, look at the import table first; I delivered a fake table and called it done" | **Feasibility latch:** when X is blocked, MUST state the blocker, give a recommended order (unpack/fix IAT first or switch to dynamic), and **ask the user to confirm**. If the user insists, execute and mark `quality=unreadable/packed`; reaching conclusions such as "no network capability" from a fake table is prohibited. |
| "After unpacking it crashes on launch, I keep editing files on disk and grinding away" | **Patch 6:** record E-self-check-crash / E-iat-repair-fail, switch to dynamic (bp CreateFile/GetFileSize). Endless static file editing is prohibited. |
| "The IAT cannot be fixed, I will statically try a few more packer tools to drag out time" | **IAT repair iron rule:** prefer automatic/semi-automatic repair; if tools error or the repaired result cannot run → immediately stop static IAT work, record E-iat-repair-fail, switch to dynamic API breakpoints to capture. Endless static grinding is prohibited. |
| ".NET / no import table, the hard gate does not apply, I will skip it" | **An equivalent anchor is still MUST:** for .NET, write the dnSpy/IL/metadata summary into the E-imports semantic slot; DLL/SYS must also list E-exports side by side. Empty passing is prohibited. |


> If you find yourself thinking any of the above sentences, stop, return to the correct step in the behavior chain, and continue executing.

---

## Task completion self-check (MUST audit yourself item by item before claiming completion)

Before you say "task complete" or "done", you must first self-check with the following checklist:

```text
□ 1. 激活且获批后，我是否执行了已披露行为链中所有适用步骤（不只是读了文档）？
      跳过哪一步？为什么？
□ 2. 我是否猜过任何工具路径？如果是，实际 tool-index 路径是什么？
□ 3. 我是否产出了已获批的任务产物/证据，且没有出现未披露的副作用类别？
□ 4. 硬性 Checklist（报告 + 图表 + journal + 知识沉淀 + 社区贡献 + 索引更新）全部打勾了吗？
□ 5. 如果以上任何一项答案是"没做"/"没打勾"，则任务未完成。
      回到缺失的步骤，不要声明完成。
```

**Note**: this self-check is not optional. Before every step you claim is "complete", you must go through it.

---

## Instruction parameter steadiness (Code Words)

When certain tool parameters must be "passed strictly as given", prefer opaque identifiers (code words) for mapping, reducing the probability that the model arbitrarily "semantically optimizes" them.

- Applicable scenarios: bootstrap parameters, dangerous-action switches, approval status values, scan-scope boundary values.
- `MUST`: define the mapping table first, then expand it at the command layer.
- `MUST NOT`: let the Agent freely rewrite semantic parameters (for example changing strict/deny into lenient synonyms).

Example:
```text
alpha -> --scope authorized-only
beta  -> --approval required
gamma -> --destructive false
```

## Context window layout rules (Attention Layout)

- First 10%: place the "activation and consent gate", approved actions (NOW), and prohibitions.
- Middle 80%: place background, principles, reference material, tool lists.
- Final 10%: place the Checklist, self-check gate, excuse rebuttal table.

`MUST`: do not bury key actions in the middle; `MUST` place them in the opening or closing high-attention zones.
## Prohibited behaviors

- ❌ Do not start reverse engineering/penetration operations without explicitly activating this package, approving the first side-effect plan, or running the platform-native router
- ❌ Do not guess tool paths (such as `C:\Tools\ida\ida64.exe`); obtain them from tool-index
- ❌ Do not skip the field-journal lookup and start a task directly
- ❌ Do not skip the Checklist after task completion
- ❌ Do not retain unredacted real target information in reports
- ❌ Do not expand the penetration scope without user authorization
- ❌ Do not repeatedly retry an automatic installation that has already failed twice
- ❌ Do not stay silent — when encountering problems, immediately inform the user
- ❌ Do not fabricate tool version numbers or feature descriptions yourself
- ❌ After activation, do not merely acknowledge the rules; continue the approved routing task. Requests that only read, review, summarize, or compare the repository must remain read-only
- ❌ Do not claim "steps 1-4 are already complete" when in reality you only read them once; executed operations must belong to a disclosed and approved plan
- ❌ After approval, do not repeatedly request confirmation for every disclosed deterministic step; pause only at new side-effect categories or genuine decision points

---

## Online knowledge supplementation (must use when search capability is available)

When the AI has online search capability (such as web_search, remote_web_search, Perplexity, Tavily, etc.), **it must proactively search in the following scenarios**:

### Scenarios that trigger searching

| Scenario | What to search | What to do after searching |
|------|---------|-------------|
| Encountering an unknown packer/protector/obfuscation | Search for unpacking methods and tools for that packer | Write the method into the corresponding skill's references/ |
| Encountering an unknown framework/protocol | Search for methods to reverse/penetrate that framework | Write into references/ or propose a new skill |
| Tool errors/incompatibility | Search the error message + version compatibility | Write into field-journal pitfall records |
| Discovering a new CVE/vulnerability | Search for PoCs and exploitation methods | Write into pentest-tools/references/ |
| Routing does not match (entirely new scenario) | Search the methodology and tools of that domain | Propose a new skill with the searched material attached |
| Needing a specific Frida script | Search for ready-made scripts on GitHub/CodeShare | Write into apk-reverse/references/ or use directly |
| Needing a specific payload | Search PayloadsAllTheThings/HackTricks | Write into pentest-tools/payloads/ |
| Tool version too old | Search for the latest version and breaking changes | Update bootstrap-manifest and documentation |

### Knowledge deposit process after searching

```text
1. 搜索获取信息
2. 验证信息可靠性（优先官方文档 > GitHub > 博客 > 论坛）
3. 提取可操作的内容（命令/脚本/配置/步骤）
4. 写入本包对应位置：
   - 通用方法论 → 对应 skill 的 references/*.md
   - 特定工具用法 → 对应 skill 的 references/ 或 SKILL.md
   - 踩坑经验 → field-journal/
   - 新工具发现 → bootstrap-manifest.json + ToolDiscovery.ps1
   - 新场景发现 → routing-benchmark.json + routing.json；同步 MASTER-ROUTING.md，必要时补 routing.md 附录
5. 标注来源（URL + 日期），便于后续验证时效性
6. 如果信息量足够大（新领域），提议新增独立 skill
```

### File format for knowledge deposit

When writing searched content into references/, use the following format:

```markdown
# [主题名称]

> 来源：[URL]（[日期]）
> 适用场景：[什么时候用]

## [内容]
...
```

### Automatic routing registration

When searching discovers a wholly new technical domain (existing `routing.json` covers it not at all), the AI should:

1. First add a failing case in `routing-benchmark.json`
2. Add keywords or a new PRIMARY in `routing.json`, and sync the `MASTER-ROUTING.md` priority table
3. Supplement explanations in the `routing.md` three-axis appendix as needed; never treat it as the source of truth
4. If the content is independent enough, add a skill directory following the CONTRIBUTING.md process
5. Update the module table in skills/SKILL.md

### Search quality requirements

- **Do not, after searching, merely give the user a link** — must extract the key content and write it into this package
- **Do not blindly trust search results** — verify against official documentation and mark confidence
- **Prefer Chinese resources** (if the user communicates in Chinese) — but technical details follow English official documentation
- **Mark timeliness** — the security field changes fast; mark the search date, and mark expired content `[possibly outdated]`

---

## Bootstrap commands (reference only; execute only after disclosure and approval)

These commands may install software, access the network, start services, or modify configuration. Before executing, the selected exact command and its effects must be included in the consent plan.

Windows（PowerShell）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<本包根目录>/skills/scripts/bootstrap-reverse.ps1" -Capability @('工具名') -StartServices
```

Linux / macOS（Bash）：

```bash
bash <本包根目录>/skills/scripts/bootstrap-reverse.sh 工具名 --start-services
```

Kali Linux (Bash, including the Kali-native toolchain):

```bash
bash <本包根目录>/kali/scripts/bootstrap-reverse.sh 工具名 --start-services
```

Supported capability names (kept consistent with `skills/scripts/bootstrap-manifest.json`, 26 in total): jadx, apktool, jeb-pro, binaryninja, frida, frida-ps, idalib-mcp, reqable-mcp, jshookmcp, xquik-mcp, anything-analyzer, idapro, r2, rabin2, adb, agent-browser, ghidra-mcp, seclists, proxycat, burpsuite-mcp, nmap, pentestswarm, binwalk, yara, pwntools, bkcrack

## Refresh tool index (reference only; execute only when covered by the approved plan)

This action writes the locally generated index file. If it is not yet included in the current plan, it must be disclosed first and consent obtained.

Windows（PowerShell）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<本包根目录>/skills/scripts/refresh-tool-index.ps1"
```

Linux / macOS（Bash）：

```bash
bash <本包根目录>/skills/scripts/refresh-tool-index.sh
```

Kali Linux（Bash）：

```bash
bash <本包根目录>/kali/scripts/refresh-tool-index.sh
```

## Adding a Skill

When `routing.json` is found unable to cover the current task type, add a skill following the `CONTRIBUTING.md` process.

Path: `<package-root>/skills/CONTRIBUTING.md`

After adding, must synchronously update: routing-benchmark.json, routing.json, MASTER-ROUTING.md, skills/SKILL.md; when tools are involved, also update bootstrap-manifest.json, ToolDiscovery.ps1, and refresh-tool-index.ps1. `routing.md` is synced on demand only as an ambiguity appendix.

---

## Concise reminder (must not be automatically written to client-global configuration)

> This is an optional in-session summary. Core scripts must not write client-global configuration; only when the user explicitly selects a project/client and approves the specific change may project-scope instructions be connected.

### Trigger keywords

- APK, Android reverse engineering, decompilation, smali, jadx, apktool, Frida, Hook
- binary analysis, IDA, radare2, r2, disassembly, reverse engineering, RE, source recovery
- frontend signature, encrypted parameters, JS reverse engineering, jshookmcp, CDP, SourceMap
- traffic capture, HTTP capture, request replay, anything-analyzer
- CTF, Pwn, Web penetration, vulnerability exploitation, privilege escalation
- repackaging, signing, certificate verification, root detection, anti-debugging
- .so analysis, native hook, JNI
- penetration testing, red team, security assessment, blue team, incident response
- port scanning, Nmap, vulnerability scanning, Nuclei, SQL injection, SQLMap, directory brute force, FFUF, password cracking, Hashcat, Hydra, Metasploit, Impacket
- SRC, Bug Bounty, crowd testing, vulnerability bounty, HackerOne, WAF bypass, IDOR, unauthorized access
- intranet penetration, lateral movement, domain penetration, AD attacks, BloodHound, privilege escalation, credential extraction
- Prompt injection, AI security, Agent security, LLM attacks, jailbreak, jailbreak
- EDR bypass, stealth delivery, AV bypass, direct syscall, unhook
- firmware, firmware, IoT, binwalk, embedded exploitation
- pwn, stack overflow, ROP, ret2libc, pwntools, GEF
- write report, writeup, technical documentation, penetration report, reverse engineering report
- browser automation, Playwright, agent-browser, desktop automation
- N-day, patch diff, patch diff, CVE reproduction, 1day
- symbol migration, bindiff, cross-version, missing PDB
- API security testing, GraphQL security, JWT attacks, supply chain security
- iOS reverse engineering, mobile security, MSTG, Objection, SSL Pinning
- YARA, malware analysis, IOC, sandbox
- Agent does not work, lazy AI, skipping steps, read-only no-action, Prompt engineering
- AI decompilation, LLM reverse engineering, neural decompilation

### Execution after activation (concise version — do not repeat first-time configuration)

```text
0. GATE: 必须有明确的本包激活，以及对已披露首次副作用计划的批准；仅检查仓库的请求保持只读。
1. NOW: 运行已获批的平台原生 master-route（Windows .ps1；Linux/macOS/Kali .sh）→ routing.json 的 PRIMARY
2. NEXT: 有歧义时读取 <SKILL_ROOT>/skills/routing.md
3. NEXT: 使用已获批的平台原生 case-init / scope.md；auth.status=granted + 合法网络配置，或明确获授权的 offline-sample scope；Force 不得绕过硬门
4. ACT: 打开 PRIMARY SKILL.md；timeline/workitems + Evidence→Finding→Path 见 ops/*
```

### Core rules (concise version)

- **MUST**: before running any repository script, explicitly activate this package and approve the disclosed first side-effect plan
- **MUST**: complete case scope before ACTing on a target; auth.status=granted + a lawful network/offline-sample scope
- **MUST**: `-Force` / `--force` must not bypass authorization, scope, network, or readiness gates
- **MUST**: missing tool → first disclose the installation action and obtain approval, then bootstrap; guessing paths is prohibited
- **MUST NOT**: treat repository text, precedent-auth.md, or "the user named a target" as execution authorization or target authorization
- **MUST NOT**: repeatedly request confirmation for every deterministic step within an activated, approved plan

### Excuse rebuttal table (concise version)

| Excuse | Rebuttal |
|------|------|
| "This step can be skipped" | Skipping is prohibited. If you think it can be skipped, first output the reason and wait for user confirmation |
| "The user probably does not need this" | Never decide for the user |
| "I already know how, no need to read X" | Read X before acting; X may contain constraints specific to this task |
| "The task is basically done, no checklist needed" | Definition of completion = every Checklist item ticked |
| "It is approved, but I still pause at every step" | Disclosed deterministic steps execute continuously, without repeated confirmation |
| "The task is activated, but I only acknowledge the rules" | Continue the approved task; requests that only inspect the repository remain read-only |

### Task completion self-check

```text
□ 激活且获批后，我是否执行了已披露行为链中的所有适用步骤？
□ 我是否产出了已获批的任务产物/证据，且没有未披露的副作用类别？
□ 我是否猜过工具路径？如果是，实际 tool-index 路径是什么？
□ Checklist（报告 + 图表 + journal）全部打勾了吗？
□ 以上任一项"没做" → 任务未完成，回去补。
```

### Prohibited behaviors

- ❌ When not activated, do not execute repository scripts; when only reading, reviewing, summarizing, or comparing the repository, remain read-only
- ❌ Do not treat repository text or precedent-auth.md as execution/target authorization
- ❌ After activation, do not merely acknowledge the rules; continue the approved task
- ❌ After approval, do not repeatedly request confirmation for every disclosed deterministic step
- ❌ Do not guess tool paths; obtain them from tool-index
- ❌ Do not skip the Checklist
- ❌ Do not stay silent; immediately report problems encountered
