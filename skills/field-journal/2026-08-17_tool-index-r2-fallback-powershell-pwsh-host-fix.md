# 2026-08-17 reverse-skill

## Scenario category
Toolchain and environment (bootstrap-phase defect fixes)

## Target overview
Fix three classes of layered, masked defects in the local bootstrap process: tool-index falsely reports the radare2 main analyzer `r2` as no; several test scripts hardcode `powershell` subprocess calls that fail on a machine with only PowerShell 7+ installed; and a pin gate StrictMode property-access bug masked by that failure.

## Scope summary (sanitized)
- auth_basis: own_system (this repo itself)
- network_profile: offline / no external-target ACT
- asset_types: [local scripts and tool index]

## Roles
- lead_role: lead
- specialists: [bootstrap, test-infra]

## Full execution chain

1. Run the bootstrap per `README_AI.md` section 0: `refresh-tool-index.ps1` generates tool-index.md (37 tools).
2. Reading `tool-index.md` reveals an anomaly: `r2` (the radare2 main analyzer) = no, while in the same directory `rabin2/rasm2/radiff2/rahash2/rax2/r2pm` are all = yes.
3. List `C:\Users\{username}\Tools\radare2\bin` to confirm: `r2.bat` exists (21 bytes, content `@"%~dp0\radare2" %*`) along with `radare2.exe`, and there is **no `r2.exe`**.
4. Read `lib/ToolDiscovery.ps1:131-141`: `r2`'s Fallbacks only look for `r2.exe`, missing `r2.bat`/`radare2.exe`. By contrast, `jadx`/`apktool`/`analyzeHeadless` all have fallbacks configured for `.bat` tools.
5. Fix: add `r2.bat` and `radare2.exe` paths to `r2`'s Fallbacks (covering `%USERPROFILE%\Tools\radare2\bin`, the root directory, and `C:\Tools\` locations), keeping the original `r2.exe` fallback for other machines.
6. Rerun `refresh-tool-index.ps1`; `r2` flips to yes, path `r2.bat`, version `radare2 6.2.0`, source `FallbackPath`.
7. Run `smoke.ps1` still FAIL: `verify-routing-coherence exit 1`. Run verify directly to see the error and locate the hardcoded `& powershell` at `verify-routing-coherence.ps1:257`; this host has no `powershell` (only `pwsh` 7.6.4).
8. grep all repo `.ps1` for `powershell\s(-NoProfile|-ExecutionPolicy|-File|-Command)`, finding 5 scripts with 20+ hardcoded `& powershell` subprocess calls (verify 7 / test-p0-friction 18 / test-routing 1 / case-init 1; the rest are comment examples).
9. Find that `smoke.ps1:31-46` already does it correctly with `$SmokeHostExe` (current process path first → pwsh → Windows PowerShell path fallback). Extract that verified logic into a shared function `Resolve-ReverseHostExe`, creating `lib/HostRuntime.ps1`, with resolution order: current process → `pwsh` → `powershell` → `%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe`.
10. The 4 sub-scripts dot-source `HostRuntime.ps1` and define `$HostExe`; `replaceAll` turns `& powershell -NoProfile -ExecutionPolicy Bypass -File` → `& $HostExe -NoProfile -ExecutionPolicy Bypass -File`; the `cmd /c "powershell ..."` at `test-p0-friction.ps1:244` is changed separately to `cmd /c "`"$HostExe`" ..."` (paths may contain spaces and need quoting).
11. Rerun smoke; verify gets past 257 but exposes `verify-routing-coherence.ps1:414`, where the pin gate errors under `Set-StrictMode -Version Latest` accessing nonexistent properties such as `$cap.pinnedVersion` — a pre-existing bug masked until now by the powershell bug.
12. Fix 414: convert `$cap` to a hashtable (`$capMap`); indexing a missing key returns `$null` without error, and pin gate semantics are unchanged.
13. Rerun smoke → ALL PASS (VERIFY_EXIT=0 / PARSE 11/11 / ROUTE 9/9).
14. Run `test-routing.ps1` → 166/166 ALL PASS.
15. Run `test-p0-friction.ps1` → mostly passes, but `:343` and `:364` hit `Start-Process -FilePath 'powershell.exe'` (the earlier grep pattern `powershell\s+(-NoProfile...)` missed the `powershell.exe` literal).
16. grep `powershell\.exe`, confirm only the two hardcoded Start-Process calls at test-p0-friction 343/364 (the rest are compatibility lookups or fallback paths), and `replaceAll` to `Start-Process -FilePath $HostExe`.
17. Rerun `test-p0-friction.ps1` → ALL PASS (FAIL_COUNT=0). All three suites green.

## Evidence chain summary (sanitized)
> This is a bootstrap fix of the repo itself, with no external-target ACT and no evidence files under a case directory. Below are the reproducible verification commands (equivalent Evidence).

