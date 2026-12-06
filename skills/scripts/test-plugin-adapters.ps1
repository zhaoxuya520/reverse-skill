#Requires -Version 5.1
# Regression lock for official optional client plugin adapters (Claude Code & Codex).
# Verifies JSON manifest syntax, BOM-free UTF-8 encoding, schema fields, path
# resolution, version alignment with VERSION, and client-neutral core isolation.
param(
    [string]$PackageRoot = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptDir = $PSScriptRoot
if (-not $scriptDir) { $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
$skillsRoot = Split-Path -Parent $scriptDir
if (-not $PackageRoot) { $PackageRoot = Split-Path -Parent $skillsRoot }
$root = (Resolve-Path -LiteralPath $PackageRoot).ProviderPath.TrimEnd([char[]]@('\', '/'))

$fail = New-Object System.Collections.Generic.List[string]
function Ok([string]$m) { Write-Host "[OK] $m" -ForegroundColor Green }
function Bad([string]$m) { Write-Host "[FAIL] $m" -ForegroundColor Red; [void]$fail.Add($m) }

function Read-BomFreeJson([string]$relPath) {
    $fullPath = Join-Path $root ($relPath -replace '/', [IO.Path]::DirectorySeparatorChar)
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        Bad ("missing manifest: {0}" -f $relPath)
        return $null
    }
    $bytes = [System.IO.File]::ReadAllBytes($fullPath)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        Bad ("{0} must not carry a UTF-8 BOM (breaks strict JSON parsers such as Codex CLI)" -f $relPath)
    } else {
        Ok ("BOM-free UTF-8: {0}" -f $relPath)
    }
    try {
        $text = [System.Text.Encoding]::UTF8.GetString($bytes)
        $obj = $text | ConvertFrom-Json
        Ok ("valid JSON: {0}" -f $relPath)
        return $obj
    } catch {
        Bad ("invalid JSON in {0}: {1}" -f $relPath, $_.Exception.Message)
        return $null
    }
}

function Resolve-BoundedPath([string]$baseDir, [string]$relTarget, [string]$label) {
    if ([string]::IsNullOrWhiteSpace($relTarget)) {
        Bad ("{0}: empty path" -f $label)
        return $null
    }
    if (-not $relTarget.StartsWith('./')) {
        Bad ("{0}: expected relative path starting with './', got '{1}'" -f $label, $relTarget)
        return $null
    }
    $candidate = Join-Path $baseDir ($relTarget.Substring(2) -replace '/', [IO.Path]::DirectorySeparatorChar)
    if (-not (Test-Path -LiteralPath $candidate)) {
        Bad ("{0}: target path does not exist ({1})" -f $label, $relTarget)
        return $null
    }
    $resolved = (Resolve-Path -LiteralPath $candidate).ProviderPath.TrimEnd([char[]]@('\', '/'))
    $boundedBase = (Resolve-Path -LiteralPath $baseDir).ProviderPath.TrimEnd([char[]]@('\', '/'))
    if ($resolved -ne $boundedBase -and -not $resolved.StartsWith($boundedBase + [IO.Path]::DirectorySeparatorChar)) {
        Bad ("{0}: path '{1}' escapes base directory" -f $label, $relTarget)
        return $null
    }
    return $resolved
}

$versionPath = Join-Path $root 'VERSION'
if (-not (Test-Path -LiteralPath $versionPath -PathType Leaf)) {
    throw "VERSION file not found under $root"
}
$expectedVersion = ([System.IO.File]::ReadAllText($versionPath)).Trim()
Ok ("VERSION={0}" -f $expectedVersion)

$pluginDirRel = 'plugins/reverse-skill'
$pluginDirAbs = Join-Path $root ($pluginDirRel -replace '/', [IO.Path]::DirectorySeparatorChar)

# 1. Plugin manifests (Codex + Claude Code)
$codexPlugin = Read-BomFreeJson 'plugins/reverse-skill/.codex-plugin/plugin.json'
$claudePlugin = Read-BomFreeJson 'plugins/reverse-skill/.claude-plugin/plugin.json'

if ($codexPlugin -and $claudePlugin) {
    foreach ($pair in @(
        @{ Label = 'codex plugin.json'; Obj = $codexPlugin },
        @{ Label = 'claude plugin.json'; Obj = $claudePlugin }
    )) {
        $p = $pair.Obj
        $lbl = $pair.Label
        if ($p.name -eq 'reverse-skill') { Ok "$lbl name=reverse-skill" } else { Bad "$lbl name must be 'reverse-skill'" }
        if ($p.version -eq $expectedVersion) { Ok "$lbl version=$expectedVersion" } else { Bad "$lbl version '$($p.version)' != VERSION '$expectedVersion'" }
        if (-not [string]::IsNullOrWhiteSpace([string]$p.description)) { Ok "$lbl has description" } else { Bad "$lbl missing description" }
        if ($p.PSObject.Properties['author'] -and -not [string]::IsNullOrWhiteSpace([string]$p.author.name)) { Ok "$lbl has author.name" } else { Bad "$lbl missing author.name" }
        if ($p.license -eq 'MIT') { Ok "$lbl license=MIT" } else { Bad "$lbl license '$($p.license)' != MIT" }
        $skillsResolved = Resolve-BoundedPath $pluginDirAbs ([string]$p.skills) "$lbl skills"
        if ($skillsResolved) {
            $skillDocs = @(Get-ChildItem -LiteralPath $skillsResolved -Recurse -File -Filter 'SKILL.md')
            if ($skillDocs.Count -ge 1) { Ok "$lbl skills dir resolves with $($skillDocs.Count) SKILL.md" } else { Bad "$lbl skills dir contains no SKILL.md" }
        }
    }
    if ($claudePlugin.repository -eq $codexPlugin.repository -and -not [string]::IsNullOrWhiteSpace([string]$claudePlugin.repository)) {
        Ok 'claude and codex plugin.json share repository URL'
    } else {
        Bad 'claude and codex plugin.json repository URL mismatch or empty'
    }
    if ($claudePlugin.homepage -eq $codexPlugin.homepage -and -not [string]::IsNullOrWhiteSpace([string]$claudePlugin.homepage)) {
        Ok 'claude and codex plugin.json share homepage URL'
    } else {
        Bad 'claude and codex plugin.json homepage URL mismatch or empty'
    }
}

# 2. Claude Code marketplace manifest
$claudeMarket = Read-BomFreeJson '.claude-plugin/marketplace.json'
if ($claudeMarket) {
    if ($claudeMarket.name -eq 'reverse-skill') { Ok 'claude marketplace name=reverse-skill' } else { Bad 'claude marketplace name must be reverse-skill' }
    if ($claudeMarket.PSObject.Properties['owner'] -and -not [string]::IsNullOrWhiteSpace([string]$claudeMarket.owner.name)) {
        Ok 'claude marketplace has owner.name'
    } else {
        Bad 'claude marketplace missing owner.name'
    }
    if ($claudeMarket.PSObject.Properties['metadata'] -and $claudeMarket.metadata.version -eq $expectedVersion) {
        Ok "claude marketplace metadata.version=$expectedVersion"
    } else {
        Bad 'claude marketplace metadata.version mismatch'
    }
    $entry = @($claudeMarket.plugins | Where-Object { $_.name -eq 'reverse-skill' }) | Select-Object -First 1
    if (-not $entry) {
        Bad 'claude marketplace missing reverse-skill plugin entry'
    } else {
        Ok 'claude marketplace lists reverse-skill'
        if ($entry.version -eq $expectedVersion) { Ok "claude marketplace entry version=$expectedVersion" } else { Bad 'claude marketplace entry version mismatch' }
        $resolvedSource = Resolve-BoundedPath $root ([string]$entry.source) 'claude marketplace source'
        if ($resolvedSource -and $resolvedSource -eq $pluginDirAbs) {
            Ok 'claude marketplace source resolves to plugins/reverse-skill'
        } else {
            Bad 'claude marketplace source does not resolve to plugins/reverse-skill'
        }
    }
}

# 3. Codex marketplace manifest
$codexMarket = Read-BomFreeJson '.agents/plugins/marketplace.json'
if ($codexMarket) {
    if ($codexMarket.name -eq 'reverse-skill') { Ok 'codex marketplace name=reverse-skill' } else { Bad 'codex marketplace name must be reverse-skill' }
    if ($codexMarket.PSObject.Properties['interface'] -and -not [string]::IsNullOrWhiteSpace([string]$codexMarket.interface.displayName)) {
        Ok 'codex marketplace has interface.displayName'
    } else {
        Bad 'codex marketplace missing interface.displayName'
    }
    $entry = @($codexMarket.plugins | Where-Object { $_.name -eq 'reverse-skill' }) | Select-Object -First 1
    if (-not $entry) {
        Bad 'codex marketplace missing reverse-skill plugin entry'
    } else {
        Ok 'codex marketplace lists reverse-skill'
        if ($entry.source.source -eq 'local') { Ok 'codex marketplace source.source=local' } else { Bad 'codex marketplace source.source must be local' }
        $resolvedSource = Resolve-BoundedPath $root ([string]$entry.source.path) 'codex marketplace source.path'
        if ($resolvedSource -and $resolvedSource -eq $pluginDirAbs) {
            Ok 'codex marketplace source.path resolves to plugins/reverse-skill'
        } else {
            Bad 'codex marketplace source.path does not resolve to plugins/reverse-skill'
        }
        if ($entry.policy.installation -in @('AVAILABLE', 'INSTALLED_BY_DEFAULT', 'NOT_AVAILABLE')) {
            Ok "codex marketplace policy.installation=$($entry.policy.installation)"
        } else {
            Bad "codex marketplace invalid policy.installation '$($entry.policy.installation)'"
        }
        if ($entry.policy.authentication -in @('ON_INSTALL', 'ON_USE')) {
            Ok "codex marketplace policy.authentication=$($entry.policy.authentication)"
        } else {
            Bad "codex marketplace invalid policy.authentication '$($entry.policy.authentication)'"
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$entry.category)) {
            Ok "codex marketplace category=$($entry.category)"
        } else {
            Bad 'codex marketplace missing category'
        }
    }
}

# 4. Thin adapter skill & client-neutral boundary
$adapterSkillPath = Join-Path $pluginDirAbs ('skills/reverse-skill-router/SKILL.md' -replace '/', [IO.Path]::DirectorySeparatorChar)
if (-not (Test-Path -LiteralPath $adapterSkillPath -PathType Leaf)) {
    Bad 'missing plugins/reverse-skill/skills/reverse-skill-router/SKILL.md'
} else {
    $skillText = [System.IO.File]::ReadAllText($adapterSkillPath)
    if ($skillText -match '(?m)^name:\s*reverse-skill-adapter\s*$') {
        Ok 'adapter SKILL.md keeps unique name reverse-skill-adapter'
    } else {
        Bad 'adapter SKILL.md must declare name: reverse-skill-adapter'
    }
    if ($skillText -match 'Claude Code' -and $skillText -match 'Codex') {
        Ok 'adapter SKILL.md covers both Claude Code and Codex'
    } else {
        Bad 'adapter SKILL.md must cover both Claude Code and Codex'
    }
    if ($skillText -match 'RULES\.md' -and $skillText -match 'master-route' -and $skillText -match 'case-init' -and $skillText -match 'case-guard') {
        Ok 'adapter SKILL.md delegates to canonical routing and scope gates'
    } else {
        Bad 'adapter SKILL.md missing delegation to RULES.md / master-route / case-init / case-guard'
    }
}

foreach ($forbidden in @('routing.json', 'bootstrap-manifest.json')) {
    $dups = @(Get-ChildItem -LiteralPath $pluginDirAbs -Recurse -File -Filter $forbidden -ErrorAction SilentlyContinue)
    if ($dups.Count -eq 0) {
        Ok "plugins/reverse-skill does not duplicate $forbidden"
    } else {
        Bad "plugins/reverse-skill must not duplicate core file $forbidden"
    }
}

$pluginReadmePath = Join-Path $pluginDirAbs 'README.md'
if (-not (Test-Path -LiteralPath $pluginReadmePath -PathType Leaf)) {
    Bad 'missing plugins/reverse-skill/README.md'
} else {
    $readmeText = [System.IO.File]::ReadAllText($pluginReadmePath)
    $words = @([regex]::Matches($readmeText, '\S+'))
    if ($words.Count -ge 40) { Ok "plugins/reverse-skill/README.md word count=$($words.Count)" } else { Bad 'plugins/reverse-skill/README.md too short (<40 words)' }
    foreach ($needle in @('claude plugin marketplace add', 'claude plugin install', 'codex plugin marketplace add', 'codex plugin add', '/plugin install reverse-skill --marketplace')) {
        if ($readmeText.Contains($needle)) {
            Ok "plugins/reverse-skill/README.md documents '$needle'"
        } else {
            Bad "plugins/reverse-skill/README.md missing '$needle'"
        }
    }
}

if ($fail.Count -gt 0) {
    Write-Host ("FAILED {0}" -f $fail.Count) -ForegroundColor Red
    $fail | ForEach-Object { Write-Host " - $_" }
    exit 1
}
Write-Host 'ALL PLUGIN ADAPTER CONTRACTS PASSED' -ForegroundColor Green
exit 0
