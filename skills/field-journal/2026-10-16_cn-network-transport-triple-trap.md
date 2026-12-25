---
name: cn-network-transport-triple-trap
description: Three transport-layer traps when reaching overseas APIs from mainland China: Node fetch ignores proxies, CF TLS fingerprinting, execFile mangles UTF-8 request bodies via GBK
metadata:
  type: project
---

# Three transport-layer traps when reaching overseas APIs from mainland China

**Date**: 2026-10-16
**Scenario category**: Packet capture analysis / other (network transport layer)
**Target**: `{target_domain}` (overseas API, accessed via a local proxy)

## Background

Direct connection to the overseas target from this host is unusable; a local proxy (`127.0.0.1:{port}`) is required. During the same period,
`curl` requests succeeded reliably while Node's native `fetch` reported `fetch failed`. Step-by-step investigation confirmed **three independent problems stacked**.

## The three traps and their criteria

### Trap 1: Node's fetch (undici) **does not read** `HTTPS_PROXY` / `HTTP_PROXY` env vars by default

| Call style | Reads proxy env vars |
|---|---|
| `curl` | ✅ yes |
| Node `fetch` | ❌ **no by default** → `fetch failed` |

**Fix (Node 24+)**: `NODE_USE_ENV_PROXY=1 node app.js` or `node --use-env-proxy app.js`

### Trap 2: even with the proxy configured, Node's undici **TLS fingerprint fails Cloudflare** (403 Just a moment)

At the same moment `curl` returns 200 — so it is not the IP or the proxy, it is the **client fingerprint**.
⇒ **Conclusion: for CF-protected overseas endpoints, do not use Node fetch; use curl directly.**

### Trap 3: on Windows, `execFile('curl', args)` **arguments go through the system code page (GBK/CP936)**, corrupting UTF-8 request bodies

The symptom is highly misleading:

| Request body content | Result |
|---|---|
| Pure ASCII | **success** |
| Contains Chinese | upstream returns `illegal parameter` (server-side UTF-8 decoding fails) |
| **Contains Korean** | **"unexpectedly" succeeds** — because GBK cannot represent Korean, it is replaced with `?`, falling back to ASCII |

**Fix**: always write the request body to a **temp file** and use `--data-binary @<file>` (the file is written as UTF-8);
**never** use `-d '<json>'`. Go through a file even when the content is currently ASCII only — so that the day a higher layer adds Chinese, you will not step on it again.

## Recommended transport shape (directly reusable)

```js
// Use curl as the transport layer; rationale and key points:
//  ① DNS poisoning / proxy: curl reads the system proxy, Node fetch does not
//  ② CF challenge: Node TLS fingerprint is blocked, curl passes
//  ③ Chinese body: command-line args get mangled by GBK ⇒ write body to a temp file + --data-binary @file
//  ④ windowsHide: true — see "side trap" below
const args = [
  '-s', '--compressed', '-m', String(sec), '-A', UA,
  '-X', method, '-w', '\n__HTTP__%{http_code}',
];
if (proxy) args.push('--proxy', proxy);
args.push('--data-binary', '@' + tmpFile);   // ← body must go through a file
args.push(url);
execFile('curl', args, { windowsHide: true, maxBuffer: 32 * 1024 * 1024 }, cb);
```

**Side trap**: `execFile` / `spawn` default to **`windowsHide: false`** on Windows (note `exec` defaults to true),
and this host's default terminal is Windows Terminal ⇒ **every curl call pops a terminal window and steals focus**.
In high-frequency polling this shows as "windows constantly popping up and closing". Adding `windowsHide: true` fixes it at the root with no functional impact.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| All Node requests `fetch failed` | undici does not read proxy env vars | `NODE_USE_ENV_PROXY=1` | 20 min |
| Still 403 with the proxy configured | undici TLS fingerprint blocked by CF | Switch to curl | 25 min |
| POST with Chinese reports invalid parameter, but Korean succeeds | Command-line args mangled by GBK, breaking UTF-8 | Body via temp file + `--data-binary @file` | 40 min |
| Terminal windows popping wildly during high-frequency requests | `execFile` defaults to `windowsHide:false` | Add `windowsHide:true` | 15 min |

## Reusable patterns

**"Try both clients at the same moment" is the fastest layered criterion**:
`curl` succeeds while Node fails ⇒ the problem is in the **client stack** (proxy / TLS fingerprint), not the network or target;
both fail ⇒ it really is a network / target problem. Do not suspect DNS first.

**"The error content changes with the data language" is a strong encoding-problem signal**:
ASCII succeeds / Chinese fails / Korean "unexpectedly" succeeds — this combination is basically a direct verdict of **code-page conversion breaking UTF-8**.

## Improvement suggestions for this package

- `bootstrap` and the docs layer should add a **general note**: in "Windows + mainland China + overseas API" scenarios
  default the transport layer to curl, with explicit `windowsHide`.
- If package examples use Node fetch against overseas endpoints, the docs should state the two limits: `NODE_USE_ENV_PROXY` and the CF fingerprint.

## Evolution actions

- [x] Added pitfalls entries
- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs

## Environment info

- OS: Windows 10.0.22631
- Tool versions: Node v26.7.0 / curl (system) / PowerShell 5.1
- Target platform/version: overseas API (HTTPS, behind CDN/WAF)

---

<!-- [evolution stats] New patterns this time: 3 (proxy / fingerprint / encoding) | Toolchain issues fixed this time: 3 -->
