@echo off
title BrandHRMS Speech-to-Text Microservice
cd /d "%~dp0"

echo ========================================================
echo   BrandHRMS Speech-to-Text Microservice (Faster-Whisper)
echo ========================================================
echo.

if not exist "venv\Scripts\activate.bat" (
    echo [INFO] Virtual environment not found. Creating one...
    python -m venv venv
    if errorlevel 1 (
        echo [ERROR] Failed to create venv. Please ensure Python 3.10+ is installed.
        pause
        exit /b 1
    )
    echo [INFO] Installing required packages...
    call venv\Scripts\activate.bat
    pip install -r requirements.txt
) else (
    call venv\Scripts\activate.bat
)

echo [INFO] Starting Uvicorn on http://0.0.0.0:8000 ...
echo [INFO] Swagger API Docs available at http://localhost:8000/docs
echo.

call venv\Scripts\python.exe -m uvicorn main:app --host 0.0.0.0 --port 8000

pause
