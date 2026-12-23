# Auditoría y Guía de Parches — Turing 4 GB (`GTX 1650 SUPER`) en `VIctory-VR-Portable`

> **Política de integridad:** Este repositorio **no modifica** archivos dentro de una instalación existente de `VIctory-VR-Portable` porque `tools\Portable.ps1` y `tools\Audit-Portable.ps1` validan tamaños y hashes SHA-256 contra `tools\Bin.sha256` (y `tools\Game.sha256`). Este documento registra los hallazgos auditados con números de línea exactos y provee un procedimiento reproducible y reversible para que el operador aplique y re-indexe el parche bajo su control.

---

## 1. Línea Base de Hardware y Causa del Incidente TDR 153

Medición real de hardware sobre plataforma Turing 4 GB:

| Componente | Medición verificada | Implicación técnica |
| :--- | :--- | :--- |
| **GPU** | NVIDIA GeForce GTX 1650 SUPER (`PCI\VEN_10DE&DEV_2187`, **Turing TU116**) | **HW Mesh Shaders nativos** (no usar `meshemu`), `SV_Barycentrics`, **FP16 2×**, **HW VRS Tier 2**, sin núcleos RT |
| **VRAM** | **`4,096 MiB` GDDR6** | Margen estricto: `--card-budget 3350` como techo inicial en Flat y rango `2560–3350` en VR según compositor OpenXR |
| **BAR1 / ReBAR** | **`256 MiB` (ReBAR OFF)** | Ventana de acceso PCIe (NO resta de los `4,096 MiB` usables); mantener ReBAR como decisión manual del operador |
| **Driver NVIDIA** | `560.94` | Registró 1 evento `nvlddmkm Event ID 153` (señal de inestabilidad / TDR; requiere correlación con residencia DXGI en corridas repetidas, no prueba aislada de causa única) |
| **CPU / RAM / Disco** | Intel Core i5-8400 (6C/6T AVX2+FMA) · `27.9 GB` RAM · NVMe | Ideal para `LARP_DSTORAGE_WORKERS=6` (3 NORMAL + 3 BELOW_NORMAL) y caché ZLIB NVMe |

En `VIctory-VR-Portable\tools\Portable.ps1` (líneas `62–68` y `147–157`), la detección de perfil **ya clasifica correctamente** la GTX 1650 SUPER como `GTX-TURING` (`if($Name -match 'GTX\s*16\d\d\b'){return 'GTX-TURING'}`) y selecciona los ejecutables nativos sin `meshemu` (`victory-native.exe` / `larp-vr-native.exe`). Sin embargo, la auditoría reveló **cuatro brechas concretas** que exponen a tarjetas Turing de 4 GB a saturación de VRAM, TDR `153` y pérdida de rendimiento/calidad.

---

## 2. Hallazgos Auditados en `tools\Portable.ps1`

### Hallazgo 1 — Modo VR omite `--card-budget 3350` (`tools\Portable.ps1`, línea `244`)

**Código auditado (línea `244`):**
```powershell
$budget=if(!$vr -and $hw.MiB -gt 0 -and $hw.MiB -le 4200){' --card-budget 3350'}elseif(!$vr -and $hw.MiB -gt 0 -and $hw.MiB -le 6200){' --card-budget 5050'}else{''}
```

- **Problema:** La condición `!$vr` deja `$budget` vacío en modo VR. En VR, las cadenas de intercambio estéreo y el compositor OpenXR consumen VRAM externa que `--card-budget` **no** controla directamente (solo limita el asignador interno del juego). Dejar `--card-budget` vacío en `4,096 MiB` expone el proceso a sobre-suscripción severa de VRAM y riesgo de TDR `153`.
- **Alcance y calibración VR (`2560–3350` MiB):** `3350` es el techo inicial (`<= 3350`) coherente con Flat; según la huella del runtime OpenXR activo (SteamVR / Meta Link / Virtual Desktop), conviene evaluar en A/B valores entre **`2560` y `3072` MiB** para resguardar memoria para el compositor y DWM.
- **Brecha relacionada (líneas `178–200` vs `207–215`):** La rama VR no define `LARP_RT_MISS`, `LARP_TEXTURE_DETAIL`, `LARP_KEPT_MIPS_MB` ni `LARP_THIN_LARGEST_FIRST`. En Flat, `GTX-TURING` (`207–215`) sí define `LARP_RT_MISS='1'` y, si `$hw.MiB -le 4200`, `LARP_TEXTURE_DETAIL='2'` y `LARP_UPSCALER_SCALE='0.58'`. `LARP_KEPT_MIPS_MB` y `LARP_THIN_LARGEST_FIRST` no aparecen en ninguna rama (ni en `potato`, `220–236`).

