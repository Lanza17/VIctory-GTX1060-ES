@echo off
setlocal EnableDelayedExpansion
title PascalVODKA Vanguard v3.5 (GTX 1650 SUPER 4GB Turing TU116) - Native Mesh Shaders + 4GB Anti-TDR (MVFG 2x)

rem ============================================================================
rem  PERFIL DEDICADO: NVIDIA GeForce GTX 1650 SUPER 4 GB (Turing TU116)
rem  - Arquitectura: Turing TU116 (4,096 MiB GDDR6, HW Mesh Shaders, FP16 2x,
rem    SV_Barycentrics, HW VRS Tier 2, sin nucleos RT por hardware).
rem  - IMPORTANTE (SIN MESHEMU): Turing tiene Mesh Shaders nativos en DX12.
rem    NO copiar el proxy d3d12.dll de meshemu ni la carpeta meshemu\ junto a
rem    vodka.exe / victory-native.exe. Si existe d3d12.dll de Pascal, quitarlo.
rem ============================================================================

set "ROOT=%~dp0"
set "GAME=%~1"
if defined GAME (
    if exist "%GAME%\" (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else if exist "%ROOT%game-path.txt" (
    for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%ROOT%game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
)

if not defined GAMEDIR (
    echo.
    echo   Uso primera vez:
    echo     Jugar-GTX1650S-4GB-Turing.cmd "C:\Games\TuCarpetaDelJuego"
    echo     o ejecutar: .\scripts\import-game.ps1 "C:\Games\TuCarpetaDelJuego"
    echo.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo   No se encontro game_scarlett_master.exe en "%GAMEDIR%"
    pause
    exit /b 1
)

rem ----------------------------------------------------------------------------
rem  Verificacion 1: Guard anti-meshemu (Turing TU116 usa HW Mesh Shaders)
rem ----------------------------------------------------------------------------
if exist "%ROOT%d3d12.dll" (
    echo.
    echo   [ADVERTENCIA TURING] Se detecto "%ROOT%d3d12.dll" ^(proxy meshemu de Pascal^).
    echo   La GTX 1650 SUPER ^(TU116^) tiene Mesh Shaders nativos por hardware.
    echo   Renombra o elimina d3d12.dll para evitar emulacion innecesaria y overhead.
    echo.
)

rem ----------------------------------------------------------------------------
rem  Verificacion 2: Seguridad VRAM 4 GB (detectar Ollama u otros procesos GPU)
rem  Un modelo cargado en ollama_llama_server.exe puede ocupar ~2.3 GB de los
rem  4 GB y disparar nvlddmkm Event ID 153. ollama.exe / ollama serve idle,
rem  sin modelo en "ollama ps", no retiene esa VRAM: se avisa y no bloquea.
rem ----------------------------------------------------------------------------
set "OLLAMA_RUNNING=0"
set "OLLAMA_RUNNER=0"
tasklist /FI "IMAGENAME eq ollama.exe" /NH 2>nul | find /I "ollama.exe" >nul && set "OLLAMA_RUNNING=1"
tasklist /FI "IMAGENAME eq ollama_llama_server.exe" /NH 2>nul | find /I "ollama_llama_server.exe" >nul && set "OLLAMA_RUNNER=1"

set /a VRAM_USED_MIB=0
where nvidia-smi >nul 2>&1
if !ERRORLEVEL! EQU 0 (
    for /f "usebackq tokens=1 delims=," %%v in (`nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits 2^>nul`) do (
        if !VRAM_USED_MIB! EQU 0 (
            set "RAW_VRAM=%%v"
            set "RAW_VRAM=!RAW_VRAM: =!"
            set "NON_DIGIT="
            for /f "delims=0123456789" %%x in ("!RAW_VRAM!") do set "NON_DIGIT=%%x"
            if not defined NON_DIGIT if defined RAW_VRAM set /a VRAM_USED_MIB=!RAW_VRAM!
        )
    )
)

set "VRAM_WARN=0"
if "!OLLAMA_RUNNER!"=="1" set "VRAM_WARN=1"
if !VRAM_USED_MIB! GTR 900 set "VRAM_WARN=1"

