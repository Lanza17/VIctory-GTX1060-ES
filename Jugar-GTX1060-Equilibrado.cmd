@echo off
title VIctory-GTX1060-ES - Modo Equilibrado (Con Sombras 1024px)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Jugar-GTX1060-Equilibrado.ps1" %*
if errorlevel 1 pause
