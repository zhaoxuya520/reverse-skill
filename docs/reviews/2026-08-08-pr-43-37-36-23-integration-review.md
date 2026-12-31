# Local review and integration report for PR #43 / #37 / #36 / #23

- Date: 2026-08-08
- Baseline: `origin/main` at `6315d02`
- Review branch: `codex/review-pr-43-37-36-23`
- Scope: review only the incremental value of the four PRs relative to the current mainline; no external target actions performed
- Conclusion: all four PRs have reusable value, but only #43 and #37 are suitable for keeping their main body; #36 and #23 must be integrated selectively

## Executive summary

| PR | Value relative to mainline | Integration decision | Key boundary |
|---|---|---|---|
| #43 | Very high | Keep structured routing, the 163-case current regression baseline, dual-platform CI, the supply-chain pin gate, dynamic indexing | Remove OpenCode configuration, installers, and dedicated agents; the core binds to no client |
| #37 | High | Merge case-review, evidence-graph review, hash verification and unit tests, and add R40 | Accept both `done` and the currently agreed `completed` |
| #36 | Medium-high | Selectively merge Burp reconnect/newline message handling, atomic token, Anything Analyzer auth, process tree and sudo home fixes | Reject semantic regressions such as "every capability is ready" |
| #23 | Medium (low as a whole package) | Merge only Bash case-init, case-guard, structured Bash routing and CI parity | Exclude the client manifests, GIFs, demo artifacts, and hardcoded routing copies among the 92 files |

## Platform boundary

The single source of truth for structured routing is `skills/config/routing.json`. Both the PowerShell and Bash entry points read that file; host clients may exist only as optional adapters and must not determine repository identity, routing rules, test baselines, or install paths.

```mermaid
flowchart LR
    C["Any host / CLI / Agent"] --> A["Optional adapter layer"]
    A --> R["routing.json single source of truth"]
    P["PowerShell router"] --> R
    B["Bash router"] --> R
    R --> S["41 routes / 42 tracked skill modules"]
    R --> T["163 regression baselines"]
    T --> W["Windows CI"]
    T --> L["Linux CI"]
```

## Review findings and corrections

1. #43's design value comes from structured data and automated gates, not from OpenCode integration. All OpenCode-specific files and CI jobs were removed.
2. #37's original implementation recognized only `done`, so it misjudged the mainline's `completed` as incomplete; compatibility and a 7th unit test were added.
3. #36's bridge reconnect and token writing are a net gain; its capability-status rewrite creates false positives and was not merged.
4. #23's Bash router copied the hardcoded table verbatim, which would immediately drift from #43's R40/priority; it was rewritten to read `routing.json`, with R1/R3/R40 parity verified in CI.
5. The new supply-chain gate exposed 7 floating install sources in the Kali manifest. Frida 14.10.4, the IDA MCP commit, Agent Browser 0.31.1, the ProxyCat commit, Nuclei v3.8.0, and pwntools 4.15.0 were pinned, and the install commands now actually use those pins.
6. A mandatory re-review after pushing found that Bash `case-init` did not inherit the CaseName path constraints; path separators, control characters, wildcards, and trailing dots/spaces are now rejected, with negative CI added.
7. Bash's authorization URL had wrongly fallen into `offline` and could report ready; it is now aligned with PowerShell as `authorized_target_only`, making clear that offline accepts only local samples.
8. Bash `case-guard` now reads values only from the corresponding `auth`, `network_profile`, and `signoff` sections, so pseudo-fields in notes/evidence cannot pass the gate.
9. Kali's pinned-source ProxyCat install now generates a detectable `~/.local/bin/proxycat` wrapper; the CI checkout was also pinned from a mutable tag to the v4.2.2 commit.
10. The original dynamic INDEX wrongly picked up 12 local modules excluded by `.gitignore` on the development machine, so a clean clone failed; the generator now enumerates only Git-tracked skills, yielding a stable 42 core modules on both clean clones and workspaces with private extensions.

## Quantified improvement over the old mainline

Using the same set of 163 baselines, the old mainline hardcoded router and the new structured router were each invoked in an independent PowerShell process:

| Version | Passed | Accuracy | No output |
|---|---:|---:|---:|
| Old mainline `6315d02` | 137 / 163 | 84.05% | 0 |
| Current structured implementation | 163 / 163 | 100% | 0 |

An absolute gain of 26 correct routes, 15.95 percentage points. The improvement covers scenarios where the old implementation fell back to R0: Frida/Android, certificate and root detection, capture replay, ransomware, Burp/Metasploit, Go binaries, BLE, USB, native `.so`, memory dumps.

## Verification results

| Verification item | Result |
|---|---|
| Full structured-routing regression | 163 / 163 passed |
| Routing coherence and supply-chain pin gate | Passed |
| PowerShell smoke | Passed |
| P0 friction / scope-guard regression | Passed |
| Old/new 163-case A/B | 137/163 → 163/163 |
| case-review Python unit tests | 7 / 7 passed |
| Burp bridge Node regression | 1 / 1 passed |
| Bash router/case-init/case-guard parity | Passed |
| PowerShell, Bash syntax, and JSON parsing | Passed |
| Java compile check | The Gradle 8.7 distribution download was blocked by the host's certificate-revocation network; switched to the declared dependencies from Maven Central with JDK 21, and `McpHttpServer.java` compiled successfully |

## Remaining risks

- Bash structured routing depends on Python 3; this is an explicit runtime dependency, but it avoids a second routing table.
- Pinned dependency versions need periodic, explicit upgrades and no longer follow `latest` implicitly.
- Client adapters can keep expanding, but the core data and tests must remain fully host-agnostic.
- Gradle task-level tests were not completed on this machine; the 128 MB wrapper distribution download was blocked by the certificate-revocation network and a slow link, so an independent compile check of the modified Java sources was done with same-version dependencies.

## Final recommendation

Merge the selective result of the current review branch, not the original whole-package form of the four PRs. Future PRs should be split into "core routing / host adapters / demo assets / docs" so they can be reviewed and rolled back independently.
