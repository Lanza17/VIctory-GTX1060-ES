# PascalVODKA v0.7.5 + AURA — **Vanguard Pascal v2.2** (Ultrawide, Mouselook Fix & Interlaced GI) — GTX 1060 6 GB

Integración optimizada para **NVIDIA GeForce GTX 1060 6 GB** (arquitectura Pascal, sin Mesh Shaders ni Ray Tracing por hardware) que combina:

1. **[PascalVODKA v0.7.5](https://github.com/CheatoOfficial/pascalvodka)** (`VODKA v0.6.3` + 40 fixes de `larp` del 8–12 dic + `meshemu` con *corner vertex draws* y *mesh batching* de 64 draws + `MVFG 3×` con `LARP_FG_TURN_RESET=8` + `FSR 2.4.0` + `with_miss_form=5` para autos y ventanas nocturnas + **VI-Ultrawide `larp-ultrawide`** integrado).
2. **Parches portados de [AURA (`nogueiraaaabb/aura` v1.0.3)](https://github.com/nogueiraaaabb/aura)** (`01-aura-pacing-and-dyn-lod.patch` + `pace.rs`, 100% open-source, auditado limpio):
   - **`pace.rs` (`LARP_PACE_FPS` + `LARP_EVEN_PACING=1`)**: grilla de *frame pacing* exacta donde un cuadro tardío nunca acorta al siguiente (elimina *judder* con MVFG 3×).
   - **`LARP_DYN_LOD` Full-Props (`apply_lod_scale_only`)**: gobernador de distancia de detalle dinámico basado en mediana de 2 s (piso `0.55`) que **solo escala `lod_scale` y `grass_lod` y NUNCA sube `small_cull_threshold`** — así mesas, sillas y muebles interiores **siempre se dibujan al 100%**.
   - **`Fix-NVIDIA-ShaderHeap-ADMIN.cmd`**: sube el *shader heap* del driver NVIDIA de 512 MiB a 1024 MiB (`vodka.exe nvprofile`) para prevenir `0x887A0005`.
3. **Fix definitivo de cámara / mouse (`02-mouselook-no-freeze.patch`)**:
   - Extiende `STALE_US` (`100 ms → 1.5 s`) y `MINIGAME_LOCK_US` (`250 ms → 2.0 s`), hace auto-recuperable el hilo `vodka-raw-mouse` (re-registra `WM_INPUT` en lugar de terminar) y limpia `LOOK_LOCKED_BY_BLOCK` al recapturar el cursor (`F6` / `Alt+Tab`) para que la cámara **nunca deje de responder al mouse**.
4. **🚀 Vanguard Pascal v2.2 (`03-vanguard-adaptive-shadows-temporal-gi.patch`) — Optimizaciones de vanguardia GPU/HLSL:**
   - **GI Temporal Entrelazado por Filas + Deduplicación (`LARP_AMBIENT_TEMPORAL=1`)**: en `ambient.rs`, el cómputo pesado de *N-body GI gather* (`160×90` puntos × `2,304` celdas = `33.2M` iteraciones) se ejecuta entrelazado en filas pares/impares (`20×6` en vez de `20×12` grupos por frame → **−50% de carga de cómputo en cada frame**, sin dientes de sierra en el frametime y continuidad bilateral `2×2`), deduplica `place + gather` entre `Role::Miss` y `Role::Resolve` en el mismo frame/depth y pasa `Role::Radiance` a mitad de tasa una vez inicializado (`KEPT=true`).
   - **Micro-optimización SFU para NVIDIA Pascal (`ambient.rs`)**: reemplaza `d / sqrt(...)` y multiplicaciones redundantes por `wdir = d * (w * rsqrt(...))` dentro del bucle interno de 2,304 iteraciones (~200M menos ops ALU/SFU por `gather`) y `sincos` + `rsqrt` + `inv_r2` precargado en el bucle SSAO de 12 taps por píxel.
   - **Gobernador Dinámico Adaptativo de Cascadas de Sombra Solar (`LARP_SKIP_SHADOW_MESH=auto`)**: ajusta automáticamente las cascadas solares `keep: 2 ↔ 1 ↔ 0` con histéresis de 2 segundos según FPS en vivo en el mundo 3D (`draws >= 200`), ahorrando hasta **3,699 draws de sombras por frame** bajo carga pesada y restaurando sombras cercanas automáticamente cuando sube el FPS, sin tocar nunca luces interiores ni objetos/mesas.
   - **Filtro de viewports secundarios (`LARP_EXP_AMBIENT_CLEAN=1`)**: evita más de **2,048** cómputos GI inútiles en viewports secundarios diminutos (`72×30`).
   - **Soporte nativo `2560×1080` (21:9 Ultrawide)** vía `ultrawide\uw-options.ini` + **NVIDIA Reflex Boost (`LARP_REFLEX=boost`)** + **Post-FX limpios** + **`LARP_PROMPTS=auto`** + densidad equilibrada (`0.75`).

---

## Rendimiento real verificado en GTX 1060 6 GB + Core i5-8400

| Escena / Perfil en vivo | FPS Base | FPS en pantalla (MVFG 3×) | Frametime / Hitches | RAM / VRAM |
| :--- | :---: | :---: | :---: | :---: |
| **🚀 v2.2 `2560×1080` Ultrawide (Test #46, 300 s)** | **21.3 avg · 13.1 min · 35.8 pico** | **64 – 107 FPS** | `27.9 – 56.7 ms` · **−49% hitches** · hasta **3,699 shadow draws ahorrados/frame** | `7.7 – 8.1 GB` RAM · `0` crashes · `0` TDR |
| **Robo al banco (`2,088 draws`)** | **24 – 28 FPS** | **72 FPS** | `36.5 – 41.1 ms` | `7.6 GB` RAM / `4.7 GB` VRAM |
| **Prisión sala común (`5,864 draws`, +18 NPCs)** | **18 FPS** | **~54 FPS** | `56.9 ms` | `7.7 GB` RAM / `4.8 GB` VRAM |
| **Celda de Lucía (`3,896 draws`, 1% low = 16 FPS)** | **16 – 23 FPS** | **49 – 60 FPS** | `43.6 – 61.7 ms` | `7.7 GB` RAM / `4.8 GB` VRAM |

> **Nota de ingeniería A/B (i5-8400 6C/6T + GTX 1060 6 GB):** En pruebas controladas A/B (Test #45 vs Test #46), activar `LARP_SUBMIT_AHEAD=1` o bajar `--card-budget` por debajo del presupuesto real DXGI (`5.1 GB`) en 2560×1080 produjo contención en CPUs de 6 hilos y compactación `level=2` innecesaria; dejarlos en su valor óptimo nativo redujo los hitches `>70 ms` en **−49.1%** (`275 → 140`), los stalls VRAM `no_room` en **−77.0%** (`1,853 → 427`) y subió el piso mínimo 3D en **+28.4%** (`10.2 → 13.1 FPS`).

---

## Instalación rápida (sin archivos del juego ni cachés incluidos)

1. Descargá el paquete base de **[PascalVODKA Releases](https://github.com/CheatoOfficial/pascalvodka/releases)** (`vodka-win64.zip`).
2. Descargá los 4 archivos de **AMD FidelityFX SDK 2.4.0 (`fsr\`)** o ejecutá `scripts\get-runtimes.ps1`.
3. Renombrá `meshemu\skip.txt` a `meshemu\skip.txt.off` para que no se omita ningún *mesh shader*.
4. *(Recomendado — `v0.7.5 Vanguard Pascal v2.2`)*:
   - Cloná `https://github.com/CheatoOfficial/pascalvodka` (commit `b1b0016` o posterior).
   - Copiá `patches\pace.rs` a `crates\larp-gpu\src\pace.rs` y aplicá en orden:
     - `git apply patches\01-aura-pacing-and-dyn-lod.patch`
     - `git apply patches\02-mouselook-no-freeze.patch`
     - `git apply patches\03-vanguard-adaptive-shadows-temporal-gi.patch`
   - Compilá con `cargo build --locked --release -p larp` (con `DXC` apuntando a `dxc.exe` para compilar los 5 `*.compute.miss.dxil`).
   - Copiá `target\release\vodka.exe` y `target\shader-replace\*` a tu carpeta de PascalVODKA.
5. Copiá los `.cmd`, `ambient-live.txt` y la carpeta `ultrawide\` de esta carpeta (`pascalvodka-aura\`) a tu carpeta de PascalVODKA.
6. Ejecutá **una vez** `Fix-NVIDIA-ShaderHeap-ADMIN.cmd` como Administrador.
7. Elegí tu perfil:
   - **`Jugar-PascalVODKA-2560x1080-Ultrawide.cmd`**: monitor **2560×1080 (21:9)** borderless, FSR 2.4.0 (`0.45`), MVFG 3×, Vanguard v2.2 (GI entrelazado + sombras adaptativas `auto`), Reflex Boost, Full Props.
   - **`Jugar-PascalVODKA-2560x1080-MaxFPS.cmd`**: monitor **2560×1080 (21:9)** máximo rendimiento (FSR `0.38`, `TEXTURE_DETAIL=2`, sombras mesh `all`, GI entrelazado).
   - **`Jugar-PascalVODKA-GTX1060-1Clic.cmd`**: monitor **16:9** (`1280×720`, FSR `0.67`, MVFG 3×, Vanguard v2.2, Reflex Boost, Full Props); leaves native presents uncapped for maximum FPS.
   - **`Jugar-PascalVODKA-GTX1060-Paced60.cmd`**: grilla exacta **`20×3 = 60 FPS`** (`LARP_PACE_FPS=20` + `LARP_EVEN_PACING=1` + Vanguard v2.2).

> **Nota Windows 10 / Windows 11 < 24H2:** cambiá `LARP_AGILITY=0` a `LARP_AGILITY=1` en el `.cmd` para usar el Agility SDK `1.620.2` incluido.

## Controles en vivo

- **`F9`**: HUD de rendimiento (FPS base / MVFG, GPU ms, VRAM, RAM).
- **`F10`**: Menú en vivo de gráficos y controles.
- **`F6`**: Bloquear / liberar mouse · **`F7`**: 1ra / 3ra persona · **`Alt+Enter`**: Pantalla completa.

## Créditos

- `CheatoOfficial/pascalvodka` · `skuza-oss/vodka` · `larpcity/larp` · `cicicitroen/pascal-gtx10` · `nogueiraaaabb/aura` · `outcome/VI-Ultrawide` · `bymsec/victory-rx580`
