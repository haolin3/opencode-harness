<#
.SYNOPSIS
Install or update the OpenCode research harness into %USERPROFILE%\.config\opencode.

.DESCRIPTION
Copies AGENTS.md, custom subagents, slash commands, and skills into the OpenCode global
config directory. Preserves local adaptations (AGENTS.local.md,
skills\cluster-compute\SKILL.md, and existing provider/model settings in opencode.json)
unless -ForceLocal is specified.

.PARAMETER TargetDir
Override the OpenCode config directory (default: $env:USERPROFILE\.config\opencode).

.PARAMETER ForceLocal
Overwrite existing AGENTS.local.md and skills\cluster-compute\SKILL.md with templates.

.PARAMETER DryRun
Print planned actions without writing files.
#>
[CmdletBinding()]
param(
    [string]$TargetDir = "",
    [switch]$ForceLocal,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if (-not $TargetDir) {
    $BaseHome = if ($env:USERPROFILE) { $env:USERPROFILE } else { $HOME }
    $TargetDir = Join-Path $BaseHome ".config\opencode"
}

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SrcRoot = Join-Path $RepoRoot "opencode"
$LocalInstruction = "~/.config/opencode/AGENTS.local.md"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path -LiteralPath $SrcRoot)) {
    throw "Source directory not found: $SrcRoot"
}

function Ensure-Dir([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) {
        if ($DryRun) {
            Write-Host "[dry-run] mkdir $Path"
        } else {
            New-Item -ItemType Directory -Path $Path -Force | Out-Null
        }
    }
}

function Copy-FileSafe([string]$Source, [string]$Dest) {
    Ensure-Dir (Split-Path -Parent $Dest)
    if ($DryRun) {
        Write-Host "[dry-run] copy $Source -> $Dest"
    } else {
        Copy-Item -LiteralPath $Source -Destination $Dest -Force
    }
}

Write-Host "Installing OpenCode harness into: $TargetDir"
Ensure-Dir $TargetDir

# 1. Core global rules (always updated)
Copy-FileSafe (Join-Path $SrcRoot "AGENTS.md") (Join-Path $TargetDir "AGENTS.md")

# 2. Local override template (preserve once created)
$LocalAgentsDest = Join-Path $TargetDir "AGENTS.local.md"
if ($ForceLocal -or -not (Test-Path -LiteralPath $LocalAgentsDest)) {
    Copy-FileSafe (Join-Path $SrcRoot "AGENTS.local.template.md") $LocalAgentsDest
} else {
    Write-Host "Preserving existing $LocalAgentsDest (pass -ForceLocal to reset)"
}

