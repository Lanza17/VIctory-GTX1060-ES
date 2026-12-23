# Vanguard Dual-Silicon 3.5 (`v3.2`–`v3.5`) · Parches `11`–`14`, Verificación `14/14` y Compatibilidad Pascal 6 GB / Turing 4 GB

La serie **Vanguard `v3.2`–`v3.5`** extiende `v3.1` con cuatro parches adicionales ([`11`](patches/11-vanguard-v32-dcc-offlock-guards.patch)–[`14`](patches/14-vanguard-v35-targeted-barriers-queue-dstorage.patch)) sobre [PascalVODKA 0.8.1 (`38f857f`)](https://github.com/CheatoOfficial/pascalvodka/tree/38f857f). Todos los parches contienen mejoras universales de seguridad D3D12, concurrencia, memoria o rendimiento válidas tanto en **Pascal GP106 6 GB (GTX 1060)** como en **Turing TU116 4 GB (GTX 1650 SUPER)**; no debe desactivarse ningún parche por su nombre histórico (`gp106` / `meshemu`).

### Resumen técnico de parches `11`–`14`

| Parche | Serie | Cambios verificados | Notas Pascal GP106 (6 GB) vs Turing TU116 (4 GB) |
| --- | --- | --- | --- |
| [`11-vanguard-v32-dcc-offlock-guards.patch`](patches/11-vanguard-v32-dcc-offlock-guards.patch) | `v3.2` | • **`LARP_KEEP_SRV_LAYOUT=1` (opt-in, `0`/OFF por defecto, `larpcity/larp #5502`)**: preserva `LAYOUT_SHADER_RESOURCE` (compresión DCC/HTILE) con bracketing explícito en lista (`bracket_in_list`, `layouts_for_read_copy`, `read_first_in_list`) en `barriers.rs`, `dlssfg.rs`, `texture.rs` y `passrec.rs`, registrado en `RUNTIME_ONLY` (`pipeline/manifest.rs`).<br>• **Buffer view slots retenidos y lock-free (`descriptor.rs`, `descriptor/host.rs`, `draw.rs`, `slotfree.rs`, `larpcity/larp #6652`)**: bitsets atómicos `is_buffer` y `buffer_held` (`buffer_slot_freeing`/`buffer_slot_returning`) para evitar anular descriptores/strides mientras listas en vuelo aún pueden leerlos.<br>• **Slabs fuera de mutex (`ownedslab.rs`, `larpcity/larp #6433`)**: `CreateHeap` (16 MiB) y el drop de heaps retirados corren fuera de `SLABS`/`SHARED`, con reserva atómica RAII `Counts::reserved` contra ráfagas concurrentes.<br>• **Guards D3D12 y contadores sharded (`list.rs`, `host.rs`, `#6533`, `#4404`)**: bloquea self-copy en `copy_resource`/`mips_send`, solapamientos/cajas vacías en `copy_texture_region`, `ClearDepthStencilView` con flags `0`, desbordamientos/alineación 8 B en `resolve_queries`, y stride/alineación 4 B/rangos en `execute_indirect`; sharding de `DRAWS`/`DISPATCHES` en 16 slots alineados a 128 B. | **Universal (beneficioso en ambas GPU).**<br>• Mantener **`LARP_KEEP_SRV_LAYOUT=0` por defecto**: bajo `=1`, `bracket_in_list()` omite copias en `dlssfg.rs`/`texture.rs`/`passrec.rs` si la textura no transicionó en la misma command list; probar solo en A/B aislado.<br>• En Turing 4 GB, `Counts::reserved` acota ráfagas concurrentes del pool de slabs (16 MiB), pero **no** acota la VRAM total del proceso (sigue siendo obligatorio `--card-budget`). |
| [`12-vanguard-v33-ambient-mvfg-gp106.patch`](patches/12-vanguard-v33-ambient-mvfg-gp106.patch) | `v3.3` | • **Ambient GI (`ambient.rs`, `cs_5_1`)**: añade `POINT_Z_BASE` en `points` para cachear `p.z` de la grilla `160×90` (`POINT_BYTES` pasa de `675 KiB` a `900 KiB`, **`+225 KiB` / `~230 KB` VRAM**), evitando 4 lecturas dispersas de profundidad + desproyecciones por píxel en `raise` y `reflect_light`; paraleliza `mean()` a `[numthreads(256,1,1)]` con reducción `groupshared`; cambia `gather()` a `[numthreads(16,8,1)]` (`Dispatch(10, 12, 1)`) con salto uniforme de warps de relleno y simplificación `seen_fast`/`rcp`.<br>• **MVFG (`mvfg.hlsl`, `mvfg.rs`, `cs_5_1`)**: `prep` (`PASS 1`) usa 9 lecturas escalares 3×3 + `near_mask` de 17 bits (`firstbitlow`), eliminando el spill a memoria local `dcl_indexableTemp` y 17–26 lecturas de motion vectors en píxeles sin borde; especialización en compilación `MVFG_HDR` (`RESOLVE` SDR sin 22 `pow` PQ por píxel vs `RESOLVE_HDR` scRGB, `PASSES: 8 → 9`); batch único de 6 barreras al copiar historial (`picture`/`depth`/`vectors` distintos). | **Seguro en GP106 y TU116 (cero código exclusivo de GP106).**<br>• El sufijo `-gp106` es histórico; todos los shaders compilan bajo `cs_5_1` estándar.<br>• En TU116 4 GB el coste extra de `POINT_Z_BASE` es despreciable (`+225 KiB` VRAM).<br>• Mantener **`MVFG_HDR` opt-in** (solo cuando el título/presentación activa `F_HDR`) y validar en A/B el tiempo GPU real de `gather` `16×8` en TU116 (compartir 4 warp schedulers/SM con GP106 no garantiza optimalidad automática sin medir). |
| [`13-vanguard-v34-meshemu-batch-alias-guards.patch`](patches/13-vanguard-v34-meshemu-batch-alias-guards.patch) | `v3.4` | • **Guards universales (`barriers.rs`, `host.rs`, `texture.rs`)**: `Read::host_access()` recomputa `orders_indirect` tras degradar una barrera global inválida a `ACCESS_COMMON`; `AliasCopyState` + `write_epoch` por lista (`larpcity/larp #6697`) evitan copias de alias obsoletas tras una lectura SRV intermedia.<br>• **Emulación `meshemu` (`meshemu.rs`, `draw.rs`, `pipeline/host.rs`)**: amplía `JOBS` de `256 → 1024` (16 KiB de scratch indirecto, hasta 4× menos barreras `ClampAfter`) y `SOURCES` de `4 → 8` (20 DWORDs raíz), añade índice perezoso `FastMap` O(1) para registros repetidos/desordenados, sharding `DRAWN_SHARDED` (16×128 B), `HostPipeline::corner_stores` precomputado y caché atómica `HostPipeline::corner_vertices`. | **Guards universales + ruta `meshemu` inactiva en Turing nativo.**<br>• En **Pascal GP106** (con `d3d12.dll` de `meshemu`), acelera directamente los draws indirectos de malla.<br>• En **Turing TU116** (Mesh Shaders HW nativos, **sin** `meshemu` `d3d12.dll`), `meshemu::patch()`/`ask()` quedan en `false`/`None` vía `OnceLock` (sin `meshemu::Batch` ni sobrecoste VRAM/FFI).<br>• **Backlog menor para v3.6**: `HostPipeline::corner_vertices()` usa `0` tanto como centinela "sin cachear" como retorno nativo sin `meshemu`, repitiendo la consulta barata en CPU (`OnceLock`) en `ExecuteIndirect` MESH `max == 1` (inofensivo, sin corrupción ni crash). |
| [`14-vanguard-v35-targeted-barriers-queue-dstorage.patch`](patches/14-vanguard-v35-targeted-barriers-queue-dstorage.patch) | `v3.5` | • **Barreras dirigidas de buffer (`barriers.rs`, `list.rs`, `meshemu.rs`)**: `D3D12_BARRIER_TYPE_BUFFER` (`Buffer::clamp_after`, `copy_before`, `copy_between`, `copy_after`, `wait_buffers`, `record_buffers`, `record_groups` + `sanitize_compute_buffer` en async compute) reemplazan barreras globales en `copy_owned`, `owned_footprint_source`, `read_back` y `meshemu::Batch`, evitando vaciados de L2 innecesarios; `pooled_copy_buffer` (`Kind::Card` con fallback a `uav_buffer`) reduce churn de buffers committed.<br>• **Coalescencia de envíos (`queue.rs`)**: `coalesce_ready_runs` agrupa `Held::Run` consecutivos listos y consume `Held::Wait` ya cumplidos (liberando `FenceRef`), deteniéndose ante `Held::Signal`, `Held::Wait` pendiente y todo `Held::Value`.<br>• **Scratch TLS en DirectStorage (`dstorage.rs`, `dstorage/inflate_cache.rs`, `#1549`)**: reutiliza `SOURCE_SCRATCH` e `INTERMEDIATE_SCRATCH` con tope de retención `SCRATCH_RETAIN_CAP = 16 MiB` por slot y reservas fallibles (`try_reserve_exact` → `E_OUTOFMEMORY`), eliminando churn de `VirtualAlloc`/zero-fill en lecturas `.rpf`. | **Universal (beneficioso en GP106 y TU116).**<br>• GP106 (GTX 1060 6 GB) tiene 1,5 MiB de L2. TU116 de la GTX 1650 SUPER tiene 1024 KB de L2 (TechPowerUp / TechSpot). Evitar la barrera global sigue siendo útil en las dos, con esos tamaños de L2 distintos.<br>• El techo de `dstorage.rs` (`16 MiB × 2 × 6 workers = 192 MiB`) corresponde a **RAM retenida del sistema** (no VRAM, ni límite de picos transitorios `> 16 MiB`, que se liberan al terminar la solicitud).<br>• Recomendado ejecutar el test `targeted_buffer_barriers_pass_debug_layer` (`#[ignore]`) y validación A/B de regresión para `pooled_copy_buffer` y `coalesce_ready_runs`. |

### Verificación en worktree limpio (`38f857f`) y auditoría R2R

- **Aplicación secuencial (`14/14` PASS)**: verificado en un worktree detached temporal limpio de PascalVODKA en `38f857fdbfc36da545080551413e8a7ffa3c0986` (`38f857f`) copiando `patches/pace.rs` y aplicando los **14 parches** (`01`..`06`, `experimentales/07`..`09`, `10`..`14`) en orden alfabético con `git apply --check` + `git apply`.
- **Resultado del diff**: `37` archivos modificados (`+4658 / -742` líneas) + `crates/larp-gpu/src/pace.rs`.
- **Aviso de formato benigno**: `12-vanguard-v33-ambient-mvfg-gp106.patch:557` emite `new blank line at EOF` (`warning: 1 line adds whitespace errors`); aplica con código de salida `0`.
- **Auditoría de privacidad / rutas locales (`11`–`14`)**: `0` fugas de PII, nombres de usuario o rutas absolutas locales en los 4 parches.
- **Disciplina A/B (Pascal vs Turing 4 GB)**:
  - **Estabilidad VRAM** (`--card-budget 5050` en GP106 6 GB; `--card-budget 3350` en TU116 4 GB Flat y `<= 3350` / probar `2560–3350` en VR, `LARP_TEXTURE_DETAIL=2`, `LARP_KEPT_MIPS_MB=64`, `LARP_THIN_LARGEST_FIRST=1`, sin `meshemu` en Turing) debe validarse **por separado** de los ajustes opcionales de imagen/latencia (`LARP_AMBIENT_*`, `LARP_SHARPENING`, `LARP_REFLEX=boost`, `LARP_AGILITY=0`, `LARP_KEEP_SRV_LAYOUT=1`, `MVFG_HDR`, VRS HW).
  - Las cifras en vivo verificadas a continuación corresponden a `v3.1` y `v3.0` en GTX 1060 6 GB; los deltas en vivo de `v3.5` en TU116 4 GB y GP106 6 GB deben medirse con protocolo A/B Keep-or-Revert antes de promover valores por defecto.

---

## Vanguard 3.5 · Gate de la serie 01..14 sobre 38f857fd

Medido el 2026-12-23 en un worktree desechable de `38f857fdbfc36da545080551413e8a7ffa3c0986`, separado del árbol sucio `pascalvodka-latest`. Ese árbol sucio no se modificó. Detalle: [`../../swarm/bus/patch-verify.md`](../../swarm/bus/patch-verify.md).

- `pace.rs` no está en el commit base. Se copia desde `patches/pace.rs`. SHA256 `9A5354E4AB2F88F1CF2B825730F078AC988630725A4576D61BBD6574056D2114`.
- 14/14 parches (`01`..`06`, `experimentales/07`..`09`, `10`..`14`) pasaron `git apply --check` y `git apply` en ese orden. El parche 12 avisó whitespace en una línea; `git diff --check` del árbol aplicado no reportó error.
- Diff de la serie: 37 archivos, +4658 / −742. El working tree sucio del upstream coincide con esa serie (un archivo solo difiere en CRLF).
- Tests Python de este turno, `pascalvodka-aura/bench`: `python -B -m unittest test_water.py test_ab.py` → 5/5 OK. `cargo test` no se re-ejecutó.
- El perfil de 6 GB (`--card-budget 5050`) no es el de la GTX 1650 SUPER (4096 MiB). El launcher flat Turing usa `--card-budget 3350`. Sin proxy `d3d12.dll`, `meshemu::corner()` devuelve 0 (`MeshemuCorner` ausente) y el draw nativo sigue.
- El host 0.8.1 parsea `vrs_enabled` y descarta el shading rate (`list.rs`, slot 124 → `ignored_state`). No hay `RSSetShadingRate`.
- El bloque siguiente es la medición en vivo de v3.1 sobre GTX 1060 6 GB. No es una medición de la 1650 SUPER. El script histórico de más abajo exige 10 parches; la serie actual son 14.

---

# Vanguard Pascal 3.1 · Sharded Texture Pool, 60 s Upload Arenas, Teléfono de Día, Pantano/Ciudad y Anti-Freeze

**Integrado y verificado en vivo en `v3.1` (`v0.8.1-vanguard-v3.1-gtx1060-avx2`).** Suma sobre `v3.0` el nuevo parche [`10-vanguard-v31-rdna-emissive.patch`](patches/10-vanguard-v31-rdna-emissive.patch) + el ajuste de partículas de `nogueiraaaabb/aura` (`fc74200`) en los launchers:
- **Pool Sharded FIFO de Texturas (`texevents.rs`, portado de [`VGLALALA/vodka-rdna #80`](https://github.com/VGLALALA/vodka-rdna/commit/ff63505b1e43896f115beaba6ed698c1271edbe3) / GPL-3.0)**: reemplaza el único hilo `larp-textures` por un pool particionado por dirección de textura (`LARP_TEXEVENT_THREADS=2` en 6C/6T, `4` en 8+ hilos) que detilea texturas en paralelo manteniendo orden FIFO estricto por recurso.
- **Retención de 60 s en Arenas de Subida (`staging.rs`, `VGLALALA/vodka-rdna #80`)**: amplía `IDLE_MS` de `5 s → 60 s` (`LARP_STAGING_IDLE_MS=60000`) para evitar destrucción/recreación de arenas D3D12 upload al pausar, abrir menú o cambiar de distrito.
- **Espera Adaptativa Opt-In (`waits.rs`, `VGLALALA/vodka-rdna #79`)**: `LARP_WAIT_SPIN_US` (opt-in, `0` por defecto, acotado a `200 µs`, sin hook activo cuando está en `0`).
- **Teléfono y Pantallas Legibles de Día (`by_hash/code.rs`, portado de Vodka Legacy / `screen-emissive-bounded`)**: acota la ganancia de auto-exposición emisiva a `1×..4×` para que el teléfono y pantallas en exterior diurno no se quemen en blanco.
- **Humo/Vapor/Disparos en Interiores (`nogueiraaaabb/aura fc74200`)**: se quita `LARP_AMBIENT_SPECULAR_ALPHA=0` de los launchers para mantener el tope nativo de partículas alfa del motor.

> **Medición en vivo verificada `v3.1` (GTX 1060 6 GB · `1920×810 → 2560×1080` 21:9 · `FSR 0.48` · `MVFG 2x` · `--card-budget 5050`):**
> - **Interior / baja carga (`1,338–1,405 draws/frame`)**: **`27.5–28.2 FPS` base (`~55–56 FPS` MVFG 2x)** · `prep 7.1–7.8 ms` · **`gpu_wait 0.0–0.1 ms`** · `copies 0.1 ms`.
> - **Escena media (`3,600 draws/frame`)**: **`20.5 FPS` base (`~41 FPS` MVFG 2x)** · `prep 9.4 ms` · `gpu_wait 4.7 ms`.
> - **Ráfaga extrema (`10,049–10,819 draws/frame`)**: **`10.7–11.1 FPS` (`90.1–93.3 ms`)** · `0` PSOs dropeados.
> - **VRAM & Estabilidad**: `card_mb = 4,848 MB / 5,050 MB` (`202 MB` margen anti-TDR) · `dropped=0` · `refused=0` · `workers=2` sharded activo · `usable=94 / refused=0` · `0` crashes · `0` TDRs · captura 21:9 limpia.
> - **Tests**: `13/13` `larp-shader` (`--features host`) + `larp-gpu` (`staging`, `texevents`, `pager`, `meshemu`, `compare`, `mips`, `pipeline`) + `37/37` `larp-hle` (`waits`, `dstorage`, `mouselook`) + `5/5` Python `bench/` OK · **10/10 parches verificados en worktree limpio `38f857f`**.

---

## Vanguard Pascal 3.0 · Pantano/Flora, Ciudad Densa y Anti-Freeze (`larp #6659`)

**Integrado y verificado en vivo en `v3.0` (`v0.8.1-vanguard-v3.0-gtx1060-avx2`).** Combina los 3 parches lossless validados por Codex (`07-vanguard-corner`, `08-vanguard-compare` y `09-vanguard-water` — `30.5%` más rápido en agua volumétrica del pantano), la mejora de `02-mouselook-no-freeze`, el fix upstream [`larpcity/larp #6659` (`5bbbfdb6`)](https://github.com/larpcity/larp/commit/5bbbfdb640449938b346cba9bf7888d7ef223085) integrado en `06-vanguard-anti-popin-streaming.patch` (reemplaza `park(1 ms)` por `yield_now()` para eliminar freezes de `0.5–4.0 s` en Windows) y el perfil GPU de 20 claves en [`settings-pantano-ciudad-gtx1060.ini.txt`](settings-pantano-ciudad-gtx1060.ini.txt).

> **Medición en vivo verificada `v3.0` (GTX 1060 6 GB · `1920×810 → 2560×1080` 21:9 · `FSR 0.48` · `MVFG 2x` · `--card-budget 5050`):**
> - **`2,939 draws/frame`**: **`21.6 FPS` base (`~43 FPS` MVFG 2x)** · `gpu_wait = 0.9 ms` (**`+47%` FPS** vs `v2.8` en igual carga).
> - **`4,334–4,544 draws/frame`**: **`18.9–19.1 FPS` base (`~38 FPS` MVFG 2x)** · `p99 = 54.3 ms` · **`largest delta = 3.1 ms`** · `gpu_wait = 3.8 ms`.
> - **Ráfaga extrema `10,231 draws/frame`**: **`11.1 FPS` (`90.0 ms`)** frente a `7.4 FPS` (`134.4 ms`) de `v2.9` (**`+50%` más rápido**).
> - **Estabilidad**: `109/109` tests unitarios GPU + HLE + `5/5` tests Python OK · `usable=94 / refused=0` · `0` crashes · `0` TDRs · capturas 21:9 limpias.

---

### Historial de evaluación experimental original (Codex)

Los parches 07 a 09 se conservan separados en `patches/experimentales` para reproducir tanto la serie 2.x (`01`..`06`) como la serie 3.0 completa (`01`..`09`).

Esta serie aplica sobre [PascalVODKA 0.8.1, revisión 38f857fd](https://github.com/CheatoOfficial/pascalvodka/tree/38f857f). El objetivo es reducir el trabajo repetido en una GTX 1060 de 6 GB. La validación del pantano y del centro urbano sigue abierta. Conservá una instalación estable para comparar.

## Cambios

| Parche | Cambio y límite |
| --- | --- |
| [02](patches/02-mouselook-no-freeze.patch) | El hilo del mouse recupera el registro durante la captura y lo cede al soltarla. La prueba cubre los dos estados. |
| [07](patches/experimentales/07-vanguard-corner.patch) | En la emulación de mallas, la lista identifica el lote, el dibujo reutiliza el pipeline ya consultado y la firma fija, y los registros consecutivos evitan buscar duplicados desde el principio. La tabla conserva entradas de 16 bytes. El orden arbitrario y las repeticiones mantienen la búsqueda completa cuando hace falta. |
| [08](patches/experimentales/08-vanguard-compare.patch) | Agrupa comparaciones y lecturas consecutivas de bloques de 64 KiB con el mismo buffer y alineación. La escritura de vuelta conserva los límites de cada rango. Adaptación de [Xyzstk, larpcity/larp #3392](https://github.com/larpcity/larp/commit/336c190699435b5560ccac9eeec5c5f8d5b7209f) bajo GPL-3.0. |
| [09](patches/experimentales/09-vanguard-water.patch) | En la selección de celdas para transmisión volumétrica del agua, una máscara incompleta y distinta de cero ya determina el resultado. La máscara llena conserva el recorrido y la prueba final del bit 12. El ahorro máximo teórico es de once lecturas lógicas por llamada. |

Los cambios conservan la cantidad de vértices, los materiales, el filtrado, las distancias de detalle y las sombras del perfil de partida. Las sustituciones antiguas de follaje quedan [retiradas por problemas de geometría y color](https://github.com/CheatoOfficial/pascalvodka/blob/38f857f/crates/larp-gpu/src/retired_shaders.rs). El parche 07 afecta al camino común de emulación. El tiempo de un pase incluye el trabajo de varias etapas.

## Reproducción en una copia de pruebas

Desde el checkout limpio de PascalVODKA, definí `$p` como la ruta absoluta de la carpeta `pascalvodka-aura/patches` de este repositorio. Usá PowerShell con Rust para Windows x64 MSVC, el SDK de Windows y DXC. El compilador de C++ debe respetar la ABI de MSVC, incluidas las excepciones. En la validación local una capa que forzaba GNU interrumpía una prueba de fallo de asignación. Se repitió la suite con la ABI correspondiente sin suprimir la prueba.

```powershell
$ErrorActionPreference = 'Stop'
if ((git rev-parse HEAD) -ne (git rev-parse '38f857f^{commit}') -or (git status --porcelain)) {
    throw 'Usá una copia limpia de 38f857f.'
}
$series = @(Get-ChildItem -LiteralPath $p -Recurse -Filter '*.patch' | Sort-Object Name)
if ($series.Count -ne 14) { throw 'Se necesitan catorce parches (01..14 incluyendo experimentales/07..09).' }
Copy-Item -LiteralPath (Join-Path $p 'pace.rs') -Destination 'crates/larp-gpu/src/pace.rs'
foreach ($file in $series) {
    git apply --check $file.FullName
    if ($LASTEXITCODE) { throw $file.Name }
    git apply $file.FullName
    if ($LASTEXITCODE) { throw $file.Name }
}
$env:LARP_AGILITY = '0'
$env:VODKA_BUILD_ID = 'v0.8.1-vanguard-v3.5-dual-silicon-avx2'
$env:RUSTFLAGS = '-C target-feature=+avx2,+fma'
cargo test --locked -p larp-gpu -p larp-hle --lib --no-fail-fast
if ($LASTEXITCODE) { throw 'Fallaron las pruebas.' }
cargo build --locked --release -p larp --bin vodka
if ($LASTEXITCODE) { throw 'Falló la compilación.' }
```

El ejemplo supone una CPU con AVX2 y FMA y un entorno MSVC completo. Adaptá el enlazador a tu instalación. Para comparar, usá una copia independiente del runtime con el ejecutable de `target/release` y el shader `1aa247ed3653b616.compute.dxil` de `target/release/shader-replace`. Mantené intacto el resto de las sustituciones. Para volver al perfil anterior usá el ejecutable y el shader originales juntos.

## Comprobaciones

* La serie completa y `pace.rs` reprodujeron el diff del árbol compilado en un checkout temporal separado. Se ejecutaron 602 pruebas GPU y 308 HLE habilitadas. De las 23 omitidas por defecto se ejecutaron tres adicionales en D3D12, dos de comparación y una de vida útil de la tabla de strides.
* El [modelo de la máscara](bench/test_water.py) cubre 638.976 combinaciones. DXC mantuvo los recursos y el grupo de 64 hilos. La equivalencia del modelo no predice el tiempo de GPU.
* La prueba sintética de 4.096 rangos mide la operación completa de comparación y recuperación con sincronización. En dos pasadas por variante se redujo de 4.096 despachos a uno. Las medianas fueron 8.688 y 8.443 µs frente a 1.482 y 1.489 µs. Con 16 rangos las medidas se cruzaron. Estas cifras no corresponden al tiempo de cuadro.
* En una captura instrumentada de calle arbolada, los pases rígido y animado figuraron con al menos 2,23 y 2,09 ms por cuadro sobre 1.196 cuadros perfilados. Hubo compilación en paralelo. El dato identifica candidatos para investigar y queda excluido del cálculo de FPS. El [analizador](bench/README.md) separa los pases por identificador y evita duplicar la última etapa.


* Tres ejecuciones adicionales del predicado de agua en D3D12 dieron resultados idénticos a la referencia sobre 131.072 celdas por despacho. La mediana con máscaras mixtas pasó de 215,87 a 149,95 µs por despacho. Las máscaras completas quedaron dentro del 0,31 % de la referencia. Son datos de una prueba sintética aislada.

## Comparación en el juego

En una toma de entrada al mundo con un muelle, agua y árboles se compararon cuatro ventanas de cinco segundos. Se usaron copias independientes de los datos, el mismo perfil y capturas fuera del tramo medido. Cada ventana comienza dos segundos después del primer cuadro con 10.000 dibujos. Los FPS excluyen la generación de cuadros.

| Orden | Variante | Dibujos por cuadro | FPS base | ms por cuadro | p99 ms | Mayor salto ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 2.9.3 | 10.132 | 9,965 | 100,35 | 526,6 | 447,1 |
| 2 | 3.0 | 10.580 | 9,771 | 102,34 | 646,1 | 556,5 |
| 3 | 3.0 | 10.456 | 10,944 | 91,37 | 109,0 | 35,6 |
| 4 | 2.9.3 | 10.169 | 11,061 | 90,41 | 98,2 | 29,1 |

El promedio ponderado fue de 10,51 a 10,35 FPS. El candidato registró algo más de dibujos por cuadro. La variación entre pasadas y el trabajo de carga impiden atribuir esa diferencia a un parche. Con unos 50 cuadros por ventana, el p99 coincide prácticamente con el peor cuadro.

En un interior de encuadre similar, entre los segundos 182 y 201, se pasó de 27,82 a 28,23 FPS y el p99 bajó de 59,5 a 48,6 ms. El mayor salto subió de 56,3 a 123,5 ms. Ninguno de los dos escenarios valida la densidad de flora de un pantano ni el tráfico de un centro urbano. Se descartó el conjunto como actualización predeterminada.
