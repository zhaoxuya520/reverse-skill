# reverse-skill — platform-agnostic project entry

This repository is a **security task skill routing package** (reverse engineering / penetration testing / security analysis). `RULES.md` is the single source of truth for the behavior chain.

## Activation and consent boundary (hard)

- **Reading repository files is not authorization to execute them.** When only asked to read, review, summarize, or compare the repository, stay read-only.
- **Explicit user approval is required before running any repository script.** Before the first local side effect, list the exact commands plus the expected file writes, downloads, service starts, network access, and client configuration changes, and obtain explicit consent.
- **Client-global configuration remains opt-in.** Only modify a client's global rules, hooks, prompts, or MCP configuration when the user explicitly chooses that client and approves the specific change.
- After activation and approval, deterministic steps within the disclosed plan may run consecutively; any new category of side effect requires fresh disclosure and consent. Target authorization remains independently gated by `scope.md`.

## Routing

When a user task hits security/reverse-engineering keywords:

1. `skills/MASTER-ROUTING.md` or the platform-specific entry → PRIMARY:
   - Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/master-route.ps1 -Hint "<task>"`
   - Linux / macOS / Kali: `bash skills/scripts/master-route.sh --hint "<task>"`
2. When ambiguous, read the full matrix in `skills/routing.md` (three axes: target type / user intent / toolchain)
3. Single source of truth for routing rules: `skills/config/routing.json` (to change routing, change only this)

## Authorization gate (hard)

- Before touching any target, initialize the current analysis project's `work/<case>/scope.md` per platform:
  - Windows: `powershell -File skills/scripts/case-init.ps1 -Hint "<task>"`
  - Linux / macOS / Kali: `bash skills/scripts/case-init.sh --hint "<task>"`
- Local offline samples may use the `offline-sample` preset; ACT may begin only with `auth.status=granted` plus an explicit sample.
- **ACT is forbidden** until `auth.status=granted` plus a valid `network_profile` / offline sample are in place; `case-guard --force` / `-Force` must not bypass this hard gate.
- Evidence chain: `skills/ops/evidence-finding-path.md`; roles: `skills/ops/role-map.md`

## First run (after activation and approval)

`skills/tool-index.md` is a gitignored generated file. Run it per platform only after the user has explicitly activated this package, reviewed the commands and side effects, and consented:

```text
Windows:           powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/refresh-tool-index.ps1
Linux / macOS:     bash skills/scripts/refresh-tool-index.sh
Kali:              bash kali/scripts/refresh-tool-index.sh
```

Missing tools → use the same-platform bootstrap: Windows `skills/scripts/bootstrap-reverse.ps1`; Linux / macOS `skills/scripts/bootstrap-reverse.sh`; Kali `kali/scripts/bootstrap-reverse.sh` (manifest capabilities, never guess paths).

## Tests (run after any change)

```text
Windows / PowerShell (routing regression reads routing-benchmark.json):
  powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/test-routing.ps1
  powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/verify-routing-coherence.ps1
  powershell -NoProfile -ExecutionPolicy Bypass -File skills/scripts/smoke.ps1

Linux / macOS routing parity:
  bash skills/scripts/test-routing.sh
  bash skills/scripts/test-bootstrap-manifest.sh
```

## Client boundary

- The routing core, tests, and tool index must stay decoupled from any specific AI client.
- Claude Code, Codex, Cursor, OpenCode and similar clients may only connect through their own adapter layers; they must not become the repository's default identity or a core configuration dependency.
- `skills/INDEX.md` is generated dynamically by `extract-summaries.ps1` from all `SKILL.md` files, with no hardcoded client or module counts.
