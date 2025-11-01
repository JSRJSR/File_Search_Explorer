@echo off
REM File & Folder Scanner - Easy Run Batch File
REM No admin permissions required

echo ===============================================
echo    File ^& Folder Scanner - Easy Run
echo ===============================================
echo.

REM Check if PowerShell is available
powershell -Command "Get-Host" >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: PowerShell is not available or not working properly.
    echo Please ensure PowerShell is installed and accessible.
    pause
    exit /b 1
)

REM Get the directory where this batch file is located
set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%FileFolderScanner_Standalone.ps1"

REM Check if the PowerShell script exists
if not exist "%PS_SCRIPT%" (
    echo ERROR: PowerShell script not found: %PS_SCRIPT%
    echo Please ensure FileFolderScanner_Standalone.ps1 is in the same directory.
    pause
    exit /b 1
)

echo Starting File & Folder Scanner...
echo.

REM Run the PowerShell script with bypass execution policy
powershell -ExecutionPolicy Bypass -File "%PS_SCRIPT%"

REM Check if the script ran successfully
if %errorlevel% neq 0 (
    echo.
    echo Script completed with errors (Exit code: %errorlevel%)
) else (
    echo.
    echo Script completed successfully!
)

echo.
pause
