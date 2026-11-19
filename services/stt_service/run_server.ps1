Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  BrandHRMS Speech-to-Text Microservice (Faster-Whisper)  " -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $PSScriptRoot

if (-not (Test-Path "venv\Scripts\python.exe")) {
    Write-Host "[INFO] Virtual environment not found. Creating one..." -ForegroundColor Yellow
    python -m venv venv
    & .\venv\Scripts\pip.exe install -r requirements.txt
}

Write-Host "[INFO] Uvicorn server running on http://0.0.0.0:8000" -ForegroundColor Green
Write-Host "[INFO] Swagger API Docs at http://localhost:8000/docs" -ForegroundColor Green
Write-Host ""

& .\venv\Scripts\python.exe -m uvicorn main:app --host 0.0.0.0 --port 8000