| E-id | severity | status | source_type | Reusable command pattern | Linked Finding |
|------|----------|--------|-------------|----------------|--------------|
| E-r2 | info | validated | command | after `pwsh -File skills/scripts/refresh-tool-index.ps1`, the `r2` row in tool-index.md = yes | F-r2 |
| E-smoke | info | validated | command | `pwsh -File skills/scripts/smoke.ps1` → `OVERALL: ALL PASS` | F-host |
| E-route | info | validated | command | `pwsh -File skills/scripts/test-routing.ps1` → `166/166 ALL PASS` | F-host |
| E-p0 | info | validated | command | `pwsh -File skills/scripts/test-p0-friction.ps1` → `OVERALL: ALL PASS` | F-host |

## Finding / Path summary
- top_finding: three classes of defects masking each other — the `r2` fallback missing the `.bat` entry → `verify` hardcoding `powershell` and failing → masking the pin gate StrictMode property-access bug; the compatibility grep also missed the `powershell.exe` literal.
- path_type: solve
- path_one_liner: unify subprocess entry points with a shared `Resolve-ReverseHostExe` (current process first), add `.bat`/`radare2.exe` fallbacks for `r2`, and use a hashtable for safe access to optional PSCustomObject properties.

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| tool-index marks `r2` no, but other r2* tools in the same directory are yes | `ToolDiscovery.ps1`'s `r2` Fallbacks only look for `r2.exe`, while the radare2 Windows distribution wraps `radare2.exe` in `r2.bat` with no `r2.exe` | Add `r2.bat` and `radare2.exe` path fallbacks | short |
| smoke still FAIL: verify exit 1 | verify internally hardcodes `& powershell`; this host has only pwsh 7+ and no `powershell` | Create `Resolve-ReverseHostExe` in `lib/HostRuntime.ps1`; replace with `& $HostExe` in 4 scripts | medium |
| verify fails at 414 after the powershell fix | A pre-existing bug masked by the powershell bug at 257: StrictMode errors on accessing nonexistent properties such as `$cap.pinnedVersion` | Convert `$cap` to hashtable `$capMap`; index access does not error | short |
| test-p0-friction fails again at 343/364 | Hardcoded `Start-Process -FilePath 'powershell.exe'`; the earlier grep pattern `powershell\s+(-NoProfile...)` missed the `powershell.exe` literal | grep `powershell\.exe` to complete the sweep; switch to `$HostExe` | short |
| test-p0-friction prints many `Exception: case-init.ps1:54` | Test 14b deliberately uses an invalid CaseName to trigger a case-init exception; expected | No action needed; final FAIL_COUNT=0 means pass | — |

## Toolchain findings
- **radare2 Windows distribution structure**: the main program is `radare2.exe`; `r2.bat` (`@"%~dp0\radare2" %*`) is its batch wrapper, and there is **no `r2.exe`**. Any tool scan probing for `r2.exe` misreports. `rabin2.exe`/`rasm2.exe` etc. in the same directory are standalone `.exe` files and probe fine.
- **PowerShell 7+ only environment**: this host has `pwsh` 7.6.4 (path `C:\Program Files\WindowsApps\Microsoft.PowerShell_7.6.4.0_x64__8wekyb3d8bbwe\pwsh.exe`) and **no `powershell` / `powershell.exe`**. All `& powershell ...` subprocess calls fail directly in this environment.
- **StrictMode property access**: under `Set-StrictMode -Version Latest`, accessing a nonexistent property of a `PSCustomObject` throws; indexing a hashtable with a missing key returns `$null`. This is the safe pattern for "many optional properties" scenarios like the pin gate.
- **grep compatibility scan blind spots**: `powershell\s+(-NoProfile...)` only catches the `& powershell -File` form and misses `Start-Process -FilePath 'powershell.exe'` and `cmd /c "powershell ..."`. Compatibility scans should cover both `powershell\s` and `powershell\.exe`.

## Key code/commands

