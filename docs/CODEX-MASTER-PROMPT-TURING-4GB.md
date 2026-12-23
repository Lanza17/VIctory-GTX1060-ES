# Codex Master Prompt — Dual-Silicon Optimization & Beautification (Turing TU116 4 GB + Pascal GP106 6 GB)

This document provides a reproducible, zero-PII, R2R-grade **Master Prompt** for **Codex** (or any autonomous coding agent) to continue optimizing and visually beautifying the **Vanguard v3.5+** stack (`CheatoOfficial/pascalvodka` `v0.8.1` @ `38f857f` + patches `01`..`14` + `pace.rs`) on:

1. **NVIDIA GeForce GTX 1650 SUPER 4 GB (Turing TU116)** — primary beautification & anti-TDR 4 GB target.
2. **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106)** — regression-protected baseline target.

All work enforces strict **A/B Keep-or-Revert** discipline: every visual upgrade must stay strictly within the 4 GB VRAM envelope with **zero PCIe/BAR1 spill** and **zero `nvlddmkm Event ID 153` TDRs**.

---

## 1. Hardware Ground Truth & Dual-Silicon Constraints

| Attribute | Target A: GTX 1650 SUPER (Turing TU116) | Target B: GTX 1060 6 GB (Pascal GP106) |
| :--- | :--- | :--- |
| **PCI ID / Architecture** | `VEN_10DE&DEV_2187` · Turing TU116 | Pascal GP106 |
| **VRAM / Bus** | **4,096 MiB GDDR6** (`BAR1 = 256 MiB`, ReBAR OFF) | **6,144 MiB GDDR5** |
| **Safe `--card-budget`** | **`3350` MiB** (Flat **and** VR — hard anti-TDR cap) | **`4850–5050` MiB** |
| **Mesh Shaders & Barycentrics** | **Native HW Mesh Shaders + `SV_Barycentrics`** (NO `meshemu` `d3d12.dll`) | Emulated via `meshemu` (`d3d12.dll`) |
| **FP16 & VRS** | **FP16 2× native** + **HW VRS** (`vrs_mode=1` on TU116) | FP32 only (`FFX_HALF=0`), no HW VRS |
| **Texture & Mip Guards** | `LARP_TEXTURE_DETAIL=2`, `LARP_KEPT_MIPS_MB=64`, `LARP_THIN_LARGEST_FIRST=1` | `LARP_TEXTURE_DETAIL=1`, `LARP_KEPT_MIPS_MB=96`, `LARP_THIN_LARGEST_FIRST=1` |
| **Host Baseline** | 6C/6T AVX2+FMA CPU · 16–28 GB RAM · PCIe NVMe SSD · NVIDIA Driver `560.94` | Same host baseline |

### Known Failure Modes & Cross-Talk Guardrails (Never Re-Introduce)
- **TDR `nvlddmkm Event ID 153` on 4 GB Turing:** While Event ID 153 alone does not prove a single root cause, primary contributors on 4 GB TU116 are leaving `--card-budget` unset (especially in VR where OpenXR compositor needs headroom — test `2560–3350` MiB), letting background VRAM consumers (e.g., local Ollama models holding ~2.3 GB VRAM) run alongside the game, or pushing render-target / mip budgets into WDDM shared-memory thrashing (`BAR1 = 256 MiB` is a CPU-visible PCIe aperture, not a VRAM subtraction; keep ReBAR / `NvStrapsReBar` strictly operator-gated).
- **Loading `meshemu` on Turing:** Never route TU116 through Pascal's compute mesh-emulation `d3d12.dll`; always use the native HW mesh shader executable.
- **Patch `11`–`14` Runtime Safety Invariants (from Phase-2 Audit):**
  - Keep **`LARP_KEEP_SRV_LAYOUT=0` (opt-in, default OFF)** (`11-v32`): `bracket_in_list()` does not cover unbracketed copies in `dlssfg.rs`/`texture.rs`/`passrec.rs`.
  - Keep **`MVFG_HDR` opt-in** (`12-v33`) and A/B-verify `gather` `16×8` occupancy on TU116 rather than assuming 4 schedulers/SM guarantees optimality.
  - Known v3.6 backlog (`13-v34`): `HostPipeline::corner_vertices` uses `0` both as "uncached" and as native no-`meshemu` result, causing harmless CPU re-queries on `ExecuteIndirect` MESH `max==1` on TU116 native — clean candidate for a dedicated v3.6 sentinel patch (`u32::MAX` / `Option<u32>`).
  - `14-v35` TLS `dstorage.rs` scratch caps at `192 MiB` **system RAM** across 6 workers (not VRAM), with `E_OUTOFMEMORY` fallback.
- **Broken indoor smoke/particles:** Never set `LARP_AMBIENT_SPECULAR_ALPHA=0` (breaks native alpha particle caps; removed in v3.1).
- **Pascal FP16 traps:** Never force `FFX_HALF=1` or FSR Optical Flow FG unconditionally across GP106; gate Turing FP16/VRS fast paths cleanly behind hardware capability checks.
- **Oscillating `LARP_DYN_LOD`:** Keep LOD stable (`1.00`) to avoid geometry pop-in thrashing.

