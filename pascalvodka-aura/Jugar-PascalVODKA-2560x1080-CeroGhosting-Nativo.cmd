@echo off
setlocal
title PascalVODKA v0.8.1 Vanguard v2.7 (GTX 1060 6GB) - 2560x1080 CERO GHOSTING (TAAU Nativo)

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
    echo     Jugar-PascalVODKA-2560x1080-CeroGhosting-Nativo.cmd "C:\Games\TuCarpetaDelJuego"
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
rem 2560x1080 21:9 Ultrawide nativo via larp-ultrawide (ultrawide\uw-options.ini)
set "LARP_ULTRAWIDE=1"
set "LARP_DISPLAY_MODE=borderless"

rem v0.8.1 TAAU nativo de Rockstar @ 0.50 (1280x540 -> 2560x1080), 0% ghosting de FG y 0% smearing FSR!
set "LARP_UPSCALER=off"
set "LARP_RENDER_SCALE=0.50"
set "LARP_TEXTURE_DETAIL=2"
set "LARP_FRAME_GENERATION=off"
set "LARP_SKIP_SHADOW_MESH=all"
set "LARP_FRAME_RATE=60"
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

rem AURA Even Pacing + Anti-Pop-In LOD + Streaming Boost (si el juego sigue en HDD, descomenta LARP_DSTORAGE_CACHE_ALL=1)
set "LARP_EVEN_PACING=1"
set "LARP_DYN_LOD=24,30,0.45,0.85"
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
echo   PascalVODKA v0.8.1 Vanguard v2.7 (GTX 1060 6 GB) - 2560x1080 CERO GHOSTING
echo   Rockstar TAAU Nativo 0.50 (SIN FG) + Noche Clara + Colores Naturales
echo   Controles: F9 = HUD / F10 = Menu Graficos / F6 = Mouse / F7 = 1ra Persona
echo ============================================================================
echo.

"%ROOT%vodka.exe" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
