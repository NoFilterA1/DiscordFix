@echo off
chcp 65001 >nul
cd /d "%~dp0"

:: Check PowerShell version
for /f "tokens=*" %%v in ('powershell -NoProfile -Command "$PSVersionTable.PSVersion.Major" 2^>nul') do set "PSVER=%%v"
if "%PSVER%"=="" (
    echo [ERROR] PowerShell не найден. Требуется PowerShell 3.0+
    pause
    exit /b
)
if %PSVER% LSS 3 (
    echo [ERROR] Нужен PowerShell 3.0 или новее. Установлен: %PSVER%
    pause
    exit /b
)

start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0launcher.ps1"