---

## 2. Beautification Strategy Without VRAM Spill (TU116 4 GB)

Prioritize **high visual return / near-zero VRAM cost** improvements:

1. **Lighting, GI & Material Cleanliness (Zero Extra VRAM):**
   - Preserve `LARP_AMBIENT_TEMPORAL=1`, `LARP_EXP_AMBIENT_CLEAN=1`, `LARP_AMBIENT_SPECULAR_BOUND=1`, `LARP_AMBIENT=0.8`, `LARP_AMBIENT_ASIDE=1`, and bounded daytime screen/phone emissive (`1×..4×` from patch `10`).
   - Tune `pascalvodka-aura/ambient-live.txt` carefully (`night=0.28`, `neutral=1.2`, `air=1.5`, `specular=0.08..0.14`, `calm=0.70`, `knee=1.5`, `most=6.5`) for rich nocturnal clarity and clean wet-road reflections without violet spots or clipped highlights.
2. **Crisp Upscaling & Sharpening (Separate Stability vs Beautification Knobs in A/B):**
   - Isolate VRAM stability knobs (`--card-budget 3350`, `LARP_TEXTURE_DETAIL=2`, `LARP_KEPT_MIPS_MB=64`, `LARP_THIN_LARGEST_FIRST=1`) from visual/latency knobs (`LARP_AMBIENT_*`, `LARP_REFLEX=boost`, `LARP_AGILITY=0`, `vrs_mode=1`) so each A/B run attributes deltas cleanly.
   - Flat TU116 baseline: `LARP_UPSCALER=fsr`, `LARP_UPSCALER_SCALE=0.58` (`0.48` A/B fallback; probe up to `0.62–0.67` only if `card_mb <= 3350` and P99 stays flat), `LARP_SHARPENING=0.28`, `LARP_FRAME_GENERATOR=mvfg`, `LARP_FRAME_GENERATION=2x`, `LARP_FG_HUDLESS=1`, `LARP_FG_TURN_RESET=3`, `LARP_REFLEX=boost`.
   - Maintain a zero-ghosting native TAAU alternative (`LARP_UPSCALER=off`, `LARP_RENDER_SCALE=0.50..0.60`) for visual A/B comparisons.
3. **Turing-Native Silicon Wins (FP16 2× + HW VRS):**
   - Test HW VRS (`vrs_mode=1` on TU116 in VR, documented in `docs/TURING-4GB-VR-FIXES.md`) as an **A/B opt-in** by hardware capability — never as a substitute for explicit VRAM budgets (`2560–3350` MiB in VR for OpenXR compositor headroom). Explore conservative coarse-shading masks (sky, distant foliage, volumetrics) that reclaim GPU frame budget for sharper lighting/shadows without hurting UI or character faces.
   - Explore runtime-gated FP16 shader paths in `larp-shader` / `shader-replace` specifically for Turing+ (`SM 6.2+` native 16-bit types), leaving Pascal on exact FP32 paths.
4. **4 GB Budget Discipline & Streaming Smoothness:**
   - Keep NVMe streaming saturated without stalling 6C/6T CPUs: `LARP_KEEP_WORLD_BUDGETS=1`, `LARP_DSTORAGE_STAGING_MB=128`, `LARP_DSTORAGE_WORKERS=6`, `LARP_INFLATE_CACHE_MB=1024`, `LARP_TEXEVENT_THREADS=2`, `LARP_STAGING_IDLE_MS=60000`.
   - Trim VRAM-heavy swamp/water/volumetric/tessellation settings in `pascalvodka-aura/settings-turing-4gb.ini.txt` so shadow quality, materials, and lighting stay crisp inside `3,350 MiB`.

---

## 3. Strict A/B Keep-or-Revert Protocol

Every proposed optimization or beautification change MUST pass this 5-step loop:

1. **Single Atomic Hypothesis:** One patch (`pascalvodka-aura/patches/15-<slug>.patch`) or one isolated profile change. State the exact bottleneck or visual target, expected delta, and rollback path before writing code.
2. **Clean Worktree Verification:** Apply the full patch stack (`01`..`N` + `pace.rs`) in a temporary detached Git worktree at `38f857f` (always removed in `finally`). Run Rust unit tests (`cargo test --locked -p larp-gpu -p larp-hle --lib`) and Python bench tests (`python -B -m unittest discover -s pascalvodka-aura/bench -p "test_*.py" -v`).
3. **Pre-Flight Check:** Confirm zero competing VRAM workloads (no active Ollama models, no browser hardware acceleration bloat) and verify `<GAME_DATA_DIR>` live saves are untouched (benchmark only on an isolated test copy).
4. **Controlled A/B Measurement (`pascalvodka-aura/bench/ab.py`):**
   - Run `LARP_LOG=info` and `LARP_HITCH_MS=1` on identical warm cache, identical save/camera path, ABBA run order, excluding load/menus/screenshots from the timed window.
   - Run `python -B pascalvodka-aura/bench/ab.py A.log B.log --start <S> --end <E> --json`.
   - Verify draw-count variance `< 10%` and pair with lossless before/after screenshots for visual inspection.
