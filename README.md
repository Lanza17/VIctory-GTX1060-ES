<div align="center">

# 🥔🚀 VIctory-GTX1060-ES — **Modo ULTRA POTATO + v2.9 Vanguard Pascal Anti-Popping & Ultra Fast-Load (PascalVODKA v0.8.1 + AURA)**
### Resucitando una **GTX 1060 6 GB de 2016 (10 años de antigüedad)**, GTX 1660 / RTX 2060 y **16–20 GB de RAM**

[![Licencia: GPL-3.0](https://img.shields.io/badge/Licencia-GPL--3.0--or--later-blue.svg)](LICENSE)
[![v2.9: PascalVODKA 0.8.1 + Vanguard](https://img.shields.io/badge/v2.9-Anti--Popping%20%2B%20Fast--Load%20NVMe%20%F0%9F%94%A5-brightgreen.svg)](pascalvodka-aura/README.md)
[![Modo: ULTRA POTATO](https://img.shields.io/badge/Legacy-VIctory%20Ola%2015d%20Smooth%20Gold%20%F0%9F%A5%94-yellow.svg)](#-inicio-rápido-en-3-pasos)
[![Rust](https://img.shields.io/badge/Rust-AVX2%20Nativo-orange.svg)](#-inicio-rápido-en-3-pasos)
[![GTX 1060 6GB](https://img.shields.io/badge/Verificado-GTX%201060%206GB%20%7C%202560x1080%20%7C%20Anti--Popping%20v2.9-brightgreen.svg)](#benchmarks-reales-verificados)

> **🔥 NOVEDAD 13 DE DICIEMBRE 2026 — `v2.9 Vanguard Pascal Anti-Popping Alta Velocidad + Calidad 21:9 + Carga ~1m NVMe (PascalVODKA v0.8.1 + 6 Parches)` ([ver carpeta `pascalvodka-aura/`](pascalvodka-aura/README.md)):**
> Nuevo parche **`06-vanguard-anti-popin-streaming.patch`** + **`04-vanguard-hdd-nvme-streaming.patch`** actualizados sobre **PascalVODKA v0.8.1** (`38f857f`), verificados en vivo sobre GTX 1060 6 GB + Core i5-8400 + SSD NVMe PCIe (`1920×810 → 2560×1080` 21:9):
> - **🏎️ Overhaul Anti-Popping al Conducir Rápido (`v2.9`)**:
>   - **`LARP_KEEP_WORLD_BUDGETS=1` (`pager.rs`)**: mantiene las categorías `1..9` de mundo/geometría/rutas/edificios/autos/colisiones al **100% nativo de Xbox Series S (`417 MB` en RAM)** mientras protege la VRAM de 6 GB escalando solo la categoría `0` (Texturas: `1,029 → 453.7 MB`).
>   - **Dual-Tier 6-Core Decompression + Staging `4×` (`dstorage.rs`)**: `LARP_DSTORAGE_STAGING_MB=128` (`32 → 128 MiB`) + `LARP_DSTORAGE_WORKERS=6` (**3 `NORMAL` + 3 `BELOW_NORMAL` burst** para `2×` descompresión sin robar CPU al render en 6C/6T).
>   - **Caché ZLIB Persistente en NVMe + 1 GB RAM (`store.rs` + `inflate_cache.rs`)**: `LARP_DSTORAGE_CACHE_ZLIB=1` + `LARP_INFLATE_CACHE_MB=1024` (`96,427` chunks / `7.9 GB` en NVMe con `bad_records=0`, `0%` descompresión CPU al revisitar zonas).
>   - **Upstream `larpcity/larp` #3700 + #6555**: rechazo `300×` más rápido en heaps D3D12MA llenos + lecturas AVX2 `MOVNTDQA` de mips en upload write-combined, junto a `LARP_ARENA_KEEP=512`, `maxTexUpgradesPerFrame=32`, `LARP_IN_WORLD_PIPELINE_WORKERS=3` y LOD `1.00` fijo.
>   - **Verificado en vivo en mundo abierto exterior (`~5,650 draws/frame` en movimiento)**: picos máximos de frame **`504.2 ms → 99.6 ms` (`5×`)**, jitter cuadro a cuadro **`437.1 ms → 4.3–6.2 ms` (`70×`)**, **`0` crashes, `0` TDRs, `0` PSOs dropeados**.
> - **⚡ Incluye `v2.7–v2.8`**: carga **3m 38s → ~1m** en NVMe (`05-vanguard-fast-load-and-stability.patch`), calidad 21:9 nítida (`1920×810 → 2560×1080`, `FSR 0.62`, `TEXTURE_DETAIL=1`, `SKIP_SHADOW_MESH=keep=1`), noche clara (`night=0.28`), colores naturales, anti-ghosting `MVFG 2×` (`TURN_RESET=3°`) + perfil TAAU Nativo, fix de mouse (`02-mouselook`) y `pace.rs` (`01-aura`).
>
> **Una GPU de hace 10 años —sin Mesh Shaders, sin Ray Tracing, sin DLSS y con apenas 6 GB de VRAM— contra el juego más exigente de la generación.**
> Este repositorio conserva la rama completa de **VIctory-GTX1060-ES (Ola 15d Smooth Gold)** en la raíz y suma la nueva edición **`pascalvodka-aura/`** lista para 1-clic.

> 🇬🇧 **English TL;DR — v2.7 Vanguard Pascal Ultra Fast-Load (PascalVODKA v0.8.1 + −66% Faster Load: 3m 38s → 1m 14s on NVMe + Night/Color/Anti-Ghosting Overhaul) for 2016 Pascal GPUs:** Open-source **GPL-3.0** project for **NVIDIA GTX 1060 6 GB** (no HW Mesh Shaders, no RT, no DLSS) and **16–20 GB RAM** PCs. Rebased on **[PascalVODKA v0.8.1](https://github.com/CheatoOfficial/pascalvodka)** (`38f857f`) with 5 cleanly-applying patches (`01-aura`, `02-mouselook`, `03-vanguard`, `04-vanguard-hdd-nvme-streaming`, and **`05-vanguard-fast-load-and-stability`**). Live-verified on GTX 1060 6 GB + Core i5-8400 + PCIe NVMe SSD (`2560×1080` lossless captures): **cuts total Launch-to-Complete-3D-World time from `218.0 s` (`3m 38s`) → `74.3 s` (`1m 14s`, `−66%` / `2.93×` faster)** with **Main Menu in `18.9 s` (`4.3×`)**, **Render Phases → 3D World in `11.3 s` (`4.2×`)**, **`0` missing world geometry (`0` dropped draws)**, `18.4–22.6 ms` GPU, `1.9 ms` median frame-to-frame delta, `0` crashes, and `0` TDRs. Bring your own Xbox Series dump.

</div>

---

## ðŸŽ¬ Demo Real en Vivo (GTX 1060 6 GB Â· Modo ULTRA POTATO)

<div align="center">

[Gameplay en vivo GTX 1060 6 GB Modo Ultra Potato](https://github.com/Lanza17/VIctory-GTX1060-ES/blob/ea2f0d28f34c180757585eae44e8d145cd302bcc/docs/demo-gtx1060-ultrapotato.gif)

*Clip real sin cortes ni ediciÃ³n (`00:47â€“01:05`), recortado de grabaciÃ³n en vivo en una **GTX 1060 6 GB (2016) + Core i5-8400** caminando e interactuando en la prisiÃ³n (**6â€“10 FPS reales**, **~2,550 draw calls/frame**, **0 crashes**).*

</div>

---

## ðŸ“¸ Capturas Reales en Vivo (GTX 1060 6 GB + Core i5-8400)

Todas las capturas fueron tomadas **en tiempo real** en una **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106)** + **Intel Core i5-8400 (6C/6T)** con el HUD de telemetrÃ­a nativo activado (sin trucos, sin ediciÃ³n, sin fakes):

| Gameplay en celda â€” **8.4 FPS Â· GPU 99.4 ms Â· VRAM 4.3/5.0 GiB** | Celda interactiva limpia â€” **5.9 FPS Â· 0 manchas Â· KBM nativo** |
| :---: | :---: |
| [Gameplay GTX 1060 8.4 FPS](https://github.com/Lanza17/VIctory-GTX1060-ES/blob/ea2f0d28f34c180757585eae44e8d145cd302bcc/docs/screenshots/01-prision-8fps-gtx1060.jpg) | [Celda limpia GTX 1060](https://github.com/Lanza17/VIctory-GTX1060-ES/blob/ea2f0d28f34c180757585eae44e8d145cd302bcc/docs/screenshots/02-prision-celda-limpia.jpg) |

| Avance al pasillo de la prisiÃ³n â€” **6.0 FPS Â· GPU 109.1 ms Â· 0 crashes** |
| :---: |
| [Pasillo prisiÃ³n guardia GTX 1060](https://github.com/Lanza17/VIctory-GTX1060-ES/blob/ea2f0d28f34c180757585eae44e8d145cd302bcc/docs/screenshots/03-pasillo-prision-guardia.jpg) |

---

## ðŸ“Š Benchmarks Reales Verificados

Medidos en hardware real (**GTX 1060 6 GB GDDR5, Driver 560.94 + Intel Core i5-8400 + NVMe SSD + Windows 11**, perfil Series S `1280Ã—720`):

| MÃ©trica | `GabeGTA6` Stock | **VIctory Olas 1â€“5 (Nativo)** | **VIctory Ola 15d Smooth Gold (FG 3Ã—)** | **ðŸ”¥ v2.0 PascalVODKA v0.7.5 + AURA (MVFG 3Ã—)** |
| :--- | :---: | :---: | :---: | :---: |
| **FPS en pantalla (mundo 3D)** | 1.8 â€“ 2.2 FPS | 6.0 â€“ 8.4 FPS | 23.6 â€“ 24.5 FPS | **~60 FPS** *(MVFG 3Ã—, `dlssfg_ms = 0.6 ms`)* |
| **FPS base reales (sin FG)** | 1.8 â€“ 2.2 FPS | 6.0 â€“ 8.4 FPS | 6.5 â€“ 7.1 FPS | **21.7 â€“ 28.0 FPS** *(22.9 FPS @ 3,651 draws)* |
| **Frametime base (ms/frame)** | 450 â€“ 550 ms | 119 â€“ 166 ms | 141 â€“ 157 ms | **36.3 â€“ 46.0 ms** *(CPU prep: `6.5â€“8.8 ms`)* |
| **Draw calls / frame (3D)** | 5,500 â€“ 8,057 | 1,406 â€“ 3,010 | ~2,400 â€“ 3,031 | **1,410 â€“ 3,651 draws** *(0 corner drops)* |
| **Uso de RAM (`WorkingSet`)** | 19.3 â€“ 28.0 GiB | 17.3 â€“ 18.4 GiB | ~12 â€“ 18 GiB | **7.4 â€“ 7.8 GB** *(Private `13.8 GB`)* |
| **IluminaciÃ³n nocturna / interior** | Caras negras | Limpia | Piso anti-negro | **`with_miss_form=5` + `ambient-live` (0 fallos)** |
| **Estabilidad (sesiones 420â€“453 s)** | TDR / OOM | 0 crashes | 0 crashes / 0 TDR | **0 crashes / 0 TDR (`nvlddmkm = 0`)** |

> **Honestidad tÃ©cnica total:** Incluso en `v2.0 PascalVODKA + AURA`, la **GTX 1060 6 GB (2016)** corre en **~22â€“28 FPS base reales** (subidos a **60 FPS fluidos con MVFG 3Ã—** a `1280Ã—720` con FSR 0.67 y `LARP_DYN_LOD`). La primera carga desde HDD SATA sigue tardando unos minutos y el cachÃ© de shaders se compila una sola vez; despuÃ©s arranca estable con **0 crashes**, **7.6 GB de RAM** y controles nativos de teclado+mouse PC. En **GTX 1660 / RTX 2060 / 3060** el mismo stack escala todavÃ­a mÃ¡s alto.

---

## âš™ï¸ Requisitos del Sistema

### MÃ­nimo probado (Perfil **Ultra Potato** â€” incluido)
- **GPU:** NVIDIA **GTX 1060 6 GB** (Pascal GP106) o superior (**GTX 1660 / 1660 Ti / RTX 2060 / 3050 / 3060**).
  - *Nota:* En GTX 1060 (sin Mesh Shaders ni `SV_Barycentrics` por hardware), los mesh shaders se emulan por compute + baricÃ©ntricas emuladas automÃ¡ticamente.
- **CPU:** Procesador x86-64 con **AVX2** (probado en **Intel Core i5-8400** 6C/6T).
- **RAM:** **16 GB DDR4** *(obligatorio configurar archivo de paginaciÃ³n / Pagefile de **24â€“32 GB** en un SSD NVMe/SATA)* o **20â€“32 GB** recomendados.
- **Sistema Operativo:** Windows 11 22H2+ (nativo) o Windows 10 22H2 *(requiere copiar `D3D12Core.dll` del DirectX 12 Agility SDK en `target\release\D3D12\`)*.
- **Copia propia del juego:** Tu propio dump legal de Xbox Series (`game_scarlett_master.exe` y sus `.rpf`). **Este repositorio NO incluye ningÃºn archivo del juego.**

---

## âš¡ Inicio RÃ¡pido en 3 Pasos

### 1. Clonar y compilar en AVX2 nativo
NecesitÃ¡s [Rust](https://rustup.rs/) (toolchain MSVC x64) y las Build Tools de Visual Studio C++.

```powershell
git clone https://github.com/Lanza17/VIctory-GTX1060-ES.git
cd VIctory-GTX1060-ES
powershell -ExecutionPolicy Bypass -File .\scripts\Compilar-AVX2.ps1
```
*(El script detecta automÃ¡ticamente tu CPU con `-C target-cpu=native` para activar AVX2/FMA/BMI2 y usa `sccache` si lo tenÃ©s instalado.)*

### 2. *(Solo si tenÃ©s 16 GB de RAM)* ConfigurÃ¡ el Pagefile en tu SSD
En PCs con **16 GB de RAM**, Windows necesita archivo de paginaciÃ³n en SSD para que el commit del juego (~25â€“27 GB) nunca tire error `OOM`:
- `Panel de Control â†’ Sistema â†’ ConfiguraciÃ³n avanzada â†’ Rendimiento â†’ Memoria virtual â†’ TamaÃ±o personalizado en tu SSD: Inicial 24576 MB / MÃ¡ximo 32768 MB`.
- CerrÃ¡ Chrome/Brave/Discord antes de abrir el juego para liberar 1.5â€“2 GB extra de RAM fÃ­sica.

### 3. Doble clic para jugar (con Teclado + Mouse estilo GTA V)
- **MÃ¡ximo rendimiento (GTX 1060 6 GB / 16 GB RAM):** doble clic en **`Jugar-GTX1060-UltraPotato.cmd`**
  - Te pedirÃ¡ una sola vez la ruta de tu `game_scarlett_master.exe` (podÃ©s arrastrar la carpeta y apretar Enter) y la guarda en `.game-path.txt` (ignorado por git).
  - Incluye modo **Sin Sombras quirÃºrgico**, escala `0.4` con nitidez CAS (`0.25`), `VICTORY_AMBIENT=constant:0.15` para interiores claros, teclado y mouse estilo PC (`F2` o `` ` `` traba la cÃ¡mara, `F3` oculta/muestra el HUD).
- **MÃ¡s nitidez con sombras (GTX 1660 / RTX 2060 / 6â€“8 GB):** doble clic en **`Jugar-GTX1060-Equilibrado.cmd`** (escala `0.55`, sombras 1024px, texturas 1024px).

#### Opciones Ãºtiles desde PowerShell
```powershell
# Perfil especial 16 GB RAM (reduce aÃºn mÃ¡s presiÃ³n de commit)
.\Jugar-GTX1060-UltraPotato.ps1 -Ram16GB

# Ultra Potato pero manteniendo sombras activas (1024px)
.\Jugar-GTX1060-UltraPotato.ps1 -ConSombras

# Precompilar todos los shaders de tu copia antes de jugar (recomendado la primera vez)
.\Jugar-GTX1060-UltraPotato.ps1 -PrecompilarShaders
```

---

## ðŸ› ï¸ QuÃ© trae adentro este build (IngenierÃ­a de Olas 1 a 8)

El detalle tÃ©cnico completo archivo por archivo estÃ¡ en [docs/OPTIMIZACIONES.md](docs/OPTIMIZACIONES.md). Resumen de las 8 olas integradas:

1. **Ola 1 â€” Supervivencia en 6 GB VRAM (`VIctory-LITE v4` + Pascal):**
   - Fix de rotaciÃ³n BC7 (`bcpack.rs`), cap inteligente de texturas (`512px` albedo / `256px` auxiliares), bloques de pool de `16 MiB` para evitar fragmentaciÃ³n de VRAM, barrido de render targets muertos (`VICTORY_TARGET_SWEEP=1`), skip de `CopyForBVHUpdate` sin BVH builder y nitidez CAS en compositor (`compose.rs`).
2. **Ola 2 â€” Fin de los congelamientos de 6 segundos (`VIctory-Hydra` + `NVIDIA-Lite` + `RTX3060`):**
   - CachÃ© DXIL acotada (`16 MiB`), pool de preludes reutilizables (`prelude_pool.rs`), sincronizaciÃ³n fina de descriptores (`VICTORY_SYNC_FINE=1`), `VICTORY_LAND_SKIP=1`, `VICTORY_KEEP_LIST_VIEWS=1` y limpieza de buffers indirectos gigantes. BajÃ³ el peor freeze de `MakeResident` de **`6,028 ms â†’ 121 ms`**.
3. **Ola 3 â€” CompilaciÃ³n AVX2 nativa + streaming 64Ã— mÃ¡s rÃ¡pido (`Victory-4080Super` + `RTX3060`):**
   - `-C target-cpu=native` (AVX2 + FMA + BMI2), `VICTORY_SKIP_IDLE_SYNCS=2`, prioridad de texturas parcialmente visibles y despertar inmediato de cola (`TextureQueue::wake()`), mÃ¡s punto dulce `VICTORY_CARD_BUFFERS_MIN_KB=256`.
4. **Ola 4 â€” Control de RAM/Commit para 16 GB (`ScarlettPort @ 745d6f3`):**
   - Detector `commit_tight()` (>85% commit de Windows): recorta el pool de host-lists inactivas de `512 â†’ 32` (~350 MB menos de commit), olvida al instante texturas colocadas cuya memoria se liberÃ³ (`PLACED_TEXTURES` + `XMemFreeDefault` 32-bit) y `VICTORY_FREED_COPIES=drop`. Peor `MakeResident` bajado a **`61.7 ms`**.
5. **Ola 5 â€” Desbloqueo de CPU 6 nÃºcleos + Recorte quirÃºrgico de GPU (`VIctory-Neo` + `Hydra` + RAGE 9):**
   - `K32QueryWorkingSetEx` de 1 sola pÃ¡gina en `watch.rs` (**6Ã— menos tiempo de CPU** en write-faults vs `VirtualQuery`), **32 colas por hilo** para objetos retirados en `host.rs`, espera sin bloqueo global para descriptor slots (`VICTORY_DYNAMIC_WAIT=1`), movimiento de ventanas de geometrÃ­a desde PCIe hacia la VRAM libre (`VICTORY_CARD_WINDOWS_MB=1024`) y skips quirÃºrgicos seguros (casters de sombras, volumÃ©tricos 3D, SSR, bloom y `CS_ProjDecalReduceClassification` de 149 barreras) sin romper nunca `CS_GenerateShadowMasks`, `ScreenProbes` ni `Alpha`.
6. **Ola 6 â€” Barreras D3D12 acotadas, Zero-Alloc Draw & `-97%` esperas `MakeResident` (`Hydra @ a7bfab0` + `victory-tapin @ 1dbb8f8` + `VIctory-NVIDIA`):**
   - **`VICTORY_WAIT_RESIDENT=textures`** (`host.rs`): deja las esperas sÃ­ncronas `MakeResident` solo en bloques de texturas (protecciÃ³n anti-TDR intacta) y las saca de buffers temporales/upload/UAV (**~97% menos esperas de CPU** en los hilos de traducciÃ³n).
   - **Barreras Enhanced + `PipelineSync` acotado + deduplicaciÃ³n UAV** (`list.rs`, `list/thin.rs`, `host/rec.rs`): parsea `D3D12_BARRIER_GROUP` y `D3D12XBOX_SYNC_FLAGS` para eliminar stalls globales innecesarios, deduplica barreras UAV consecutivas y recicla command lists del pool de forma perezosa (sin pares redundantes `Close`+`Reset`).
   - **Fast-paths zero-alloc por draw** (`draw.rs`): `AddressHash` en `root_srv_slots`/`root_uav_slots` sin `Arc::clone` en aciertos, `Few<u32, 16>` en stack en lugar de `Vec` en `tables()`, `ReadyReader` compacto de 24 B en cachÃ© L1 y cachÃ© TLS `'static` en `host_signature()` (cero locks ni COM `AddRef/Release` por `ExecuteIndirect`).
   - **DirectStorage con prioridad baja (`VICTORY_DS_PRIORITY=-1`, `VICTORY_DS_WORKERS=4`)**, reducciÃ³n paralela 64-hilos en `ambient.rs` (`constant:0.28` para pasillos claros) y **`VICTORY_SKIP_RT_TRACE=1`** para saltar ray-binning BVH inÃºtil en Pascal sin tocar `ScreenProbes_TemporalResolve`.
7. **Ola 7 â€” ProtecciÃ³n 6 GB VRAM y Estabilidad Visual (`Marvisak` + `VIctory-LITE`):**
   - `VICTORY_RESIDENCY_PRIORITY=1` (fija RTs/depth/UAVs con prioridad `HIGH`), guarda dura sobre presupuesto VRAM, `VICTORY_EVICT_FLOOR=8`, reintento OOM exponencial (`VICTORY_TEXTURE_OOM_RETRY=1`), 3 fixes de decodificaciÃ³n BC7/rANS (`VICTORY_BCPACK_FIXES=1`) y `VICTORY_XMEM_USED=title`.
8. **Ola 8 â€” Cero Freezes NVIDIA, Best-Fit VRAM, WDDM Shared Guard y Per-Pipeline Wakeup (`foxhound` + `VIctory-LITE v5.2` + `VIctory-Neo` + `VIctory-SandBar`):**
   - **Per-pipeline `Completion` condvar** (`pipeline/make.rs`, `foxhound`): elimina el *thundering herd* en CPUs de 6 nÃºcleos.
   - **Sin freezes de 1â€“38 s en NVIDIA** (`host.rs`, `VIctory-Neo`): `VICTORY_D3D12_BACKGROUND=0` por defecto en NVIDIA (`NvMemMapStoragex.dll`), mÃ¡s barreras UAV en ambos gemelos depth-stencil (`twin_resource` + `twin_plane_resource`) corrigiendo parches oscuros en paredes.
   - **Guardia WDDM Shared (80%/88%) + `emergency_reclaim()` + Prelude no pegajoso** (`residency.rs`, `host.rs`, `prelude_pool.rs`, `VIctory-LITE v5.2`) y asignador **best-fit VRAM** (`VICTORY_POOL_TIGHTEST=1`, `VIctory-SandBar`).
   - **1,082 hashes RT/BVH verificados** (+48 de `VIctory-LITE v5`), `VICTORY_ENHANCED_BARRIERS=0` unificado para evitar crashes `CrossQueueBarrier` en Pascal y nuevo **Launcher Pro Interactivo** (`Launcher-VIctory-GTX1060.cmd`).

---

## ðŸ¤ CrÃ©ditos y Comunidad Open-Source

Este repositorio se apoya en el trabajo extraordinario de toda la comunidad de ingenierÃ­a inversa de VIctory (se mantiene el historial de git y las atribuciones originales):

- **[Marvisak/VIctory](https://github.com/Marvisak/VIctory)** â€” Proyecto base (loader, HLE, D3D12 y traductor de shaders).
- **[GabrieelDuart/GabeGTA6](https://github.com/GabrieelDuart/GabeGTA6)** â€” Base GTX 1060 Pascal con emulaciÃ³n de baricÃ©ntricas, mesh-as-compute y reuso de buffers de vistas.
- **[vix0e0e/VIctory-LITE](https://github.com/vix0e0e/VIctory-LITE)** â€” Optimizaciones de 4â€“6 GB VRAM, fix BC7, CAS sharpen y gestiÃ³n de pools.
- **[ToLIManl/VIctory-Hydra](https://github.com/ToLIManl/VIctory-Hydra)** â€” Parches de motor RAGE 9 (`engine.rs`), `prelude_pool` y `VICTORY_DYNAMIC_WAIT`.
- **[ZigZagBoi1/ScarlettPort](https://github.com/ZigZagBoi1/ScarlettPort)** â€” Control de `commit_tight`, olvido de `PLACED_TEXTURES` y `FREED_COPIES=drop`.
- **[KyleS98/VIctory-Neo](https://github.com/KyleS98/VIctory-Neo)** â€” Write-faults de 1 pÃ¡gina (`K32QueryWorkingSetEx`), 32 colas de retiro y anÃ¡lisis de `CS_ProjDecalReduceClassification`.
- **[Dipuuu111/VIctory-NVIDIA-Lite](https://github.com/Dipuuu111/VIctory-NVIDIA-Lite)**, **[HypeLobbiesHD/VIctory-RTX3060](https://github.com/HypeLobbiesHD/VIctory-RTX3060)**, **[jzvgrow-dot/Victory-4080Super](https://github.com/jzvgrow-dot/Victory-4080Super)**, **[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)** y **[Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD)**.

---

## âš–ï¸ Aviso Legal y Licencia

- Distribuido bajo licencia **[GNU General Public License v3.0 o posterior (GPL-3.0-or-later)](LICENSE)**.
- Este proyecto **no contiene, distribuye ni enlaza** archivos con derechos de autor de Rockstar Games, Take-Two Interactive ni Microsoft.
- Para usarlo debÃ©s aportar tu propia copia legÃ­tima. Todo el cÃ³digo aquÃ­ es una capa experimental de compatibilidad con fines educativos y de preservaciÃ³n/investigaciÃ³n tÃ©cnica.
