<div align="center">

# 🥔🚀 VIctory-GTX1060-ES — **ULTRA POTATO Mode**
### Reviving a **10-year-old 2016 GTX 1060 6 GB**, GTX 1660 / RTX 2060, and **16 GB RAM**

[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)
[![Mode: ULTRA POTATO](https://img.shields.io/badge/Mode-ULTRA%20POTATO%20%F0%9F%A5%94-yellow.svg)](#-quick-start-in-3-steps)
[![Rust](https://img.shields.io/badge/Rust-Native%20AVX2-orange.svg)](#-quick-start-in-3-steps)
[![GTX 1060 6GB](https://img.shields.io/badge/Verified-GTX%201060%206GB%20(2016)%20%7C%2016GB%20RAM-brightgreen.svg)](#-verified-real-benchmarks)
[![Idioma: Español](https://img.shields.io/badge/Leer%20en-Espa%C3%B1ol-red.svg)](README.md)

> **A 10-year-old GPU — no Mesh Shaders, no Ray Tracing, no DLSS, and barely 6 GB of VRAM — up against the most demanding game of the generation.**
>
> Everyone wrote off the veteran **NVIDIA GTX 1060 6 GB (Pascal, 2016)** alongside modest **16 GB RAM** PCs. **VIctory-GTX1060-ES (Ultra Potato Mode)** pushes aging hardware to its limit with 5 waves of Rust optimizations + native AVX2 + surgical trimming of heavy shader passes to **4×** baseline performance, keep VRAM at **3.9–4.3 GB**, and deliver real, clean 3D gameplay with **0 crashes**.

</div>

---

## 🎬 Live Real Demo (GTX 1060 6 GB · ULTRA POTATO Mode)

<div align="center">

![Live gameplay on GTX 1060 6 GB Ultra Potato Mode](docs/demo-gtx1060-ultrapotato.gif)

*Uncut, unedited clip (`00:47–01:05`), trimmed from a live recording on a **GTX 1060 6 GB (2016) + Core i5-8400** walking and interacting inside the prison (**6–10 real FPS**, **~2,550 draw calls/frame**, **0 crashes**).*

</div>

---

## 📸 Live Real Screenshots (GTX 1060 6 GB + Core i5-8400)

All screenshots were captured **in real time** on an **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106)** + **Intel Core i5-8400 (6C/6T)** with the native telemetry HUD enabled (no tricks, no editing, no fakes):

| Cell gameplay — **8.4 FPS · GPU 99.4 ms · VRAM 4.3/5.0 GiB** | Clean interactive cell — **5.9 FPS · 0 artifacts · Native KBM** |
| :---: | :---: |
| ![Gameplay GTX 1060 8.4 FPS](docs/screenshots/01-prision-8fps-gtx1060.jpg) | ![Clean cell GTX 1060](docs/screenshots/02-prision-celda-limpia.jpg) |

| Moving into the prison hallway — **6.0 FPS · GPU 109.1 ms · 0 crashes** |
| :---: |
| ![Prison hallway guard GTX 1060](docs/screenshots/03-pasillo-prision-guardia.jpg) |

---

## 📊 Verified Real Benchmarks

Measured on real hardware (**GTX 1060 6 GB GDDR5, Driver 560.94 + Intel Core i5-8400 + NVMe SSD + Windows 11**, Series S `1280×720` profile):

| Metric | Stock `GabeGTA6` (GTX 1060) | **VIctory-GTX1060-ES (Waves 1–5)** | Real Improvement |
| :--- | :---: | :---: | :---: |
| **Interactive gameplay FPS (prison)** | 1.8 – 2.2 FPS | **6.0 – 8.4 FPS (peaks at 10 FPS)** | **~4× faster** |
| **3D scene GPU frame time** | 313 – 500 ms | **84.9 – 109.1 ms** | **-73% GPU time** |
| **Draw calls / frame (prison)** | 5,500 – 8,057 draws | **1,406 – 3,010 draws** | **-60% to -78% draws** |
| **Worst hitch (`MakeResident`)** | 6,028.2 ms (6 sec) | **61.7 ms** | **97× less stutter** |
| **Local VRAM usage (6 GB physical)** | 4.6 – 4.9 / 5.0 GiB | **3.9 – 4.5 / 5.0 GiB** | **Safe headroom** |
| **System RAM usage** | 19.3 – 28.0 GiB | **17.3 – 18.4 GiB** *(16 GB + pagefile OK)* | **No OOM crashes** |
| **Visual corruption / green blotches** | Black faces / artifacts | **Clean 3D image** | **Fixed** |
| **Crashes in test sessions (480s+)** | Frequent (TDR / OOM) | **0 crashes** | **Stable** |

> **Full technical honesty:** This is an experimental open-source reverse-engineering project running on a **2016** GPU. It does not promise a magical 60 FPS on a GTX 1060; it promises to **boot, enter the 3D world with a clean image, keep VRAM/RAM under control on 6 GB VRAM / 16 GB RAM, and multiply baseline performance by 4×** with measurable on-screen telemetry. On **GTX 1660 Super / RTX 2060 / 3060**, these same changes scale much higher.

---

## ⚙️ System Requirements

### Tested Minimum (**Ultra Potato** Profile — included)
- **GPU:** NVIDIA **GTX 1060 6 GB** (Pascal GP106) or better (**GTX 1660 / 1660 Ti / RTX 2060 / 3050 / 3060**).
  - *Note:* On GTX 1060 (no hardware Mesh Shaders or `SV_Barycentrics`), mesh shaders are automatically emulated via compute + emulated barycentrics.
- **CPU:** x86-64 processor with **AVX2** (tested on **Intel Core i5-8400** 6C/6T).
- **RAM:** **16 GB DDR4** *(requires configuring a **24–32 GB** Pagefile on an NVMe/SATA SSD)* or **20–32 GB** recommended.
- **OS:** Windows 11 22H2+ (native) or Windows 10 22H2 *(requires copying `D3D12Core.dll` from the DirectX 12 Agility SDK into `target\release\D3D12\`)*.
- **Your own copy of the game:** Your own legal Xbox Series dump (`game_scarlett_master.exe` and its `.rpf` archives). **This repository does NOT include any game files.**

---

## ⚡ Quick Start in 3 Steps

### 1. Clone and build with native AVX2
You need [Rust](https://rustup.rs/) (MSVC x64 toolchain) and the Visual Studio C++ Build Tools.

```powershell
git clone [https://github.com/Lanza17/VIctory-GTX1060-ES.git](https://github.com/Lanza17/VIctory-GTX1060-ES.git)
cd VIctory-GTX1060-ES
powershell -ExecutionPolicy Bypass -File .\scripts\Compilar-AVX2.ps1
```
*(The script automatically targets your CPU with `-C target-cpu=native` to enable AVX2/FMA/BMI2 and uses `sccache` if installed.)*

### 2. *(16 GB RAM only)* Configure a Pagefile on your SSD
On **16 GB RAM** PCs, Windows needs an SSD pagefile so the game's memory commit (~25–27 GB) never triggers an `OOM` error:
- `Control Panel → System → Advanced system settings → Performance → Virtual memory → Custom size on your SSD: Initial 24576 MB / Maximum 32768 MB`.
- Close Chrome/Brave/Discord before launching to free up an extra 1.5–2 GB of physical RAM.

### 3. Double-click to play (with GTA V-style Keyboard + Mouse)
- **Maximum performance (GTX 1060 6 GB / 16 GB RAM):** double-click **`Jugar-GTX1060-UltraPotato.cmd`**
  - Prompts once for the path to your `game_scarlett_master.exe` (you can drag and drop the folder and press Enter) and saves it to `.game-path.txt` (git-ignored).
  - Includes surgical **No-Shadows** mode, `0.4` render scale with CAS sharpening (`0.25`), `VICTORY_AMBIENT=constant:0.15` for brighter interiors, and PC-style keyboard & mouse (`F2` or `` ` `` locks the camera, `F3` toggles the HUD).
- **Sharper image with shadows (GTX 1660 / RTX 2060 / 6–8 GB):** double-click **`Jugar-GTX1060-Equilibrado.cmd`** (`0.55` render scale, 1024px shadows, 1024px textures).

#### Useful PowerShell options
```powershell
# Dedicated 16 GB RAM profile (further reduces commit pressure)
.\Jugar-GTX1060-UltraPotato.ps1 -Ram16GB

# Ultra Potato while keeping shadows enabled (1024px)
.\Jugar-GTX1060-UltraPotato.ps1 -ConSombras

# Precompile all shaders from your copy before playing (recommended on first run)
.\Jugar-GTX1060-UltraPotato.ps1 -PrecompilarShaders
```

---

## 🛠️ What's Inside This Build (Waves 1 to 5 Engineering)

The full file-by-file technical breakdown is in [docs/OPTIMIZACIONES.md](docs/OPTIMIZACIONES.md) *(Spanish)*. Summary of the 5 integrated waves:

1. **Wave 1 — 6 GB VRAM Survival (`VIctory-LITE v4` + Pascal):**
   - BC7 rotation fix (`bcpack.rs`), smart texture cap (`512px` albedo / `256px` auxiliary), `16 MiB` pool blocks to avoid VRAM fragmentation, dead render-target sweep (`VICTORY_TARGET_SWEEP=1`), skipping `CopyForBVHUpdate` without a BVH builder, and CAS sharpening in the compositor (`compose.rs`).
2. **Wave 2 — Eliminating 6-Second Freezes (`VIctory-Hydra` + `NVIDIA-Lite` + `RTX3060`):**
   - Bounded DXIL cache (`16 MiB`), reusable prelude pool (`prelude_pool.rs`), fine-grained descriptor synchronization (`VICTORY_SYNC_FINE=1`), `VICTORY_LAND_SKIP=1`, `VICTORY_KEEP_LIST_VIEWS=1`, and cleanup of oversized indirect buffers. Cut the worst `MakeResident` freeze from **`6,028 ms → 121 ms`**.
3. **Wave 3 — Native AVX2 Builds + 64× Faster Streaming (`Victory-4080Super` + `RTX3060`):**
   - `-C target-cpu=native` (AVX2 + FMA + BMI2), `VICTORY_SKIP_IDLE_SYNCS=2`, priority for partially visible textures and immediate queue wakeups (`TextureQueue::wake()`), plus the `VICTORY_CARD_BUFFERS_MIN_KB=256` sweet spot.
4. **Wave 4 — RAM/Commit Control for 16 GB Systems (`ScarlettPort @ 745d6f3`):**
   - `commit_tight()` detector (>85% Windows commit): trims the idle host-list pool from `512 → 32` (~350 MB less commit), immediately drops placed textures whose backing memory was freed (`PLACED_TEXTURES` + 32-bit `XMemFreeDefault`), and `VICTORY_FREED_COPIES=drop`. Brought worst `MakeResident` down to **`61.7 ms`**.
5. **Wave 5 — Unlocking 6-Core CPUs + Surgical GPU Pass Trimming (`VIctory-Neo` + `Hydra` + RAGE 9):**
   - Single-page `K32QueryWorkingSetEx` in `watch.rs` (**6× less CPU time** on write-faults vs `VirtualQuery`), **32 per-thread retirement queues** in `host.rs`, lock-free waits for descriptor slots (`VICTORY_DYNAMIC_WAIT=1`), migrating geometry windows from PCIe into free VRAM (`VICTORY_CARD_WINDOWS_MB=1024`), and safe surgical skips (shadow casters, 3D volumetrics, SSR, bloom, and the 149-barrier `CS_ProjDecalReduceClassification`) without ever breaking `CS_GenerateShadowMasks`, `ScreenProbes`, or `Alpha`.

---

## 🤝 Credits & Open-Source Community

This repository builds on the work of the broader VIctory reverse-engineering community (git history and original attributions are preserved):

- **[Marvisak/VIctory](https://github.com/Marvisak/VIctory)** — Base project (loader, HLE, D3D12, and shader translator).
- **[GabrieelDuart/GabeGTA6](https://github.com/GabrieelDuart/GabeGTA6)** — GTX 1060 Pascal baseline with emulated barycentrics, mesh-as-compute, and view-buffer reuse.
- **[vix0e0e/VIctory-LITE](https://github.com/vix0e0e/VIctory-LITE)** — 4–6 GB VRAM optimizations, BC7 fix, CAS sharpen, and pool management.
- **[ToLIManl/VIctory-Hydra](https://github.com/ToLIManl/VIctory-Hydra)** — RAGE 9 engine patches (`engine.rs`), `prelude_pool`, and `VICTORY_DYNAMIC_WAIT`.
- **[ZigZagBoi1/ScarlettPort](https://github.com/ZigZagBoi1/ScarlettPort)** — `commit_tight` control, `PLACED_TEXTURES` eviction, and `FREED_COPIES=drop`.
- **[KyleS98/VIctory-Neo](https://github.com/KyleS98/VIctory-Neo)** — Single-page write-faults (`K32QueryWorkingSetEx`), 32 retirement queues, and `CS_ProjDecalReduceClassification` analysis.
- **[Dipuuu111/VIctory-NVIDIA-Lite](https://github.com/Dipuuu111/VIctory-NVIDIA-Lite)**, **[HypeLobbiesHD/VIctory-RTX3060](https://github.com/HypeLobbiesHD/VIctory-RTX3060)**, **[jzvgrow-dot/Victory-4080Super](https://github.com/jzvgrow-dot/Victory-4080Super)**, **[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)**, and **[Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD)**.

---

## ⚖️ Legal Notice & License

- Distributed under the **[GNU General Public License v3.0 or later (GPL-3.0-or-later)](LICENSE)**.
- This project **does not contain, distribute, or link** any copyrighted files from Rockstar Games, Take-Two Interactive, or Microsoft.
- You must supply your own legitimate copy. All code here is an experimental compatibility layer intended for educational, preservation, and technical research purposes.
