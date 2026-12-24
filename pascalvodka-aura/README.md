# PascalVODKA v0.8.1 para GTX 1060 de 6 GB

[**Vanguard 3.1 (activo)**](VANGUARD-3.md) integra la serie completa de **10 parches** (`01`..`06`, `experimentales/07`..`09` y **`10-vanguard-v31-rdna-emissive.patch`**): pool sharded FIFO de texturas (`LARP_TEXEVENT_THREADS=2`), retención de arenas upload de 60 s (`LARP_STAGING_IDLE_MS=60000`), `LARP_WAIT_SPIN_US` opt-in, pantalla de teléfono legible de día (`by_hash/code.rs`), fix de humo/partículas en interiores (`aura fc74200`), anti-freeze `larp #6659` (`yield_now`), agua volumétrica `+30.5%` y el perfil GPU de 20 claves para pantano y ciudad ([`settings-pantano-ciudad-gtx1060.ini.txt`](settings-pantano-ciudad-gtx1060.ini.txt)). Verificado en vivo en GTX 1060 6 GB (`27.5–28.2 FPS` base / `~56 FPS` MVFG 2x en interior, `20.5 FPS` base @ `3,600 draws`, `4,848 / 5,050 MB` VRAM, `0` crashes, `0` TDRs).

## Arquitectura Dual-Silicon (Pascal 6 GB vs Turing 4 GB)

La serie Vanguard v3.5 soporta de forma explícita dos arquitecturas NVIDIA con restricciones opuestas — **Pascal 6 GB** (sin Mesh Shaders por hardware, más VRAM) y **Turing 4 GB** (Mesh Shaders y FP16 2× por hardware, presupuesto estricto de `4,096 MiB` GDDR6). El silicio TU116 tiene VRS Tier 2; el host PascalVODKA 0.8.1 no emite `RSSetShadingRate` (`list.rs`, slot de shading rate en `ignored_state`).

| Parámetro / Capacidad | Pascal 6 GB (`GTX 1060`, GP106) | Turing 4 GB (`GTX 1650 SUPER`, TU116) |
| :--- | :--- | :--- |
| **Mesh Shaders DX12** | Emulados vía proxy `d3d12.dll` (`meshemu`) | **Nativos por hardware** (**NO** usar `meshemu` `d3d12.dll`) |
| **Capacidades Hardware** | FP16 1/64× · sin VRS · sin RT | **FP16 2× · `SV_Barycentrics` · VRS Tier 2 en silicio, no emitido por el host 0.8.1** · sin RT |
| **VRAM y Presupuesto** | `6,144 MiB` · `--card-budget 5050` · `KEPT_MIPS_MB=96` | `4,096 MiB` · **`--card-budget 3350` en el .cmd flat** · el VR del portable hoy no pasa budget · **`KEPT_MIPS_MB=64`** · `LARP_KEEP_SRV_LAYOUT` default off |
| **Escalado y FG** | `FSR 0.48` + `MVFG 2x` (o `TAAU 0.50` nativo) | **`FSR 0.58` + `RCAS 0.28` + `MVFG 2x`** (`TURN_RESET=3`) en el .cmd flat |
| **Sombras y Beautification** | `SKIP_SHADOW_MESH=all` + ambient limpio (`aura fc74200`) | **Sombras solares preservadas (`medium`)** + ambient temporal limpio (`vrs_enabled=on` en `settings.ini` sin ahorro medido en host 0.8.1) |
| **Guard VRAM Pre-Flight** | Opcional (`~1 GB` margen) | **No destructivo**: alerta automática si Ollama u otro proceso retiene VRAM antes de lanzar |
| **Launcher Flat** | [`Jugar-PascalVODKA-2560x1080-Ultrawide.cmd`](Jugar-PascalVODKA-2560x1080-Ultrawide.cmd) | [`Jugar-GTX1650S-4GB-Turing.cmd`](Jugar-GTX1650S-4GB-Turing.cmd) |
| **Perfil `settings.ini`** | [`settings-pantano-ciudad-gtx1060.ini.txt`](settings-pantano-ciudad-gtx1060.ini.txt) | [`settings-turing-4gb.ini.txt`](settings-turing-4gb.ini.txt) |
| **Guía VR / Portable** | Motor `pascal` (`larp-vr-pascal.exe`) | [`docs/TURING-4GB-VR-FIXES.md`](../docs/TURING-4GB-VR-FIXES.md) (VR hoy sin `--card-budget`; no editar el portable sin reindexar SHA-256) |

