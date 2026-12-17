@echo off
title Xbox-to-VM Host Uninstaller
cd /d "%~dp0"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ========================================================
    echo  Access denied. Please run this script as Administrator.
    echo ========================================================
    pause
    exit /b
)

echo Stopping and removing XboxToVMTransceiver Task...
schtasks /end /tn "XboxToVMTransceiver" >nul 2>&1
schtasks /delete /tn "XboxToVMTransceiver" /f >nul 2>&1

powershell -Command "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*transceiver.py*' } | Stop-Process -Force" >nul 2>&1

if exist config.json del config.json

echo.
echo ========================================================
echo SUCCESS! Transceiver completely removed from Host.
echo ========================================================
pause