**Parche reproducible (línea `244` + rama VR `178–194`):**
```powershell
# En rama if($vr) (despues de $envs.LARP_VR_6DOF='1'):
if($hw.Profile -eq 'GTX-TURING'){
    $envs.LARP_RT_MISS='1'
    if($hw.MiB -le 4200){
        $envs.LARP_TEXTURE_DETAIL='2'
        $envs.LARP_KEPT_MIPS_MB='64'
        $envs.LARP_THIN_LARGEST_FIRST='1'
    }
}

# En linea 244 (aplicar techo <= 3350 tambien en VR; probar 2560..3072 en A/B segun compositor OpenXR):
$vr4gBudget = 3350
$budget=if($hw.MiB -gt 0 -and $hw.MiB -le 4200){
    if($vr){" --card-budget $vr4gBudget"}else{' --card-budget 3350'}
}elseif($hw.MiB -gt 0 -and $hw.MiB -le 6200){
    ' --card-budget 5050'
}else{''}
```

---

### Hallazgo 2 — HW VRS desactivado (`vrs_mode = 0`) en `GTX-TURING` (`tools\Portable.ps1`, líneas `189–193`)

**Código auditado (líneas `189–193`):**
```powershell
$stereo=0;$rt=3;$vrs=0;$fov=100;$divider=2
if($hw.Profile -like 'RTX*') {
    $envs.LARP_UPSCALER='dlss';$stereo=2;$divider=1;$vrs=1;$fov=75
    if($hw.Profile -eq 'RTX-FG'){$stereo=5}
}
```

- **Problema:** `vrs_mode = 1` solo se asigna si `$hw.Profile -like 'RTX*'`. La familia **GTX 16xx (Turing TU116/TU117)** sí tiene VRS Tier 2 en el silicio. Dejar `vrs_mode = 0` no está demostrado como pérdida de fillrate: PascalVODKA 0.8.1 parsea `vrs_enabled` (no `vrs_mode`) y el host descarta el shading rate (`ignored_state`). El exe VR `larp-vr-native.exe` `v0.9.30` conoce la clave `vrs_mode`, y no contiene el string `RSSetShadingRate`. No hay medición de FPS nueva.

**Parche reproducible (añadir `elseif` tras línea `193`):**
```powershell
$stereo=0;$rt=3;$vrs=0;$fov=100;$divider=2
if($hw.Profile -like 'RTX*') {
    $envs.LARP_UPSCALER='dlss';$stereo=2;$divider=1;$vrs=1;$fov=75
    if($hw.Profile -eq 'RTX-FG'){$stereo=5}
}elseif($hw.Profile -eq 'GTX-TURING'){
    $vrs=1
}
```

> **Nota de migración:** La línea `196` solo crea `vr_settings.ini` si no existe (`if(![IO.File]::Exists($ini))`). Si ya ejecutaste VR previamente, editá manualmente `config\vr\<GPU_ID>\Local\larp\vr_settings.ini` y cambiá `vrs_mode = 0` → `vrs_mode = 1`.

---

### Hallazgo 3 — Variables de Beautification y Protección VRAM ausentes en Flat `GTX-TURING` (`tools\Portable.ps1`, líneas `207–215`)

**Código auditado (líneas `207–215`):**
```powershell
}elseif($hw.Profile -eq 'GTX-TURING'){
    $envs.LARP_RT_MISS='1'
    $envs.LARP_AMBIENT_ASIDE='1'
    $envs.LARP_SKIP_INTRO='1'
    if($hw.MiB -le 4200){
        $envs.LARP_TEXTURE_DETAIL='2'
        $envs.LARP_UPSCALER_SCALE='0.58'
    }
}
```

