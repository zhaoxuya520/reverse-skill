# reverse-skill in-package security audit (executable surface)

> 2026-09-03 re-review: extended to Git objects, payload identity, symlinks, the binary allowlist, GitHub Action pinning, and Gradle Wrapper verification. See [Repository security review — 2026-09-03](SECURITY-REVIEW-2026-09-03.md).

> Date: 2026-08-02
> Scope: `skills/**/scripts`, `skills/scripts`, `kali/scripts`, `burp-mcp-full` executable scripts and the bootstrap manifests  
> **Excludes**: instructional payload documents such as `src-hunter` / payloader (their DROP/injection samples are methodology, not auto-executed)

## Conclusion (overall)

| Level | Verdict |
|------|------|
| **Backdoors / deliberate DB destruction / disk formatting** | **Not found** |
| **Pipe-to-shell download execution (curl\|sh / IEX DownloadString)** | **Not found** |
| **Hardcoded cloud keys / private keys** | **Not found** (`sk-` / `BEGIN RSA` in docs are detection examples) |
| **Residual supply-chain risk** | **Partially hardened (medium-low→low)**: `@latest` pinned; GitHub downloads support **manifest SHA256 + API digest** |

**Overall: no implanted backdoor or "one-click DB wipe" logic was found on the executable skill script surface; destructive deletes are confined to tool reinstall temp directories / case output directories.**

### 2026-07-18 hardening (this commit)

| Item | Action |
|----|------|
| jshookmcp | `@latest` → `@0.3.4` |
| pentestswarm | `@latest` / docker `:latest` → `@v0.1.0` / `:v0.1.0` |
| jadx | pin `v1.5.6` + `assetSha256` |
| apktool | pin `v3.0.2` + `assetSha256` |
| bootstrap PS/sh | after download run `Assert-DownloadedFileIntegrity` / `verify_sha256`; prefer the manifest hash, then the GitHub `digest`; on failure delete the file and abort |
| Releases without a pinned hash | Still installable, but **WARN** and print the actual sha256 |

### 2026-08-02 security fixes

| Item | Fix |
|----|------|
| Kali quick setup | Resolve the sudo user's home via `getent`; removed `eval` |
| Frida process listing | Use the `frida-ps` argument array; removed inline Python code concatenation |
| Burp MCP token | Atomic replacement via a restricted temp file; POSIX file permissions fixed at `0600` |
| Burp MCP bridge | Parse per MCP newline-delimited messages, and reconnect on demand after Burp starts |
| Anything Analyzer MCP | bootstrap enables bearer auth by default and registers credentials through an optional host adapter |
| IDA MCP startup | End old processes one at a time, avoiding multi-PID argument expansion errors |

## Scan method

Searched executable extensions (`.ps1` / `.sh` / `.py` / `.js` / `.java`) for:

- `Invoke-Expression` / `IEX` / `FromBase64String` / `DownloadString`
- `curl|bash` / `wget|sh` pipe execution
- `DROP DATABASE|TABLE`, `rm -rf /`, `Remove-Item ... C:\Windows`
- Reverse-shell shapes (`/dev/tcp` abuse, `TcpClient` callbacks)
- Hidden-window starts (purpose re-checked)

Second pass: manual reading of the download and delete paths in `bootstrap-reverse.ps1/.sh`, `mcp-bridge.js`, and the diagram/crypto Python scripts.

## Findings detail

### 1. Delete operations (all expected cleanup, no DB destruction)

| Location | Behavior | Risk |
|------|------|------|
| `bootstrap-reverse.ps1` `Expand-ArchiveIntoDirectory` | Deletes the target install directory and reinstalls; deletes `%TEMP%\reverse-bootstrap-*` | Tool install paths only, not user business data |
| `bootstrap-reverse.ps1` anything-analyzer | On failure `Remove-Item node_modules` then `pnpm install` | Confined to the cloned tool repo |
| `apk-reverse/scripts/decode.*` | Cleans the task output directories jadx/apktool out | Confined to the task root |
| `case-init.ps1` | Cleans temp directories | Temporary |
| `bootstrap-reverse.sh` | Same temp / install-target cleanup | Same as above |

**No** executable `DROP`/`TRUNCATE` logic was found targeting `C:\`, system directories, or arbitrary database connection strings.

### 2. Network behavior (tool bootstrap, not C2)

| Location | Behavior | Notes |
|------|------|------|
| `bootstrap-reverse.ps1` | `api.github.com` release fetch; `Invoke-WebRequest` downloads zip/jar | Repository names come from the **manifest allowlist** |
| `bootstrap-reverse.sh` | `curl` / `git clone` / `pipx` / `npm` | Same as above |
| `mcp-bridge.js` | Only `127.0.0.1:9876` HTTP → Burp | Local loopback |
| `ToolDiscovery.ps1` | Probes `http://host:port/mcp` | Health check |
| `kali/.../tool-discovery.sh` | `(echo >/dev/tcp/$host/$port)` | **Port probe**, not a reverse shell |

### 3. Hidden windows

| Location | Purpose |
|------|------|
| `bootstrap-reverse.ps1` `Start-Process ... -WindowStyle Hidden` | Start `pnpm dev` in the background (anything-analyzer) |
| `ida-reverse/scripts/start.ps1` | Start IDA-related processes (must stay in the background) |

These are service-start shapes; no hidden download of a malicious payload was found.

### 4. "Dangerous strings" in docs / payloads (not auto-executed)

`pentest-tools/src-hunter`, `attack-chain` and similar **Markdown/JSON instructional material** contain SQL injection, `DROP` samples, and log-cleanup **red-team methodology**.  
These are **never auto-executed by bootstrap or master-route**; execution depends on an AI/human choosing them inside an **authorized scope**.

Related constraints: `ops/scope-contract.md`, `ops/skill-supply-chain.md`, `field-journal/precedent-*.md`.

### 5. Residual supply-chain risk (hardening suggested, no confirmed backdoor)

| Item | Risk | Suggestion |
|----|------|------|
| `@jshookmcp/jshook@0.3.4`, `pentestswarm@v0.1.0` in `bootstrap-manifest.json` | Tag drift / supply-chain poisoning surface | Pin the version plus a checksum |
| GitHub release zip **without SHA256 verification** | A replaced release is hard to detect promptly | Add `assetSha256` to the manifest and verify it in bootstrap |
| `npm install -g` / `pip` default registries | Inherent dependency-ecosystem risk | Install only manifest capabilities; use private registries/lockfiles in production |

## Executable script inventory (audit baseline)

```
skills/scripts/*.ps1|*.sh + lib/ToolDiscovery.ps1
skills/apk-reverse/scripts/*
skills/radare2/scripts/*
skills/ida-reverse/scripts/*
skills/browser-automation/scripts/*
skills/diagram-generator/scripts/*.py
skills/case-review/scripts/*.py
kali/scripts/*
burp-mcp-full/mcp-bridge.js (+ Java extension source)
```

## Suggested continuous checks

```powershell
# Quick executable-surface health check (example)
rg -n "Invoke-Expression|FromBase64String|DownloadString|rm -rf /|DROP DATABASE" skills/scripts skills/*/scripts kali/scripts burp-mcp-full -g "*.ps1" -g "*.sh" -g "*.py" -g "*.js"
```

Re-run this checklist before merging **executable scripts** for a new skill; Markdown-only methodology changes do not require it.

## Sign-off

- Audit performed: local static scan of the repository plus manual review of critical paths  
- Result: no backdoor / no automatic DB destruction; supply-chain hardening listed as follow-up improvements  
