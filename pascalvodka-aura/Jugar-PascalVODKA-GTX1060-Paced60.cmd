@echo off
setlocal
title PascalVODKA v0.8.1 Vanguard v2.7 (GTX 1060 6GB) - 900p Paced 60 (MVFG 2x)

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
    echo     Jugar-PascalVODKA-GTX1060-Paced60.cmd "C:\Games\TuCarpetaDelJuego"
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
set "LARP_RESOLUTION=1600x900"
set "LARP_DISPLAY_MODE=borderless"
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.60"
set "LARP_SHARPENING=0.25"
set "LARP_TEXTURE_DETAIL=1"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=4"
set "LARP_SKIP_SHADOW_MESH=all"
set "LARP_FRAME_RATE=30"
rem Vanguard Pascal v2.5 (PascalVODKA v0.8.1 + Anti-Ghosting + Noche Clara + Streaming Rapido)
set "LARP_AMBIENT_TEMPORAL=1"
set "LARP_EXP_AMBIENT_CLEAN=1"
set "LARP_AMBIENT_SPECULAR_BOUND=1"
set "LARP_AMBIENT_SPECULAR_ALPHA=0"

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
set "LARP_CROWD_DENSITY=0.45"
set "LARP_TRAFFIC_DENSITY=0.45"

rem Pace 30 real frames/s; MVFG 2x nominally targets 60 output FPS when render throughput allows.
set "LARP_PACE_FPS=30"
set "LARP_EVEN_PACING=1"
set "LARP_DYN_LOD=18,24,0.80,1.00"
set "LARP_INFLATE_CACHE_MB=512"
set "LARP_DSTORAGE_WORKERS=3"
set "LARP_THIN_LARGEST_FIRST=1"
rem set "LARP_DSTORAGE_CACHE_ALL=1"
rem set "LARP_DSTORAGE_CACHE_GB=64"

rem Iluminacion natural, noche clara (night=0.28) y reflejos limpios (ambient-live.txt)
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
if exist "%ROOT%ambient-live.txt" set "LARP_AMBIENT_LIVE=%ROOT%ambient-live.txt"
set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"

rem Arranque rapido + 3 workers en mundo abierto (sin perder muebles/objetos)
set "LARP_SKIP_INTRO=1"
set "LARP_PIPELINE_WORKERS=6"
set "LARP_PRELOAD_THREADS=6"
if not defined LARP_IN_WORLD_PIPELINE_WORKERS set "LARP_IN_WORLD_PIPELINE_WORKERS=2"
set "LARP_LAZY_PIPELINES=1"
set "LARP_LAZY_COMPUTE=1"
set "LARP_DRIVER_CACHE_TRIM=0"
set "LARP_PRELOAD_NO_DEPTH=drawn"
set "LARP_HITCH_MS=70"

echo.
echo ============================================================================
echo   PascalVODKA v0.8.1 Vanguard v2.7 (GTX 1060 6 GB) - 900p PACED 60
echo   FSR 0.60 + MVFG 2x (Reset 4 deg) + Noche Clara + Colores Naturales
echo   Controles: F9 = HUD / F10 = Menu Graficos / F6 = Mouse / F7 = 1ra Persona
echo ============================================================================
echo.

"%ROOT%vodka.exe" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