- **Problema:** En el preset estándar `vanguard`, `GTX-TURING` (`207–215`) no define `LARP_KEPT_MIPS_MB`, `LARP_THIN_LARGEST_FIRST`, `LARP_SHARPENING`, `LARP_REFLEX`, `LARP_AGILITY` ni el bloque limpio (`LARP_AMBIENT`, `LARP_AMBIENT_TEMPORAL`, `LARP_EXP_AMBIENT_CLEAN`, `LARP_AMBIENT_SPECULAR_BOUND`). En `potato` (`220–236`) el bloque ambiental, `LARP_SHARPENING='0.28'`, `LARP_SKIP_SHADOW_MESH='all'` y la escala `0.48` sí se aplican a todo Flat, no solo a Turing. `LARP_KEPT_MIPS_MB`, `LARP_THIN_LARGEST_FIRST`, `LARP_REFLEX` y `LARP_AGILITY` no están en `potato` tampoco.
- **Separación Estabilidad vs. Beautification/Latencia (disciplina A/B):**
  - *Estabilidad VRAM 4 GB:* `--card-budget 3350`, `LARP_TEXTURE_DETAIL='2'`, `LARP_KEPT_MIPS_MB='64'`, `LARP_THIN_LARGEST_FIRST='1'`, `LARP_KEEP_SRV_LAYOUT='0'` (default OFF seguro en v3.2) y pre-flight check no destructivo de VRAM.
  - *Beautification y Latencia (knobs A/B independientes — no son fixes probados de estabilidad VRAM):* `LARP_AMBIENT='0.8'`, `LARP_AMBIENT_TEMPORAL='1'`, `LARP_EXP_AMBIENT_CLEAN='1'`, `LARP_AMBIENT_SPECULAR_BOUND='1'`, `LARP_SHARPENING='0.28'`, `LARP_REFLEX='boost'`, `LARP_AGILITY='0'`.

**Parche reproducible (reemplazar bloque `207–215`):**
```powershell
}elseif($hw.Profile -eq 'GTX-TURING'){
    # Estabilidad / sin nucleos RT / opt-in seguro v3.2:
    $envs.LARP_RT_MISS='1'
    $envs.LARP_KEEP_SRV_LAYOUT='0'
    $envs.LARP_SKIP_INTRO='1'
    if($hw.MiB -le 4200){
        $envs.LARP_TEXTURE_DETAIL='2'
        $envs.LARP_KEPT_MIPS_MB='64'
        $envs.LARP_THIN_LARGEST_FIRST='1'
        $envs.LARP_UPSCALER_SCALE='0.58' # A/B fallback: '0.48'
    }
    # Beautification y latencia (evaluar individualmente en A/B):
    $envs.LARP_AMBIENT='0.8'
    $envs.LARP_AMBIENT_ASIDE='1'
    $envs.LARP_AMBIENT_TEMPORAL='1'
    $envs.LARP_EXP_AMBIENT_CLEAN='1'
    $envs.LARP_AMBIENT_SPECULAR_BOUND='1'
    $envs.LARP_SHARPENING='0.28'
    $envs.LARP_REFLEX='boost'
    $envs.LARP_AGILITY='0'
}
```

> **Windows 10 / Windows 11 < 24H2:** Cambiar `$envs.LARP_AGILITY='0'` a `'1'` si el runtime D3D12 del sistema es anterior a Windows 11 24H2. No añadir `LARP_AMBIENT_SPECULAR_ALPHA='0'` (mantiene limpio el humo/vapor/partículas en interiores).

---

### Hallazgo 4 — Pre-Flight Check de VRAM para Procesos Compute/LLM (Ollama)

En las mediciones de diagnóstico, un modelo local cargado en **Ollama** retenía **`~2.3 GB` de VRAM** en segundo plano, dejando `< 1.7 GB` libres sobre los `4,096 MiB` de la GTX 1650 SUPER (hipótesis fuerte de presión VRAM asociada al evento TDR `153`, a correlacionar con residencia DXGI en corridas repetidas). El check debe ser **estrictamente no destructivo**: advertir y detener el lanzamiento si hay `>1200 MiB` ocupados, sin matar procesos del usuario automáticamente.

**Snippet reproducible de pre-flight check (agregar en `Start-Mode` justo después de `$hw = Get-Hardware`, línea `140`):**
```powershell
$ollamaProcs = @(Get-Process -Name 'ollama','ollama_llama_server' -ErrorAction SilentlyContinue)
$vramUsedMiB = 0
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $raw = (& nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits 2>$null | Select-Object -First 1)
    if ($raw -match '^\s*(\d+)\s*$') { $vramUsedMiB = [int]$Matches[1] }
}
if ($hw.MiB -le 4200 -and ($ollamaProcs.Count -gt 0 -or $vramUsedMiB -gt 900)) {
    Write-Warning "VRAM ocupada ($vramUsedMiB MiB / $($hw.MiB) MiB) o proceso Ollama activo. Ejecuta 'ollama ps' y 'ollama stop <modelo>' antes de lanzar."
    if ($vramUsedMiB -gt 1200) {
        throw "[REQUIERE_OPERADOR] Libera VRAM (>1200 MiB ocupados en GPU de 4 GB; riesgo directo de TDR 153)."
    }
}
```

---

## 3. Nota Hardware `[REQUIERE_OPERADOR]` — Resizable BAR (`NvStrapsReBar`)