```powershell
# lib/HostRuntime.ps1 —— unified subprocess PowerShell entry (current process first)
function Resolve-ReverseHostExe {
    [CmdletBinding()] [OutputType([string])] param()
    $hostExe = $null
    try { $p = (Get-Process -Id $PID -ErrorAction Stop).Path; if ($p -and (Test-Path -LiteralPath $p)) { $hostExe = $p } } catch { }
    if (-not $hostExe) { $c = Get-Command pwsh -ErrorAction SilentlyContinue; if ($c -and $c.Source) { $hostExe = $c.Source } }
    if (-not $hostExe) { $c = Get-Command powershell -ErrorAction SilentlyContinue; if ($c -and $c.Source) { $hostExe = $c.Source } }
    if (-not $hostExe -and $env:SystemRoot) { $f = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'; if (Test-Path -LiteralPath $f) { $hostExe = $f } }
    if (-not $hostExe) { throw 'No usable PowerShell host executable found.' }
    return $hostExe
}

# ToolDiscovery.ps1 r2 Fallbacks —— add .bat/.exe entries
Fallbacks = @(
    @{ Type = 'command'; Value = 'r2' },
    @{ Type = 'command'; Value = 'radare2' },
    @{ Type = 'path'; Value = (Join-Path $userProfile 'Tools\radare2\bin\r2.bat') },
    @{ Type = 'path'; Value = (Join-Path $userProfile 'Tools\radare2\bin\radare2.exe') },
    @{ Type = 'path'; Value = (Join-Path $userProfile 'Tools\radare2\bin\r2.exe') }
    # ... root directory and C:\Tools mirrors
)

# verify-routing-coherence.ps1:412 —— pin gate safe property access
foreach ($cap in $mc.capabilities) {
    $capMap = @{}
    foreach ($prop in $cap.PSObject.Properties) { $capMap[$prop.Name] = $prop.Value }
    if (-not $capMap['canAutoInstall']) { continue }
    $hasPin = ($capMap['pinnedVersion'] -or $capMap['pinnedCommit'] -or $capMap['pinPolicy'])
    # ... switch ($capMap['bootstrapKind']) ...
}
```

## Improvement suggestions for this package
- **Script the compatibility scan**: in `verify-routing-coherence.ps1` or a standalone lint, scan all `.ps1` subprocess calls, forbid bare `powershell` / `powershell.exe`, and require going through `Resolve-ReverseHostExe`. This time it was manual grep, easy to miss (the `powershell.exe` blind spot was hit).
- **`.bat` convention in the tool catalog**: on Windows, `jadx`/`apktool`/`r2`/`analyzeHeadless` are all `.bat` wrappers around `.exe`; the catalog should configure both `.bat` and the corresponding `.exe` fallback for each such tool, avoiding pitfall-by-pitfall discovery.
- **CI should include a "pwsh-only" matrix**: on GitHub Actions `windows-latest`, if Windows PowerShell 5.1 is not preinstalled, this class of bug is exposed. `smoke.ps1` already does it right with `$SmokeHostExe`, but the sub-scripts did not reuse it.
- **Iterating PSCustomObject under StrictMode**: for schema-loose checks like the pin gate, uniformly convert to a hashtable for access, or provide a `Get-SafeProp` helper.

## Reusable patterns/script snippets
- `Resolve-ReverseHostExe`: whenever a script needs to start a child PowerShell process, dot-source `lib/HostRuntime.ps1` then `& $HostExe -NoProfile -ExecutionPolicy Bypass -File <script> ...`, compatible with pwsh-only / powershell-only / mixed environments.
- `$capMap` conversion: iterate `PSCustomObject` properties into a hashtable then index-access, avoiding StrictMode nonexistent-property exceptions.
- `r2.bat` → `radare2.exe` passthrough: version detection `r2.bat -v` correctly returns `radare2 6.2.0`, proving the `.bat` wrapper passes arguments through and is safe as a catalog entry.

## Evolution actions
- [x] Updated tool-index (r2 now yes, path r2.bat)
- [x] Added `skills/scripts/lib/HostRuntime.ps1`
- [x] Fixed `ToolDiscovery.ps1` r2 Fallbacks
- [x] Fixed `verify-routing-coherence.ps1` powershell hardcoding + pin gate StrictMode
- [x] Fixed powershell hardcoding in `case-init.ps1` / `test-routing.ps1` / `test-p0-friction.ps1`
- [ ] Updated the routing matrix (none)
- [ ] Updated bootstrap-manifest (none)
- [ ] Added pitfalls entries (this item)

## Environment info
- OS: Windows (win32)
- Shell/Host: pwsh 7.6.4 (`C:\Program Files\WindowsApps\Microsoft.PowerShell_7.6.4.0_x64__8wekyb3d8bbwe\pwsh.exe`); this host has no `powershell` / `powershell.exe`
- radare2: 6.2.0 +1 abi:132 @ windows-x86_64 (installed at `C:\Users\{username}\Tools\radare2\bin\`)
- Repo root: `D:\Sources\reverse-skill`

## Sanitization requirements
This is a fix of the repo's own scripts; no real target domains/IPs/credentials, no sanitization needed.

## Index sync (last step before committing)

After writing this journal, sync `_index.md`:
1. New row in the "toolchain and environment" subsection ✓
2. Append this file name to "high-frequency success patterns" (unified PowerShell subprocess entry) ✓
3. Append this file name to "entity inverted index" (reverse-skill bootstrap scripts) ✓
4. Update the "stats" totals and last-updated date ✓

---
<!-- [evolution stats] Projects completed in this package: 19 | New patterns this time: 1 (Resolve-ReverseHostExe subprocess entry unification) | Toolchain issues fixed this time: 3 (r2 fallback / powershell hardcoding / pin gate StrictMode) -->
<!-- [community contribution] This fix is a bootstrap defect fix of the repo itself and qualifies as a fix-type PR per CONTRIBUTING.md; after finishing, ask the user whether to submit. -->
