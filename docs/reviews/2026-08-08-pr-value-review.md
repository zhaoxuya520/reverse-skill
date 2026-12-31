# 2026-08-08 open PR value assessment and merge report

## Conclusion

Reviewed 8 open PRs against the latest `origin/main`. This round merged #59, #19, #22, #29; deferred #43, #37, #36, #23. Post-merge smoke and routing coherence checks both passed.

## Assessment results

| PR | Value | Risk/status | Decision |
|---|---|---|---|
| #59 | Complete Rust cdylib differential reproduction method, highly reusable | Journal and index only, no executable code | Merge |
| #19 | Broad Windows 24H2 toolchain compatibility experience | Journal and index only | Merge |
| #22 | Complete Electron/Bytenode/update-chain analysis method | Journal and index only | Merge |
| #29 | Complete Next.js dual API serializer and contract reconstruction experience | Journal and index only | Merge |
| #43 | Single routing source of truth, regression baseline, CI and version pinning are very valuable; client integration may only be an optional adapter layer | 38 files, conflicts with 4 key mainline files, original proposal contains OpenCode-specific configuration | Defer; recommend dedicated review after rebase; the core must not bind to OpenCode |
| #37 | Evidence graph/case review can complete delivery auditing | Conflicts with mainline routing verification and docs | Defer; recommend running its unit tests after rebase |
| #36 | MCP/bootstrap security hardening direction is correct | 6 key files conflict, some capabilities already absorbed by recent mainline | Defer; do a differential de-duplication |
| #23 | Bash parity and presentation material have ecosystem value | 92 files, many presentation assets, 2 script conflicts | Defer; recommend splitting the PR |

## Decision chart

```mermaid
flowchart TD
    A[Open PR] --> B{Docs and redacted journal only?}
    B -->|Yes| C{Content complete and method reusable?}
    C -->|Yes| D[Merge and unify the index]
    C -->|No| E[Request additions]
    B -->|No| F{Core script conflicts or change surface too large?}
    F -->|Yes| G[Defer and require rebase/split]
    F -->|No| H[Run tests in isolation before deciding]
```

## Verification

- `skills/scripts/smoke.ps1`: ALL PASS (9 script parses, 8 routing cases).
- `skills/scripts/verify-routing-coherence.ps1`: ALL ROUTING COHERENCE CHECKS PASSED.
- The user's pre-existing uncommitted journal was isolated and preserved via stash during the sync and merge, then restored.

## Follow-up recommendations

1. Rebase #43 onto current `main` first, focusing on JSON routing equivalence, the supply-chain pin gate, and cross-platform paths.
2. Rebase #37 separately and run `skills/case-review/tests/test_review_case.py`.
3. Compare #36 file by file against already-merged security fixes, extracting only tests or boundary handling not yet covered.
4. Split #23 into three independent PRs: Bash parity, plugin metadata, demo assets.
