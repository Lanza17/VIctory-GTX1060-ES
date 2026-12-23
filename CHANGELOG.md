# Changelog — VIctory-GTX1060-ES

All notable changes for the **Vanguard** PascalVODKA series (`CheatoOfficial/pascalvodka v0.8.1 @ 38f857fd`) are documented below.
This repository distributes open-source text-only patches, launchers, profiles, and verification tooling under **GPL-3.0-or-later**.

---

## [v3.5 Dual-Silicon R2R] — 2026-12-23 (`feat/r2r-swarm-turing-4gb` @ `797cf06`, unreleased / no push)

Dual-Silicon R2R expansion adding first-class **NVIDIA GeForce GTX 1650 SUPER 4 GB (Turing TU116)** support alongside the verified **GTX 1060 6 GB (Pascal GP106)** baseline, integrating and auditing patches **`11`–`14`** (`v3.2`–`v3.5`).

### Patch Stack (`11`–`14`, verified `14/14` on clean `38f857fd` worktree + `pace.rs`)
- **`v3.2` — [`11-vanguard-v32-dcc-offlock-guards.patch`](pascalvodka-aura/patches/11-vanguard-v32-dcc-offlock-guards.patch)**:
  - Opt-in `LARP_KEEP_SRV_LAYOUT=1` (default **`0`/OFF**; `larpcity/larp #5502`) to preserve DCC/HTILE compression with explicit command-list bracketing (`bracket_in_list`).
  - Lock-free retained buffer view slots (`is_buffer` / `buffer_held`, `larpcity/larp #6652`).
  - Off-lock 16 MiB slab `CreateHeap`/drop (`ownedslab.rs`, `larpcity/larp #6433`) with atomic `Counts::reserved` burst cap.
  - D3D12 spec guards (`#6533`, `#4404`) and 16-slot 128 B-aligned sharded draw/dispatch counters.
- **`v3.3` — [`12-vanguard-v33-ambient-mvfg-gp106.patch`](pascalvodka-aura/patches/12-vanguard-v33-ambient-mvfg-gp106.patch)**:
  - Standard `cs_5_1` shaders (safe on both GP106 and TU116 despite historic filename).
  - Ambient GI `POINT_Z_BASE` depth cache (`+225 KiB` VRAM), 256-thread `groupshared` `mean()`, and `16×8` `gather()` dispatch.
  - MVFG scalar 3×3 `prep` pass (zero `dcl_indexableTemp` register spill), compile-time `MVFG_HDR` SDR/HDR split (keep HDR opt-in), and batched 6-barrier history copies.
- **`v3.4` — [`13-vanguard-v34-meshemu-batch-alias-guards.patch`](pascalvodka-aura/patches/13-vanguard-v34-meshemu-batch-alias-guards.patch)**:
  - Universal `Read::host_access()` `orders_indirect` recalculation + `AliasCopyState`/`write_epoch` (`larpcity/larp #6697`).
  - `meshemu` batching (`JOBS=1024`, `SOURCES=8`, lazy O(1) `FastMap`, sharded `DRAWN_SHARDED`) for Pascal GP106; automatically dormant via `OnceLock` on native HW Mesh Shader Turing TU116.
- **`v3.5` — [`14-vanguard-v35-targeted-barriers-queue-dstorage.patch`](pascalvodka-aura/patches/14-vanguard-v35-targeted-barriers-queue-dstorage.patch)**:
  - Targeted `D3D12_BARRIER_TYPE_BUFFER` barriers (`copy_owned`, `owned_footprint_source`, `read_back`, `meshemu::Batch`) preserving GPU L2 cache (`1.5 MiB` GP106 / `1 MiB` TU116) + `pooled_copy_buffer`.
  - Command-queue submission coalescing (`queue.rs` `coalesce_ready_runs`).
  - Thread-local DirectStorage scratch buffers (`dstorage.rs`, `16 MiB` retain cap/slot = up to `192 MiB` system **RAM** across 6 workers, fallible `E_OUTOFMEMORY` allocation).

