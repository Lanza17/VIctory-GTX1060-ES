# Swarm Goal — VIctory-GTX1060-ES (R2R-Grade Multi-Silicon: Pascal 6 GB + Turing 4 GB)

## Objetivo Principal
Llevar este repositorio y el stack **Vanguard 3.5 (`01`..`14`)** a nivel R2R (cero bloat, reproducible, verificado A/B) soportando de forma limpia y explícita las dos arquitecturas NVIDIA reales medidas en el banco de pruebas:
1. **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106):** `meshemu` (`d3d12.dll`), `FFX_HALF=0`, `--card-budget 5050`, FSR + MVFG 2x.
2. **NVIDIA GeForce GTX 1650 SUPER 4 GB (Turing TU116 — GPU activa actual `[MEDIDO]`):** Mesh Shaders HW nativos (`victory-native.exe` / `larp-vr-native.exe`, sin overhead de `meshemu`), FP16 2x nativo, VRS HW, techo estricto VRAM `≤ 3,350 MiB` (Flat) / `2,560–3,350 MiB` (VR) para prevenir TDR `nvlddmkm Event ID 153` y *thrashing* PCIe.

## Criterios de Éxito (Gate Determinista)
- **0 cambios directos en `main`** (trabajo aislado en `feat/r2r-swarm-turing-4gb` y `git worktree`s dedicados).
- **14/14 parches (`01`..`14`) + `pace.rs`** auditados y verificados con `git apply --check` en worktree limpio sobre `CheatoOfficial/pascalvodka@38f857f`.
- **0 fugas de PII, secretos o binarios propietarios** en el repositorio.
- **0 modificaciones a partidas reales** (`LARP_DATA_DIR` intacto).
- **Empaquetado R2R completo:** `RELEASE.nfo`, `CHANGELOG.md`, `SHA256SUMS` y `scripts/Rollback-Total.ps1 -WhatIf` validado.
- **0 `git push` sin autorización explícita del operador.**
