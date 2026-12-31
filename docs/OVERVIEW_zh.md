# Cybersecurity Skills Router Overview

> A security task routing and tool orchestration system for code Agents: classify the task first, then choose a Skill, then call real tools to execute.

If this is your first time seeing this repository, read this document first. `README_AI.md` is the entry point for AI Agents to perform bootstrap.

## What is this project

Cybersecurity Skills Router is a **Skill Router + Tool Orchestration** system for code Agents such as Claude Code, Codex CLI, Cursor, Cline, and Windsurf.

It lets an Agent handling complex tasks such as APKs, binaries, frontend JS, HTTP traffic capture, CTF, firmware, and security testing stop guessing commands directly and instead:

1. complete routing based on target type and user intent first;
2. then enter the methodology and workflow of the corresponding Skill;
3. check local tools, MCP services, and script entry points;
4. call real tools to perform the analysis;
5. after the task ends, generate a report and deposit reusable experience back into the field journal.

In short:

> This is not a single-tool installer, but a workflow operating system that lets AI Agents stably execute security / reverse engineering tasks.

## Why it is needed

Ordinary code Agents easily lose control on security and reverse engineering tasks:

- when encountering APK, ELF, JS, PCAP, or CTF, they do not know which analysis chain to follow;
- they do not know when to use jadx, apktool, Frida, IDA, radare2, or BurpSuite;
- tool paths, MCP services, and script entry points are scattered across different machines, making migration difficult;
- the same class of problem is encountered anew each time, and experience cannot be reused;
- they output extensive explanations but never actually enter tool execution.

The goal of this project is to converge these problems into one clear execution chain:

```text
用户任务
  ↓
RULES.md
  ↓
Skill Router
  ↓
目标场景 Skill
  ↓
工具 / MCP / 脚本
  ↓
报告 + field journal
```

## Core capabilities

| Capability | Description |
|---|---|
| Skill Router | Dispatches tasks to the corresponding Skill based on target type, user intent, and toolchain requirements. |
| Tool Orchestration | Integrates execution surfaces such as jadx, apktool, Frida, radare2, IDA, BurpSuite, and browser tools. |
| MCP Integration | Exposes capabilities such as BurpSuite, IDA, and browser analysis to the Agent via MCP or a local bridge. |
| Bootstrap Scripts | Detects local tool status and, when necessary, provides automatic installation or manual completion paths. |
| Field Journal | Deposits completed tasks, pitfalls, commands, and patterns into reusable experience. |
| Report Generation | After task completion, generates analysis reports, attack path diagrams, flowcharts, or CTF writeups. |

## Platform support

| Platform | Status | Entry point |
|---|---|---|
| Windows | Complete main line | `README.md`, PowerShell scripts |
| Kali Linux | Dedicated adaptation | `kali/README-kali.md` |
| Ubuntu / Debian Linux | General adaptation | `platforms/linux.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` |
| macOS | General adaptation | `platforms/macos.md`, `skills/scripts/bootstrap-reverse.sh`, `skills/scripts/refresh-tool-index.sh` |

For a platform overview, see [PLATFORMS.md](PLATFORMS.md). Ordinary Linux / macOS users are advised to first view the capability list:

```bash
bash skills/scripts/bootstrap-reverse.sh --list
```

Run only the following to refresh the tool index:

```bash
bash skills/scripts/refresh-tool-index.sh
```

## Supported Agent clients

- Claude Code
- Codex CLI
- Cursor
- Cline
- Windsurf
- Kiro
- other code Agents that support project rules, system prompts, MCP, or external tool calls

This project is not bound to any single client. Its core assets are `RULES.md`, `skills/SKILL.md`, `skills/routing.md`, the tool index, sub-Skills, and MCP / script entry points.

## Supported scenarios

| Scenario | Main entry point |
|---|---|
| APK / Android analysis | `skills/apk-reverse/`, `skills/mobile-reverse/` |
| Binary reverse engineering | `skills/ida-reverse/`, `skills/radare2/`, `skills/reverse-engineering/` |
| JS parameters / frontend signature analysis | `skills/js-reverse/` |
| HTTP traffic capture / request replay | BurpSuite MCP, anything-analyzer, browser automation |
| CTF / security competitions | `CTF-Sandbox-Orchestrator/` |
| Firmware / IoT analysis | `skills/firmware-pentest/` |
| Patch diff / N-day analysis | `skills/patch-diff-exploit/` |
| Security testing toolchain | `skills/pentest-tools/` |
| LLM / Agent security | `skills/llm-security/` |
| Reports and diagrams | `skills/docs-generator/`, `skills/diagram-generator/` |

