---
name: browser-automation
description: |
  Unified automation entry. Covers browser automation (Playwright) and Windows desktop application automation (OpenReverse).
  Browser scenarios: open pages, click, fill forms, crawl, screenshot, automate logins, interact with pentest pages.
  Desktop scenarios: drive GUI tools such as IDA/x64dbg, Windows UI Automation, vision-driven interaction, capture desktop-app network traffic.
  Trigger keywords: browser automation, desktop automation, open a web page, fill a form, crawl, screenshot, automated login, Playwright, agent-browser, headless, OpenReverse, UIA, CUA, desktop operations, Windows automation.
---

# Desktop & Browser Automation

## ACTION REQUIRED (execute immediately after reading)

1. `NOW`: confirm whether the current task falls inside this skill's scope
2. `NOW`: read `../tool-index.md` and verify tool availability and real paths
3. `NEXT`: when a tool is missing, call bootstrap; never guess paths
4. `ACT`: enter the first workflow step and execute it; do not stop at acknowledgment

## Scope

Use this skill when the task involves:

### Browser scenarios (Playwright / agent-browser)
- Opening pages and operating page elements (click, fill, submit)
- Crawling page content or taking screenshots
- Automating login flows
- Interacting with web pages during pentesting (submit payloads, trigger XSS)
- Automating captcha pages
- Batch form submission

### Desktop application scenarios (OpenReverse)
- Driving Windows desktop applications (IDA Pro, x64dbg, Wireshark, and similar)
- Needing vision-driven interaction (CUA mode)
- Needing structured UI operations (UIA mode)
- Observing desktop-application network traffic (built-in mitmproxy)
- Automating GUI operations of reverse-engineering tools
- Black-box testing desktop software

### Division of labor

| Scenario | Use |
|----------|-----|
| Operate a web page (inside a browser) | **Playwright / agent-browser** |
| Operate a desktop application (Windows GUI) | **OpenReverse** |
| Packet-capture analysis, HTTP request capture | anything-analyzer or the OpenReverse network lane |
| JS breakpoints, hooks, CDP debugging | jshookmcp |
| Locating signature algorithms, environment rebuild | js-reverse |

Simple rule:
- The target is a web page → Playwright
- The target is a Windows desktop application → OpenReverse
- Both → combine them

---

## Part 1: Browser automation (Playwright / agent-browser)

### Core workflow

```bash
# 1. Open the page
agent-browser open <url>

# 2. Get interactive elements (returns @e1, @e2... references)
agent-browser snapshot -i

# 3. Operate elements by reference
agent-browser click @e1
agent-browser fill @e2 "text"

# 4. Close when done
agent-browser close
```

### Command reference

```bash
# Navigation
agent-browser open <url>
agent-browser close

# Page snapshots
agent-browser snapshot        # full accessibility tree
agent-browser snapshot -i     # interactive elements only (recommended)

# Interaction
agent-browser click @e1
agent-browser fill @e2 "text"
agent-browser type @e2 "text"
agent-browser press Enter
agent-browser scroll down 500

# Read information
agent-browser get text @e1
agent-browser get title
agent-browser get url

# Waiting
agent-browser wait @e1
agent-browser wait 2000
agent-browser wait --load networkidle
```

### Cautions
- Always run `agent-browser close`, otherwise the process leaks
- Snapshot before operating; never guess element references
- After submitting a form, wait for the page to settle with `wait --load networkidle`

---

## Part 2: Desktop application automation (OpenReverse)

### Overview

