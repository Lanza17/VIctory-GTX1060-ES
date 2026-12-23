<#
.SYNOPSIS
    Rollback seguro en 1 clic al estado verificado de la rama main (sin borrar partidas ni respaldos).
.DESCRIPTION
    Compatible con Windows PowerShell 5.1 y PowerShell 7+ (pwsh).
    Soporta -WhatIf para simular exactamente qué worktrees temporales se limpiarían y a qué commit vuelve.
    NUNCA toca partidas reales (`LARP_DATA_DIR`) ni archivos fuera del repositorio Git.
.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Rollback-Total.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [string]$TargetRef = 'main'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $RepoRoot
try {
    $currentBranch = (& git rev-parse --abbrev-ref HEAD).Trim()
    $currentCommit = (& git rev-parse --short HEAD).Trim()
    $targetCommit  = (& git rev-parse --short $TargetRef).Trim()
    Write-Host "[ROLLBACK] Repo: $RepoRoot"
    Write-Host "[ROLLBACK] Actual: $currentBranch @ $currentCommit -> Destino: $TargetRef @ $targetCommit"

    # 1. Detectar worktrees auxiliares bajo .\wt\ o ..\wt-*
    $wtLines = & git worktree list --porcelain
    $extraWorktrees = @()
    foreach ($line in $wtLines) {
        if ($line -match '^worktree\s+(.+)$') {
            $path = $Matches[1].Trim()
            if ((Resolve-Path $path).Path -ne $RepoRoot) {
                $extraWorktrees += $path
            }
        }
    }

    foreach ($wt in $extraWorktrees) {
        if ($PSCmdlet.ShouldProcess($wt, "git worktree remove --force")) {
            & git worktree remove --force $wt
            Write-Host "[ROLLBACK] Worktree eliminado: $wt"
        }
    }

    # 2. Volver a $TargetRef sin destruir archivos sin seguimiento
    if ($currentBranch -ne $TargetRef) {
        if ($PSCmdlet.ShouldProcess($TargetRef, "git checkout $TargetRef")) {
            & git checkout $TargetRef
            Write-Host "[ROLLBACK] Rama restaurada a $TargetRef ($targetCommit)."
        }
    } else {
        Write-Host "[ROLLBACK] Ya estás en $TargetRef ($targetCommit). No se requiere cambio de rama."
    }

    Write-Host "[ROLLBACK] Nota: los archivos untracked (ej. parches locales) y partidas reales NO se eliminan."
} finally {
    Pop-Location
}