## Vanguard Pascal 2.9 y versiones anteriores

Integración optimizada para **NVIDIA GeForce GTX 1060 6 GB** (arquitectura Pascal, sin Mesh Shaders ni Ray Tracing por hardware) que combina:

1. **[PascalVODKA v0.8.1](https://github.com/CheatoOfficial/pascalvodka)** (rebase completo sobre **VODKA v0.7.0**, commit `38f857f`):
   - **Escala de render con TAAU nativo de Rockstar (`LARP_UPSCALER=off` + `LARP_RENDER_SCALE=0.50`)**: upscaler temporal nativo a `1280×540 → 2560×1080` sin *smearing* de FSR y sin *ghosting* de Frame Generation (perfil **`Jugar-PascalVODKA-2560x1080-CeroGhosting-Nativo.cmd`**).
   - **Texturas 1–2 niveles de mip más nítidas con FSR (`05a8d6d` + `b4840e9`)**, nubes 3D restauradas (`#4123`), bloques compactos de **`32 MiB`** en GPUs de 6 GB (`−91.5%` descartes de texturas), proxy **`d3d12.dll` (`meshemu` `00422be9` "sans gels")** con compilación asíncrona de mesh shaders sin congelamientos, sombras limpias en 32 lanes (`#6164`) y guardados en segundo plano.
2. **Parches portados de [AURA (`nogueiraaaabb/aura` v1.0.3)](https://github.com/nogueiraaaabb/aura)** (`01-aura-pacing-and-dyn-lod.patch` + `pace.rs`, rebased sobre `v0.8.1`, 100% open-source):
   - **`pace.rs` (`LARP_PACE_FPS` + `LARP_EVEN_PACING=1`)** + **`LARP_DYN_LOD` Full-Props (`apply_lod_scale_only`)** (`0.78–0.98` para eliminar pop-in al conducir rápido sin ocultar nunca mesas ni muebles) + **`Fix-NVIDIA-ShaderHeap-ADMIN.cmd`** (`1024 MiB`).
3. **Fix definitivo de cámara / mouse (`02-mouselook-no-freeze.patch`, rebased sobre `v0.8.1`)**:
   - Extiende `MINIGAME_LOCK_US` (`250 ms → 2.0 s`), hace auto-recuperable el hilo `vodka-raw-mouse` y limpia `LOOK_LOCKED_BY_BLOCK` al recapturar el cursor (`F6` / `Alt+Tab`) para que la cámara nunca se trabe.
4. **🚀 Vanguard Pascal v2.5.1 → v2.9 Anti-Popping Alta Velocidad + Ultra Fast-Load (`03`..`06`, rebased sobre `v0.8.1`)**:
   - **🏎️ Overhaul Anti-Popping a Alta Velocidad en Auto `v2.9` (`04-vanguard-hdd-nvme-streaming.patch` + `06-vanguard-anti-popin-streaming.patch`)**:
     - **`LARP_KEEP_WORLD_BUDGETS=1` (`pager.rs`)**: en GPUs de 6 GB, `scale_categories()` recortaba al `44%` las **10** categorías de streaming, ahorrando apenas `233 MB` de RAM mientras asfixiaba el streaming de edificios, rutas, puentes, árboles, autos y colisiones (`417 MB → 184 MB`). Ahora solo escala la categoría `0` (Texturas en VRAM: `1,029 → 453.7 MB`) y mantiene las **categorías `1..9` al 100% nativo de Xbox Series S (`96, 100, 80, 100, 16, 8, 16, 1 MB`)**.
     - **Descompresión Dual-Tier 6-Core + Staging `4×` (`dstorage.rs`)**: `LARP_DSTORAGE_STAGING_MB=128` cuadruplica el buffer en vuelo (`32 → 128 MiB`) para ráfagas de `.rpf` al manejar rápido; `LARP_DSTORAGE_WORKERS=6` corre los primeros **3 workers a prioridad `NORMAL`** (streaming base/audio garantizado) y los **3 workers burst adicionales a `BELOW_NORMAL`** (`2×` throughput de descompresión sin robar CPU a los hilos de render en CPUs 6C/6T).
     - **Caché ZLIB Persistente en NVMe + 1 GB RAM (`dstorage/store.rs` + `inflate_cache.rs`)**: `LARP_DSTORAGE_CACHE_ZLIB=1` + `LARP_INFLATE_CACHE_MB=1024` persiste paquetes ZLIB de mapa/geometría/rutas en el `data.bin` NVMe (`96,427` entradas / `7.9 GB` verificadas con `bad_records=0`) sin duplicar lecturas `Plain` sin compresión; al volver a pasar por cualquier ruta o distrito, se sirve directo desde RAM/NVMe con **0% descompresión CPU**.
     - **Fixes Upstream `larpcity/larp` portados en `06`**: **#3700** (`D3D12MemAlloc.cpp`: rechazo `300×` más rápido en heaps llenos de VRAM al colocar texturas en 6 GB) y **#6555** (`mips.rs`: lecturas AVX2 `MOVNTDQA` `_mm256_stream_load_si256` en memoria upload write-combined).
     - **Ajuste de streaming sin oscilaciones**: `LARP_ARENA_KEEP=512` (`512 MB` comprometidos en RAM, `0` stalls de `VirtualAlloc`), `maxTexUpgradesPerFrame=32` (`2.7×` más upgrades de mips por frame), `LARP_IN_WORLD_PIPELINE_WORKERS=3` (`+50%` carga de PSOs al cambiar de distrito) y eliminación de `LARP_DYN_LOD` oscilatorio (LOD fijo `1.00`).
     - **Resultado medido en vivo (escena exterior pesada `~5,650 draws` en movimiento)**: picos máximos de frame bajaron de **`504.2 ms → 99.6 ms` (`5×` menos picos)**, jitter cuadro a cuadro de **`437.1 ms → 4.3–6.2 ms` (`70×` más parejo)**, **`0` crashes, `0` TDRs, `0` PSOs dropeados**.
   - **⚡ Overhaul de Carga Ultra-Rápida y Estabilidad `v2.7` (`05-vanguard-fast-load-and-stability.patch`)**:
     - **Precarga Selectiva de Shaders Compute (`LARP_LAZY_COMPUTE=1` + `dispatched-compute.txt`)**: GTA VI crea `2,677` pipelines compute al iniciar, pero solo despacha **`~875` (`32%`)** en toda la sesión. Evita precargar **`~1,800` PSOs compute inutilizados**, reduciendo el arranque al Menú de **`80.6 s → 18.9 s` (`4.3×` más rápido)** y la cola de startup de **`78.3 s → 27.5 s` (`2.8×`)**.
     - **Eliminación del cuello en `created::note()` y `load_disk_text_only()` (`v2.7`)**: omite 81,487 serializaciones/bloqueos innecesarios de subobjetos `created::Record` en modo lazy (bajando el costo acumulado de `create_stream` a `2.67 s` para las 81,487 llamadas!) y evita leer/hashear `249 MB` (`created-pipelines.bin` + `created-shaders.bin`) en BLAKE3 al guardar las listas livianas de texto (`drawn-pipelines.txt`, `dispatched-compute.txt`).
     - **`shed_dxil_async()` en segundo plano + DXIL caliente hasta `WORLD_LOADED` (`v2.7`)**: elimina el bloqueo síncrono de `1,339 ms` en el hilo principal al construir render phases y mantiene los 2,536 blobs DXIL calientes en RAM durante Menú → Continuar, liberándolos en un hilo `BELOW_NORMAL` apenas se termina la carga del mundo.
     - **6 Núcleos Activos hasta Mundo Cargado (`leaves()` + `bulk_building()`) + `HOLD_EMPTY_AFTER_BATCH >= 500`**: mantiene los 6 workers *burst* listos a `0%` CPU en el menú y despiertos a prioridad `NORMAL` durante toda la carga del guardado, evitando cortes prematuros en el lote inicial de 109 pipelines.
     - **`warm-manifest-v1.bin` activo también en modo lazy + `RUNTIME_ONLY` ampliado (`manifest.rs`)** + **`LARP_DRIVER_CACHE_TRIM=0`** (elimina 5 escaneos vacíos de `563–872 ms` en drivers NVIDIA `560.94`).
     - **Geometría 100% completa desde el segundo 0**: todos los `drawn-pipelines` de geometría siguen precargándose en paralelo antes de entrar al mundo (`0 without a host pipeline`, `0` objetos/mesas/paredes faltantes); `LARP_LAZY_ASYNC_GEO=1` queda solo como switch diagnóstico opcional (*default OFF*).
   - **Overhaul de Iluminación Nocturna, Colores Naturales y Reflejos Limpios (`ambient-live.txt` + `LARP_AMBIENT_SPECULAR_BOUND=1`)**:
     - **`night=0.28`** (**5.6× más piso lunar** con SSAO), **`neutral=1.2`** (colores ricos sin tinte gris ni puntos blancos), **`raymiss=1` + `specular=0.14` + `air=1.5` + `LARP_AMBIENT_SPECULAR_ALPHA=0` + `LARP_AMBIENT_SPECULAR_BOUND=1`** (sin manchas violetas ni ruido blanco en rutas húmedas), **`ambient=4.0` + `knee=1.5` + `most=6.5` + `calm=0.70`**.
   - **Overhaul Anti-Ghosting**:
     - Perfil principal **`MVFG 2x`** (`LARP_FG_TURN_RESET=3`) (~60% menos ghosting que MVFG 3x) + perfil **`Jugar-PascalVODKA-2560x1080-CeroGhosting-Nativo.cmd`** con **TAAU nativo de Rockstar (`v0.8.1`)** (**0% ghosting FG**).
   - **Streaming Anti-Pop-In (`04-vanguard-hdd-nvme-streaming.patch`)**:
     - Caché opcional HDD → NVMe (`LARP_DSTORAGE_CACHE_ALL=1`) + perfil NVMe directo (`LARP_INFLATE_CACHE_MB=512`, `LARP_DSTORAGE_WORKERS=6`, `LARP_DYN_LOD=18,24,0.78,0.98`, recomendado `anisotropicFiltering=8`, `maxTexUpgradesPerFrame=12`, `vSync=0` en `settings.xml`).
   - **GI Rápido Sin Bandas (90 filas completas + dedup Miss/Resolve) + SSAO Adaptativo por Distancia + SFU Pascal (`LARP_AMBIENT_TEMPORAL=1`)** + **Gobernador Adaptativo de Cascadas Solares (`LARP_SKIP_SHADOW_MESH=auto`)** + **`LARP_EXP_AMBIENT_CLEAN=1`**.

---

## Rendimiento y Tiempos de Carga Reales Verificados (GTX 1060 6 GB + Core i5-8400 · `2560×1080`)

### Evolución de Tiempos de Carga (`v2.5.1` HDD → `v2.6` HDD → **`v2.7` SSD NVMe PCIe**)

| Fase (guardado real en Cayos de Leonida, 0 objetos faltantes) | `v2.5.1` (HDD SATA) | `v2.6` Fast-Load (HDD SATA) | **`v2.7` Ultra Fast-Load (NVMe PCIe)** | Mejora total |
| :--- | :---: | :---: | :---: | :---: |
| **Arranque → Menú Principal (FSR ctx)** | `80.6 s` | `48.5 s` | **`18.9 s`** | **`−61.7 s` (`4.3×` más rápido)** |
| **Arranque → Cola de startup vacía** | `78.3 s` | `26.3 s` | **`27.5 s`** | **`−50.8 s` (`2.8×` más rápido)** |
| **Arranque → Render Phases construidos** | `170.6 s` | `124.7 s` | **`63.0 s`** | **`−107.6 s` (`2.7×` más rápido)** |
| **Render Phases → Jugando en Mundo 3D** | `47.4 s` | `21.8 s` | **`11.3 s`** | **`−36.1 s` (`4.2×` más rápido)** |
| **TOTAL Arranque → Mundo 3D Completo** | `218.0 s` (`3m 38s`) | `147.9 s` (`2m 28s`) | **`74.3 s` (`1m 14s`)** | **`−143.7 s` (`−66%` / `2.93×`)** |
| **Draws descartados sin PSO en mundo 3D** | `0` | `0` | **`0` (`0 being made`)** | **Geometría 100% completa** |

### Rendimiento En Vivo en Mundo Abierto (`2560×1080` 21:9)

| Perfil / Prueba en vivo (`2560×1080` 21:9) | Tiempo GPU / FPS Base | En pantalla / Estabilidad | Carga & Pacing |
| :--- | :---: | :---: | :--- |
| **🔥 v2.7 Ultra Fast-Load `FSR 0.46 + MVFG 2x` (NVMe PCIe)** | **`18.4 – 22.6 ms` GPU** (`4,757–6,082 draws`) | **~60% menos ghosting** (`TURN_RESET=4°`) · **`0` crashes · `0` TDR** | **`74.3 s` total · pacing mediano `1.9 ms` · `0` drops PSO** |
| **🔥 v2.5–v2.7 TAAU Nativo `0.50` — Cero Ghosting** | **`23.3 – 31.5 ms` GPU (`~32–43 FPS` GPU)** | **0% ghosting FG · 0% smearing FSR** (imagen cristalina) | **`0` drops · `0` crashes · `0` TDR** |
| Prueba descartada: `FSR 3.1.6 Optical Flow FG 2x` (GTX 1060) | `56.9 – 97.6 ms` GPU (`9.2 FPS`) | `106 MB` VRAM extra + cuello FP16 en Pascal | **Descartado en GTX 1060** (usar `MVFG 2x` o `TAAU Nativo`) |

---

## Instalación rápida (sin archivos del juego ni cachés incluidos)

1. Descargá **[PascalVODKA v0.8.1 Releases](https://github.com/CheatoOfficial/pascalvodka/releases)** (`vodka-win64.zip`, con `d3d12.dll` `meshemu` `00422be9`).
2. Descargá los 4 archivos de **AMD FidelityFX SDK (`fsr\`)** o ejecutá `scripts\get-runtimes.ps1`.
3. Renombrá `meshemu\skip.txt` a `meshemu\skip.txt.off` para que no se omita ningún *mesh shader*.
4. **Compilación desde fuentes**:
   - Cloná `https://github.com/CheatoOfficial/pascalvodka` (tag `v0.8.1` / commit `38f857f`).
   - Copiá `patches\pace.rs` a `crates\larp-gpu\src\pace.rs` y aplicá los **6 parches de la serie 2.x** en orden (verificado limpio sobre `38f857f`):
     - `git apply patches\01-aura-pacing-and-dyn-lod.patch`
     - `git apply patches\02-mouselook-no-freeze.patch`
     - `git apply patches\03-vanguard-adaptive-shadows-temporal-gi.patch`
     - `git apply patches\04-vanguard-hdd-nvme-streaming.patch`
     - `git apply patches\05-vanguard-fast-load-and-stability.patch`
     - `git apply patches\06-vanguard-anti-popin-streaming.patch`
   - Para reproducir el experimento 3.0 usá **otra copia limpia** y seguí la [guía de compilación y verificación](VANGUARD-3.md).
   - Compilá con `cargo build --locked --release -p larp` (con `DXC` apuntando a `dxc.exe`).
   - Copiá `target\release\vodka.exe`, `third-party\meshemu\d3d12.dll` y `target\release\shader-replace\*` a tu carpeta de PascalVODKA.
5. Copiá los `.cmd`, `ambient-live.txt` y `ultrawide\` de esta carpeta (`pascalvodka-aura\`) a tu carpeta de PascalVODKA.
6. Ejecutá **una vez** `Fix-NVIDIA-ShaderHeap-ADMIN.cmd` como Administrador.
7. *(Recomendado para menos pop-in y sin ruido blanco en rutas)*: instalá el juego en un **SSD NVMe** (o si queda en HDD, descomentá `LARP_DSTORAGE_CACHE_ALL=1` en el `.cmd`) y en `data\7952987A\storage\settings\settings.xml` ajustá `anisotropicFiltering=8`, `maxTexUpgradesPerFrame=12` y `vSync=0`.
8. Elegí tu perfil:
   - **`Jugar-GTX1650S-4GB-Turing.cmd`** *(Dedicado Turing 4 GB — GTX 1650 SUPER TU116)*: **HW Mesh Shaders nativo (sin `meshemu` `d3d12.dll`)**, `--card-budget 3350`, `KEPT_MIPS_MB=64`, `FSR 0.58` (`RCAS 0.28`) + `MVFG 2x`, sombras preservadas, ambient temporal limpio, `Reflex Boost` y verificación automática de VRAM (Ollama). Complementar con [`settings-turing-4gb.ini.txt`](settings-turing-4gb.ini.txt) y, para modo VR portable, ver [`../docs/TURING-4GB-VR-FIXES.md`](../docs/TURING-4GB-VR-FIXES.md).
   - **`Jugar-PascalVODKA-2560x1080-Ultrawide.cmd`** *(Principal recomendado 21:9 — GTX 1060 6 GB)*: `FSR 0.48` + **`MVFG 2x`** (`TURN_RESET=3°`), carga ultra-rápida `v2.7` (`1m 14s` en NVMe), noche clara, colores naturales, anti-pop-in.
   - **`Jugar-PascalVODKA-2560x1080-CeroGhosting-Nativo.cmd`** *(0% Ghosting 21:9)*: **TAAU nativo de Rockstar `0.50`** (`v0.8.1`), sin Frame Generation, imagen ultra limpia.
   - **`Jugar-PascalVODKA-2560x1080-MaxFPS.cmd`**: `FSR 0.42` + `MVFG 3x` (`TURN_RESET=4°`), máximos FPS.
   - **`Jugar-PascalVODKA-GTX1060-1Clic.cmd`** (`1920×1080` `MVFG 2x`): uncapped native presents, with no title frame-rate cap or pacing grid.
   - **`Jugar-PascalVODKA-GTX1060-Paced60.cmd`** (`1600×900` `MVFG 2x`): a `30 FPS` real-frame cap and pacing target (nominally `60 FPS` generated output when render throughput allows; not a guarantee).
   - **`Jugar-PascalVODKA-GTX1060-MaxFPS.cmd`** (`1280×720` `MVFG 3x`).

> **Nota Windows 10 / Windows 11 < 24H2:** cambiá `LARP_AGILITY=0` a `LARP_AGILITY=1` en el `.cmd`.

## Controles en vivo

- **`F9`**: HUD de rendimiento · **`F10`**: Menú en vivo de gráficos (incluye `Exposure` si querés aún más brillo de noche) · **`F6`**: Bloquear / liberar mouse · **`F7`**: 1ra / 3ra persona · **`Alt+Enter`**: Pantalla completa.

## Créditos

- `CheatoOfficial/pascalvodka` · `skuza-oss/vodka` · `larpcity/larp` · `cicicitroen/pascal-gtx10` · `nogueiraaaabb/aura` · `outcome/VI-Ultrawide` · `bymsec/victory-rx580`
