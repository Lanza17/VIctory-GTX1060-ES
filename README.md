<div align="center">

# 🥔🚀 VIctory-GTX1060-ES — **Modo ULTRA POTATO**
### Resucitando una **GTX 1060 6 GB de 2016 (10 años de antigüedad)**, GTX 1660 / RTX 2060 y **16 GB de RAM**

[![Licencia: GPL-3.0](https://img.shields.io/badge/Licencia-GPL--3.0--or--later-blue.svg)](LICENSE)
[![Modo: ULTRA POTATO](https://img.shields.io/badge/Modo-ULTRA%20POTATO%20%F0%9F%A5%94-yellow.svg)](#-inicio-rápido-en-3-pasos)
[![Rust](https://img.shields.io/badge/Rust-AVX2%20Nativo-orange.svg)](#-inicio-rápido-en-3-pasos)
[![GTX 1060 6GB](https://img.shields.io/badge/Verificado-GTX%201060%206GB%20(2016)%20%7C%2016GB%20RAM-brightgreen.svg)](#benchmarks-reales-verificados)
[![Idioma](https://img.shields.io/badge/Idioma-Espa%C3%B1ol-red.svg)](#-inicio-rápido-en-3-pasos)
[![English README](https://img.shields.io/badge/Docs-English%20README-blue.svg)](README_EN.md)

> **Una GPU de hace 10 años —sin Mesh Shaders, sin Ray Tracing, sin DLSS y con apenas 6 GB de VRAM— contra el juego más exigente de la generación.**
>
> Todos dieron por jubilada a la veterana **NVIDIA GTX 1060 6 GB (Pascal, 2016)** junto a las PCs humildes de **16 GB de RAM**. **VIctory-GTX1060-ES (Modo Ultra Potato)** exprime al límite el hardware antiguo con 5 olas de optimizaciones en Rust + AVX2 nativo + recorte quirúrgico de shaders pesados para multiplicar por **4×** el rendimiento base, mantener la VRAM en **3.9–4.3 GB**, y lograr gameplay 3D real, limpio y con **0 crashes**.

> 🇬🇧 **English TL;DR — ULTRA POTATO Edition for aging 2016 Pascal GPUs:** Open-source **GPL-3.0** community fork of `VIctory` / `GabeGTA6` built to keep **10-year-old GTX 1060 6 GB** (no HW Mesh Shaders, no RT, no DLSS), **GTX 1660 / RTX 2060**, and **16 GB RAM** rigs alive. Combines 5 waves of low-VRAM/low-RAM Rust optimizations (`VIctory-LITE`, `ScarlettPort`, `VIctory-Neo`, `VIctory-Hydra`, `Victory-4080Super`) + surgical **Ultra Potato** pass trimming (no shadow-caster geometry, no 3D volumetrics/SSR, no 149-barrier `CS_ProjDecalReduceClassification`) to take a 2016 **GTX 1060 6 GB** from `1.8–2.2 FPS (313–500 ms GPU)` up to **`6–10 FPS (84.9–99 ms GPU)`**, **3.9–4.5 / 5.0 GiB VRAM**, worst hitch **`6,028 ms → 61.7 ms`**, **0 crashes**. Bring your own Xbox Series dump.

</div>

---

## 🎬 Demo Real en Vivo (GTX 1060 6 GB · Modo ULTRA POTATO)

<div align="center">

![Gameplay en vivo GTX 1060 6 GB Modo Ultra Potato](docs/demo-gtx1060-ultrapotato.gif)

*Clip real sin cortes ni edición (`00:47–01:05`), recortado de grabación en vivo en una **GTX 1060 6 GB (2016) + Core i5-8400** caminando e interactuando en la prisión (**6–10 FPS reales**, **~2,550 draw calls/frame**, **0 crashes**).*

</div>

---

## 📸 Capturas Reales en Vivo (GTX 1060 6 GB + Core i5-8400)

Todas las capturas fueron tomadas **en tiempo real** en una **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106)** + **Intel Core i5-8400 (6C/6T)** con el HUD de telemetría nativo activado (sin trucos, sin edición, sin fakes):

| Gameplay en celda — **8.4 FPS · GPU 99.4 ms · VRAM 4.3/5.0 GiB** | Celda interactiva limpia — **5.9 FPS · 0 manchas · KBM nativo** |
| :---: | :---: |
| ![Gameplay GTX 1060 8.4 FPS](docs/screenshots/01-prision-8fps-gtx1060.jpg) | ![Celda limpia GTX 1060](docs/screenshots/02-prision-celda-limpia.jpg) |

| Avance al pasillo de la prisión — **6.0 FPS · GPU 109.1 ms · 0 crashes** |
| :---: |
| ![Pasillo prisión guardia GTX 1060](docs/screenshots/03-pasillo-prision-guardia.jpg) |

---

## 📊 Benchmarks Reales Verificados

Medidos en hardware real (**GTX 1060 6 GB GDDR5, Driver 560.94 + Intel Core i5-8400 + NVMe SSD + Windows 11**, perfil Series S `1280×720`):

| Métrica | `GabeGTA6` Stock (GTX 1060) | **VIctory-GTX1060-ES (Olas 1–5)** | Mejora real |
| :--- | :---: | :---: | :---: |
| **FPS en gameplay interactivo (prisión)** | 1.8 – 2.2 FPS | **6.0 – 8.4 FPS (picos 10 FPS)** | **~4× más rápido** |
| **Tiempo de GPU en escena 3D** | 313 – 500 ms | **84.9 – 109.1 ms** | **-73% tiempo de GPU** |
| **Draw calls / frame (prisión)** | 5,500 – 8,057 draws | **1,406 – 3,010 draws** | **-60% a -78% draws** |
| **Peor congelamiento (`MakeResident`)** | 6,028.2 ms (6 seg) | **61.7 ms** | **97× menos stutter** |
| **Uso de VRAM local (6 GB físicos)** | 4.6 – 4.9 / 5.0 GiB | **3.9 – 4.5 / 5.0 GiB** | **Margen seguro libre** |
| **Uso de RAM del sistema** | 19.3 – 28.0 GiB | **17.3 – 18.4 GiB** *(16 GB + pagefile OK)* | **Sin OOM crashes** |
| **Corrupción visual / manchas verdes** | Caras negras / artefactos | **Imagen 3D limpia** | **Resuelto** |
| **Crashes en sesiones de prueba (480s+)** | Frecuentes (TDR / OOM) | **0 crashes** | **Estable** |

> **Honestidad técnica total:** Esto es un proyecto open-source experimental de ingeniería inversa sobre una GPU de **2016**. No promete 60 FPS mágicos en una GTX 1060; promete **arrancar, entrar al mundo 3D con imagen limpia, mantener VRAM/RAM bajo control en 6 GB VRAM / 16 GB RAM y multiplicar por 4× el rendimiento base** con datos medibles en pantalla. En **GTX 1660 Super / RTX 2060 / 3060** los mismos cambios escalan todavía mucho más alto.

---

## ⚙️ Requisitos del Sistema

### Mínimo probado (Perfil **Ultra Potato** — incluido)
- **GPU:** NVIDIA **GTX 1060 6 GB** (Pascal GP106) o superior (**GTX 1660 / 1660 Ti / RTX 2060 / 3050 / 3060**).
  - *Nota:* En GTX 1060 (sin Mesh Shaders ni `SV_Barycentrics` por hardware), los mesh shaders se emulan por compute + baricéntricas emuladas automáticamente.
- **CPU:** Procesador x86-64 con **AVX2** (probado en **Intel Core i5-8400** 6C/6T).
- **RAM:** **16 GB DDR4** *(obligatorio configurar archivo de paginación / Pagefile de **24–32 GB** en un SSD NVMe/SATA)* o **20–32 GB** recomendados.
- **Sistema Operativo:** Windows 11 22H2+ (nativo) o Windows 10 22H2 *(requiere copiar `D3D12Core.dll` del DirectX 12 Agility SDK en `target\release\D3D12\`)*.
- **Copia propia del juego:** Tu propio dump legal de Xbox Series (`game_scarlett_master.exe` y sus `.rpf`). **Este repositorio NO incluye ningún archivo del juego.**

---

## ⚡ Inicio Rápido en 3 Pasos

### 1. Clonar y compilar en AVX2 nativo
Necesitás [Rust](https://rustup.rs/) (toolchain MSVC x64) y las Build Tools de Visual Studio C++.

```powershell
git clone https://github.com/Lanza17/VIctory-GTX1060-ES.git
cd VIctory-GTX1060-ES
powershell -ExecutionPolicy Bypass -File .\scripts\Compilar-AVX2.ps1
```
*(El script detecta automáticamente tu CPU con `-C target-cpu=native` para activar AVX2/FMA/BMI2 y usa `sccache` si lo tenés instalado.)*

### 2. *(Solo si tenés 16 GB de RAM)* Configurá el Pagefile en tu SSD
En PCs con **16 GB de RAM**, Windows necesita archivo de paginación en SSD para que el commit del juego (~25–27 GB) nunca tire error `OOM`:
- `Panel de Control → Sistema → Configuración avanzada → Rendimiento → Memoria virtual → Tamaño personalizado en tu SSD: Inicial 24576 MB / Máximo 32768 MB`.
- Cerrá Chrome/Brave/Discord antes de abrir el juego para liberar 1.5–2 GB extra de RAM física.

### 3. Doble clic para jugar (con Teclado + Mouse estilo GTA V)
- **Máximo rendimiento (GTX 1060 6 GB / 16 GB RAM):** doble clic en **`Jugar-GTX1060-UltraPotato.cmd`**
  - Te pedirá una sola vez la ruta de tu `game_scarlett_master.exe` (podés arrastrar la carpeta y apretar Enter) y la guarda en `.game-path.txt` (ignorado por git).
  - Incluye modo **Sin Sombras quirúrgico**, escala `0.4` con nitidez CAS (`0.25`), `VICTORY_AMBIENT=constant:0.15` para interiores claros, teclado y mouse estilo PC (`F2` o `` ` `` traba la cámara, `F3` oculta/muestra el HUD).
- **Más nitidez con sombras (GTX 1660 / RTX 2060 / 6–8 GB):** doble clic en **`Jugar-GTX1060-Equilibrado.cmd`** (escala `0.55`, sombras 1024px, texturas 1024px).

#### Opciones útiles desde PowerShell
```powershell
# Perfil especial 16 GB RAM (reduce aún más presión de commit)
.\Jugar-GTX1060-UltraPotato.ps1 -Ram16GB

# Ultra Potato pero manteniendo sombras activas (1024px)
.\Jugar-GTX1060-UltraPotato.ps1 -ConSombras

# Precompilar todos los shaders de tu copia antes de jugar (recomendado la primera vez)
.\Jugar-GTX1060-UltraPotato.ps1 -PrecompilarShaders
```

---

## 🛠️ Qué trae adentro este build (Ingeniería de Olas 1 a 5)

El detalle técnico completo archivo por archivo está en [docs/OPTIMIZACIONES.md](docs/OPTIMIZACIONES.md). Resumen de las 5 olas integradas:

1. **Ola 1 — Supervivencia en 6 GB VRAM (`VIctory-LITE v4` + Pascal):**
   - Fix de rotación BC7 (`bcpack.rs`), cap inteligente de texturas (`512px` albedo / `256px` auxiliares), bloques de pool de `16 MiB` para evitar fragmentación de VRAM, barrido de render targets muertos (`VICTORY_TARGET_SWEEP=1`), skip de `CopyForBVHUpdate` sin BVH builder y nitidez CAS en compositor (`compose.rs`).
2. **Ola 2 — Fin de los congelamientos de 6 segundos (`VIctory-Hydra` + `NVIDIA-Lite` + `RTX3060`):**
   - Caché DXIL acotada (`16 MiB`), pool de preludes reutilizables (`prelude_pool.rs`), sincronización fina de descriptores (`VICTORY_SYNC_FINE=1`), `VICTORY_LAND_SKIP=1`, `VICTORY_KEEP_LIST_VIEWS=1` y limpieza de buffers indirectos gigantes. Bajó el peor freeze de `MakeResident` de **`6,028 ms → 121 ms`**.
3. **Ola 3 — Compilación AVX2 nativa + streaming 64× más rápido (`Victory-4080Super` + `RTX3060`):**
   - `-C target-cpu=native` (AVX2 + FMA + BMI2), `VICTORY_SKIP_IDLE_SYNCS=2`, prioridad de texturas parcialmente visibles y despertar inmediato de cola (`TextureQueue::wake()`), más punto dulce `VICTORY_CARD_BUFFERS_MIN_KB=256`.
4. **Ola 4 — Control de RAM/Commit para 16 GB (`ScarlettPort @ 745d6f3`):**
   - Detector `commit_tight()` (>85% commit de Windows): recorta el pool de host-lists inactivas de `512 → 32` (~350 MB menos de commit), olvida al instante texturas colocadas cuya memoria se liberó (`PLACED_TEXTURES` + `XMemFreeDefault` 32-bit) y `VICTORY_FREED_COPIES=drop`. Peor `MakeResident` bajado a **`61.7 ms`**.
5. **Ola 5 — Desbloqueo de CPU 6 núcleos + Recorte quirúrgico de GPU (`VIctory-Neo` + `Hydra` + RAGE 9):**
   - `K32QueryWorkingSetEx` de 1 sola página en `watch.rs` (**6× menos tiempo de CPU** en write-faults vs `VirtualQuery`), **32 colas por hilo** para objetos retirados en `host.rs`, espera sin bloqueo global para descriptor slots (`VICTORY_DYNAMIC_WAIT=1`), movimiento de ventanas de geometría desde PCIe hacia la VRAM libre (`VICTORY_CARD_WINDOWS_MB=1024`) y skips quirúrgicos seguros (casters de sombras, volumétricos 3D, SSR, bloom y `CS_ProjDecalReduceClassification` de 149 barreras) sin romper nunca `CS_GenerateShadowMasks`, `ScreenProbes` ni `Alpha`.

---

## 🤝 Créditos y Comunidad Open-Source

Este repositorio se apoya en el trabajo extraordinario de toda la comunidad de ingeniería inversa de VIctory (se mantiene el historial de git y las atribuciones originales):

- **[Marvisak/VIctory](https://github.com/Marvisak/VIctory)** — Proyecto base (loader, HLE, D3D12 y traductor de shaders).
- **[GabrieelDuart/GabeGTA6](https://github.com/GabrieelDuart/GabeGTA6)** — Base GTX 1060 Pascal con emulación de baricéntricas, mesh-as-compute y reuso de buffers de vistas.
- **[vix0e0e/VIctory-LITE](https://github.com/vix0e0e/VIctory-LITE)** — Optimizaciones de 4–6 GB VRAM, fix BC7, CAS sharpen y gestión de pools.
- **[ToLIManl/VIctory-Hydra](https://github.com/ToLIManl/VIctory-Hydra)** — Parches de motor RAGE 9 (`engine.rs`), `prelude_pool` y `VICTORY_DYNAMIC_WAIT`.
- **[ZigZagBoi1/ScarlettPort](https://github.com/ZigZagBoi1/ScarlettPort)** — Control de `commit_tight`, olvido de `PLACED_TEXTURES` y `FREED_COPIES=drop`.
- **[KyleS98/VIctory-Neo](https://github.com/KyleS98/VIctory-Neo)** — Write-faults de 1 página (`K32QueryWorkingSetEx`), 32 colas de retiro y análisis de `CS_ProjDecalReduceClassification`.
- **[Dipuuu111/VIctory-NVIDIA-Lite](https://github.com/Dipuuu111/VIctory-NVIDIA-Lite)**, **[HypeLobbiesHD/VIctory-RTX3060](https://github.com/HypeLobbiesHD/VIctory-RTX3060)**, **[jzvgrow-dot/Victory-4080Super](https://github.com/jzvgrow-dot/Victory-4080Super)**, **[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)** y **[Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD)**.

---

## ⚖️ Aviso Legal y Licencia

- Distribuido bajo licencia **[GNU General Public License v3.0 o posterior (GPL-3.0-or-later)](LICENSE)**.
- Este proyecto **no contiene, distribuye ni enlaza** archivos con derechos de autor de Rockstar Games, Take-Two Interactive ni Microsoft.
- Para usarlo debés aportar tu propia copia legítima. Todo el código aquí es una capa experimental de compatibilidad con fines educativos y de preservación/investigación técnica.
