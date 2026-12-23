<#
.SYNOPSIS
    Bootstrap auditable para agentes CLI, Swarm, RE/MCP y profiling GPU en Windows.
.DESCRIPTION
    Compatible con Windows PowerShell 5.1 y PowerShell 7+ (pwsh).
    Soporta -WhatIf para vista previa segura antes de instalar paquetes vía winget/npm.
    Guarda registro completo en swarm\logs\bootstrap-<timestamp>.log.
.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Bootstrap-SwarmAgents.ps1 -WhatIf
.EXAMPLE
    pwsh -NoProfile -File .\scripts\Bootstrap-SwarmAgents.ps1 -IncludeProfilers
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [switch]$IncludeProfilers,
    [switch]$IncludeOllamaModel
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$LogDir   = Join-Path $RepoRoot 'swarm\logs'
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
}
$LogFile = Join-Path $LogDir ("bootstrap-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Write-Host $line
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

function Test-Tool {
    param([string]$CommandName)
    return [bool](Get-Command $CommandName -ErrorAction SilentlyContinue)
}

Write-Log "Inicio Bootstrap-SwarmAgents.ps1 | Shell: PS $($PSVersionTable.PSVersion) | Repo: $RepoRoot"

$wingetBase = @(
    @{ Cmd = 'git';    Id = 'Git.Git';              Desc = 'Git para Windows' },
    @{ Cmd = 'node';   Id = 'OpenJS.NodeJS.LTS';    Desc = 'Node.js LTS' },
    @{ Cmd = 'pwsh';   Id = 'Microsoft.PowerShell'; Desc = 'PowerShell 7+' },
    @{ Cmd = 'ollama'; Id = 'Ollama.Ollama';        Desc = 'Ollama LLM Local' }
)

foreach ($pkg in $wingetBase) {
    if (Test-Tool $pkg.Cmd) {
        Write-Log "OK  [winget] $($pkg.Desc) ($($pkg.Cmd)) ya instalado."
    } elseif ($PSCmdlet.ShouldProcess($pkg.Id, "winget install --exact --silent")) {
        Write-Log "RUN winget install --id $($pkg.Id) -e --accept-package-agreements --accept-source-agreements --silent"
        & winget install --id $pkg.Id -e --accept-package-agreements --accept-source-agreements --silent
    }
}

$npmTools = @(
    @{ Cmd = 'gemini';     Pkg = '@google/gemini-cli' },
    @{ Cmd = 'codex';      Pkg = '@openai/codex' },
    @{ Cmd = 'opencode';   Pkg = '@opencode/cli' },
    @{ Cmd = 'swarm-code'; Pkg = 'swarm-code' },
    @{ Cmd = 'rea';        Pkg = 'rea-agents' }
)

foreach ($tool in $npmTools) {
    if (Test-Tool $tool.Cmd) {
        Write-Log "OK  [npm] $($tool.Pkg) ($($tool.Cmd)) ya instalado."
    } elseif ($PSCmdlet.ShouldProcess($tool.Pkg, "npm install -g")) {
        Write-Log "RUN npm install -g $($tool.Pkg)"
        & npm install -g $tool.Pkg
    }
}

if ($IncludeProfilers) {
    $profilers = @(
        @{ Cmd = 'PresentMon'; Id = 'Intel.PresentMon'; Desc = 'Intel PresentMon (A/B frametimes)' },
        @{ Cmd = 'CapFrameX';  Id = 'CXWorld.CapFrameX'; Desc = 'CapFrameX (captura A/B P99 / 1% low)' }
    )
    foreach ($p in $profilers) {
        if (Test-Tool $p.Cmd) {
            Write-Log "OK  [profiler] $($p.Desc) ya instalado."
        } elseif ($PSCmdlet.ShouldProcess($p.Id, "winget install --exact --silent")) {
            Write-Log "RUN winget install --id $($p.Id) -e --accept-package-agreements --accept-source-agreements --silent"
            & winget install --id $p.Id -e --accept-package-agreements --accept-source-agreements --silent
        }
    }
}

if ($IncludeOllamaModel -and (Test-Tool 'ollama')) {
    $model = 'qwen2.5-coder:3b'
    $list = (& ollama list 2>$null) -join "`n"
    if ($list -match [regex]::Escape($model)) {
        Write-Log "OK  [ollama] Modelo $model ya descargado (seguro para 4 GB VRAM)."
    } elseif ($PSCmdlet.ShouldProcess($model, "ollama pull")) {
        Write-Log "RUN ollama pull $model"
        & ollama pull $model
    }
}

Write-Log "Bootstrap finalizado. Log guardado en: $LogFile"
