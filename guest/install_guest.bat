@echo off
title Xbox-to-VM Guest Installer
cd /d "%~dp0"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ========================================================
    echo  Access denied. Please run this script as Administrator.
    echo ========================================================
    pause
    exit /b
)

echo [1/5] Stopping previous receiver instances...
taskkill /f /im XboxReceiver.exe >nul 2>&1
taskkill /f /im receiver.exe >nul 2>&1

echo [2/5] Checking vJoy installation...
if not exist "vJoyInterface.dll" (
    if exist "C:\Program Files\vJoy\x86\vJoyInterface.dll" (
        copy "C:\Program Files\vJoy\x86\vJoyInterface.dll" "vJoyInterface.dll" >nul
    ) else if exist "C:\Program Files\vJoy\vJoyInterface.dll" (
        copy "C:\Program Files\vJoy\vJoyInterface.dll" "vJoyInterface.dll" >nul
    ) else (
        echo ERROR: vJoy is not installed!
        echo Please install vJoy 2.1.8 first.
        pause
        exit /b
    )
)

echo [3/5] Compiling XboxReceiver.exe...
set CSC_PATH=
if exist "C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe" set CSC_PATH=C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe
if not defined CSC_PATH if exist "C:\Windows\Microsoft.NET\Framework\v2.0.50727\csc.exe" set CSC_PATH=C:\Windows\Microsoft.NET\Framework\v2.0.50727\csc.exe

if not defined CSC_PATH (
    echo ERROR: .NET Framework compiler not found!
    pause
    exit /b
)

"%CSC_PATH%" /target:winexe /platform:x86 XboxReceiver.cs >nul
if %errorlevel% neq 0 (
    echo ERROR: Compilation failed!
    pause
    exit /b
)

echo [4/5] Configuring Windows Firewall...
netsh advfirewall firewall add rule name="XboxToVM_UDP" dir=in action=allow protocol=UDP localport=55155 >nul 2>&1

echo [5/5] Registering Startup and Launching...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "XboxReceiver" /t REG_SZ /d "\"%~dp0XboxReceiver.exe\"" /f >nul
start "" "%~dp0XboxReceiver.exe"

echo.
echo ========================================================
echo SUCCESS! XboxReceiver compiled and running in background!
echo ========================================================
pause