<#
.SYNOPSIS
    Restore sanitized Orca 4-bot configurations into a target BotsRoot directory.
.DESCRIPTION
    Windows PowerShell 5.1 compatible restoration script with -WhatIf support.
    - Copies SOUL.md for each bot (creating a timestamped .bak backup before overwriting differing content).
    - Syncs sanitized skills and scripts for bot-2 (netops).
    - Initializes MEMORY.md, memory/board.md, and bot-2/memory/devices.md ONLY when missing.
    - Never touches Orca databases, bot.json, AGENTS.md, CLAUDE.md, or credentials.
.PARAMETER BotsRoot
    Target Orca bots directory. Defaults to %USERPROFILE%\.orca\bots.
.PARAMETER RepoRoot
    Root of the orca-setup repository. Defaults to the parent directory of this script.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
param(
    [Parameter(Mandatory = $false)]
    [string]$BotsRoot = (Join-Path $env:USERPROFILE '.orca\bots'),

    [Parameter(Mandatory = $false)]
    [string]$RepoRoot = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $scriptDir = $PSScriptRoot
    if ([string]::IsNullOrWhiteSpace($scriptDir)) {
        $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    }
    $RepoRoot = Split-Path -Parent $scriptDir
}

function Test-BytesEqual {
    param(
        [Parameter(Mandatory = $true)][string]$PathA,
        [Parameter(Mandatory = $true)][string]$PathB
    )
    $bytesA = [System.IO.File]::ReadAllBytes($PathA)
    $bytesB = [System.IO.File]::ReadAllBytes($PathB)
    if ($bytesA.Length -ne $bytesB.Length) {
        return $false
    }
    for ($i = 0; $i -lt $bytesA.Length; $i++) {
        if ($bytesA[$i] -ne $bytesB[$i]) {
            return $false
        }
    }
    return $true
}

function Get-UniqueBackupPath {
    param(
        [Parameter(Mandatory = $true)][string]$TargetPath
    )
    $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
    $candidate = "$TargetPath.$stamp.bak"
    $index = 1
    while (Test-Path -LiteralPath $candidate) {
        $candidate = "$TargetPath.$stamp-$index.bak"
        $index++
    }
    return $candidate
}

function Ensure-Directory {
    param(
        [Parameter(Mandatory = $true)][string]$DirPath
    )
    if (-not (Test-Path -LiteralPath $DirPath)) {
        if ($PSCmdlet.ShouldProcess($DirPath, 'Create directory')) {
            New-Item -ItemType Directory -Force -Path $DirPath | Out-Null
        }
    }
}

$forbiddenNames = @('bot.json', 'AGENTS.md', 'CLAUDE.md')

$botMappings = @(
    @{ RepoName = 'secretary';   LiveName = 'bot';   DisplayName = '小秘书' },
    @{ RepoName = 'netops';      LiveName = 'bot-2'; DisplayName = '全能网管' },
    @{ RepoName = 'dev-master';  LiveName = 'bot-3'; DisplayName = '开发大神' },
    @{ RepoName = 'bot-manager'; LiveName = 'bot-4'; DisplayName = 'BOT管家' }
)

if (-not (Test-Path -LiteralPath $RepoRoot)) {
    throw "RepoRoot not found: $RepoRoot"
}

$stats = [ordered]@{
    SoulUpdated    = 0
    SoulUnchanged  = 0
    SoulBackedUp   = 0
    TemplateInit   = 0
    TemplateKept   = 0
    SkillUpdated   = 0
    SkillUnchanged = 0
}

Write-Output "Orca bot restore plan: RepoRoot='$RepoRoot' -> BotsRoot='$BotsRoot'"

