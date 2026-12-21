@echo off
setlocal
title PascalVODKA v0.8.1 Vanguard v3.1 (GTX 1060 6GB) - 2560x1080 Pantano + Ciudad + Sharded Tex + Anti-TDR (MVFG 2x)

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
    echo     Jugar-PascalVODKA-2560x1080-Ultrawide.cmd "C:\Games\TuCarpetaDelJuego"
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

if not exist "%ROOT%cache" mkdir "%ROOT%cache"
if not exist "%ROOT%data" mkdir "%ROOT%data"
set "LARP_CACHE_DIR=%ROOT%cache"
set "LARP_DATA_DIR=%ROOT%data"
if exist "%ROOT%fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%ROOT%fsr"

rem Windows 11 24H2/25H2: runtime nativo D3D12Core mas rapido en Pascal (en Win10 cambiar a 1)
set "LARP_AGILITY=0"

rem 1920x810 21:9 exacto escalado a 2560x1080 via larp-ultrawide (ultrawide\uw-options.ini)
set "LARP_ULTRAWIDE=1"
set "LARP_DISPLAY_MODE=borderless"

rem FSR 3.1.6 @ 0.48 + TEXTURE_DETAIL=2 (VRAM < 4.8GB) + MVFG 2x (3 deg) + SKIP_SHADOW_MESH=all (+25-30% FPS constantes)
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.48"
set "LARP_SHARPENING=0.28"
set "LARP_TEXTURE_DETAIL=2"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=3"
set "LARP_SKIP_SHADOW_MESH=all"
set "LARP_FRAME_RATE=60"

rem Vanguard Pascal v3.1: Iluminacion limpia, noche clara, reflejos controlados
rem (Sin LARP_AMBIENT_SPECULAR_ALPHA=0: corrige humo/vapor/disparos blancos en interiores - aura fc74200)
set "LARP_AMBIENT_TEMPORAL=1"
set "LARP_EXP_AMBIENT_CLEAN=1"
set "LARP_AMBIENT_SPECULAR_BOUND=1"

rem NVIDIA Reflex Boost + Post-FX limpios + Prompts auto (KBM/Xbox/PS)
set "LARP_REFLEX=boost"
set "LARP_PROMPTS=auto"
set "LARP_FIRST_PERSON=0"
set "LARP_DEPTH_OF_FIELD=0"
set "LARP_MOTION_BLUR=0"
set "LARP_VIGNETTE=0"
set "LARP_AIM_VIGNETTE=0"
set "LARP_DARK_EDGES=0"
set "LARP_HEAT_HAZE=0"
set "LARP_CROWD_DENSITY=0.35"
set "LARP_TRAFFIC_DENSITY=0.38"

rem Vanguard v2.9 Anti-Popping Alta Velocidad en Auto:
rem  - LARP_KEEP_WORLD_BUDGETS=1: geometria/mapa/rutas/edificios/autos/colisiones al 100% nativo Series S (solo textura capada a 6GB VRAM)
rem  - LARP_ARENA_KEEP=512: 512MB comprometidos en RAM (elimina stalls de VirtualAlloc al conducir rapido)
rem  - LARP_DSTORAGE_WORKERS=6: 3 NORMAL + 3 BELOW_NORMAL burst (2x descompresion sin robar CPU al render)
rem  - LARP_DSTORAGE_STAGING_MB=128: 4x buffer en vuelo para rafagas RPF
rem  - LARP_DSTORAGE_CACHE_ZLIB=1 + LARP_INFLATE_CACHE_MB=1024: cache ZLIB en RAM (1GB) + NVMe (32GB)
rem  - Sin LARP_DYN_LOD: LOD fijo 1.00 (elimina oscilaciones y popping de edificios/arboles)
set "LARP_EVEN_PACING=1"
set "LARP_KEEP_WORLD_BUDGETS=1"
set "LARP_ARENA_KEEP=512"
set "LARP_INFLATE_CACHE_MB=1024"
set "LARP_DSTORAGE_WORKERS=6"
set "LARP_DSTORAGE_STAGING_MB=128"
set "LARP_DSTORAGE_CACHE_ZLIB=1"
set "LARP_DSTORAGE_CACHE_GB=64"
set "LARP_KEPT_MIPS_MB=96"
set "LARP_THIN_LARGEST_FIRST=1"
rem Vanguard v3.1 (vodka-rdna #80): 2 workers sharded FIFO para detiling paralelo + 60s retencion de arenas upload
set "LARP_TEXEVENT_THREADS=2"
set "LARP_STAGING_IDLE_MS=60000"
rem Si el juego esta en HDD mecanico, cambia a LARP_DSTORAGE_CACHE_ALL=1 para cachear tambien lecturas Plain:
rem set "LARP_DSTORAGE_CACHE_ALL=1"

rem Iluminacion natural, noche clara (night=0.28) y reflejos limpios (ambient-live.txt)
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
if exist "%ROOT%ambient-live.txt" set "LARP_AMBIENT_LIVE=%ROOT%ambient-live.txt"
set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"

rem Arranque ultra-rapido NVMe + 3 workers PSO en mundo abierto (carga rapida al cambiar de zona)
set "LARP_SKIP_INTRO=1"
set "LARP_PIPELINE_WORKERS=6"
set "LARP_PRELOAD_THREADS=6"
if not defined LARP_IN_WORLD_PIPELINE_WORKERS set "LARP_IN_WORLD_PIPELINE_WORKERS=3"
set "LARP_LAZY_PIPELINES=1"
set "LARP_LAZY_COMPUTE=1"
set "LARP_DRIVER_CACHE_TRIM=0"
set "LARP_PRELOAD_NO_DEPTH=drawn"
set "LARP_HITCH_MS=140"

echo.
echo ============================================================================
echo   PascalVODKA v0.8.1 Vanguard v3.1 (GTX 1060 6 GB) - PANTANO/CIUDAD + 21:9
echo   1920x810->2560x1080 FSR 0.48 + World Budgets 100%% + Sharded Tex + ZLIB NVMe + MVFG 2x
echo   Controles: F9 = HUD / F10 = Menu Graficos / F6 = Mouse / F7 = 1ra Persona
echo ============================================================================
echo.

rem --card-budget 5050 evita thrashing de heaps y deja ~210 MB de colchon VRAM anti-TDR junto con TdrDelay=10s
"%ROOT%vodka.exe" run "%GAME_EXE%" --execute --console series-s --card-budget 5050
exit /b %ERRORLEVEL%
