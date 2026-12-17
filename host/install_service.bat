@echo off
title Xbox-to-VM Host Installer
cd /d "%~dp0"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ========================================================
    echo  Access denied. Please run this script as Administrator.
    echo ========================================================
    pause
    exit /b
)

echo [1/3] Cleaning up previous tasks...
schtasks /end /tn "XboxToVMTransceiver" >nul 2>&1
schtasks /delete /tn "XboxToVMTransceiver" /f >nul 2>&1
powershell -Command "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*transceiver.py*' } | Stop-Process -Force" >nul 2>&1
timeout /t 1 /nobreak >nul

echo [2/3] Configuring Windows 7 VM IP address...
python -c "import ipaddress, json; p = input('Enter Windows 7 VM IP address: ').strip(); ipaddress.ip_address(p); open('config.json', 'w', encoding='utf-8').write(json.dumps({'vm_ip': p, 'port': 55155}, indent=4))"
if %errorlevel% neq 0 (
    echo ERROR: Invalid IP address.
    pause
    exit /b
)

echo [3/3] Registering Background Task: XboxToVMTransceiver...
for /f "tokens=*" %%i in ('python -c "import sys; print(sys.executable)"') do set PYTHON_PATH=%%i
set PYTHONW_PATH=%PYTHON_PATH:python.exe=pythonw.exe%
set SCRIPT_PATH=%~dp0transceiver.py

schtasks /create /tn "XboxToVMTransceiver" /tr "\"%PYTHONW_PATH%\" \"%SCRIPT_PATH%\"" /sc onlogon /f
schtasks /run /tn "XboxToVMTransceiver"

echo.
echo ========================================================
echo SUCCESS! Transceiver registered and running in background!
echo ========================================================
pause