if "!OLLAMA_RUNNING!"=="1" if "!VRAM_WARN!"=="0" (
    echo.
    echo   [NOTA] ollama.exe esta en ejecucion. ollama serve idle, sin modelo en "ollama ps",
    echo   no retiene VRAM. El aviso de TDR queda para ollama_llama_server.exe o mas de 900 MiB.
    echo   Comproba con: ollama ps
    echo.
)

if "!VRAM_WARN!"=="1" (
    echo.
    echo ============================================================================
    echo   [ADVERTENCIA VRAM 4 GB - RIESGO DE TDR 153]
    if "!OLLAMA_RUNNING!"=="1" echo   * Proceso Ollama detectado en ejecucion ^(ollama.exe^).
    if "!OLLAMA_RUNNER!"=="1" echo   * Runner GPU activo de Ollama detectado ^(ollama_llama_server.exe^).
    if !VRAM_USED_MIB! GTR 0 echo   * VRAM actualmente ocupada antes de lanzar: !VRAM_USED_MIB! MiB / 4096 MiB.
    echo.
    echo   Antes de jugar en una GPU de 4 GB, detene los modelos cargados:
    echo     ollama ps
    echo     ollama stop ^<nombre-del-modelo^>
    echo   o cerra Ollama desde la bandeja del sistema para liberar toda la VRAM.
    echo ============================================================================
    echo.
    if !VRAM_USED_MIB! GTR 1200 (
        choice /C SN /N /M "  Hay mas de 1200 MiB ocupados. Continuar igualmente? [S/N]: "
        if errorlevel 2 exit /b 2
    )
)

rem ----------------------------------------------------------------------------
rem  Directorios locales y runtime FSR
rem ----------------------------------------------------------------------------
if not exist "%ROOT%cache" mkdir "%ROOT%cache"
if not exist "%ROOT%data" mkdir "%ROOT%data"
set "LARP_CACHE_DIR=%ROOT%cache"
set "LARP_DATA_DIR=%ROOT%data"
if exist "%ROOT%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%ROOT%fsr"

rem Windows 11 24H2/25H2: runtime nativo D3D12Core (en Windows 10 cambiar a 1)
set "LARP_AGILITY=0"

rem Pantalla: 16:9 nativo por defecto (descomentar LARP_ULTRAWIDE=1 para 21:9)
set "LARP_DISPLAY_MODE=borderless"
rem set "LARP_ULTRAWIDE=1"

rem ----------------------------------------------------------------------------
rem  Bloque A — Estabilidad VRAM 4 GB (NO usar perfiles 6 GB / --card-budget 5050)
rem  - --card-budget 3350 + LARP_TEXTURE_DETAIL=2 + LARP_KEPT_MIPS_MB=64 +
rem    LARP_THIN_LARGEST_FIRST=1 contienen el asignador dentro de 4,096 MiB.
rem  - LARP_KEEP_SRV_LAYOUT=0 (default OFF, opt-in seguro de Vanguard v3.2).
rem  - FSR 0.58 en Turing FP16 2x (fallback A/B: 0.48 si falta margen de VRAM/GPU).
rem ----------------------------------------------------------------------------
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.58"
rem Fallback A/B para escenas pesadas:
rem set "LARP_UPSCALER_SCALE=0.48"
set "LARP_TEXTURE_DETAIL=2"
set "LARP_KEPT_MIPS_MB=64"
set "LARP_THIN_LARGEST_FIRST=1"
set "LARP_KEEP_SRV_LAYOUT=0"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=3"
set "LARP_FRAME_RATE=60"
rem Descomentar solo si buscas FPS maximos a costa de sombras de malla:
rem set "LARP_SKIP_SHADOW_MESH=all"

rem ----------------------------------------------------------------------------
rem  Bloque B — Beautification y Latencia (knobs A/B independientes de VRAM)
rem  - Iluminacion limpia, noche clara, reflejos acotados y nitidez RCAS 0.28.
rem  - SIN LARP_AMBIENT_SPECULAR_ALPHA=0: conserva humo/vapor/disparos limpios
rem    en interiores (fix aura fc74200).
rem  - LARP_RT_MISS=1: evita costo de miss RT en GTX Turing sin nucleos RT.
rem  - Evaluar individualmente en A/B sin alterar las guardas del Bloque A.
rem ----------------------------------------------------------------------------
set "LARP_SHARPENING=0.28"
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_TEMPORAL=1"
set "LARP_EXP_AMBIENT_CLEAN=1"
set "LARP_AMBIENT_SPECULAR_BOUND=1"
set "LARP_RT_MISS=1"
if exist "%ROOT%ambient-live.txt" set "LARP_AMBIENT_LIVE=%ROOT%ambient-live.txt"