5. **Hard Keep-or-Revert Decision Gate:**
   - **KEEP** only if **all** hold:
     - `0` crashes, `0` `nvlddmkm` TDRs (Event ID `153` / `4101`), `0` dropped PSOs (`without a host pipeline = 0`).
     - `card_mb <= 3,350 MiB` (TU116 4 GB) and `<= 5,050 MiB` (GP106 6 GB), with `refused = 0` and `no_room = 0`.
     - Either **(Perf track)** `>= +3%` `sampled_base_fps` OR `>= -10%` `frame_ms.p99` / `largest_delta_ms` with **zero visual regression**, OR **(Beautification track)** clear visual improvement verified in lossless A/B captures with `<= 3%` frametime overhead and **zero VRAM spill**.
   - **REVERT IMMEDIATELY** if any TDR, crash, visual defect (banding, dark faces, broken alpha/smoke, ghosting spike), VRAM ceiling breach, or within-noise result occurs.

---

## 4. Copy-Paste Codex Master Prompt

Use the block below directly with `codex exec` or an interactive Codex session from `<REPO_ROOT>`:

```text
You are an R2R-grade graphics systems engineer working inside <REPO_ROOT> on a dedicated feature branch (NEVER commit to `main`, NEVER run `git push`, NEVER touch live user saves or hash-pinned portable runtime folders).

MISSION:
Continue optimizing and visually beautifying the Vanguard v3.5+ stack (rebased on CheatoOfficial/pascalvodka v0.8.1 @ 38f857f, patches 01..14 + pace.rs) for Dual-Silicon NVIDIA GPUs:
- Primary Target: NVIDIA GeForce GTX 1650 SUPER 4 GB (Turing TU116, 4096 MiB GDDR6, BAR1 256 MiB ReBAR OFF, Native HW Mesh Shaders, SV_Barycentrics, FP16 2x, HW VRS, hard `--card-budget 3350`).
- Protected Baseline: NVIDIA GeForce GTX 1060 6 GB (Pascal GP106, `meshemu` d3d12.dll, FP32 / FFX_HALF=0, `--card-budget 4850..5050`).

MANDATORY CONTEXT FILES TO READ FIRST:
- SECURITY.md
- pascalvodka-aura/VANGUARD-3.md
- pascalvodka-aura/README.md
- pascalvodka-aura/Jugar-GTX1650S-4GB-Turing.cmd
- pascalvodka-aura/settings-turing-4gb.ini.txt
- pascalvodka-aura/ambient-live.txt
- pascalvodka-aura/bench/README.md
- docs/TURING-4GB-VR-FIXES.md

HARD INVARIANTS:
1. Open-source text-only repo: zero proprietary assets, binaries, keys, PII, local machine paths, or `.pyc`/`__pycache__` (always run `python -B`).
2. Never route Turing TU116 through `meshemu` `d3d12.dll`; never break Pascal GP106 compatibility (runtime-gate any FP16/VRS/mesh-native optimization).
3. Never set `LARP_AMBIENT_SPECULAR_ALPHA=0`, never uncap VR `--card-budget` on 4 GB cards, and never introduce oscillating `LARP_DYN_LOD`.
4. Every PowerShell maintenance script must support `-WhatIf` and stay Windows PowerShell 5.1 + pwsh 7 compatible (in PS 5.1 avoid `&&`).
5. Validate every patch in a clean temporary detached git worktree at `38f857f` (always removed in `finally`) with `git apply --check` + `git apply`, Rust unit tests, and `python -B -m unittest discover -s pascalvodka-aura/bench -p "test_*.py" -v`.

WORKFLOW (STRICT A/B KEEP-OR-REVERT):
1. Audit the current patch stack (`01`..`14`), shaders, and Turing 4 GB profile to propose ONE concrete, high-leverage beautification or frame-pacing/VRAM improvement (e.g., Turing FP16 compute path, selective HW VRS mask, ambient/specular cleanliness, or D3D12 residency/barrier reduction that preserves `card_mb <= 3350 MiB`).
2. Implement the change cleanly as a minimal, self-contained patch or profile update with unit tests covering edge cases.
3. Run the full Deterministic Gate (clean worktree apply, unit tests, `-WhatIf` script checks, zero-PII & zero-`.pyc` leak scan).
4. Provide exact A/B measurement instructions using `pascalvodka-aura/bench/ab.py` (ABBA order, pre-flight check that VRAM consumers like Ollama are stopped, `<10%` draw variance, paired lossless screenshots) and explicit KEEP / REVERT thresholds:
   - KEEP iff: 0 crashes, 0 TDR (nvlddmkm 153), 0 dropped PSOs, `card_mb <= 3350 MiB` (TU116) / `<= 5050 MiB` (GP106), `refused=0`, AND verifiable visual gain (<=3% cost) or >=3% base FPS / >=10% P99 win.
   - REVERT otherwise.
```