### Turing TU116 4 GB Profiles, Docs & R2R Governance
- **Added [`pascalvodka-aura/Jugar-GTX1650S-4GB-Turing.cmd`](pascalvodka-aura/Jugar-GTX1650S-4GB-Turing.cmd)**: Native HW Mesh Shaders Flat launcher (explicit anti-`meshemu` `d3d12.dll` check), cleanly separating Block A (4 GB VRAM stability: `--card-budget 3350`, `LARP_TEXTURE_DETAIL=2`, `LARP_KEPT_MIPS_MB=64`, `LARP_THIN_LARGEST_FIRST=1`, `LARP_KEEP_SRV_LAYOUT=0`) from Block B (beautification/latency A/B knobs), plus a non-destructive Ollama/VRAM pre-flight warning.
- **Added [`pascalvodka-aura/settings-turing-4gb.ini.txt`](pascalvodka-aura/settings-turing-4gb.ini.txt)**: 46/46 schema-verified `[untested]` keys balancing visual clarity (shadows/lighting/materials) inside 4 GB VRAM.
- **Added [`docs/TURING-4GB-VR-FIXES.md`](docs/TURING-4GB-VR-FIXES.md)**: Audited line-by-line patch guide for VR `Portable.ps1` (line 244 missing VR `--card-budget`, lines 189–193 `vrs_mode=0` on `GTX-TURING`, non-destructive Ollama check, operator-gated ReBAR notes, and `tools\Bin.sha256` re-index procedure).
- **Added [`docs/CODEX-MASTER-PROMPT-TURING-4GB.md`](docs/CODEX-MASTER-PROMPT-TURING-4GB.md)**: Zero-PII reproducible Master Prompt for Codex A/B optimization & beautification loops without VRAM spill or TDR 153.
- **Added [`SECURITY.md`](SECURITY.md), [`RELEASE.nfo`](RELEASE.nfo), [`SHA256SUMS`](SHA256SUMS)** and operational PowerShell `-WhatIf` scripts (`scripts/Rollback-Total.ps1`, `scripts/Bootstrap-SwarmAgents.ps1`).
- **Updated [`pascalvodka-aura/VANGUARD-3.md`](pascalvodka-aura/VANGUARD-3.md) & [`pascalvodka-aura/README.md`](pascalvodka-aura/README.md)** with `14/14` worktree verification and Dual-Silicon (Pascal 6 GB vs Turing 4 GB) guidance.

### Deterministic Gate Verification
- Clean detached worktree apply (`38f857fd` + `pace.rs`): **`14/14` PASS** (`37` files, `+4658 / -742`, temp worktree removed).
- Python bench unit tests (`python -B -m unittest discover -s pascalvodka-aura/bench -p "test_*.py" -v`): **`5/5` PASS** (`0` `.pyc` / `__pycache__`).
- `Rollback-Total.ps1 -WhatIf` & `Bootstrap-SwarmAgents.ps1 -WhatIf -IncludeProfilers`: **PASS (`exit 0`)**.
- Zero PII / zero personal paths across tracked/release files; `main` branch, external saves, and portable `Bin.sha256` untouched. Live v3.5 TU116 A/B runs and full Rust `cargo test` remain operator-gated next steps.

---

## [v3.1] — Commit `797cf06` (Vanguard Pascal 3.1)

- **Added [`10-vanguard-v31-rdna-emissive.patch`](pascalvodka-aura/patches/10-vanguard-v31-rdna-emissive.patch)**:
  - Sharded FIFO texture event worker pool (`texevents.rs`, ported from `VGLALALA/vodka-rdna #80`, `LARP_TEXEVENT_THREADS=2` on 6C/6T).
  - 60-second upload staging arena retention (`staging.rs`, `LARP_STAGING_IDLE_MS=60000`) preventing pause/menu/district arena churn.
  - Opt-in adaptive wait spin (`waits.rs`, `LARP_WAIT_SPIN_US`, default `0`, capped at `200 µs`, `vodka-rdna #79`).
  - Bounded daytime screen/phone emissive gain (`1×..4×`, `by_hash/code.rs`) preventing whiteout in daylight.
