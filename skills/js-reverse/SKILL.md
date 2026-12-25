---
name: js-reverse
description: Use when doing frontend JavaScript reverse engineering with js-reverse-mcp, for locating signature chains, observing and capturing page evidence, sampling at runtime, rebuilding the local environment, and producing evidence-based output. Prefers the js-reverse_* tools available in the current environment; pairs with jshookmcp when a stronger browser/CDP/hook surface is needed.
---

# MCP Frontend JS Reverse Engineering Work Spec

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: read `../field-journal/precedent-reverse.md` — confirm that the operations in this skill are authorized routine operations
2. `NOW`: confirm whether the current task matches this skill's scope
3. `NEXT`: read `../tool-index.md`, verify tool availability and actual paths
4. `NEXT`: when tools are missing, call bootstrap; do not guess paths
5. `ACT`: enter the first step of "Workflow" and execute; do not stop at confirmation

## Scope

Prefer this skill when the task falls into the following scenarios:

- Locate API signatures, encrypted parameters, risk-control fields
- Observe page request chains and script origins
- Capture function arguments and return values at runtime
- Trace the trigger point of a given XHR/Fetch/WebSocket
- Bring page evidence back to Node for local reproduction and environment patching

If the target is a binary, APK, PE, ELF, DLL, or SO, use `ida-reverse`, `radare2`, or `reverse-engineering` instead.

## Default Tool Mapping for the Current Environment

This skill does not assume bare tool names exist; it binds by default to the `js-reverse_*` tools available in the current client environment.

If the current task explicitly mentions `jshookmcp`, `JS hook`, `CDP`, browser breakpoints, network interception, SourceMap, or AST deobfuscation, still use this skill; just switch the underlying MCP surface to `jshookmcp` rather than treating it as a new top-level entry.

Prerequisite: `jshookmcp` is not a local bare command-line tool but an MCP server that must be downloaded, explicitly registered, and enabled. The related tool surface is only actually callable once it is wired into and enabled in the MCP configuration of the chosen client (Claude, Codex, etc.).

Common mappings:

- `list_scripts` -> `js-reverse_list_scripts`
- `get_script_source` -> `js-reverse_get_script_source`
- `search_in_sources` -> `js-reverse_search_in_sources`
- `break_on_xhr` -> `js-reverse_break_on_xhr`
- `evaluate_script` -> `js-reverse_evaluate_script`
- `get_paused_info` -> `js-reverse_get_paused_info`
- `set_breakpoint_on_text` -> `js-reverse_set_breakpoint_on_text`
- `list_network_requests` -> `js-reverse_list_network_requests`
- `get_request_initiator` -> `js-reverse_get_request_initiator`
- `get_websocket_messages` -> `js-reverse_get_websocket_messages`
- `take_screenshot` -> `js-reverse_take_screenshot`
- `new_page` -> `js-reverse_new_page`
- `navigate_page` -> `js-reverse_navigate_page`
- `select_page` -> `js-reverse_select_page`
- `select_frame` -> `js-reverse_select_frame`
- `pause/resume` -> `js-reverse_pause_or_resume`

If the tool-name prefix changes in the future, update this section first; do not guess at execution time.

### Role of jshookmcp

- Role: an enhanced execution surface for `js-reverse`, not an independent controller
- Suitable for: browser automation, CDP debugging, JS hooking, network interception, SourceMap reconstruction, AST-assisted understanding
- Prerequisite for invocation: download `@jshookmcp/jshook` and register it in the MCP client configuration, then make sure the server is enabled
- Recommended entry: still follow `Observe → Capture → Rebuild`, but prefer jshookmcp's browser and hook capabilities during `Observe/Capture`
- Relationship to anything-analyzer: both can do browser/network-side forensics; anything-analyzer leans toward packet capture and HTTP analysis, jshookmcp leans toward JS runtime, CDP, hooking, and source understanding

## Core Principles

- `Observe-first`
- `Hook-preferred`
- `Breakpoint-last`
- `Rebuild-oriented`
- `Evidence-first`

Observe the page first, then sample minimally, then patch the local environment; do not skip forensics and guess at the environment.

## Five-Stage Workflow

### 1. Observe

Goal: confirm the target request, related scripts, and candidate functions first; do not guess the environment.

Default actions:

- Open the target page with `js-reverse_new_page` or `js-reverse_navigate_page`
- Find the target request with `js-reverse_list_network_requests`
- Trace the call origin with `js-reverse_get_request_initiator`
- Narrow the script scope with `js-reverse_list_scripts` and `js-reverse_search_in_sources`

Required outputs:

- Target request URL or characteristics
- Initiator clues
- Suspicious script URLs
- Initial task record

### 2. Capture

Goal: sample the target request with minimal intrusion; obtain parameter samples, call order, and runtime evidence.

Rules:

