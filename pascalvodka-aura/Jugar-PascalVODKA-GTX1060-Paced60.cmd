@echo off
setlocal
title PascalVODKA v0.7.5 Vanguard v2.2 (GTX 1060 6GB) - Grilla Exacta 20x3=60 FPS (AURA Even Pacing)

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
    echo     Jugar-PascalVODKA-GTX1060-1Clic.cmd "D:\Ruta\A\Tu\Juego"
    echo     o ejecutar: .\scripts\import-game.ps1 "D:\Ruta\A\Tu\Juego"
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

rem Windows 11 24H2/25H2: runtime nativo D3D12Core es mas rapido en Pascal que Agility SDK
rem (En Windows 10 o Win11 viejo, cambia esto a 1 o borra esta linea)
set "LARP_AGILITY=0"

rem Video + Escalado FSR 2.4.0 + Generacion de Cuadros MVFG 3x
set "LARP_RESOLUTION=1280x720"
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.67"
set "LARP_SHARPENING=0.45"
set "LARP_TEXTURE_DETAIL=1"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=3x"
set "LARP_FG_HUDLESS=1"
set "LARP_FG_TURN_RESET=8"
set "LARP_SKIP_SHADOW_MESH=auto"
set "LARP_DISPLAY_MODE=windowed"
set "LARP_PROMPTS=kb"
set "LARP_FIRST_PERSON=0"
set "LARP_DEPTH_OF_FIELD=0"
set "LARP_MOTION_BLUR=0"

rem AURA integration: pace the real presents at 20 FPS (20 x 3 MVFG = 60) + Dynamic LOD
set "LARP_PACE_FPS=20"
set "LARP_EVEN_PACING=1"
set "LARP_DYN_LOD=19,23,0.50,0.85"

rem Iluminacion indirecta sin RT por hardware + exclusion de 3 shaders con grano blanco interior
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_TEMPORAL=1"
set "LARP_EXP_AMBIENT_CLEAN=1"
set "LARP_AMBIENT_ASIDE=1"
if exist "%ROOT%ambient-live.txt" set "LARP_AMBIENT_LIVE=%ROOT%ambient-live.txt"
set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"

rem Arranque rapido + workers seguros para 16-20 GB RAM
set "LARP_SKIP_INTRO=1"
set "LARP_IN_WORLD_PIPELINE_WORKERS=2"
set "LARP_LAZY_PIPELINES=1"
set "LARP_PRELOAD_NO_DEPTH=off"
set "LARP_HITCH_MS=70"

echo.
echo ============================================================================
echo   PascalVODKA v0.7.5 Vanguard v2.2 (GTX 1060 6 GB) - 720p FSR 0.67 + AURA Paced 20x3=60 FPS
echo   Controles: F9 = HUD FPS/VRAM / F10 = Menu Graficos / F6 = Mouse / F7 = 1ra P.
echo ============================================================================
echo.

"%ROOT%vodka.exe" run "%GAME_EXE%" --execute --console series-s -- -skipToIIS
exit /b %ERRORLEVEL%