- **Fixed indoor smoke/alpha particles**: Removed `LARP_AMBIENT_SPECULAR_ALPHA=0` from launchers (`nogueiraaaabb/aura fc74200`).
- **Verified live on GTX 1060 6 GB (`2560×1080` 21:9, `FSR 0.48`, `MVFG 2x`, `--card-budget 5050`)**: `27.5–28.2 FPS` base (`~56 FPS` MVFG) indoor, `20.5 FPS` base @ `3,600 draws`, `4,848 / 5,050 MiB` VRAM, `0` drops, `0` crashes, `0` TDRs; `10/10` patches + Rust/Python tests OK.

---

## [v3.0] — Commit `0ca5ba1` (Vanguard Pascal 3.0)

- Integrated lossless Codex experimental patches [`07-vanguard-corner.patch`](pascalvodka-aura/patches/experimentales/07-vanguard-corner.patch), [`08-vanguard-compare.patch`](pascalvodka-aura/patches/experimentales/08-vanguard-compare.patch) (`larpcity/larp #3392`), and [`09-vanguard-water.patch`](pascalvodka-aura/patches/experimentales/09-vanguard-water.patch) (`+30.5%` faster swamp volumetric water predicate), plus updated `02-mouselook-no-freeze.patch`.
- Integrated upstream anti-freeze fix `larpcity/larp #6659` (`yield_now()` replacing `park(1 ms)` in `06-vanguard-anti-popin-streaming.patch`, eliminating `0.5–4.0 s` Windows stalls).
- Added 20-key GPU profile [`pascalvodka-aura/settings-pantano-ciudad-gtx1060.ini.txt`](pascalvodka-aura/settings-pantano-ciudad-gtx1060.ini.txt) for dense swamp flora and downtown city scenes.
- Added standalone A/B telemetry & water-mask verification suite (`pascalvodka-aura/bench/ab.py`, `test_ab.py`, `test_water.py`).
- **Verified live on GTX 1060 6 GB**: `21.6 FPS` base (`~43 FPS` MVFG 2x) @ `2,939 draws` (`+47%` vs `v2.8`), `18.9–19.1 FPS` base @ `4.4k draws` (`largest delta 3.1 ms`), `11.1 FPS` in `10,231`-draw spikes (`+50%` vs `v2.9`), `0` crashes, `0` TDRs.

---

## [v2.9 – v2.9.3] — Commits `c966561` → `ea2f0d2` (Vanguard Pascal Anti-Pop-In & Stability)

- **`v2.9` (`c966561`) — High-Speed Anti-Pop-In Overhaul (`04` + `06`)**:
  - `LARP_KEEP_WORLD_BUDGETS=1` (`pager.rs`): preserves world/geometry categories `1..9` at 100% Xbox Series S budgets (`417 MB` RAM) while scaling only category `0` textures for 6 GB VRAM.
  - Dual-tier 6-core DirectStorage decompression (`3 NORMAL` + `3 BELOW_NORMAL` workers) + `4×` staging (`128 MiB`) + persistent NVMe ZLIB cache (`LARP_DSTORAGE_CACHE_ZLIB=1`, `LARP_INFLATE_CACHE_MB=1024`).
  - Backported `larpcity/larp #3700` (fast full-heap D3D12MA rejection) and `#6555` (AVX2 `MOVNTDQA` write-combined mip reads); fixed LOD `1.00` (removed oscillating `LARP_DYN_LOD`).
  - **Measured live**: frame spikes cut `504.2 ms → 99.6 ms` (`5×`), frame-to-frame jitter `437.1 ms → 4.3–6.2 ms` (`70×`), `0` crashes/TDRs.
- **`v2.9.1` (`d0b1ecc`)**: Recovered `2.2×` FPS on GTX 1060 by keeping VRAM `< 5 GB` (eliminating PCIe paging) with adaptive shadows and `FSR 0.52`.
- **`v2.9.2` (`e21ea90`)**: Long-session 6 GB anti-TDR tuning (`--card-budget 4850`, `LARP_KEPT_MIPS_MB=96`, 48 GB cache) + opt-in `Fix-AntiCrash-TDR-10s-ADMIN.cmd`.
- **`v2.9.3` (`ea2f0d2`)**: Extra stable FPS tuning (`SKIP_SHADOW_MESH=all`, `FSR 0.48` + sharpening `0.28`, balanced ped/vehicle density `0.35/0.38`) and text-only repo baseline cleanup (`64d0913`).
