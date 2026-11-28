# 🔬 Detalle Técnico de Optimizaciones (Olas 1 a 5)

Este documento registra cada cambio de código y ajuste de runtime verificado sobre **NVIDIA GeForce GTX 1060 6 GB (Pascal GP106)** + **Intel Core i5-8400 (6C/6T)** + **20 GB RAM** (y perfil **16 GB RAM + Pagefile**).

## 1. Arquitectura de las 5 Olas

### Ola 1 — Base Pascal 6 GB VRAM (`VIctory-LITE v4` sobre `GabeGTA6`)
- `crates/victory-formats/src/bcpack.rs`: corrección de rotación en descompresión BC7.
- `crates/victory-gpu/src/compose.rs`: nitidez CAS de 5 taps (`VICTORY_SHARPEN`) y elevación suave de sombras en planos oscuros (`VICTORY_SHADOW_LIFT`) únicamente sobre la capa 3D (nunca sobre el HUD).
- `crates/victory-gpu/src/pipeline/make.rs`: skip de `CopyForBVHUpdate` cuando `VICTORY_BVH_BUILDER=0`.
- `crates/victory-gpu/src/resource.rs` & `texture.rs`: límites independientes para texturas albedo (`VICTORY_TEXTURE_MAX_DIM=512`) y auxiliares (`VICTORY_TEXTURE_MAX_DIM_AUX=256`), más limpieza de render targets/UAVs huérfanos (`VICTORY_TARGET_SWEEP=1`).
- `crates/victory-gpu/src/pool.rs`: bloques de pool de `16 MiB` (`VICTORY_POOL_BLOCK_MB=16`) y liberación de spares al pasar del 92% de presupuesto VRAM.

### Ola 2 — Eliminación de tirones de 6 segundos (`Hydra` + `NVIDIA-Lite` + `RTX3060`)
- `crates/victory-gpu/src/pipeline.rs` & `pipeline/host.rs`: caché DXIL acotada (`VICTORY_DXIL_CACHE_MB=16`).
- `crates/victory-gpu/src/host/prelude_pool.rs`: reutilización de command lists de preludio (`VICTORY_PRELUDE_POOL=1`).
- `crates/victory-gpu/src/descriptor.rs` & `descriptor/host.rs`: sincronización fina (`VICTORY_SYNC_FINE=1`) y `VICTORY_KEEP_LIST_VIEWS=1`.
- `crates/victory-gpu/src/land.rs`: `VICTORY_LAND_SKIP=1` por defecto.
- `crates/victory-gpu/src/list/thin.rs`: tope `BACKS_MAX=64` para evitar retención ilimitada de listas cerradas.
- **Resultado medido:** peor espera de `MakeResident` reducida **50×** (`6,028.2 ms → 121.4 ms`).

### Ola 3 — AVX2 nativo + Streaming rápido (`Victory-4080Super` + `RTX3060`)
- Compilación nativa `-C target-cpu=native` (AVX2 + FMA + BMI2 + POPCNT).
- `crates/victory-gpu/src/draw.rs` & `list.rs`: `VICTORY_SKIP_IDLE_SYNCS=2`.
- `crates/victory-gpu/src/descriptor/host.rs`: prioridad a texturas parcialmente mostradas y despertar inmediato (`TextureQueue::wake()`), bajando la mediana de carga tras llegada a memoria de `<16,000 ms` a `<250 ms`.

### Ola 4 — Supervivencia en 16–20 GB RAM (`ScarlettPort @ 745d6f3`)
- `crates/victory-gpu/src/residency.rs`: estado `commit_tight()` con histéresis (activa >85% del límite de commit de Windows, desactiva <80%).
- `crates/victory-gpu/src/list.rs`: reduce el pool de host-lists inactivas de `512 → 32` bajo presión de commit (~350 MB menos de commit).
- `crates/victory-gpu/src/resource.rs`, `watch.rs` & `crates/victory-hle/src/modules/xmem.rs`: olvida entradas muertas de `PLACED_TEXTURES` al liberar/desmapear memoria (incluyendo `XMemFreeDefault` 32-bit).
- `crates/victory-gpu/src/shadow.rs`: `VICTORY_FREED_COPIES=drop` suelta copias sombra no referenciadas apenas el juego libera la memoria.
- **Resultado medido:** peor `MakeResident` bajó a **`61.7 ms`**; RAM del sistema bajó de `19.3 GiB` a **`17.3–18.4 GiB`**.

### Ola 5 — CPU 6 núcleos + GPU Pascal (`VIctory-Neo` + `Hydra` + Auditoría RAGE 9)
- `crates/victory-gpu/src/watch.rs`: `K32QueryWorkingSetEx` de 1 página (`VICTORY_PAGE_ASK=1`) en lugar de `VirtualQuery` sobre regiones de cientos de MB (**~6× menos CPU en write-faults**).
- `crates/victory-gpu/src/host.rs`: 32 colas por hilo en `RETIRED` y espera sin bloqueo global `wait_for_slots` (`VICTORY_DYNAMIC_WAIT=1`).
- `crates/victory-loader/src/engine.rs`: control de resolución de sombras (`VICTORY_LOW_SHADOWS=2` → `1024px`) y volumétricos (`VICTORY_LOW_VOLUMETRIC=1` → `128px`).
- **Aprovechamiento de GDDR5 libre:** al liberar VRAM en Olas 1–4 (`3.9 / 5.0 GiB`), subir `VICTORY_CARD_WINDOWS_MB` a `1024` movió geometría y constantes calientes del bus PCIe (~10 GB/s) a la GDDR5 de la GTX 1060 (192 GB/s), bajando `GPU ms` de `140–186 ms` a **`84.9–99.4 ms`**.
- **Skips quirúrgicos seguros (`VICTORY_SKIP_NAMES`):** recorte de casters de sombras (`CascadeShadows`, `ParaboloidShadows`, `PS_shadow_`), volumétricos 3D, SSR raymarched, espejos planares, charcos, bloom, DOF y `CS_ProjDecalReduceClassification` (149 barreras Wave64), manteniendo **intactos** `CS_ClearShadowMask`, `CS_GenerateShadowMasks`, `CS_DenoiseShadowMask`, `CS_ScreenProbes_TemporalResolve`, `CS_CacheScreenSpaceRadiance`, `CS_GatherRaymarchedLocalLights`, `CS_SSSResolve` y `Alpha`.

## 2. Regresiones medidas y descartadas (lecciones aprendidas)
- **`VICTORY_CARD_BUFFERS_MIN_KB=64` + `VICTORY_WINDOW_KB=1024` + `VICTORY_KEEP_FREED=0` + `VICTORY_RIPE_BLOCKS=0`:** en benchmark real de 485 s dispararon `MakeResident` de `14,000` llamadas (`61.7 ms` máx.) a `91,400` llamadas (`6,201 ms` máx.). Descartados; el punto dulce en GTX 1060 es `MIN_KB=256`, ventanas de `4096 KB` y `commit_tight()` dinámico.
- **Saltear `CS_GenerateShadowMasks` / `CS_ScreenProbes_TemporalResolve` / `PS_AlphaPrepass`:** provoca manchas verdes/negras en personajes y paredes. **Nunca** se saltean en este fork.
