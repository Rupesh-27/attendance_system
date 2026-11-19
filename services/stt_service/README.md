# BrandHRMS Speech-to-Text Microservice

A standalone, self-hosted Speech-to-Text (STT) microservice powered by **Faster-Whisper** and **FastAPI**.

## Features
- **Fast Transcription:** Uses CTranslate2-based Faster-Whisper (~4x faster than original Whisper).
- **VAD Silence Filtering:** Integrated Silero VAD strips out background silence and clicks.
- **Multilingual Support:** Supports 99+ languages (English, German, Russian, Belarusian, etc.) with automatic language detection.
- **Privacy & GDPR-Compliant:** Audio files are processed in-memory / temporary cache and deleted immediately after transcription.

## Endpoints
- `GET /health` - Service health status and loaded model info.
- `POST /api/v1/stt/transcribe` - Accepts audio file (`file` field via multipart/form-data) and returns:
  ```json
  {
    "success": true,
    "text": "I need two days of sick leave.",
    "language": "en",
    "language_probability": 0.98,
    "duration": 2.45
  }
  ```
- `GET /docs` - Interactive Swagger UI for testing in browser.

## How to Run

### Option A: Using the batch script (Windows)
Double-click `run_server.bat` or run:
```cmd
run_server.bat
```

### Option B: Manual Setup
```bash
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

## Production Deployment on Company GPU Server
Set environment variables:
```bash
export WHISPER_MODEL="large-v3-turbo"
export WHISPER_DEVICE="cuda"
export WHISPER_COMPUTE_TYPE="float16"
uvicorn main:app --host 0.0.0.0 --port 8000 --workers 2
```