La GTX 1650 SUPER en plataforma Coffee Lake (i5-8400) reporta `BAR1 = 256 MiB` (Resizable BAR deshabilitado).

- **Aclaración técnica importante:** `BAR1 = 256 MiB` es una **ventana de acceso PCIe**, **NO** una resta sobre los `4,096 MiB` de VRAM utilizable, y no debe señalarse como causa de TDR `153` sin medir transferencias y paginación PCIe reales.
- **Impacto potencial:** En escenarios con transferencias frecuentes host→VRAM, una ventana BAR1 mayor puede reducir segmentación de copias, pero queda totalmente separada del control de presupuesto VRAM (`--card-budget`).
- **Límite de seguridad (`[REQUIERE_OPERADOR]`):** NVIDIA no soporta oficialmente ReBAR en VBIOS Turing (`GTX 16xx` / `RTX 20xx`). Habilitarlo requiere:
  1. Verificar en UEFI/BIOS soporte real de **`Above 4G Decoding`** y desactivar **CSM** (requiere disco de arranque GPT/UEFI puro).
  2. Inyectar un módulo DXE de terceros (**`NvStrapsReBar`**) en la imagen UEFI o cargarlo vía entorno UEFI compatible, revisando estado de **Secure Boot**.
  3. Contar con respaldo completo de BIOS y mecanismo de recuperación (USB BIOS Flashback / programador SPI) antes de modificar firmware.
- **Política R2R:** Ningún script de este repositorio toca UEFI, VBIOS ni registros de PCIe. Esta mejora queda estrictamente como evaluación manual del operador. El perfil flat `--card-budget 3350` + `LARP_KEPT_MIPS_MB=64` + `LARP_TEXTURE_DETAIL=2` es contención de VRAM, no un cierre demostrado del TDR `nvlddmkm` 153 del 2026-12-22: fue un solo evento y no quedó correlacionado con flat o VR.

---

## 4. ADVERTENCIA CRÍTICA — Verificación SHA-256 y Re-Indexado de `tools\Bin.sha256`

En `VIctory-VR-Portable`, `tools\Portable.ps1` **está registrado dentro de `tools\Bin.sha256`** con formato exacto:

```text
<SHA256_64_HEX_MAYUSCULAS> <TAMANO_EN_BYTES> tools\Portable.ps1
```

Tanto `tools\Audit-Portable.ps1` (`Assert-Package -BinaryHashes`) como `tools\Verify-SHA256.ps1` (`Assert-Package -Full`) lanzarán excepción (`Longitud incorrecta: tools\Portable.ps1` o `SHA-256 incorrecto: tools\Portable.ps1`) si editás `tools\Portable.ps1` sin actualizar su entrada en `tools\Bin.sha256`.

### Procedimiento seguro y reversible (ejecutar solo desde la raíz de `VIctory-VR-Portable`)

```powershell
# 1. Respaldo previo (permite rollback inmediato en 1 comando)
Copy-Item '.\tools\Portable.ps1' '.\tools\Portable.ps1.bak' -Force
Copy-Item '.\tools\Bin.sha256'   '.\tools\Bin.sha256.bak'   -Force

# 2. Aplicar los cambios documentados en la Seccion 2 sobre .\tools\Portable.ps1
#    (NO modificar ningun archivo dentro de .\Game ni .\tools\Game.sha256)

# 3. Re-indexar UNICAMENTE la linea de tools\Portable.ps1 en tools\Bin.sha256
$target = (Resolve-Path '.\tools\Portable.ps1').Path
$hash   = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToUpperInvariant()
$bytes  = (Get-Item -LiteralPath $target).Length
$entry  = "$hash $bytes tools\Portable.ps1"

$lines = [IO.File]::ReadAllLines((Resolve-Path '.\tools\Bin.sha256').Path)
$updated = $lines | ForEach-Object {
    if ($_ -match '^[0-9A-Fa-f]{64} [0-9]+ tools\\Portable\.ps1$') { $entry } else { $_ }
}
[IO.File]::WriteAllLines((Resolve-Path '.\tools\Bin.sha256').Path, [string[]]$updated)

# 4. Validar integridad completa de binarios y herramientas
pwsh -NoProfile -File '.\tools\Audit-Portable.ps1'
```

> **Rollback total:** Si querés revertir al paquete original bit-a-bit:
> ```powershell
> Move-Item '.\tools\Portable.ps1.bak' '.\tools\Portable.ps1' -Force
> Move-Item '.\tools\Bin.sha256.bak'   '.\tools\Bin.sha256'   -Force
> pwsh -NoProfile -File '.\tools\Audit-Portable.ps1'
> ```
