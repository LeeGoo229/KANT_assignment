@echo off
setlocal
chcp 65001 >nul

set "SRC=%~dp0data\Raw_data\raw_data.csv"
set "DST_DIR=C:\Users\Public"
set "DST=%DST_DIR%\raw_data.csv"

echo [1/3] Check source file: "%SRC%"
if not exist "%SRC%" (
    echo [ERROR] Source file not found: "%SRC%"
    pause
    exit /b 1
)

echo [2/3] Check target folder: "%DST_DIR%"
if not exist "%DST_DIR%" (
    mkdir "%DST_DIR%"
    if errorlevel 1 (
        echo [ERROR] Failed to create target folder: "%DST_DIR%"
        pause
        exit /b 1
    )
)

echo [3/3] Copy raw_data.csv to "%DST%"
copy /Y "%SRC%" "%DST%" >nul
if errorlevel 1 (
    echo [ERROR] Failed to copy file. Check permissions for "%DST_DIR%".
    pause
    exit /b 1
)

echo [OK] Copied successfully: "%DST%"
pause
exit /b 0