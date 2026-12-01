@echo off
rem ==========================================================================
rem  GradePilot AI - stop everything started by start.bat
rem
rem  Stops only this project's API, worker and web app (matched by the project
rem  folder in their command line), then closes their windows.
rem ==========================================================================
setlocal
title Stopping GradePilot AI
cd /d "%~dp0"

echo.
echo   Stopping GradePilot AI
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = (Get-Location).Path.ToLower();" ^
  "$found = Get-CimInstance Win32_Process | Where-Object {" ^
  "  $_.ProcessId -ne $PID -and $_.CommandLine -and" ^
  "  $_.CommandLine.ToLower().Contains($root) -and" ^
  "  $_.CommandLine -match 'uvicorn|celery|vite'" ^
  "};" ^
  "foreach ($p in $found) {" ^
  "  Write-Output ('  stopped ' + $p.Name + ' (pid ' + $p.ProcessId + ')');" ^
  "  taskkill /PID $p.ProcessId /T /F *> $null" ^
  "};" ^
  "if (-not $found) { Write-Output '  Nothing was running.' }"

rem Close the service windows that start.bat opened.
taskkill /FI "WINDOWTITLE eq GradePilot AI - API*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq GradePilot AI - Worker*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq GradePilot AI - Web*" /T /F >nul 2>&1

echo.
echo   Done.
echo.
endlocal