rem ----------------------------------------------------------------------------
rem  NVIDIA Reflex Boost + Post-FX limpios + Prompts auto (KBM/Xbox/PS)
rem ----------------------------------------------------------------------------
set "LARP_REFLEX=boost"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"
set "LARP_DEPTH_OF_FIELD=0"
set "LARP_MOTION_BLUR=0"
set "LARP_VIGNETTE=0"
set "LARP_AIM_VIGNETTE=0"
set "LARP_DARK_EDGES=0"
set "LARP_HEAT_HAZE=0"
set "LARP_CROWD_DENSITY=0.40"
set "LARP_TRAFFIC_DENSITY=0.42"

rem ----------------------------------------------------------------------------
rem  NVMe Streaming + Anti-Popping + Sharded Textures (Vanguard v3.1-v3.5)
rem  - LARP_KEEP_WORLD_BUDGETS=1: geometria/rutas/edificios/colisiones al 100%
rem    Series S; solo texturas se ajustan al presupuesto de 4 GB VRAM.
rem  - LARP_TEXEVENT_THREADS=2 + LARP_STAGING_IDLE_MS=60000: detiling paralelo
rem    sharded FIFO sin recrear arenas upload en pausas o cambios de distrito.
rem ----------------------------------------------------------------------------
set "LARP_EVEN_PACING=1"
set "LARP_KEEP_WORLD_BUDGETS=1"
set "LARP_ARENA_KEEP=512"
set "LARP_INFLATE_CACHE_MB=1024"
set "LARP_DSTORAGE_WORKERS=6"
set "LARP_DSTORAGE_STAGING_MB=128"
set "LARP_DSTORAGE_CACHE_ZLIB=1"
set "LARP_DSTORAGE_CACHE_GB=32"
set "LARP_TEXEVENT_THREADS=2"
set "LARP_STAGING_IDLE_MS=60000"
rem Si el juego esta en HDD mecanico, descomentar la siguiente linea:
rem set "LARP_DSTORAGE_CACHE_ALL=1"

rem ----------------------------------------------------------------------------
rem  Arranque rapido NVMe + Compilacion PSO controlada (CPU 6C/6T)
rem ----------------------------------------------------------------------------
set "LARP_SKIP_INTRO=1"
set "LARP_PIPELINE_WORKERS=6"
set "LARP_PRELOAD_THREADS=6"
if not defined LARP_IN_WORLD_PIPELINE_WORKERS set "LARP_IN_WORLD_PIPELINE_WORKERS=3"
set "LARP_LAZY_PIPELINES=1"
set "LARP_LAZY_COMPUTE=1"
set "LARP_DRIVER_CACHE_TRIM=0"
set "LARP_PRELOAD_NO_DEPTH=drawn"
set "LARP_HITCH_MS=140"

rem Seleccion de ejecutable nativo (sin meshemu)
set "RUNNER=%ROOT%vodka.exe"
if not exist "%RUNNER%" if exist "%ROOT%victory-native.exe" set "RUNNER=%ROOT%victory-native.exe"
if not exist "%RUNNER%" (
    echo   No se encontro vodka.exe ni victory-native.exe en "%ROOT%"
    pause
    exit /b 1
)

echo.
echo ============================================================================
echo   PascalVODKA Vanguard v3.5 (GTX 1650 SUPER 4 GB Turing TU116)
echo   HW Mesh Shaders nativo (sin meshemu) + --card-budget 3350 + KEPT_MIPS 64
echo   FSR 0.58 (RCAS 0.28) + MVFG 2x (Reset 3 deg) + Ambient Clean + Reflex Boost
echo   Controles: F9 = HUD / F10 = Menu Graficos / F6 = Mouse / F7 = 1ra Persona
echo ============================================================================
echo.

rem --card-budget 3350 deja ~746 MiB de colchon en 4,096 MiB GDDR6 (DWM + driver + anti-TDR 153)
"%RUNNER%" run "%GAME_EXE%" --execute --console series-s --card-budget 3350
exit /b %ERRORLEVEL%
