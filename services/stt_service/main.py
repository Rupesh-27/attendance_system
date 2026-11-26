import os
import re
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

# Configuration: defaults to small for fast, lightweight cloud deployment on Railway.
MODEL_NAME = os.getenv("WHISPER_MODEL", "small")
DEVICE = os.getenv("WHISPER_DEVICE", "cpu")
COMPUTE_TYPE = os.getenv("WHISPER_COMPUTE_TYPE", "int8")

# Strict enterprise whitelist: ONLY these 4 business languages are permitted
ALLOWED_LANGUAGES = {"en", "de", "be", "ta"}

# HR Domain vocabulary prompts for the 4 priority languages to maximize transcription accuracy
HR_DOMAIN_PROMPTS = {
    "en": "BrandHRMS, sick leave, casual leave, earned leave, permission, check in, check out, attendance, balance, days, Ruby.",
    "de": "BrandHRMS, Krankmeldung, Erholungsurlaub, Zeiterfassung, Urlaubstage, Anwesenheit, Gleittag, Genehmigung, Urlaub, Grund, bitte, stornieren, zurückziehen.",
    "be": "BrandHRMS, бальнічны, водпуск, улік працоўнага часу, наведвальнасць, дазвол, баланс, праца, прычына.",
    "ta": "BrandHRMS, விடுப்பு, மருத்துவ விடுப்பு, சாதாரண விடுப்பு, வருகை பதிவு, அனுமதி, விடுமுறை, இருப்பு, பணி, நாள், காரணம், திரும்பப் பெறுதல்."
}
MULTILINGUAL_HR_PROMPT = (
    "BrandHRMS, бальнічны, водпуск, адгул, улік працоўнага часу, наведвальнасць, прычына, "
    "Krankmeldung, Erholungsurlaub, Zeiterfassung, Urlaubstage, Anwesenheit, "
    "விடுப்பு, மருத்துவ விடுப்பு, சாதாரண விடுப்பு, வருகை, காரணம், "
    "sick leave, casual leave, earned leave, check in, attendance."
)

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

        # Clean language code if provided (if 'auto' or not provided, Whisper detects automatically)
        target_lang = (
            language.strip().lower()
            if language and language.strip() and language.strip().lower() not in ("auto", "none")
            else None
        )
        if target_lang and target_lang not in ALLOWED_LANGUAGES:
            target_lang = None

        # Select initial prompt for vocabulary biasing
        if target_lang and target_lang in HR_DOMAIN_PROMPTS:
            initial_prompt = HR_DOMAIN_PROMPTS[target_lang]
        else:
            initial_prompt = MULTILINGUAL_HR_PROMPT

        # Transcribe with faster-whisper
        # vad_filter=True strips silence and non-speech background noise
        full_text = ""
        detected_lang = target_lang or "en"
        prob = 1.0
        dur = 0.0

        try:
            segments, info = model.transcribe(
                temp_path,
                language=target_lang,
                initial_prompt=initial_prompt,
                beam_size=5,
                vad_filter=True,
                vad_parameters=dict(threshold=0.35, min_silence_duration_ms=500)
            )
            seg_list = list(segments)
            full_text = " ".join([s.text.strip() for s in seg_list]).strip()
            if info:
                detected_lang = getattr(info, "language", detected_lang)
                prob = getattr(info, "language_probability", 1.0)
                dur = getattr(info, "duration", 0.0)
        except ValueError as ve:
            if "empty sequence" in str(ve).lower():
                print("[STT WARN] VAD found no speech segments. Retrying with vad_filter=False...")
                try:
                    segments, info = model.transcribe(
                        temp_path,
                        language=target_lang,
                        initial_prompt=initial_prompt,
                        beam_size=5,
                        vad_filter=False
                    )
                    seg_list = list(segments)
                    full_text = " ".join([s.text.strip() for s in seg_list]).strip()
                    if info:
                        detected_lang = getattr(info, "language", detected_lang)
                        prob = getattr(info, "language_probability", 1.0)
                        dur = getattr(info, "duration", 0.0)
                except Exception as inner_e:
                    print(f"[STT WARN] Fallback without VAD also yielded no speech: {inner_e}")
                    full_text = ""
            else:
                raise ve

        # AI Assistant 4-Language Focus: (en, de, be, ta)
        # 1. If Tanglish (Tamil spoken with English loan words) was mistakenly transcribed with Devanagari phonetics,
        #    re-decode strictly in Tamil ('ta') so the AI Assistant receives clean Tamil.
        # 2. If formal Telugu was tagged as Sanskrit ('sa'), re-decode in Telugu ('te').
        # 3. For any other language (Telugu 'te', Hindi 'hi', Kannada 'kn', etc.), preserve the employee's
        #    spoken text so the AI Assistant can explain politely that only 4 languages are supported.
        #    NEVER force speech into blank English!
        has_devanagari = bool(re.search(r"[\u0900-\u097F]", full_text))
        allowed_probs = {
            code: p for code, p in (getattr(info, "all_language_probs", []) or [])
            if code in ALLOWED_LANGUAGES
        }

        # Case A: Tanglish mistakenly tagged as Hindi/Devanagari
        tanglish_markers = ["enakku", "ippadi", "katturiya", "leavukku", "venum", "nandri", "romba", "varugai", "karanam"]
        is_tanglish = any(m in full_text.lower() for m in tanglish_markers) or bool(re.search(r"[\u0B80-\u0BFF]", full_text))
        if has_devanagari and is_tanglish:
            print("[STT GUARDRAIL] Detected Tanglish with Devanagari phonetics. Re-decoding in Tamil ('ta')...")
            try:
                segments, re_info = model.transcribe(
                    temp_path,
                    language="ta",
                    initial_prompt=HR_DOMAIN_PROMPTS.get("ta", MULTILINGUAL_HR_PROMPT),
                    beam_size=5,
                    vad_filter=False
                )
                re_text = " ".join([s.text.strip() for s in segments]).strip()
                if re_text:
                    full_text = re_text
                    detected_lang = "ta"
            except Exception as e:
                print(f"[STT GUARDRAIL WARN] Tanglish re-decode failed: {e}")

        # Case B: Formal Telugu tagged as Sanskrit ('sa')
        elif detected_lang == "sa":
            print("[STT GUARDRAIL] Detected formal Telugu tagged as Sanskrit ('sa'). Re-decoding in Telugu ('te')...")
            try:
                segments, re_info = model.transcribe(
                    temp_path,
                    language="te",
                    beam_size=5,
                    vad_filter=False
                )
                re_text = " ".join([s.text.strip() for s in segments]).strip()
                if re_text:
                    full_text = re_text
                    detected_lang = "te"
            except Exception as e:
                print(f"[STT GUARDRAIL WARN] Telugu re-decode failed: {e}")

        # Case C: Belarusian speech tagged as Russian ('ru') or Ukrainian ('uk')
        elif detected_lang in ("ru", "uk") and allowed_probs.get("be", 0.0) >= 0.15:
            print("[STT GUARDRAIL] Re-decoding Slavic speech into whitelisted Belarusian ('be')...")
            try:
                segments, re_info = model.transcribe(
                    temp_path,
                    language="be",
                    initial_prompt=HR_DOMAIN_PROMPTS.get("be", MULTILINGUAL_HR_PROMPT),
                    beam_size=5,
                    vad_filter=False
                )
                re_text = " ".join([s.text.strip() for s in segments]).strip()
                if re_text:
                    full_text = re_text
                    detected_lang = "be"
            except Exception as e:
                print(f"[STT GUARDRAIL WARN] Belarusian re-decode failed: {e}")

        # Guard: If Whisper acoustically tagged audio as 'ta', but the transcribed text has
        # NO Tamil script and NO Tanglish words, correct it to 'en' (prevents English misclassification).
        if detected_lang == "ta":
            has_tamil = bool(re.search(r"[\u0B80-\u0BFF]", full_text))
            tanglish_all = [
                "enakku", "ippadi", "katturiya", "leavukku", "venum", "nandri", "romba",
                "varugai", "karanam", "viduppu", "maruthuva", "naalaikku", "inraikku",
                "enraikku", "thevai", "edukka", "kodunga", "thirumba", "pannu", "panni"
            ]
            t_words = set(re.findall(r"\b[a-zA-Z]+\b", full_text.lower()))
            is_tanglish_text = any(w in t_words for w in tanglish_all)
            if not has_tamil and not is_tanglish_text:
                detected_lang = "en"

        return {
            "success": True,
            "text": full_text,
            "language": detected_lang,
            "language_probability": round(prob, 2),
            "duration": round(dur, 2)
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