foreach ($map in $botMappings) {
    $srcBotDir = Join-Path (Join-Path $RepoRoot 'bots') $map.RepoName
    $dstBotDir = Join-Path $BotsRoot $map.LiveName
    if (-not (Test-Path -LiteralPath $srcBotDir)) {
        throw "Source bot directory not found: $srcBotDir"
    }

    Ensure-Directory -DirPath $dstBotDir
    Ensure-Directory -DirPath (Join-Path $dstBotDir 'memory')

    # 1. SOUL.md (backup existing differing file before overwrite)
    $srcSoul = Join-Path $srcBotDir 'SOUL.md'
    $dstSoul = Join-Path $dstBotDir 'SOUL.md'
    if (-not (Test-Path -LiteralPath $srcSoul)) {
        throw "Missing source SOUL.md: $srcSoul"
    }
    if (Test-Path -LiteralPath $dstSoul) {
        if (Test-BytesEqual -PathA $srcSoul -PathB $dstSoul) {
            Write-Output ("[SKIP] {0} ({1}): SOUL.md unchanged" -f $map.LiveName, $map.DisplayName)
            $stats.SoulUnchanged++
        } else {
            $backupPath = Get-UniqueBackupPath -TargetPath $dstSoul
            if ($PSCmdlet.ShouldProcess($dstSoul, "Backup existing SOUL.md to '$backupPath' and update")) {
                Copy-Item -LiteralPath $dstSoul -Destination $backupPath -Force
                Copy-Item -LiteralPath $srcSoul -Destination $dstSoul -Force
                Write-Output ("[UPDATE] {0} ({1}): SOUL.md backed up to {2} and updated" -f $map.LiveName, $map.DisplayName, (Split-Path -Leaf $backupPath))
                $stats.SoulBackedUp++
                $stats.SoulUpdated++
            }
        }
    } else {
        if ($PSCmdlet.ShouldProcess($dstSoul, 'Copy SOUL.md')) {
            Copy-Item -LiteralPath $srcSoul -Destination $dstSoul -Force
            Write-Output ("[COPY] {0} ({1}): SOUL.md" -f $map.LiveName, $map.DisplayName)
            $stats.SoulUpdated++
        }
    }

    # 2. Initialize memory templates ONLY if destination does not exist
    $templatePairs = @(
        @{ Src = (Join-Path $srcBotDir 'MEMORY.template.md');        Dst = (Join-Path $dstBotDir 'MEMORY.md');           Label = 'MEMORY.md' },
        @{ Src = (Join-Path $srcBotDir 'memory\board.template.md');  Dst = (Join-Path $dstBotDir 'memory\board.md');     Label = 'memory\board.md' }
    )
    if ($map.LiveName -eq 'bot-2') {
        $templatePairs += @{
            Src   = (Join-Path $srcBotDir 'memory\devices.example.md')
            Dst   = (Join-Path $dstBotDir 'memory\devices.md')
            Label = 'memory\devices.md'
        }
    }

    foreach ($tpl in $templatePairs) {
        if (-not (Test-Path -LiteralPath $tpl.Src)) {
            throw "Missing template file: $($tpl.Src)"
        }
        if (Test-Path -LiteralPath $tpl.Dst) {
            Write-Output ("[KEEP] {0} ({1}): existing {2} preserved" -f $map.LiveName, $map.DisplayName, $tpl.Label)
            $stats.TemplateKept++
        } else {
            $tplDstParent = Split-Path -Parent $tpl.Dst
            Ensure-Directory -DirPath $tplDstParent
            if ($PSCmdlet.ShouldProcess($tpl.Dst, "Initialize $($tpl.Label) from template")) {
                Copy-Item -LiteralPath $tpl.Src -Destination $tpl.Dst -Force
                Write-Output ("[INIT] {0} ({1}): {2} initialized from template" -f $map.LiveName, $map.DisplayName, $tpl.Label)
                $stats.TemplateInit++
            }
        }
    }

    # 3. Sync skills/ directory if present in source bot folder
    $srcSkillsDir = Join-Path $srcBotDir 'skills'
    if (Test-Path -LiteralPath $srcSkillsDir) {
        $skillFiles = Get-ChildItem -LiteralPath $srcSkillsDir -Recurse -File
        foreach ($sf in $skillFiles) {
            if ($forbiddenNames -contains $sf.Name) {
                throw "Refusing to copy forbidden managed file: $($sf.FullName)"
            }
            $relPath = $sf.FullName.Substring($srcSkillsDir.Length + 1)
            $dstSkillFile = Join-Path (Join-Path $dstBotDir 'skills') $relPath
            $dstSkillParent = Split-Path -Parent $dstSkillFile
            Ensure-Directory -DirPath $dstSkillParent

            if ((Test-Path -LiteralPath $dstSkillFile) -and (Test-BytesEqual -PathA $sf.FullName -PathB $dstSkillFile)) {
                Write-Output ("[SKIP] {0} ({1}): skills\{2} unchanged" -f $map.LiveName, $map.DisplayName, $relPath)
                $stats.SkillUnchanged++
            } else {
                if ($PSCmdlet.ShouldProcess($dstSkillFile, "Sync skill file skills\$relPath")) {
                    Copy-Item -LiteralPath $sf.FullName -Destination $dstSkillFile -Force
                    Write-Output ("[SYNC] {0} ({1}): skills\{2}" -f $map.LiveName, $map.DisplayName, $relPath)
                    $stats.SkillUpdated++
                }
            }
        }
    }
}

Write-Output ("Summary: SoulUpdated={0}, SoulBackedUp={1}, SoulUnchanged={2}, TemplateInit={3}, TemplateKept={4}, SkillUpdated={5}, SkillUnchanged={6}" -f `
    $stats.SoulUpdated, $stats.SoulBackedUp, $stats.SoulUnchanged, $stats.TemplateInit, $stats.TemplateKept, $stats.SkillUpdated, $stats.SkillUnchanged)