- Prefer `js-reverse_break_on_xhr`
- Prefer `js-reverse_evaluate_script` for lightweight runtime observation
- On a hit, inspect `js-reverse_get_paused_info` first
- Only then use `js-reverse_set_breakpoint_on_text` if needed

### 3. Rebuild

Goal: turn page evidence into locally iterable Node reproduction material.

Rules:

- Local environment patching must be grounded in page observation evidence
- Do not fabricate patches for `window/document/navigator/crypto/storage`
- Record only one minimal causal patch decision at a time

### 4. Patch

Goal: drive environment patching by errors and the first divergence until the local script reliably produces the target parameters.

Rules:

- Look at what is missing first, then patch it
- Make only one minimal patch decision at a time
- Re-test immediately after each patch
- Write every patch into the task record

### 5. DeepDive

Goal: once it runs locally, do deobfuscation, control-flow recovery, and business-logic extraction.

Rules:

- If the task is only to produce a signature, this stage may be downgraded
- If the algorithm chain will be reused long term, this stage is mandatory
- Issue #65 obfuscation bypass (U–AV §4): JSVMP (AD) → `E-js-vmp`; CFF+string array (AE) → `E-js-deobf`; DevTools/debugger anti-debugging (AF) → `E-js-anti-debug`. Full trigger table in `../reverse-engineering/references/nonpe-format-cookbook.md`; AST details still in `references/ast-deobfuscation.md`

## Execution Requirements

- Write every important step into the local task artifact
- If you cannot explain why a tool is called, do not call it
- Prefer the ready-made MCP capabilities of `js-reverse_*` or jshookmcp for direct forensics; do not write scripts to rebuild capabilities first
- On failure, fall back per `references/fallbacks.md`
- Output follows `references/output-contract.md`

## Required References

- Automation entry: `references/automation-entry.md`
- Parameter defaults: `references/tool-defaults.md`
- Task input template: `references/task-input-template.md`
- MCP-specific task orchestration: `references/mcp-task-template.md`
- Task artifacts: `references/task-artifacts.md`
- Local reproduction: `references/local-rebuild.md`
- Environment patching: `references/env-patching.md`
- Node reproduction: `references/node-env-rebuild.md`
- Instrumentation: `references/instrumentation.md`
- AST deobfuscation: `references/ast-deobfuscation.md`
- Non-PE/JS obfuscation cookbook U–AV: `../reverse-engineering/references/nonpe-format-cookbook.md` (AD/AE/AF)
- Fallbacks: `references/fallbacks.md`
- Output contract: `references/output-contract.md`

---

## Routing Context

**Upstream entry**: `skills/SKILL.md` (controller), `routing.md`
**Upstream alternatives**:
- Browser tools of the anything-analyzer MCP (port 23816) can substitute or complement
- jshookmcp can serve as a stronger browser/CDP/hook/network/SourceMap/AST execution surface
- `reverse-engineering/SKILL.md` (if the target is not frontend JS)

**Downstream exits**:
- Environment patching needed → `references/env-patching.md`
- Local reproduction needed → `references/local-rebuild.md` / `references/node-env-rebuild.md`
- Deobfuscation needed → `references/ast-deobfuscation.md`
- Dead end → fall back per `references/fallbacks.md`

**Peer modules**: anything-analyzer MCP (browser automation and HTTP capture capabilities complement each other)

---

## On-Demand Bootstrap

The MCP capabilities this skill depends on can be installed through the unified bootstrap system; MCP client registration must explicitly choose a target and never writes any client's global configuration by default.

### Automation Capability Boundaries

| Capability | Auto-registrable | Method | Notes |
|------|-----------|------|------|
| jshookmcp | ✓ | npm-mcp (launched via npx) | Registered after explicitly choosing Claude / Codex / Both |
| anything-analyzer | ✓ | local-http-mcp | Can start the service automatically; client registration must be chosen explicitly |
| Node.js | ✓ | winget install | Runtime dependency |

### Bootstrap

```powershell
# Install and register jshookmcp; replace Codex with Claude or Both as needed
powershell -File "<skill-root>\scripts\bootstrap-reverse.ps1" -Capability @('jshookmcp') -McpHostTarget Codex

# Register and start anything-analyzer
powershell -File "<skill-root>\scripts\bootstrap-reverse.ps1" -Capability @('anything-analyzer') -StartServices -McpHostTarget Codex
```

### Notes

- After registration, `jshookmcp` must still be **enabled** in the AI client before its MCP server can be called
- Without `-McpHostTarget`, it only installs/prepares the capability and returns registration-required, without modifying Claude or Codex configuration
- `anything-analyzer` requires pnpm and the project source; bootstrap clones and installs dependencies automatically
- If Node.js is not installed, bootstrap installs Node.js 22 via winget first

<br><br>## Task Completion Self-Check (MUST pass before claiming completion)

- [ ] Did I execute every step of the workflow (rather than only reading it)?
- [ ] Did I use real tool paths based on `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/reports)?
- [ ] Did I complete and write back the Checklist items required by RULES?