[OpenReverse](https://github.com/zhexulong/openreverse) is a desktop interaction and evidence-capture framework built for AI agents. It supports:
- **UIA mode**: Windows UI Automation, structured desktop control operations
- **CUA mode**: vision-driven interaction (Computer Use Agent), suited to complex GUIs
- **Network observation**: built-in mitmproxy plus local capture

### Choosing an interaction mode

| Mode | Fits | Underlying mechanism |
|------|------|----------------------|
| UIA | The target app exposes standard Windows controls (buttons, text boxes, lists) | Windows UI Automation API |
| CUA | The target app has a complex or non-standard UI (IDA's disassembly view, custom-rendered interfaces) | Vision recognition + mouse/keyboard |

### Network observation modes

| Mode | Fits |
|------|------|
| Proxy Lane | The target app can be configured to use a proxy (recommended) |
| Local Lane | The target app cannot use a proxy and needs local capture |

### Install and configure

```bash
# 1. Clone the project
git clone https://github.com/zhexulong/openreverse.git
cd openreverse

# 2. Install dependencies
npm install

# 3. Wire it into the agent host (Claude Code / Codex / Zed)
npm run init:agents -- --target=all /path/to/project

# 4. Install the CUA runtime (needed for vision-driven mode)
npm run install:cua-runtime
npm run doctor:cua-runtime

# 5. Install network-observation dependencies (needed for capture)
npm run install:mitmproxy
npm run doctor:network
```

### Common combinations

| Need | Configuration |
|------|---------------|
| Drive a desktop app only | UIA or CUA, no network lane |
| Drive a desktop app + capture traffic | UIA/CUA + proxy lane |
| Drive a desktop app + local capture | UIA/CUA + local lane |

### Reverse-engineering examples

```text
Scenario: automate IDA Pro for batch analysis

1. Open IDA Pro with OpenReverse CUA mode
2. Load the target binary automatically
3. Wait for analysis to finish
4. Export the function list through UI operations
5. Simultaneously observe IDA's network behavior with the network lane (e.g. Lumina requests)
```

```text
Scenario: automate x64dbg debugging

1. Start x64dbg with OpenReverse UIA mode
2. Load the target program
3. Set breakpoints
4. Run and observe register/memory changes
5. Capture screenshots as evidence
```

---

## On-demand bootstrap

### Automation boundaries

| Tool | Auto-install | Method | Notes |
|------|--------------|--------|-------|
| Playwright | ✓ | npm + npx playwright install | Browser automation engine |
| agent-browser CLI | ✓ | npm install -g agent-browser | Browser operation CLI |
| Node.js | ✓ | winget | Prerequisite |
| OpenReverse | ✗ | Manual clone + npm install | Experimental, heavy dependencies |
| mitmproxy | ✗ | Manual install | Required by OpenReverse network observation |

### Bootstrap triggers

- Playwright missing for browser work → bootstrap automatically
- OpenReverse needed for desktop work → walk the user through manual installation (give the full steps)

### OpenReverse manual install guidance

If the AI detects that desktop automation is needed but OpenReverse is not installed:

```markdown
⚠️ **OpenReverse is required for desktop application automation**

**Install steps**:
1. `git clone https://github.com/zhexulong/openreverse.git`
2. `cd openreverse && npm install`
3. `npm run init:agents -- --target=all <your project path>`
4. For vision mode: `npm run install:cua-runtime`
5. For network observation: `npm run install:mitmproxy`

**Verify**: `npm run doctor:cua-runtime` and `npm run doctor:network`
```

---

## Routing context

**Upstream entry**: `skills/SKILL.md` (master control), `routing.md`
**Applies to**: any task that must automate a browser or a desktop application
**Downstream exits**:
- Captured requests need analysis → `anything-analyzer` or `js-reverse`
- JS debugging/hooking needed → `jshookmcp`
- Signature algorithm recovery needed → `js-reverse`
- The desktop app is a reverse-engineering tool → `ida-reverse/`

**Peer modules**: `js-reverse` (browser work may need JS analysis afterwards), `ida-reverse` (OpenReverse can automate the IDA GUI)

## Task-completion self-check (MUST pass before claiming completion)

- [ ] Did I execute every workflow step (rather than only reading them)?
- [ ] Did I use real tool paths from `tool-index`?
- [ ] Did I produce reproducible evidence (commands/scripts/screenshots/report)?
- [ ] Did I complete and write back the checklist items RULES requires?
