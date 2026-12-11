@echo off
REM ===========================================================================
REM  Sales & Order Management Analytics System - dashboard launcher (Windows)
REM  ---------------------------------------------------------------------
REM  1. Makes sure the portable PostgreSQL instance is running
REM  2. Starts the Flask dashboard on http://127.0.0.1:5000
REM ===========================================================================
setlocal

set PGBIN=C:\pg17\pgsql\bin
set PGDATA_DIR=C:\pg17\data

echo ==========================================================
echo  Sales ^& Order Management Analytics - Local Dashboard
echo ==========================================================
echo.

REM --- Start PostgreSQL only if it is not already running -------------------
"%PGBIN%\pg_ctl.exe" -D "%PGDATA_DIR%" status >nul 2>&1
if errorlevel 1 (
    echo [1/2] PostgreSQL is not running - starting it...
    "%PGBIN%\pg_ctl.exe" -D "%PGDATA_DIR%" -o "-p 5433" -l "C:\pg17\server.log" start
    timeout /t 3 /nobreak >nul
) else (
    echo [1/2] PostgreSQL is already running - leaving it alone.
)

echo [2/2] Starting the dashboard...
echo.
python "%~dp0webapp\app.py"

endlocal
