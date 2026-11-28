<#
.SYNOPSIS
  Compila VIctory-GTX1060-ES en modo release optimizado con instrucciones nativas de tu CPU (AVX2/FMA/BMI2).
#>
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot)

if (Get-Command sccache -ErrorAction SilentlyContinue) {
    $env:RUSTC_WRAPPER = (Get-Command sccache).Source
    Write-Host "[Build] Usando sccache para acelerar la compilacion." -ForegroundColor Cyan
}

if (-not $env:RUSTFLAGS) {
    $env:RUSTFLAGS = "-C target-cpu=native"
} elseif ($env:RUSTFLAGS -notmatch 'target-cpu=') {
    $env:RUSTFLAGS = "$env:RUSTFLAGS -C target-cpu=native"
}

Write-Host "[Build] Compilando target\release\victory.exe con RUSTFLAGS='$env:RUSTFLAGS'..." -ForegroundColor Green
cargo build --locked --release -p victory
Write-Host "[Build] Listo! Binario generado en target\release\victory.exe" -ForegroundColor Green
