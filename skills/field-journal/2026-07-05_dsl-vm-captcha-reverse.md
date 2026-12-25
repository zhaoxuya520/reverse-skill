---
name: dsl-vm-captcha-reverse-2026-07-05
description: Full reverse analysis of a captcha system — JS frontend modules + DSL VM risk engine
metadata:
  type: project
  tags: [captcha, reverse, dsl-vm, wasm, frontend]
  date: 2026-07-05
  status: completed
---

# Full reverse analysis of a captcha system

## Scenario
Target: reverse a large captcha system to understand its complete working principle and verification flow.

## Target entities
- **nc.js** (72KB) — Webpack-bundled slider core (9 modules)
- **fireyejs.js** (583KB) — DSL VM interpreter (26-opcode custom instruction set)
- **awsc.js** (9KB) — module loader
- **secaptcha.js** (72KB) — WASM C build artifact (emscripten)
- **et_f.js** (262KB) — another DSL VM-type file

## Validated technical approaches

### Approach A: Selenium + CDP drag (recommended)
Send native mouse events via CDP `Input.dispatchMouseEvent` to complete the check in a real browser.
- Success rate: high
- Requires: Chrome + Selenium/Playwright

### Approach B: Playwright headless browser Runner
Load the DSL VM and module loader in Playwright, expose the token over an HTTP API.
- Success rate: medium (depends on the WASM initialization environment)

### Approach C: Pure requests protocol verification
Call the API endpoints directly over HTTP to verify.
- Success rate: **extremely low** (the token is strongly bound to the browser's TLS/IP/fingerprint)
- Not recommended

## Key findings

1. **The token cannot be used outside the browser** — when a DSL VM-generated token is submitted, the server validates context consistency (TLS JA3, IP, Cookie, Referer, etc.)

2. **fireyejs.js is not a WASM binary but a DSL VM** — a 583KB pure-JS custom virtual machine executing encoded instructions through an interpreter loop over 26 opcodes

3. **nc.js's 9 modules fully reversed (100%)** — including API endpoints, slider UI, interaction logic, the ncSessionID algorithm, i18n, etc.

4. **The real WASM build artifact is secaptcha.js** — 72KB, uses SharedArrayBuffer + Atomics, emscripten-compiled from C

## Pitfall log

1. A test appkey does not trigger real verification; you must use the appkey of a real page
2. `initialize` returning a specific status code is what indicates slider mode; returning `success` is only a session-creation acknowledgment
3. In performance logs, the URL event of a JSONP request may be captured incompletely depending on how the script tag is injected
4. Exported function names do not exist in the DSL VM file (they are encoded by the VM); the real exports are exposed through the module registry

## Reusable patterns

- **DSL VM reverse pattern**: `extract cases → classify opcodes → analyze constant tables → trace functions → extract exports`
- **Generic captcha system architecture**: `entry JS → module loader (WASM/DSL) → API transport layer → frontend UI → server-side verification`
- **CDP native event bypass**: `Input.dispatchMouseEvent` bypasses detection, independent of WebDriver

## Toolchain

- Selenium + CDP: browser automation + native mouse events
- Playwright: headless browser + route interception
- Python requests: pure API calls (verification failed)
- Node.js + Playwright: Runner service

## File structure

```
project root/
├── slider_v3.py                # improved CDP drag
├── protocol_v2.py               # pure protocol version (verification failed)
├── phase3_final.py              # full Playwright capture
├── monitor_inject.js            # page monitoring Hook
├── runner/                      # Node.js Runner
├── captured_js/                 # captured JS files
├── hook_data/                   # data captured by hooks
├── wasm_output/                 # WASM extraction output
└── COMPLETE_REVERSE_REPORT.md   # full reverse report
```

## Reference links

- [[dsl-vm-reverse]] — DSL VM reverse skill doc
