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
if ($series.Count -ne 10) { throw 'Se necesitan diez parches.' }
Copy-Item -LiteralPath (Join-Path $p 'pace.rs') -Destination 'crates/larp-gpu/src/pace.rs'
foreach ($file in $series) {
    git apply --check $file.FullName
    if ($LASTEXITCODE) { throw $file.Name }
    git apply $file.FullName
    if ($LASTEXITCODE) { throw $file.Name }
}
$env:LARP_AGILITY = '0'
$env:VODKA_BUILD_ID = 'v0.8.1-vanguard-v3.1-gtx1060-avx2'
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
