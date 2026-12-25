# 2026-08-14 Windows PowerShell native command exit code PR review

## Scenario category

Other (toolchain, supply-chain bootstrap scripts, open PR review)

## Target overview

Evaluate a bootstrap-script PR with a pinned source and commit, and verify whether it stays fail-closed under Windows PowerShell 5.1 without falsely rejecting a legitimate checkout.

## Scope summary (sanitized)

- auth_basis: repository maintainer authorized to review the public PR and submit a review
- network_profile: public code hosting platform; read-only during triage, submit the review after conclusions are confirmed
- asset_types: [public source code, CI results, Windows PowerShell bootstrap script]

## Roles

- lead_role: lead
- specialists: [supply-chain-reviewer, windows-compatibility-reviewer]

## Full execution chain

1. Pin the PR head commit, read the changes, discussion, CI, and target script, avoiding a moving target.
2. Break the security goal into six items: pinned source, pinned commit, atomic replacement, dirty-tree rejection, lockfile install, and platform compatibility.
3. Confirm the design direction is sound: single manifest source, staged checkout, dirty-tree fail-closed, and frozen lockfile.
4. Locate the checkout verification function and run both the native command and the piped `Select-Object` version under Windows PowerShell 5.1.
5. Observe that both forms return the same commit text, but the piped form reads `$LASTEXITCODE` as `-1`, causing a legitimate checkout to be falsely rejected.
6. Run the supply-chain test script and confirm the failure occurs before the expected dirty-tree assertion, ruling out problems with the test fixture itself.
7. Submit a changes-requested review on the PR: save the native command's exit code before processing output, and add Windows PowerShell 5.1 verification.
8. Write the reproduction method and review criteria back in sanitized form for reuse in later PowerShell bootstrap script reviews.

## Evidence chain summary (sanitized)

| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-001 | info | observed | command | `powershell.exe -NoProfile -Command "& git -C {install_dir} rev-parse HEAD; $LASTEXITCODE"` | F-001 |
| E-002 | medium | validated | command | `powershell.exe -NoProfile -Command "& git -C {install_dir} rev-parse HEAD \| Select-Object -First 1; $LASTEXITCODE"` | F-001 |
| E-003 | medium | validated | command | `powershell.exe -NoProfile -File skills/scripts/tests/test-bootstrap-supply-chain.ps1` | F-001 |

## Finding / Path summary

- top_finding: In Windows PowerShell 5.1, piping a native command's output into an object pipeline and then reading `$LASTEXITCODE` can yield `-1`; even when the output commit exactly matches the pinned value, this triggers a false checkout verification failure.
- path_type: callflow
- path_one_liner: `git rev-parse` succeeds → output enters `Select-Object` → `$LASTEXITCODE` is overwritten → the legitimate checkout is falsely rejected by the fail-closed branch

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| All existing CI passes yet Windows still regresses | CI covers newer PowerShell and Bash, not the native-command pipeline semantics of Windows PowerShell 5.1 | Run the minimal reproduction and the full supply-chain test with `powershell.exe` | ~20 minutes |
| Commit text identical yet judged inconsistent | The verification logic depends on both the output and a deferred read of `$LASTEXITCODE` | Save the exit code immediately after the native command returns, then normalize the output separately | ~10 minutes |
| A clean PR is easily mistaken for directly mergeable | mergeable only reflects Git merge status, not target runtime compatibility | Make base freshness, platform matrix, and local reproduction separate gates | ~5 minutes |

## Toolchain findings

- The GitHub API is good for pinning the PR head and reading CI and commit status; review records should bind to the verified commit.
- `powershell.exe` and `pwsh` are not interchangeable test entry points. Scripts targeting Windows PowerShell 5.1 must be tested under the corresponding host.
- `$LASTEXITCODE` is mutable session state; any subsequent pipeline or command can rob a deferred read of the native-command semantics.

## Key code/commands

```powershell
# Capture the native command's output first, and save the exit code immediately.
$output = & git -C $CheckoutPath rev-parse HEAD 2>$null
$gitExitCode = $LASTEXITCODE
$resolvedCommit = [string]($output | Select-Object -First 1)

if ($gitExitCode -ne 0 -or $resolvedCommit.Trim() -ne $PinnedCommit) {
    throw "Checkout verification failed"
}
```

## Improvement suggestions for this package

- Add a `powershell.exe` 5.1 test job for PRs that modify PowerShell bootstrap scripts, so coverage does not rely on `pwsh` alone.
- Add "is the native command's exit code saved before the next command" to the supply-chain review checklist.
- Before merging, check the PR head, the diff against latest main, and target-platform tests together; do not substitute GitHub's clean status for runtime verification.

## Reusable patterns/script snippets

Use a three-stage treatment for all PowerShell native commands: execute and capture output, save `$LASTEXITCODE` immediately, then parse the output with PowerShell pipelines. Error decisions may only use the saved exit code.

## Evolution actions

- [ ] Updated the routing matrix
- [ ] Updated tool-index
- [ ] Updated bootstrap-manifest
- [ ] Updated sub-skill docs
- [x] Added pitfalls entries
- [ ] No update needed

## Environment info

- OS: Windows
- Tool versions: Windows PowerShell 5.1, Git 2.x
- Target platform/version: PowerShell-compatible bootstrap script, public PR head commit

## Sanitization check

- [x] No real domains, IPs, credentials, Tokens, Cookies, or PII
- [x] Local install paths replaced with `{install_dir}`
- [x] No user project files or private repo content attached

---
<!-- [evolution stats] Projects completed in this package: 18 | New patterns this time: 1 | Toolchain issues fixed this time: 0 -->
<!-- [community contribution] The user has authorized writing this sanitized experience back via a separate PR. -->
