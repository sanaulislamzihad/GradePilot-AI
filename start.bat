@echo off
rem ==========================================================================
rem  GradePilot AI - one-click start for Windows
rem
rem  1. Checks Python 3.11+ and Node.js 20+ (offers to install them with winget)
rem  2. Creates .env with generated secrets on the first run
rem  3. Installs backend and frontend dependencies when they are missing or changed
rem  4. Applies database migrations
rem  5. Starts the API, the background worker and the web app, then opens the browser
rem
rem  Usage:  start.bat              (start and open the browser)
rem          start.bat --no-browser
rem  Stop everything with stop.bat.
rem ==========================================================================
setlocal EnableExtensions EnableDelayedExpansion
title GradePilot AI - starting
cd /d "%~dp0"
set "ROOT=%CD%"
set "OPEN_BROWSER=1"
if /i "%~1"=="--no-browser" set "OPEN_BROWSER="

echo.
echo   GradePilot AI
echo   -------------
echo.

rem --------------------------------------------------------------------------
echo [1/5] Checking prerequisites
rem --------------------------------------------------------------------------
set "VENV_PY=%ROOT%\backend\.venv\Scripts\python.exe"
set "BASE_PY="
if exist "%VENV_PY%" goto :python_ok

for %%V in (3.11 3.12 3.13) do (
    if not defined BASE_PY (
        py -%%V -c "import sys" >nul 2>&1 && set "BASE_PY=py -%%V"
    )
)
if not defined BASE_PY (
    python -c "import sys; sys.exit(0 if (3, 11) <= sys.version_info[:2] < (3, 14) else 1)" >nul 2>&1 && set "BASE_PY=python"
)
if not defined BASE_PY (
    call :offer_install Python.Python.3.11 "Python 3.11"
    exit /b 1
)
:python_ok
if defined BASE_PY (echo   Python ......... found: !BASE_PY!) else (echo   Python ......... using backend\.venv)

where node >nul 2>&1
if errorlevel 1 (
    call :offer_install OpenJS.NodeJS.LTS "Node.js LTS"
    exit /b 1
)
for /f "tokens=1 delims=." %%a in ('node -p "process.versions.node"') do set "NODE_MAJOR=%%a"
if !NODE_MAJOR! LSS 20 (
    echo   Node.js !NODE_MAJOR! is too old; version 20 or newer is required.
    call :offer_install OpenJS.NodeJS.LTS "Node.js LTS"
    exit /b 1
)
echo   Node.js ........ found: v!NODE_MAJOR!

netstat -ano | findstr /r /c:":8000 .*LISTENING" >nul
if not errorlevel 1 (
    echo.
    echo   Port 8000 is already in use. GradePilot AI may already be running.
    echo   Run stop.bat first, then start.bat again.
    goto :fail
)

rem --------------------------------------------------------------------------
echo [2/5] Preparing the backend
rem --------------------------------------------------------------------------
if not exist "%VENV_PY%" (
    echo   Creating virtual environment in backend\.venv
    !BASE_PY! -m venv "%ROOT%\backend\.venv"
    if errorlevel 1 goto :fail
)

fc /b "backend\requirements.txt" "backend\.venv\requirements.installed" >nul 2>&1
if errorlevel 1 (
    echo   Installing Python packages; the first run downloads about 1 GB and takes a few minutes
    "%VENV_PY%" -m pip install --quiet --upgrade pip
    "%VENV_PY%" -m pip install -r "backend\requirements.txt" --extra-index-url https://download.pytorch.org/whl/cpu
    if errorlevel 1 goto :pip_failed
    copy /y "backend\requirements.txt" "backend\.venv\requirements.installed" >nul
) else (
    echo   Python packages are up to date
)

"%VENV_PY%" "%ROOT%\scripts\init_env.py"
if errorlevel 1 goto :fail

echo   Applying database migrations
pushd backend
"%VENV_PY%" -m alembic upgrade head >nul 2>&1
if errorlevel 1 (
    rem Run again with output visible so the reason is on screen.
    "%VENV_PY%" -m alembic upgrade head
    popd
    echo   Migrations failed. Check DATABASE_URL in .env.
    goto :fail
)
popd

rem --------------------------------------------------------------------------
echo [3/5] Preparing the frontend
rem --------------------------------------------------------------------------
fc /b "frontend\package-lock.json" "frontend\node_modules\.package-lock.installed" >nul 2>&1
if errorlevel 1 (
    echo   Installing Node packages
    pushd frontend
    call npm install --no-fund --no-audit
    set "NPM_ERROR=!errorlevel!"
    popd
    if not "!NPM_ERROR!"=="0" goto :fail
    copy /y "frontend\package-lock.json" "frontend\node_modules\.package-lock.installed" >nul
) else (
    echo   Node packages are up to date
)

rem --------------------------------------------------------------------------
echo [4/5] Starting services
rem --------------------------------------------------------------------------
start "GradePilot AI - API" /min cmd /k "cd /d "%ROOT%\backend" && "%VENV_PY%" -m uvicorn app.main:app --host 127.0.0.1 --port 8000"
start "GradePilot AI - Worker" /min cmd /k "cd /d "%ROOT%\backend" && "%VENV_PY%" -m celery -A app.tasks.celery_app worker --loglevel=info --pool=solo"
start "GradePilot AI - Web" /min cmd /k "cd /d "%ROOT%\frontend" && npm run dev"
echo   API, worker and web app started in minimised windows

rem --------------------------------------------------------------------------
echo [5/5] Waiting for the API
rem --------------------------------------------------------------------------
set /a TRIES=0
:wait_api
curl -s -f -o nul http://127.0.0.1:8000/api/health >nul 2>&1
if not errorlevel 1 goto :ready
set /a TRIES+=1
if !TRIES! GEQ 60 (
    echo   The API did not answer within 60 seconds. Open the "GradePilot AI - API" window for details.
    goto :fail
)
rem ping waits about a second and, unlike timeout, works without an interactive console
ping -n 2 127.0.0.1 >nul
goto :wait_api

:ready
echo.
echo   GradePilot AI is running
echo     App ............ http://localhost:5173
echo     API docs ....... http://localhost:8000/api/docs
echo.
echo   First time? Teachers and students sign up in the app. Create an administrator with:
echo     cd backend
echo     .venv\Scripts\python -m app.cli create-admin --email you@example.edu --name "Your Name"
echo.
echo   Stop everything with stop.bat
echo.
if defined OPEN_BROWSER (
    ping -n 4 127.0.0.1 >nul
    start "" http://localhost:5173
)
endlocal
exit /b 0

rem --------------------------------------------------------------------------
:offer_install
rem  %1 = winget package id, %2 = display name
echo.
echo   %~2 is required but was not found.
where winget >nul 2>&1
if errorlevel 1 (
    echo   Install it from the official website, then run start.bat again.
    pause
    exit /b 1
)
choice /c YN /m "  Install %~2 now with winget"
if errorlevel 2 (
    echo   Install %~2, then run start.bat again.
    pause
    exit /b 1
)
winget install -e --id %~1 --accept-package-agreements --accept-source-agreements
echo.
echo   Done. Close this window and run start.bat again so Windows picks up the new PATH.
pause
exit /b 1

:pip_failed
echo.
echo   Installing Python packages failed.
echo   If the error mentions "long path support", move the project to a shorter folder
echo   such as C:\dev\GradePilot-AI, or enable long paths in Windows, then run start.bat again.
goto :fail

:fail
echo.
echo   GradePilot AI did not start.
pause
endlocal
exit /b 1
