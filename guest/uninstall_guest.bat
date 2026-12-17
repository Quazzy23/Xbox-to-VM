@echo off
title Xbox-to-VM Guest Uninstaller
cd /d "%~dp0"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ========================================================
    echo  Access denied. Please run this script as Administrator.
    echo ========================================================
    pause
    exit /b
)

echo Stopping XboxReceiver...
taskkill /f /im XboxReceiver.exe >nul 2>&1
taskkill /f /im receiver.exe >nul 2>&1

echo Removing from Windows Startup...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "XboxReceiver" /f >nul 2>&1

echo Removing Firewall rule...
netsh advfirewall firewall delete rule name="XboxToVM_UDP" >nul 2>&1

if exist XboxReceiver.exe del XboxReceiver.exe

echo.
echo ========================================================
echo SUCCESS! XboxReceiver completely uninstalled.
echo ========================================================
pause