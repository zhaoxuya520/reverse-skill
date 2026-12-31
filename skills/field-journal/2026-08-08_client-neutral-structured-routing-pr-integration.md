# 2026-08-08 Platform-neutral structured routing PR integration

## Scenario category

Code audit / toolchain maintenance / multi-platform routing

## Target overview

Incrementally review several highly conflicting PRs, then refactor the valuable parts into a platform-neutral core and integrate them.

## Scope summary (sanitized)

- auth_basis: repository_owner_authorized
- network_profile: authorized_upstream_only
- asset_types: [source_repository, pull_request_refs, local_tests]

## Roles

- lead_role: lead
- specialists: [cae, doc]

## Full execution chain

1. Fetch PR refs from the remote and compare each PR against the current mainline in an isolated worktree.
2. Judge by incremental value first, then preserve provenance via merge parents and resolve conflicts semantically.
3. Decouple structured routing from client integration, using JSON as the shared source of truth for PowerShell/Bash.
4. For large PRs, take only the authorization gate and Bash parity, excluding client-specific and generated assets.
5. Run the full routing set, structural gates, language unit tests, syntax, and manifest validation.

## Evidence chain summary (sanitized)

| E-id | source_type | Reusable command pattern | Linked Finding |
|------|-------------|----------------|--------------|
| E-001 | git diff | `git diff <main>...<pr-ref>` | F-001 |
| E-002 | regression | `test-routing.ps1` + coherence + smoke | F-001 |
| E-003 | unit tests | Python unittest + Node test + Bash parity | F-002 |

## Finding / Path summary

- top_finding: client integration is not the core value of structured routing; a single source of truth and automated gates are.
- path_type: callflow
- path_one_liner: any host → optional adapter → routing.json → cross-platform router → unified regression gate

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Large PR mixed client manifests, GIFs, scripts, and docs together | Concerns were not separated | Merge only the minimal cross-platform subset | medium |
| Bash router and PowerShell each hardcode their own | Two sources of truth inevitably drift | Bash reads the same JSON via Python | medium |
| New pin gate fails initially | Kali manifest kept floating sources | Pin the manifest and make the actual install command use the pin | medium |
| Gradle wrapper download interrupted by TLS | External network handshake anomaly | Record it and retry in final verification | low |
| Bash CaseName can write outside the work root | Selective merge dropped the path constraint PowerShell already had | Add a cross-platform equivalence check and a negative CI test | medium |
| Authorized URL labeled offline | Bash default not aligned with PowerShell | Network targets default to authorized_target_only; offline only for local samples | low |
| INDEX passes on the dev machine, fails on a clean clone | Generator scanned ignored local private modules | Enumerate only Git-tracked SKILL.md files | medium |

## Toolchain findings

Git merge parents preserve PR provenance while still allowing semantic trimming inside the merge commit. A supply-chain gate is only effective when manifest metadata and the actual install command are pinned together.

## Key code/commands

```text
git merge --no-ff --no-commit <pr-ref>
powershell -File skills/scripts/test-routing.ps1
powershell -File skills/scripts/verify-routing-coherence.ps1
bash skills/scripts/master-route.sh --hint "case review evidence graph"
```

## Improvement suggestions for this package

Put all client adapters behind a separate boundary; never write client config into a core routing PR. Large PRs must be split into core, adapters, demo assets, and docs.

## Reusable patterns/script snippets

Structured routing parity tests must cover at least normal routes, conflicting-priority routes, and newly added routes, to prevent a platform entry from lagging behind.

Run an old/new A/B on the same 163 baselines: the old hardcoded implementation scored 137/163 (84.05%), the structured implementation 163/163 (100%). Only this kind of same-input quantitative comparison proves the refactor is a real improvement rather than file-count growth.

## Evolution actions

- [x] Updated the routing matrix
- [ ] Updated tool-index
- [x] Updated bootstrap-manifest
- [x] Updated sub-skill docs
- [x] Added pitfalls entries
- [ ] No update needed

## Environment info

- OS: Windows (primary verification) + Linux CI definition
- Tool versions: Git / PowerShell / Python 3 / Node.js / Bash
- Target platform/version: client-neutral repository core

## Sanitization requirements

This entry contains no real targets, credentials, internal addresses, or personal identity information.

---
<!-- [community contribution] Prepared for pushing to mainline per the repository owner's instruction. -->
