import os
import shutil
import tempfile
from typing import Any, Dict, List, Optional
from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from faster_whisper import WhisperModel
from ai_agent import check_ollama_health, parse_hr_message

app = FastAPI(
    title="BrandHRMS AI & Speech-to-Text Microservice",
    description="Self-hosted Faster-Whisper STT + Ollama (Qwen3.5-2B) HR Assistant for BrandHRMS",
    version="2.0.0"
)

# Enable CORS for Flutter mobile app requests
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Configuration: defaults to CPU / small model for multilingual accuracy.
# When deploying to company GPU server, set WHISPER_DEVICE=cuda and WHISPER_MODEL=large-v3-turbo.
MODEL_NAME = os.getenv("WHISPER_MODEL", "small")
DEVICE = os.getenv("WHISPER_DEVICE", "cpu")
COMPUTE_TYPE = os.getenv("WHISPER_COMPUTE_TYPE", "int8")

# HR Domain vocabulary prompts for the 4 priority languages to maximize transcription accuracy
HR_DOMAIN_PROMPTS = {
    "en": "BrandHRMS, sick leave, casual leave, earned leave, permission, check in, check out, attendance, balance, days, Ruby.",
    "de": "BrandHRMS, Krankmeldung, Erholungsurlaub, Zeiterfassung, Urlaubstage, Anwesenheit, Gleittag, Genehmigung, Urlaub.",
    "be": "BrandHRMS, бальнічны, водпуск, улік працоўнага часу, наведвальнасць, дазвол, баланс, праца.",
    "ta": "BrandHRMS, விடுப்பு, மருத்துவ விடுப்பு, வருகை பதிவு, அனுமதி, விடுமுறை, இருப்பு, பணி, நாள்."
}

print(f"Loading Faster-Whisper model '{MODEL_NAME}' on device '{DEVICE}' ({COMPUTE_TYPE})...")
model = WhisperModel(
    model_size_or_path=MODEL_NAME,
    device=DEVICE,
    compute_type=COMPUTE_TYPE
)
print(f"Faster-Whisper '{MODEL_NAME}' model loaded successfully and ready!")

class AiChatRequest(BaseModel):
    message: str
    language: str = "en"
    today: Optional[str] = None
    leave_types: Optional[List[Dict[str, Any]]] = None
    balances: Optional[List[Dict[str, Any]]] = None
    history: Optional[List[Dict[str, str]]] = None


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "BrandHRMS AI & STT Microservice",
        "stt_model": MODEL_NAME,
        "stt_device": DEVICE,
        "supported_priority_languages": ["en", "de", "be", "ta"],
        "llm": check_ollama_health(),
    }


@app.post("/api/v1/ai/chat")
def ai_chat(req: AiChatRequest):
    if not req.message or not req.message.strip():
        raise HTTPException(status_code=400, detail="Message cannot be empty.")
    try:
        return parse_hr_message(
            message=req.message,
            language=req.language,
            today_str=req.today,
            leave_types=req.leave_types,
            balances=req.balances,
            history=req.history,
        )
    except Exception as e:
        print(f"[AI ERROR] {type(e).__name__}: {e}")
        raise HTTPException(
            status_code=502,
            detail=f"Ollama AI processing failed (make sure Ollama is running with qwen3.5:2b): {str(e)}",
        )

@app.post("/api/v1/stt/transcribe")
async def transcribe_audio(
    file: UploadFile = File(...),
    language: Optional[str] = Form(None)
):
    # Validate audio file extension
    valid_extensions = ('.m4a', '.wav', '.mp3', '.ogg', '.aac', '.flac')
    filename = file.filename or "recording.m4a"
    if not filename.lower().endswith(valid_extensions):
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported audio format. Allowed formats: {valid_extensions}"
        )

    temp_path = None
    try:
        # Save uploaded audio stream to a temporary file
        suffix = os.path.splitext(filename)[1]
        with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as temp_file:
            shutil.copyfileobj(file.file, temp_file)
            temp_path = temp_file.name

        # Clean language code if provided
        target_lang = language.strip().lower() if language and language.strip() else None

        # Select initial prompt for vocabulary biasing
        initial_prompt = HR_DOMAIN_PROMPTS.get(target_lang, HR_DOMAIN_PROMPTS["en"]) if target_lang else HR_DOMAIN_PROMPTS["en"]

        # Transcribe with faster-whisper
        # vad_filter=True strips silence and non-speech background noise
        segments, info = model.transcribe(
            temp_path,
            language=target_lang,
            initial_prompt=initial_prompt,
            beam_size=5,
            vad_filter=True
        )

        full_text = " ".join([segment.text.strip() for segment in segments]).strip()

        return {
            "success": True,
            "text": full_text,
            "language": info.language,
            "language_probability": round(info.language_probability, 2),
            "duration": round(info.duration, 2)
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Transcription failed: {str(e)}")

    finally:
        # Clean up temporary audio file from disk
        if temp_path and os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except OSError:
                pass

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8000"))
    uvicorn.run("main:app", host="0.0.0.0", port=port)
