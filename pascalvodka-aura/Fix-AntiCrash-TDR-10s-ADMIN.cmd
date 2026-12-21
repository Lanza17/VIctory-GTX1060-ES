@echo off
setlocal
title Fix Anti-Crash TDR 10s (nvlddmkm 153 / 0x887A0006) - GTX 1060
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permisos de Administrador para subir TdrDelay a 10 segundos...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Aplicando TdrDelay=10 y TdrDdiDelay=10 en HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDelay /t REG_DWORD /d 10 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v TdrDdiDelay /t REG_DWORD /d 10 /f

echo.
echo ============================================================================
echo   LISTO! TdrDelay=10s y TdrDdiDelay=10s aplicados correctamente.
echo   REINICIA TU PC UNA VEZ para que Windows active el nuevo limite de 10s
echo   (evita el crash nvlddmkm 153 / 0x887A0006 en sesiones largas de GTX 1060).
echo ============================================================================
echo.
pause