# 3. Subagents and commands
foreach ($SubDir in @("agents", "commands")) {
    $SrcDir = (Resolve-Path -LiteralPath (Join-Path $SrcRoot $SubDir)).Path.TrimEnd('\', '/')
    $DstDir = Join-Path $TargetDir $SubDir
    Ensure-Dir $DstDir
    foreach ($File in (Get-ChildItem -LiteralPath $SrcDir -File -Recurse)) {
        $Rel = $File.FullName.Substring($SrcDir.Length).TrimStart('\', '/')
        Copy-FileSafe $File.FullName (Join-Path $DstDir $Rel)
    }
}

# 4. Skills (preserve customized cluster-compute unless -ForceLocal)
$SkillsSrc = (Resolve-Path -LiteralPath (Join-Path $SrcRoot "skills")).Path.TrimEnd('\', '/')
$SkillsDst = Join-Path $TargetDir "skills"
Ensure-Dir $SkillsDst

foreach ($SkillDir in (Get-ChildItem -LiteralPath $SkillsSrc -Directory)) {
    $SkillName = $SkillDir.Name
    $ClusterSkillFile = Join-Path (Join-Path $SkillsDst $SkillName) "SKILL.md"
    if ($SkillName -eq "cluster-compute" -and -not $ForceLocal -and (Test-Path -LiteralPath $ClusterSkillFile)) {
        Write-Host "Preserving existing $ClusterSkillFile (pass -ForceLocal to reset)"
        continue
    }
    foreach ($File in (Get-ChildItem -LiteralPath $SkillDir.FullName -File -Recurse)) {
        $Rel = $File.FullName.Substring($SkillsSrc.Length).TrimStart('\', '/')
        Copy-FileSafe $File.FullName (Join-Path $SkillsDst $Rel)
    }
}

# 5. Wire AGENTS.local.md into opencode.json without disturbing provider/model config
$JsoncPath = Join-Path $TargetDir "opencode.jsonc"
$JsonPath = Join-Path $TargetDir "opencode.json"

if (Test-Path -LiteralPath $JsoncPath) {
    $RawJsonc = Get-Content -LiteralPath $JsoncPath -Raw -Encoding UTF8
    if ($RawJsonc -match "AGENTS\.local\.md") {
        Write-Host "opencode.jsonc already references AGENTS.local.md"
    } else {
        Write-Host ""
        Write-Host "NOTE: Existing $JsoncPath detected (JSONC with comments is not auto-rewritten)."
        Write-Host "Add this entry to the `"instructions`" array in ${JsoncPath}:"
        Write-Host "  `"$LocalInstruction`""
    }
} elseif (Test-Path -LiteralPath $JsonPath) {
    $RawJson = Get-Content -LiteralPath $JsonPath -Raw -Encoding UTF8
    $Parsed = $null
    try {
        $Parsed = $RawJson | ConvertFrom-Json
    } catch {
        Write-Host ""
        Write-Host "NOTE: Existing $JsonPath could not be parsed as strict JSON (likely JSONC comments)."
        Write-Host "Leaving it untouched. Add `"$LocalInstruction`" to `"instructions`" manually or during /adapt-harness."
    }

    if ($null -ne $Parsed) {
        $HasProp = $Parsed.PSObject.Properties.Name -contains "instructions"
        $AlreadyPresent = $false
        $List = New-Object System.Collections.Generic.List[string]
        if ($HasProp -and $null -ne $Parsed.instructions) {
            foreach ($Item in @($Parsed.instructions)) {
                $ItemStr = [string]$Item
                $List.Add($ItemStr)
                if ($ItemStr -match "AGENTS\.local\.md") {
                    $AlreadyPresent = $true
                }
            }
        }
        if ($AlreadyPresent) {
            Write-Host "opencode.json already references AGENTS.local.md"
        } else {
            $List.Add($LocalInstruction)
            $Arr = [string[]]$List.ToArray()
            if ($HasProp) {
                $Parsed.instructions = $Arr
            } else {
                $Parsed | Add-Member -NotePropertyName "instructions" -NotePropertyValue $Arr
            }
            $OutJson = ($Parsed | ConvertTo-Json -Depth 20) + "`n"
            if ($DryRun) {
                Write-Host "[dry-run] update $JsonPath (backup to $JsonPath.bak)"
            } else {
                Copy-Item -LiteralPath $JsonPath -Destination "$JsonPath.bak" -Force
                [System.IO.File]::WriteAllText($JsonPath, $OutJson, $Utf8NoBom)
                Write-Host "Updated $JsonPath (backup saved at $JsonPath.bak)"
            }
        }
    }
} else {
    $MinimalJson = @"
{
  "`$schema": "https://opencode.ai/config.json",
  "instructions": [
    "$LocalInstruction"
  ]
}
"@
    $MinimalJson = $MinimalJson + "`n"
    if ($DryRun) {
        Write-Host "[dry-run] create $JsonPath"
    } else {
        [System.IO.File]::WriteAllText($JsonPath, $MinimalJson, $Utf8NoBom)
        Write-Host "Created $JsonPath"
    }
}

Write-Host ""
Write-Host "Done. Next: open OpenCode Desktop and run /adapt-harness (see BOOTSTRAP.md)."