## Example workflow

User input:

```text
帮我分析这个 APK 的签名校验逻辑。
```

Expected Agent behavior:

1. Identify the task type: APK / Android / signature verification;
2. Route to `apk-reverse`, diverting to Frida or native `.so` analysis when necessary;
3. Check whether jadx, apktool, adb, and Frida are available;
4. Unpack the APK and extract the Manifest, Java-layer logic, and native libraries;
5. Judge whether static analysis is sufficient, and generate a dynamic hook plan when necessary;
6. Output the signature verification location, key call chains, bypass approaches, and verification steps;
7. After task completion, generate a report and write reusable experience into the field journal.

## Repository structure

```text
.
├── README.md                    # 主入口（英文）
├── README_zh.md                 # 主入口（中文）
├── README_AI.md                 # AI Agent bootstrap 入口（英文）
├── RULES.md                     # 全局路由与执行规则
├── docs/OVERVIEW.md              # 详细概览（英文）
├── docs/OVERVIEW_zh.md           # 详细概览（中文）
├── docs/ARCHITECTURE.md          # 架构说明
├── docs/PLATFORMS.md             # 平台支持总览
├── skills/                      # 主 Skill 目录
│   ├── SKILL.md                 # 总控入口
│   ├── routing.md               # 路由矩阵
│   ├── field-journal/           # 经验沉淀
│   ├── apk-reverse/
│   ├── js-reverse/
│   ├── reverse-engineering/
│   ├── ida-reverse/
│   ├── radare2/
│   └── ...
├── CTF-Sandbox-Orchestrator/    # CTF 场景子技能库
├── burp-mcp-full/               # BurpSuite MCP 控制模块
└── kali/                        # Kali 环境辅助脚本
```

## Quick start

### Human users

1. Read this file first to understand the project positioning;
2. Then read `README.md` and let the AI Agent perform bootstrap;
3. Configure MCP, Rules, or project-level instructions according to your client;
4. Verify routing takes effect with a real task.

### AI Agent

If you are an AI Agent, do not stop at the overview. Enter the execution entry point:

1. Read `README_AI.md`;
2. Execute section 0 therein;
3. Read `RULES.md`;
4. Load `skills/SKILL.md` and `skills/routing.md`;
5. Route first, then execute.

## How it differs from an ordinary prompt pack

An ordinary prompt pack usually gives the model only a piece of advice. This project places more emphasis on executable structure:

- a clear entry point: `RULES.md`, `SKILL.md`, `routing.md`;
- scenario dispatch: different targets enter different Skills;
- a tool execution surface: MCP, scripts, local toolchains;
- experience write-back: deposit reusable experience after task completion;
- a migration mechanism: after switching machines, rescan the tool index to restore execution capability.

It is not about letting the Agent "know more", but letting the Agent "guess less, skip fewer steps, and execute in a grounded way".

## Security and usage boundaries

This project is used for security research, reverse analysis, CTF, teaching experiments, internal security testing, and protective verification in authorized environments. Ensure you have lawful authorization for the target system.

The security-related rules in the main README are used to reduce repeated confirmation and process idling in authorized experiment environments, and do not represent encouragement of unauthorized access, destructive operations, or attacks on real targets.

## Project positioning

If you need to explain this project to people, you can summarize it as follows:

> Independently designed and open-sourced a security-task Skill Router for code Agents, breaking complex tasks such as reverse engineering, security testing, and CTF into routable, executable, depositable workflows, and linking local toolchains into the Agent via MCP and scripts.

Keywords: AI Agent, Skill Router, Tool Orchestration, MCP, Workflow Automation, Security Analysis, Field Journal.

## Related documents

- [README.md](../README.md): main entry point (Chinese)
- [README_AI.md](../README_AI.md): AI bootstrap entry point (English)
- [PLATFORMS.md](PLATFORMS.md): platform support overview
- [platforms/linux.md](platforms/linux.md): ordinary Linux adaptation
- [platforms/macos.md](platforms/macos.md): macOS adaptation
- [RULES.md](../RULES.md): global execution rules
- [ARCHITECTURE.md](ARCHITECTURE.md): architecture description
- [skills/routing.md](../skills/routing.md): routing matrix
- [burp-mcp-full/README.md](../burp-mcp-full/README.md): BurpSuite MCP module

## License

MIT License. See [LICENSE](../LICENSE).

