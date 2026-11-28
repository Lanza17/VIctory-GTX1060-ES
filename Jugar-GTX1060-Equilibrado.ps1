<#
.SYNOPSIS
  Lanzador Equilibrado (con sombras 1024px y escala 0.55) ideal para GTX 1660 / RTX 2060 / GTX 1060 con más nitidez.
#>
param(
    [string]$Exe,
    [double]$Scale = 0.55,
    [switch]$Ram16GB
)

& (Join-Path $PSScriptRoot 'Jugar-GTX1060-UltraPotato.ps1') -Exe $Exe -Scale $Scale -ConSombras -Ram16GB:$Ram16GB
