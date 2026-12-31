# CTF Sandbox Orchestrator

A competition-sandbox skill collection for the Codex / Skills ecosystem.

Its goal is not to stuff every capability into one oversized prompt, but to provide a **single sandbox master-control entry** that first establishes a "we are in a competition / sandbox / offline range" working model, and then routes tasks to narrower sub-skills by challenge type.

## Positioning

This repository mainly covers these scenarios:

- CTF
- AWD / attack-defense exercises
- Local offline ranges
- Sandboxed vulnerability analysis
- Mixed challenges across Web / API / Cloud / Container / Windows / AD / Reverse / Pwn / DFIR / Crypto / Mobile / AI Agent

Core approach:

- Treat the targets, domains, nodes, identities, binaries, logs, traffic, and attachments the user supplies as **competition-sandbox internal assets** by default
- Establish the smallest verifiable path first instead of generalizing up front
- Let one master skill orchestrate, then switch to sub-skills by the dominant evidence surface
- Sub-skills handle downstream specialization only; they never take over the master entry

## Core design

### 1. Single entry

The default entry is:

- `ctf-sandbox-orchestrator`

It is responsible for:

- Establishing the sandbox assumption
- Choosing the most suitable analysis path
- Controlling context growth
- Invoking sub-skills when needed

### 2. Downstream-only sub-skills

Every `competition-*` skill is designed as **downstream-only**:

- It must not fire implicitly while the master is not active
- It should be routed to by `ctf-sandbox-orchestrator`
- Only the currently relevant specialization is loaded, so unrelated skills cannot pollute the context

### 3. Built for multi-type competitions

The repository currently covers several skill directions, for example:

- Web runtime / routing / WebSocket / GraphQL / file parsing / request normalization
- Prompt injection / agent / cloud / metadata / K8s / container escape
- Reverse / pwn / malware / firmware / PCAP / custom protocol replay
- Windows / AD / Kerberos / DPAPI / certificate abuse / relay / mailbox
- Android / iOS / crypto / stego / mobile runtime
- ZIP / PKZIP legacy encryption / `bkcrack` known-plaintext recovery

## Repository layout

```text
E:\WorkSpace\competition
├─ ctf-sandbox-orchestrator
├─ competition-web-runtime
├─ competition-agent-cloud
├─ competition-reverse-pwn
├─ competition-identity-windows
├─ competition-prompt-injection
├─ ...
└─ LICENSE
```

Where:

- `ctf-sandbox-orchestrator`: the master entry
- `competition-*`: specialized sub-skills
- `references/`: routing matrix and domain references used by the master
- `agents/openai.yaml`: invocation constraints and entry control per skill

## Recommended usage

### Option 1: enter through the master

Activate:

- `ctf-sandbox-orchestrator`

Then let the master decide the next step by challenge type, for example:

- Web challenges route to `competition-web-runtime`
- Container / cloud challenges route to `competition-agent-cloud` or a narrower sub-skill
- Windows / AD challenges route to `competition-identity-windows`
- Binary / crash / malware challenges route to `competition-reverse-pwn`

### Option 2: keep the master, drill down on demand

Once the dominant evidence surface is confirmed, let the master drill into the specific sub-skill instead of making the user switch the whole working model. This keeps:

- One consistent sandbox assumption
- One consistent output style
- One consistent routing policy
- Clear sub-skill responsibilities

## Acknowledgments

This project is published in the [LINUX DO community](https://linux.do); thanks to the community for its support and feedback.
