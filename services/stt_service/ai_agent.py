import json
import os
import re
import time
from datetime import date, datetime, timedelta
from typing import Any, Dict, List, Optional, Tuple

import requests

# Configuration: defaults to local Ollama with qwen2.5:1.5b (fast on laptop CPU).
# When moving to the company GPU server, simply set OLLAMA_URL and OLLAMA_MODEL (e.g. qwen2.5:7b or qwen3.5:2b).
OLLAMA_URL = os.getenv("OLLAMA_URL", "http://127.0.0.1:11434").rstrip("/")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "qwen2.5:1.5b")
OLLAMA_TIMEOUT_SECONDS = int(os.getenv("OLLAMA_TIMEOUT_SECONDS", "120"))

LANGUAGE_NAMES = {
    "en": "English",
    "de": "German",
    "be": "Belarusian",
    "ta": "Tamil",
}


def detect_language(text: str, fallback_lang: str = "en") -> str:
    """Auto-detect if text is Tamil, German, Belarusian, or English."""
    if not text:
        return fallback_lang or "en"

    # 1. Tamil script detection (Unicode block U+0B80 to U+0BFF)
    if re.search(r"[\u0B80-\u0BFF]", text):
        return "ta"

    # Transliterated Tamil (Tanglish) keywords
    tanglish_words = [
        "viduppu", "leavukku", "maruthuva", "varugai", "karanam",
        "naalaikku", "inraikku", "enraikku", "thevai", "venum",
        "edukka", "kodunga", "thirumba", "nandri", "romba"
    ]
    t_lower = text.lower()
    if any(re.search(rf"\b{w}\b", t_lower) for w in tanglish_words):
        return "ta"

    # 2. Cyrillic / Belarusian script detection (Unicode block U+0400 to U+04FF)
    if re.search(r"[\u0400-\u04FF]", text):
        return "be"

    # Transliterated Belarusian keywords (Latin alphabet)
    belarusian_translit_words = [
        "balnik", "balnikny", "balnikni", "balnichny", "balnicny", "bolnichny", "balnitsa",
        "chachu", "haku", "aformic", "aformits", "aformik", "ahakuaformik",
        "vodpusk", "adpachynak", "adgul", "zautra", "paslyazautra",
        "syonnya", "dzen", "dzion", "kali laska", "dziakuj"
    ]
    if any(re.search(rf"\b{w}\b", t_lower) for w in belarusian_translit_words):
        return "be"

    # 3. German keywords detection
    german_indicators = [
        "ich", "möchte", "moechte", "urlaub", "krankmeldung", "krankenstand",
        "krank", "bitte", "morgen", "übermorgen", "uebermorgen", "gestern",
        "nächste woche", "naechste woche", "tage", "tag", "grund", "mein",
        "meine", "meinen", "meines", "antrag", "stornieren", "zurückziehen",
        "zurueckziehen", "beantragen", "haben", "guthaben", "anwesenheit",
        "zeiterfassung", "abholen", "feiertag", "sonderurlaub", "arbeit", "heute"
    ]
    german_hits = sum(1 for w in german_indicators if re.search(rf"\b{re.escape(w)}\b", t_lower))
    if german_hits >= 1:
        return "de"

    # 4. Explicit English detection: If text contains common English words and has no non-English script, detect as 'en'
    english_indicators = [
        "what", "when", "where", "which", "how", "why", "who", "is", "are", "can",
        "could", "would", "please", "leave", "leaves", "type", "types", "available",
        "sick", "casual", "paid", "earned", "annual", "apply", "balance", "status",
        "attendance", "check", "today", "tomorrow", "yesterday", "need", "want",
        "reason", "date", "dates", "day", "days", "help", "hello", "hi", "good", "morning"
    ]
    english_hits = sum(1 for w in english_indicators if re.search(rf"\b{re.escape(w)}\b", t_lower))
    if english_hits >= 1 and not re.search(r"[\u0B80-\u0BFF\u0400-\u04FF]", text):
        return "en"

    # 5. Respect fallback if explicitly specified and valid
    if fallback_lang and fallback_lang in ("de", "ta", "be", "en"):
        return fallback_lang

    return "en"


UNSUPPORTED_LANGUAGES: Dict[str, Tuple[str, str, Optional[str], List[str]]] = {
    "te": ("Telugu", "తెలుగు", r"[\u0C00-\u0C7F]", ["kavali", "selavu", "eeroju", "repu", "ninna", "vaddu"]),
    "kn": ("Kannada", "ಕನ್ನಡ", r"[\u0C80-\u0CFF]", ["beku", "raje", "ivattu", "naale", "nange"]),
    "ml": ("Malayalam", "മലയാളം", r"[\u0D00-\u0D7F]", ["venam", "avadi", "innum", "naale", "ennikku"]),
    "hi": ("Hindi", "हिन्दी", r"[\u0900-\u097F]", ["chahiye", "chutti", "aaj", "kal", "bimar", "mujhe"]),
    "mr": ("Marathi", "मराठी", None, ["pahije", "sutti", "aaj", "udya"]),
    "es": ("Spanish", "Español", None, ["vacaciones", "permiso", "enfermo", "manana", "por favor"]),
    "fr": ("French", "Français", None, ["conge", "maladie", "demain", "aujourdhui", "sil vous plait"]),
    "ar": ("Arabic", "العربية", r"[\u0600-\u06FF]", []),
}


def _detect_unsupported_language(text: str, client_lang: Optional[str] = None) -> Optional[Tuple[str, str, str]]:
    """Detect if the input text or client hint represents an unsupported language (e.g. Telugu, Hindi, Spanish)."""
    if not text:
        return None

    t_lower = text.lower().strip()

    # If the text has Tamil script or Belarusian Cyrillic, it's definitely NOT an unsupported language
    if re.search(r"[\u0B80-\u0BFF]", text) or re.search(r"[\u0400-\u04FF]", text):
        return None

    # Check script & keywords for each known unsupported language
    for code, (name, native_name, script_regex, translit_words) in UNSUPPORTED_LANGUAGES.items():
        if script_regex and re.search(script_regex, text):
            # Special guard: if Hindi script matched, make sure it's not accidental Tanglish phonetic transcription
            if code == "hi":
                tanglish_markers = ["enakku", "ippadi", "katturiya", "leavukku", "venum", "nandri", "romba"]
                if any(re.search(rf"\b{w}\b", t_lower) for w in tanglish_markers):
                    return None
            return (code, name, native_name)

        if translit_words:
            if any(re.search(rf"\b{re.escape(w)}\b", t_lower) for w in translit_words):
                return (code, name, native_name)

    # Check if client explicitly sent an unsupported language code
    if client_lang and client_lang.lower() in UNSUPPORTED_LANGUAGES:
        is_pure_latin_english = bool(re.match(r"^[\w\s.,!?'\"-–—()/$%#@&*+;:]+$", text))
        if is_pure_latin_english and client_lang.lower() == "hi":
            # Indian English accent confusion by Whisper: keep as English!
            return None
        code = client_lang.lower()
        name, native_name, _, _ = UNSUPPORTED_LANGUAGES[code]
        return (code, name, native_name)

    return None


def _is_english_reply_for_non_english(reply: str, lang: str) -> bool:
    """Check if model produced an English reply when the target language was German, Tamil, or Belarusian."""
    if lang == "en" or not reply:
        return False
    # If target is Tamil but reply contains no Tamil characters
    if lang == "ta" and not re.search(r"[\u0B80-\u0BFF]", reply):
        return True
    # If target is Belarusian but reply contains no Cyrillic characters
    if lang == "be" and not re.search(r"[\u0400-\u04FF]", reply):
        return True
    # If target is German but reply contains typical English phrases and no German markers
    if lang == "de":
        r_low = reply.lower()
        has_english = any(w in r_low for w in ["i have", "i've", "your", "leave", "application", "please", "confirm", "drafted", "hello", "here is", "updated"])
        has_german = any(w in r_low for w in ["ich", "ihren", "ihre", "urlaub", "bitte", "bestätigen", "hallo", "hier ist", "aktualisiert"])
        if has_english and not has_german:
            return True
    return False


def check_ollama_health() -> Dict[str, Any]:
    """Check if local/remote Ollama is reachable and whether the configured model is pulled."""
    try:
        resp = requests.get(f"{OLLAMA_URL}/api/tags", timeout=3)
        if resp.status_code == 200:
            models = [m.get("name", "") for m in resp.json().get("models", [])]
            model_ready = any(
                m == OLLAMA_MODEL or m.startswith(f"{OLLAMA_MODEL}:")
                for m in models
            )
            return {
                "reachable": True,
                "url": OLLAMA_URL,
                "configured_model": OLLAMA_MODEL,
                "model_ready": model_ready,
                "available_models": models,
            }
        return {
            "reachable": False,
            "url": OLLAMA_URL,
            "configured_model": OLLAMA_MODEL,
            "error": f"HTTP {resp.status_code}",
        }
    except Exception as e:
        return {
            "reachable": False,
            "url": OLLAMA_URL,
            "configured_model": OLLAMA_MODEL,
            "error": str(e),
        }


def _parse_iso_date(val: Optional[str]) -> Optional[date]:
    if not val or not isinstance(val, str):
        return None
    val = val.strip()
    if not re.match(r"^\d{4}-\d{2}-\d{2}$", val):
        return None
    try:
        return datetime.strptime(val, "%Y-%m-%d").date()
    except ValueError:
        return None


def _build_upcoming_calendar(today: date) -> str:
    """Compact 7-day calendar reference so Qwen3.5-2B resolves relative dates fast and accurately."""
    parts = []
    for offset in range(8):
        d = today + timedelta(days=offset)
        day_short = d.strftime("%a")
        if offset == 0:
            tag = f"Today({day_short})"
        elif offset == 1:
            tag = f"Tomorrow({day_short})"
        elif offset == 2:
            tag = f"DayAfterTomorrow({day_short})"
        else:
            tag = f"+{offset}d({day_short})"
        parts.append(f"{tag}={d.isoformat()}")
    return ", ".join(parts)


def _match_leave_type(
    raw_type: Optional[str],
    leave_types: List[Dict[str, Any]],
) -> Optional[Dict[str, Any]]:
    """Map model output (including typos or German/Tamil/Belarusian terms) to a real company LeaveType."""
    if not raw_type or not leave_types:
        return None

    normalized = raw_type.strip().lower()

    for lt in leave_types:
        name = str(lt.get("name", "")).strip().lower()
        code = str(lt.get("code", "")).strip().lower()
        if normalized == name or normalized == code:
            return lt
    for lt in leave_types:
        name = str(lt.get("name", "")).strip().lower()
        if name and (name in normalized or normalized in name):
            return lt

    category_keywords = {
        "sick": [
            "sick", "six", "seek", "thick", "medical", "fever", "ill", "doctor", "hospital", "sl", "headache", "cold",
            "krank", "krankmeldung", "krankenstand", "krankschreibung", "arzt", "fieber", "erkältung", "unwohl",
            "бальнічн", "хвароб", "тэмпература", "урач", "лячэнне",
            "balnik", "balnikny", "balnikni", "balnichny", "balnicny", "bolnichny", "balnitsa",
            "மருத்துவ", "காய்ச்சல்", "உடல்நிலை", "உடம்பு சரி இல்லை", "டாக்டர்", "மருத்துவம்", "சிக்",
        ],
        "casual": [
            "casual", "cl", "personal", "urgent", "sonderurlaub", "gleittag", "privat", "persönlich", "dringend",
            "адгул", "асабіст", "adgul",
            "சாதாரண", "தனிப்பட்ட", "அவசர", "குடும்ப", "கோவில்",
        ],
        "earned": [
            "earned", "annual", "vacation", "privilege", "el", "pl", "al", "holiday",
            "urlaub", "erholungsurlaub", "jahresurlaub", "urlaubstage", "urlaubstag",
            "водпуск", "адпачынак", "adpachynak", "vodpusk",
            "ஈட்டிய", "விடுமுறை", "வருடாந்திர", "சுற்றுலா",
        ],
        "unpaid": [
            "unpaid", "lop", "loss of pay", "unbezahlt", "ohne bezahlung", "без захавання",
        ],
    }

    detected_category = None
    for category, keywords in category_keywords.items():
        for kw in keywords:
            if len(kw) <= 2:
                if re.search(rf"\b{re.escape(kw)}\b", normalized):
                    detected_category = category
                    break
            elif kw in normalized:
                detected_category = category
                break
        if detected_category:
            break

    if detected_category:
        for lt in leave_types:
            name = str(lt.get("name", "")).strip().lower()
            code = str(lt.get("code", "")).strip().lower()
            combined = f"{name} {code}"
            if detected_category == "sick" and ("sick" in combined or code == "sl" or "medical" in combined):
                return lt
            if detected_category == "casual" and ("casual" in combined or code == "cl"):
                return lt
            if detected_category == "earned" and (
                "earned" in combined or "annual" in combined or code == "el" or "privilege" in combined
            ):
                return lt
            if detected_category == "unpaid" and ("unpaid" in combined or "lop" in combined):
                return lt

    return None


def _build_system_prompt(
    today: date,
    language_code: str,
    leave_types: List[Dict[str, Any]],
    balances: List[Dict[str, Any]],
) -> str:
    lang_label = LANGUAGE_NAMES.get(language_code, "English")
    calendar_ref = _build_upcoming_calendar(today)

    lt_names = (
        ", ".join(str(lt.get("name", "")) for lt in leave_types if lt.get("name"))
        if leave_types
        else "Sick Leave, Casual Leave, Earned Leave"
    )
    bal_summary = (
        ", ".join(
            f"{b.get('leaveTypeName', 'Leave')}={b.get('remainingDays', 0)}d"
            for b in balances
        )
        if balances
        else "N/A"
    )

    return (
        f"You are BrandHR Assistant. Reply ONLY with a single JSON object.\n"
        f"Calendar: {calendar_ref}\n"
        f"LeaveTypes: {lt_names}\n"
        f"Balances: {bal_summary}\n"
        f"UserLang: {lang_label}\n"
        f"CRITICAL LANGUAGE RULE: The user communicates in {lang_label}. You MUST write the short friendly 'reply' field strictly in {lang_label}. Never reply in English when UserLang is {lang_label}!\n"
        f"JSON keys: intent, leave_type, start_date, end_date, is_half_day, half_day_session, reason, reply.\n"
        f"Intents:\n"
        f"- apply_leave: ONLY when user gave leave_type AND start_date AND reason.\n"
        f"- update_draft: user wants to change, update, or edit the reason, date, or leave type of their current leave request (e.g. 'change my reason to...', 'update reason...', 'change date to...'). Identify updated reason, leave_type (or null), start_date (or null).\n"
        f"- withdraw_leave: user wants to withdraw, cancel, delete, drop, or revoke an already submitted/applied leave (e.g. 'withdraw my casual leave', 'cancel leave for Nov 20', 'cancel my leave application'). Identify start_date (or null) and leave_type (or null).\n"
        f"- need_more_info: user wants leave BUT did not give start_date, leave_type, or reason. Ask briefly for the missing details in reply.\n"
        f"- check_balance: asks remaining leave balance. If user asked about a specific leave type (e.g. 'casual leave', 'sick leave', 'annual leave', 'urlaub'), extract that leave_type. Otherwise set leave_type=null.\n"
        f"- leave_status: asks to view, check, or see pending/approved leave requests or applications (e.g. 'my leave applications', 'view existing casual leave', 'leave status', 'my requests').\n"
        f"- today_attendance: asks today's check-in/hours.\n"
        f"- general_help: greeting or other.\n"
        f"STRICT ANTI-HALLUCINATION RULES:\n"
        f"1. NEVER guess or invent start_date, end_date, or reason! If the user did NOT mention a date, set start_date=null and end_date=null.\n"
        f"2. If the user did NOT mention a reason (like fever, personal work, wedding), set reason=null. NEVER invent 'family emergency' or any fake reason.\n"
        f"3. Fix voice typos ('six leave'->Sick Leave). Map Belarusian/German/Tamil terms: 'бальнічны'/'balnikny'=Sick Leave, 'водпуск'/'vodpusk'=Earned Leave, 'адгул'/'adgul'=Casual Leave, 'Krankmeldung'=Sick Leave, 'மருத்துவ விடுப்பு'=Sick Leave.\n"
        f"4. Dates must be YYYY-MM-DD or null. 'today'=Today, 'tomorrow'=Tomorrow (+1d), 'day after tomorrow'=DayAfterTomorrow (+2d), 'übermorgen'=DayAfterTomorrow (+2d). Never confuse 'day after tomorrow' with 'tomorrow'!\n"
        f"5. half_day_session is FIRST_HALF, SECOND_HALF, or null. Write short friendly 'reply' in {lang_label}.\n"
        f"6. ROLE: You are the BrandHR Assistant replying to the employee. Never speak as the employee (do NOT say 'I will be out sick' or 'I will not be able to work'). Always say 'I have drafted your leave application...'."
    )


def _has_date_mention(text: str) -> bool:
    """Deterministic check across EN/DE/BE/TA to verify the user actually mentioned a date."""
    t = text.lower()
    date_keywords = [
        # English
        "today", "tomorrow", "yesterday", "tonight", "next week", "this week",
        "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
        "january", "february", "march", "april", "may", "june", "july",
        "august", "september", "october", "november", "december",
        "jan ", "feb ", "mar ", "apr ", "jun ", "jul ", "aug ", "sep ", "oct ", "nov ", "dec ",
        # German
        "heute", "morgen", "übermorgen", "uebermorgen", "gestern", "nächste woche",
        "montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag", "sonntag",
        "januar", "februar", "märz", "maerz", "mai", "juni", "juli", "oktober", "dezember",
        # Belarusian
        "сёння", "заўтра", "паслязаўтра", "учора", "панядзелак", "аўторак",
        "серада", "чацвер", "пятніца", "субота", "нядзеля", "тыдзень",
        "студз", "лют", "сакавік", "красавік", "чэрв", "ліпен", "жніў", "верас", "кастрыч", "лістапад", "снеж",
        "zautra", "paslyazautra", "syonnya", "uchora",
        # Tamil
        "இன்று", "இன்னைக்கு", "நாளை", "நாளைக்கு", "நேற்று",
        "திங்கள்", "செவ்வாய்", "புதன்", "வியாழன்", "வெள்ளி", "சனி", "ஞாயிறு", "வாரம்",
        "ஜனவரி", "பிப்ரவரி", "மார்ச்", "ஏப்ரல்", "ஜூன்", "ஜூலை", "ஆகஸ்ட்", "செப்டம்பர்", "அக்டோபர்", "நவம்பர்", "டிசம்பர்",
        "naalaikku", "naalaiku", "naalaiki", "inraikku", "innaikku", "innikku", "netru",
    ]
    if any(kw in t for kw in date_keywords):
        return True
    # Explicit numeric date formats: 2026-11-19, 19/11, 19-11, 19.11, 19th, 21st, 2nd, 3rd
    if re.search(r"\b\d{4}-\d{2}-\d{2}\b", t):
        return True
    if re.search(r"\b\d{1,2}[/\-.]\d{1,2}(?:[/\-.]\d{2,4})?\b", t):
        return True
    if re.search(r"\b\d{1,2}(?:st|nd|rd|th)\b", t):
        return True
    return False


def _is_withdrawal_request(text: str) -> bool:
    """Detect if the user is asking to cancel, withdraw, or drop an existing leave application."""
    t = text.lower()
    withdrawal_cues = [
        "withdraw", "withdrawn", "withdrawing",
        "cancel", "cancellation", "cancelling", "canceling",
        "drop my leave", "drop leave", "revoke", "take back",
        # German
        "zurückziehen", "zurueckziehen", "stornieren", "stornierung", "abbrechen",
        # Belarusian
        "адазваць", "адмяніць", "скасаваць",
        # Tamil
        "ரத்து", "திரும்பப்பெற", "திரும்ப பெற",
    ]
    return any(cue in t for cue in withdrawal_cues)


def _is_gratitude_or_farewell(text: str) -> bool:
    """Detect if the message is purely or predominantly gratitude, polite closure, or farewell."""
    if not text:
        return False
    t = text.lower().strip()
    t_clean = re.sub(r"[^\w\s]", " ", t)
    t_clean = re.sub(r"\s+", " ", t_clean).strip()

    # If the user is combining gratitude with a concrete new request or details, don't hijack it
    request_cues = [
        "apply", "take", "need", "want", "book", "submit", "change", "cancel", "withdraw",
        "balance", "status", "attendance", "present", "check in", "urlaub", "krank",
        "водпуск", "бальнічн", "адгул", "விடுப்பு", "வருகை", "இருப்பு", "fever", "sick",
        "casual", "tomorrow", "yesterday", "heute", "morgen", "заўтра", "நாளை",
        "leave", "type", "date", "dates", "reason", "check", "verify", "duration", "client", "meeting",
        "paid", "earned", "unpaid", "november", "december", "january"
    ]
    if any(re.search(rf"\b{re.escape(cue)}\b", t_clean) for cue in request_cues):
        return False

    # Strictly match whole gratitude phrases with word boundaries — never use substring match for 'ty' or 'thx'!
    gratitude_patterns = [
        r"\bthank\s+you\b", r"\bthanks\b", r"\bthank\s+u\b", r"\bcheers\b", r"\bappreciate\s+it\b",
        r"\bdanke\b", r"\bvielen\s+dank\b", r"\bherzlichen\s+dank\b", r"\bdankeschön\b", r"\bdanke\s+schön\b", r"\bdanke\s+dir\b",
        r"\bநன்றி\b", r"\bமிக்க\s+நன்றி\b", r"\bரொம்ப\s+நன்றி\b", r"\bnandri\b", r"\bromba\s+nandri\b", r"\bmikka\s+nandri\b",
        r"\bдзякуй\b", r"\bвялікі\s+дзякуй\b", r"\bшчыры\s+дзякуй\b", r"\bdziakuj\b", r"\bdziakui\b",
        r"\bbye\b", r"\bgoodbye\b", r"\bsee\s+you\b", r"\btschüss\b", r"\bauf\s+wiedersehen\b", r"\bбывай\b", r"\bда\s+пабачэння\b"
    ]

    return any(re.search(pat, t) for pat in gratitude_patterns)


def _is_confirm_submit(text: str) -> bool:
    """Detect if user is confirming or verbally commanding to submit/apply the current draft."""
    if not text:
        return False
    t = text.lower().strip()
    t_clean = re.sub(r"[^\w\s]", " ", t)
    t_clean = re.sub(r"\s+", " ", t_clean).strip()

    # If the user is asking to check, verify, or asking a question before submitting, do NOT submit!
    inquiry_cues = [
        "check", "verify", "before", "once again", "what", "which", "wait", "hold on",
        "can you", "could you", "please check", "tell me", "show me", "how many",
        "überprüfen", "சரிபார்", "சரிபார்க்க", "правер"
    ]
    if any(re.search(rf"\b{re.escape(c)}\b", t_clean) for c in inquiry_cues):
        return False

    cues = [
        r"\bsubmit\s+now\b", r"\bsubmit\s+it\b", r"\byes\s+submit\b", r"\bplease\s+submit\b",
        r"\bconfirm\s+and\s+apply\b", r"\bconfirm\s+submit\b", r"\bconfirm\s+and\s+submit\b",
        r"\bgo\s+ahead\s+and\s+submit\b", r"\bapply\s+it\b", r"\byes\s+please\s+submit\b",
        r"^submit$", r"\bapply\s+now\b",
        # German
        r"\bjetzt\s+einreichen\b", r"\bbitte\s+einreichen\b", r"\bbestätigen\b", r"\babsenden\b",
        # Tamil
        r"\bசமர்ப்பி\b", r"\bசமர்ப்பிக்கவும்\b", r"\bஉறுதிப்படுத்து\b", r"\bsubmit\s+pannu\b",
        r"\bsubmit\s+panni\s+kudu\b", r"\bsubmit\s+pannidunga\b", r"\bconfirm\s+pannu\b", r"\baama\s+submit\b",
        # Belarusian
        r"\bпадаць\s+заяўку\b", r"\bадправіць\b", r"\bпацвердзіць\b"
    ]
    return any(re.search(cue, t) for cue in cues)


def _is_leave_types_inquiry(text: str) -> bool:
    """Detect if user is asking what leave types or categories exist in the organization."""
    if not text:
        return False
    t = text.lower()
    inquiry_phrases = [
        "what are the available leave types", "what leave types", "available leave types",
        "types of leave", "which leave types", "list of leave types", "what leaves",
        "what are the leaves", "available leaves", "what kind of leave", "what kinds of leave",
        "which types of leave", "what all leaves", "show leave types", "leave categories",
        # German
        "welche urlaubsarten", "verfügbare urlaubsarten", "arten von urlaub",
        # Belarusian
        "якія віды адпачынку", "віды водпуску",
        # Tamil
        "என்ன விடுப்பு வகைகள்", "விடுப்பு வகைகள் என்ன", "என்னென்ன லீவ் இருக்கு"
    ]
    return any(p in t for p in inquiry_phrases)


def _is_verify_draft(text: str) -> bool:
    """Detect if user is asking to verify or check what date, leave type, or reason was drafted."""
    if not text or _is_leave_types_inquiry(text):
        return False
    t = text.lower().strip()
    cues = [
        "what date", "which date", "what type", "which leave", "what leave", "check date",
        "check reason", "what reason", "what did you draft", "verify details", "verify my leave",
        "what is the date", "what is the reason", "check details", "verify that",
        "can you check", "check the leave", "check the date", "check the reason", "check leave type",
        "check duration", "check the duration", "verify the leave", "verify leave",
        "once again can you check", "can you verify",
        # German
        "welches datum", "welche art", "welcher grund", "überprüfen", "details prüfen", "antrag prüfen",
        # Tamil
        "என்ன தேதி", "என்ன விடுப்பு", "என்ன காரணம்", "சரிபார்", "சரிபார்க்க", "சரி பார்க்க",
        "enna date", "enna leave", "enna reason", "check pannu",
        # Belarusian
        "якая дата", "які від", "якая прычына", "правер", "праверыць"
    ]
    return any(cue in t for cue in cues)


def _is_identity_or_general_inquiry(text: str) -> bool:
    """Detect if the user is asking identity, capability, or conversational greeting questions."""
    if not text:
        return False
    t = text.lower().strip()
    cues = [
        "what is your name", "whats your name", "what's your name", "what are you called",
        "who are you", "what are you", "how are you", "what can you do", "introduce yourself",
        "tell me about yourself", "who made you", "who created you", "who are u",
        # German
        "wie heißt du", "wer bist du", "was bist du", "wie geht es dir", "was kannst du tun", "stell dich vor",
        # Tamil
        "உன் பெயர் என்ன", "உங்கள் பெயர் என்ன", "நீ யார்", "யார் நீ", "என்ன செய்கிறாய்", "எப்படி இருக்கிறாய்",
        "un peyar enna", "un per enna", "neenga yaar", "nee yaar",
        # Belarusian
        "як цябе завуць", "хто ты", "што ты можаш", "як справы"
    ]
    return any(cue in t for cue in cues)


def _has_balance_query(text: str) -> bool:
    """Detect if the user actually asked about remaining balance, quota, or days left."""
    if not text or _is_leave_types_inquiry(text):
        return False
    t = text.lower()
    balance_cues = [
        "balance", "how many", "remaining", "left", "quota", "days left",
        "leave balance", "available", "entitlement", "check balance", "view balance",
        # German
        "guthaben", "saldo", "resturlaub", "verbleibend", "wie viele tage", "übrig", "urlaubssaldo",
        # Tamil
        "இருப்பு", "மீதி", "எத்தனை", "எவ்ளோ", "பாக்கி", "balance",
        # Belarusian
        "баланс", "колькі", "засталося", "рэшта"
    ]
    return any(cue in t for cue in balance_cues)


def _extract_date_from_text(text: str, today: date) -> Optional[date]:
    """Helper to deterministically extract date from phrases across English, German, Belarusian, and Tamil."""
    t = text.lower()
    if any(w in t for w in ["day after tomorrow", "übermorgen", "uebermorgen", "паслязаўтра", "paslyazautra", "நாளை மறுநாள்", "நாளைமறுநாள்", "naalai marunaal", "naalaikku marunaal"]):
        return today + timedelta(days=2)
    if any(w in t for w in ["today", "heute", "сёння", "syonnya", "இன்று", "இன்னைக்கு", "inraikku", "innaikku", "innikku"]):
        return today
    if any(w in t for w in ["tomorrow", "morgen", "заўтра", "zautra", "நாளை", "நாளைக்கு", "naalaikku", "naalaiku", "naalaiki"]):
        return today + timedelta(days=1)
    if any(w in t for w in ["yesterday", "gestern", "учора", "uchora", "நேற்று", "netru"]):
        return today - timedelta(days=1)

    months = {
        "jan": 1, "january": 1, "januar": 1, "студзеня": 1, "студзень": 1,
        "feb": 2, "february": 2, "februar": 2, "лютага": 2, "люты": 2,
        "mar": 3, "march": 3, "märz": 3, "maerz": 3, "сакавіка": 3, "сакавік": 3,
        "apr": 4, "april": 4, "красавіка": 4, "красавік": 4,
        "may": 5, "mai": 5, "мая": 5, "май": 5,
        "jun": 6, "june": 6, "juni": 6, "чэрвеня": 6, "чэрвень": 6,
        "jul": 7, "july": 7, "juli": 7, "ліпеня": 7, "ліпень": 7,
        "aug": 8, "august": 8, "жніўня": 8, "жнівень": 8,
        "sep": 9, "september": 9, "верасня": 9, "верасень": 9,
        "oct": 10, "october": 10, "oktober": 10, "кастрычніка": 10, "кастрычнік": 10,
        "nov": 11, "november": 11, "лістапада": 11, "лістапад": 11,
        "dec": 12, "december": 12, "dezember": 12, "снежня": 12, "снежань": 12,
    }
    m1 = re.search(r"\b([a-zA-Z\u0400-\u04FF]+)\s+(\d{1,2})(?:st|nd|rd|th)?\b", t)
    if m1 and m1.group(1) in months:
        m_num = months[m1.group(1)]
        d_num = int(m1.group(2))
        try:
            return date(today.year, m_num, d_num)
        except ValueError:
            pass

    m2 = re.search(r"\b(\d{1,2})(?:st|nd|rd|th)?\s+([a-zA-Z\u0400-\u04FF]+)\b", t)
    if m2 and m2.group(2) in months:
        d_num = int(m2.group(1))
        m_num = months[m2.group(2)]
        try:
            return date(today.year, m_num, d_num)
        except ValueError:
            pass

    m3 = re.search(r"\b(\d{4})-(\d{2})-(\d{2})\b", t)
    if m3:
        try:
            return date(int(m3.group(1)), int(m3.group(2)), int(m3.group(3)))
        except ValueError:
            pass

    return None


def _extract_date_range_from_text(text: str, today: date) -> Tuple[Optional[date], Optional[date]]:
    """Extract start and end date from phrases like 'from November 28 to December 2' or 'з 28 лістапада да 2 снежня'."""
    m = re.search(
        r"(?:from|з|von)\s+([a-zA-Z0-9\s\u0400-\u04FF]+?)\s+(?:to|да|bis)\s+([a-zA-Z0-9\s\u0400-\u04FF]+?)(?:\s+and\s+the\s+reason|\s+прычына|\s+grund|\s+reason|\s*$)",
        text,
        re.IGNORECASE,
    )
    if m:
        d1 = _extract_date_from_text(m.group(1), today)
        d2 = _extract_date_from_text(m.group(2), today)
        if d1:
            return d1, d2 or d1
    d = _extract_date_from_text(text, today)
    return d, d


def _extract_reason_update(text: str) -> Optional[str]:
    """Detect if user asks to change/update their leave reason, cleanly stripping context/preambles."""
    t = text.strip()

    # If the user is applying for leave or mentioning date ranges, it is an application, NOT an update!
    if re.search(r"\b(apply|applying|want to apply|need to apply|take|taking)\b", t, re.IGNORECASE):
        return None
    if re.search(r"\bfrom\s+[a-z0-9]+\s+to\s+[a-z0-9]+\b", t, re.IGNORECASE):
        return None

    # Priority 1: Standard modification phrases (explicit change/update verbs)
    m = re.search(
        r"(?:change|update|modify|edit|correct)\s+(?:my\s+|the\s+)?(?:reason|recent)\s*(?:to|is|:|,|\s+that|\s+because)?\s*(.+)$",
        t,
        re.IGNORECASE,
    )
    if not m:
        m = re.search(r"new\s+(?:reason|recent)\s*(?:is|to|:)?\s*(.+)$", t, re.IGNORECASE)
    if not m:
        # German
        m = re.search(r"(?:grund\s+(?:ist|ändern\s+in|zu)|neuer\s+grund\s+ist)\s*(.+)$", t, re.IGNORECASE)
    if not m:
        # Tamil
        m = re.search(r"(?:காரணத்தை\s+மாற்று|காரணம்\s*(?:என்னவென்றால்|:)?)\s*(.+)$", t, re.IGNORECASE)
    if not m:
        # Standalone reason response (e.g. user just replies: "Reason: stomach pain" or "The reason is stomach pain")
        # ONLY if the message starts with "reason is" or "the reason is"
        m = re.match(r"^(?:(?:the|my)\s+)?(?:reason|recent)\s+(?:is|to|should be|will be|:)\s*(.+)$", t, re.IGNORECASE)

    if not m:
        return None

    raw = m.group(1).strip()

    # If raw still contains a nested 'the reason is ...' or 'reason is ...'
    sub_m = re.search(
        r"(?:(?:the|my)\s+)?(?:reason|recent)\s+(?:is|to|should be|will be|:)\s*(.+)$",
        raw,
        re.IGNORECASE,
    )
    if sub_m:
        raw = sub_m.group(1).strip()

    # Strip conversational context preambles like 'for casual leave', 'the date is 21 November 2026'
    raw = re.sub(
        r"^(?:for\s+)?(?:casual|sick|earned|annual|cl|sl|el)\s+leave[,.]?\s*",
        "",
        raw,
        flags=re.IGNORECASE,
    )
    raw = re.sub(r"^(?:the\s+)?date\s+is\s+[^,.]*[,.]?\s*", "", raw, flags=re.IGNORECASE)

    # Clean trailing polite particles and ending punctuation
    raw = re.sub(
        r"[,.]?\s*(?:okay|ok|please|thanks|thank you)\??\s*$",
        "",
        raw,
        flags=re.IGNORECASE,
    ).strip()
    raw = raw.strip(". ")

    return raw.capitalize() if raw else None


def _is_reason_grounded(reason: Optional[str], combined_user_text: str) -> bool:
    """Prevent small LLMs from inventing fake reasons like 'family emergency' when user never gave one."""
    if not reason or not isinstance(reason, str):
        return False
    r_clean = reason.strip()
    if not r_clean:
        return False

    user_lower = combined_user_text.lower()
    reason_lower = r_clean.lower()

    # Reject notorious LLM default hallucinations unless user actually said them
    hallucinated_phrases = [
        "family emergency",
        "not specified",
        "unspecified",
        "none",
        "n/a",
        "no reason",
        "general reason",
    ]
    for phrase in hallucinated_phrases:
        if phrase in reason_lower and phrase not in user_lower:
            return False

    # If user spoke in non-ASCII script (Tamil/Belarusian) and LLM translated reason to English,
    # check if user text has explicit reason cues or sufficient words beyond bare command.
    has_non_ascii_user = any(ord(ch) > 127 for ch in combined_user_text)
    reason_cues = [
        "because", "due to", "since", "for ", "having ", "suffering", "feeling",
        "wegen", "weil", "da ich",
        "бо ", "таму што", "з-за",
        "காரணமாக", "ஏனெனில்", "உடல்நிலை", "காய்ச்சல்",
    ]
    if has_non_ascii_user and not any(ord(ch) > 127 for ch in r_clean):
        return any(cue in user_lower for cue in reason_cues)

    # Check content-word overlap between LLM reason and user's actual spoken/typed words
    stopwords = {
        "the", "and", "for", "with", "that", "this", "from", "have", "need", "want",
        "apply", "leave", "sick", "casual", "earned", "annual", "medical", "half",
        "day", "days", "tomorrow", "today", "next", "week", "please", "take", "care",
        "work", "personal", "off", "time", "going", "will", "not", "able", "come",
    }
    reason_words = [
        w for w in re.findall(r"[a-zA-Z\u0400-\u04FF\u0B80-\u0BFF]+", reason_lower)
        if len(w) >= 3 and w not in stopwords
    ]
    if not reason_words:
        # e.g. reason is "Personal work" — allow ONLY if user actually said "personal"
        return ("personal" in reason_lower and "personal" in user_lower) or any(
            cue in user_lower for cue in ["because", "due to", "wegen", "காரணமாக", "таму што"]
        )

    return any(w in user_lower for w in reason_words)


def _reply_asks_for_info(reply: str) -> bool:
    """Detect if the model's own reply text is asking the user for missing details."""
    r = reply.lower()
    ask_phrases = [
        "please provide", "which date", "what date", "start date", "how many days",
        "what is the reason", "please specify", "could you provide", "tell me the date",
        "welches datum", "wie viele tage", "grund",
        "на якія даты", "які тып", "прычыну",
        "எந்த தேதி", "எத்தனை நாள்", "காரணம்",
    ]
    return any(p in r for p in ask_phrases)


def _fallback_missing_info_reply(
    lang: str,
    missing_type: bool,
    missing_date: bool,
    missing_reason: bool,
    leave_type_name: Optional[str] = None,
) -> str:
    lt_label = leave_type_name or "leave"
    if lang == "de":
        if missing_type and missing_date:
            return "Gerne! Welche Urlaubsart, welches Datum (und wie viele Tage) sowie welchen Grund möchten Sie angeben?"
        if missing_date and missing_reason:
            return f"Gerne ({lt_label})! Für welches Datum (wie viele Tage) und aus welchem Grund?"
        if missing_date:
            return f"Für welches Datum (und wie viele Tage) möchten Sie {lt_label} beantragen?"
        if missing_reason:
            return f"Alles klar für {lt_label}! Was ist der Grund für Ihren Antrag?"
        return "Welche Urlaubsart möchten Sie beantragen (z. B. Krankmeldung, Urlaub)?"
    if lang == "be":
        if missing_type and missing_date:
            return "З задавальненнем! Які тып адпачынку, на якія даты і якая прычына?"
        if missing_date and missing_reason:
            return f"Зразумела ({lt_label})! На якія даты (колькі дзён) і якая прычына?"
        if missing_date:
            return f"На якія даты (і на колькі дзён) вам патрэбны {lt_label}?"
        if missing_reason:
            return f"Добра ({lt_label})! Укажыце, калі ласка, прычыну."
        return "Які тып адпачынку вы хочаце ўзяць (напрыклад, бальнічны або водпуск)?"
    if lang == "ta":
        if missing_type and missing_date:
            return "நிச்சயமாக! எந்த வகை விடுப்பு, எந்த தேதிகள் மற்றும் காரணம் என்ன?"
        if missing_date and missing_reason:
            return f"சரி ({lt_label})! எந்த தேதியிலிருந்து எத்தனை நாட்களுக்கு, என்ன காரணத்திற்காக விடுப்பு வேண்டும்?"
        if missing_date:
            return f"{lt_label} எந்த தேதியிலிருந்து எத்தனை நாட்களுக்கு வேண்டும்?"
        if missing_reason:
            return f"சரி ({lt_label})! விடுப்புக்கான காரணத்தைக் கூறவும்."
        return "எந்த வகை விடுப்பு வேண்டும் (எ.கா: மருத்துவ விடுப்பு, சாதாரண விடுப்பு)?"

    # Default English
    if missing_type and missing_date:
        return "Sure! Which leave type, start date (and how many days), and reason would you like to apply for?"
    if missing_date and missing_reason:
        return f"Got it — {lt_label}! Which start date (and how many days) do you need, and what is the reason?"
    if missing_date:
        return f"Got it — {lt_label}! Which start date (and how many days) would you like to apply for?"
    if missing_reason:
        return f"Got it — {lt_label}! What is the reason for your leave?"
    return "Which leave type would you like to apply for (e.g., Sick Leave, Casual Leave, Earned Leave)?"


def _extract_json_object(raw_text: str) -> Dict[str, Any]:
    text = raw_text.strip()
    if text.startswith("```"):
        text = re.sub(r"^```(?:json)?\s*", "", text)
        text = re.sub(r"\s*```$", "", text)
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        match = re.search(r"\{.*\}", text, re.DOTALL)
        if match:
            return json.loads(match.group(0))
        raise


def parse_hr_message(
    message: str,
    language: str = "en",
    today_str: Optional[str] = None,
    leave_types: Optional[List[Dict[str, Any]]] = None,
    balances: Optional[List[Dict[str, Any]]] = None,
    history: Optional[List[Dict[str, str]]] = None,
) -> Dict[str, Any]:
    """Send employee text + HR context to local Ollama (Qwen3.5-2B) and return validated structured JSON."""
    t0 = time.time()
    today = _parse_iso_date(today_str) or date.today()
    lang = detect_language(message, fallback_lang=language)
    leave_types_list = leave_types or []
    balances_list = balances or []

    # 0. Instant handling for Unsupported Languages (e.g. Telugu, Hindi, Kannada, etc.)
    unsupported = _detect_unsupported_language(message, client_lang=language)
    if unsupported:
        code, name, native_name = unsupported
        unsupported_reply = (
            f"I noticed you communicated in {name} ({native_name}).\n\n"
            f"BrandHR Assistant currently supports 4 languages:\n"
            f"• 🇬🇧 English\n"
            f"• 🇩🇪 German (Deutsch)\n"
            f"• 🇧🇾 Belarusian (Беларуская)\n"
            f"• 🇮🇳 Tamil (தமிழ்)\n\n"
            f"Please send your request in one of these supported languages, and I will be happy to assist you!"
        )
        return {
            "success": True,
            "model": "rule_based",
            "intent": "unsupported_language",
            "detected_language": code,
            "leave_type": None,
            "leave_type_id": None,
            "leave_type_code": None,
            "start_date": None,
            "end_date": None,
            "total_days": None,
            "is_half_day": False,
            "half_day_session": None,
            "reason": None,
            "requires_attachment": False,
            "reply": unsupported_reply,
        }

    # 1. Instant handling for Gratitude / Pleasantries / Farewell
    if _is_gratitude_or_farewell(message):
        if lang == "de":
            g_reply = "Gern geschehen! Lassen Sie mich wissen, wenn Sie weitere Hilfe benötigen."
        elif lang == "ta":
            g_reply = "மகிழ்ச்சி! உங்களுக்கு மேலும் ஏதேனும் உதவி தேவைப்பட்டால் சொல்லுங்கள்."
        elif lang == "be":
            g_reply = "Калі ласка! Дайце мне ведаць, калі вам спатрэбіцца іншая дапамога."
        else:
            g_reply = "You're welcome! Let me know if you need any other assistance."

        return {
            "success": True,
            "model": "rule_based",
            "intent": "general_help",
            "detected_language": lang,
            "leave_type": None,
            "leave_type_id": None,
            "leave_type_code": None,
            "start_date": None,
            "end_date": None,
            "total_days": None,
            "is_half_day": False,
            "half_day_session": None,
            "reason": None,
            "requires_attachment": False,
            "reply": g_reply,
        }

    # 2. Instant handling for Verbal Confirm Submit Command
    if _is_confirm_submit(message):
        if lang == "de":
            s_reply = "Verstanden! Ich reiche Ihren Urlaubsantrag jetzt ein."
        elif lang == "ta":
            s_reply = "சரி! உங்கள் விடுப்பு விண்ணப்பத்தை இப்போது சமர்ப்பிக்கிறேன்."
        elif lang == "be":
            s_reply = "Зразумеў! Я зараз адпраўляю вашу заяўку на адпачынак."
        else:
            s_reply = "Got it! Submitting your leave application now."

        return {
            "success": True,
            "model": "rule_based",
            "intent": "confirm_submit",
            "detected_language": lang,
            "leave_type": None,
            "leave_type_id": None,
            "leave_type_code": None,
            "start_date": None,
            "end_date": None,
            "total_days": None,
            "is_half_day": False,
            "half_day_session": None,
            "reason": None,
            "requires_attachment": False,
            "reply": s_reply,
        }

    # 3. Instant handling for Verbal Verify Draft Command
    if _is_verify_draft(message):
        if lang == "de":
            v_reply = "Hier sind die Details Ihres Antrags. Soll ich ihn für Sie einreichen?"
        elif lang == "ta":
            v_reply = "இதோ உங்கள் வரைவு விடுப்பு விவரங்கள். இதை இப்போது சமர்ப்பிக்கவா?"
        elif lang == "be":
            v_reply = "Вось дэталі вашай заяўкі. Адправіць яе зараз?"
        else:
            v_reply = "Here are your draft leave details. Would you like me to submit it now?"

        return {
            "success": True,
            "model": "rule_based",
            "intent": "verify_draft",
            "detected_language": lang,
            "leave_type": None,
            "leave_type_id": None,
            "leave_type_code": None,
            "start_date": None,
            "end_date": None,
            "total_days": None,
            "is_half_day": False,
            "half_day_session": None,
            "reason": None,
            "requires_attachment": False,
            "reply": v_reply,
        }

    # 4. Instant handling for Identity, Capability, and Conversational Inquiries
    if _is_identity_or_general_inquiry(message):
        if lang == "de":
            i_reply = "Hallo! Ich bin Ihr BrandHR-Assistent. Ich kann Ihnen bei Urlaubsanträgen, Urlaubssaldo, Anwesenheit und Antragsstatus helfen. Wie kann ich Ihnen heute helfen?"
        elif lang == "ta":
            i_reply = "வணக்கம்! நான் BrandHR உதவியாளர். விடுப்பு விண்ணப்பிக்க, இருப்பு விவரங்களை அறிய, வருகைப் பதிவைச் சரிபார்க்க நான் உங்களுக்கு உதவ முடியும். இன்று உங்களுக்கு எவ்வாறு உதவ வேண்டும்?"
        elif lang == "be":
            i_reply = "Прывітанне! Я асістэнт BrandHR. Я магу дапамагчы вам аформіць адпачынак, праверыць баланс ці наведвальнасць. Чым магу дапамагчы?"
        else:
            i_reply = "Hello! I am BrandHR Assistant. I can help you apply for leave, check your balance, view attendance, or track your requests. How can I assist you today?"

        return {
            "success": True,
            "model": "rule_based",
            "intent": "general_help",
            "detected_language": lang,
            "leave_type": None,
            "leave_type_id": None,
            "leave_type_code": None,
            "start_date": None,
            "end_date": None,
            "total_days": None,
            "is_half_day": False,
            "half_day_session": None,
            "reason": None,
            "requires_attachment": False,
            "reply": i_reply,
        }

    system_prompt = _build_system_prompt(
        today=today,
        language_code=lang,
        leave_types=leave_types_list,
        balances=balances_list,
    )

    chat_messages: List[Dict[str, str]] = [{"role": "system", "content": system_prompt}]

    if history:
        for item in history[-4:]:
            role = item.get("role", "user")
            content = str(item.get("content", "")).strip()
            if role in ("user", "assistant") and content:
                chat_messages.append({"role": role, "content": content})

    chat_messages.append({"role": "user", "content": message.strip()})

    payload: Dict[str, Any] = {
        "model": OLLAMA_MODEL,
        "messages": chat_messages,
        "stream": False,
        "format": "json",
        "keep_alive": "30m",  # Keep model warm in RAM so replies stay fast
        "options": {
            "temperature": 0.0,
            "num_ctx": 2048,  # Prevents huge default KV cache allocation on CPU
            "num_predict": 220,
        },
    }
    if "qwen3" in OLLAMA_MODEL.lower():
        payload["think"] = False

    try:
        groq_key = os.getenv("GROQ_API_KEY", "").strip()
        if groq_key:
            groq_headers = {
                "Authorization": f"Bearer {groq_key}",
                "Content-Type": "application/json",
            }
            groq_payload = {
                "model": os.getenv("GROQ_MODEL", "llama-3.1-8b-instant"),
                "messages": chat_messages,
                "response_format": {"type": "json_object"},
                "temperature": 0.0,
            }
            resp = requests.post(
                "https://api.groq.com/openai/v1/chat/completions",
                headers=groq_headers,
                json=groq_payload,
                timeout=15,
            )
            resp.raise_for_status()
            raw_body = resp.json()
            content = raw_body["choices"][0]["message"]["content"]
            elapsed = round(time.time() - t0, 2)
            print(f"[AI OK] groq elapsed={elapsed}s raw={content[:200]}")
            parsed = _extract_json_object(content)
        else:
            resp = requests.post(
                f"{OLLAMA_URL}/api/chat",
                json=payload,
                timeout=OLLAMA_TIMEOUT_SECONDS,
            )
            resp.raise_for_status()
            raw_body = resp.json()
            content = raw_body.get("message", {}).get("content", "{}")
            elapsed = round(time.time() - t0, 2)
            print(f"[AI OK] model={OLLAMA_MODEL} elapsed={elapsed}s raw={content[:200]}")
            parsed = _extract_json_object(content)
    except Exception as ollama_err:
        print(f"[AI WARN] LLM call failed ({ollama_err}), falling back to deterministic parser")
        parsed = {}
        msg_l = message.lower()
        if _is_withdrawal_request(message):
            parsed["intent"] = "withdraw_leave"
        elif _is_leave_types_inquiry(message):
            parsed["intent"] = "general_help"
        elif any(w in msg_l for w in ["balance", "remaining", "left", "available", "avail", "how many", "guthaben", "verfügbar", "wieviel", "உரிமம்", "இருப்பு", "எத்தனை"]):
            parsed["intent"] = "check_balance"
        elif any(w in msg_l for w in ["status", "request", "requests", "application", "applications", "history", "antrag", "anträge", "விண்ணப்ப", "existing"]):
            parsed["intent"] = "leave_status"
        elif any(w in msg_l for w in ["attendance", "present", "check in", "anwesenheit", "வருகை"]):
            parsed["intent"] = "today_attendance"
        elif any(w in msg_l for w in ["leave", "urlaub", "விடுப்பு", "லீவு", "not coming", "taking off", "take off", "absent", "fever", "krank", "бальнічн", "водпуск", "адгул", "тэмпература", "аформіць", "balnik"]):
            parsed["intent"] = "apply_leave"

    # --- Post-validation & Normalization Safety Net ---
    valid_intents = {
        "apply_leave",
        "update_draft",
        "withdraw_leave",
        "check_balance",
        "leave_status",
        "today_attendance",
        "need_more_info",
        "general_help",
    }
    intent = str(parsed.get("intent", "general_help")).strip().lower()
    updated_reason = _extract_reason_update(message)
    if _is_leave_types_inquiry(message):
        intent = "general_help"
    elif updated_reason and intent != "apply_leave":
        intent = "update_draft"
    elif _is_withdrawal_request(message):
        intent = "withdraw_leave"
    elif intent not in valid_intents:
        intent = "general_help"

    # Ground truth: match directly against the user's message first so LLM hallucinations don't override spoken words
    user_direct_lt = _match_leave_type(message, leave_types_list)
    raw_leave_type = parsed.get("leave_type")
    matched_lt = user_direct_lt or _match_leave_type(raw_leave_type, leave_types_list)

    resolved_leave_type_name = matched_lt["name"] if matched_lt else raw_leave_type
    resolved_leave_type_id = matched_lt.get("id") if matched_lt else None
    resolved_leave_type_code = matched_lt.get("code") if matched_lt else None

    start_dt = _parse_iso_date(parsed.get("start_date"))
    end_dt = _parse_iso_date(parsed.get("end_date"))
    raw_half_day = parsed.get("is_half_day")
    is_half_day = raw_half_day is True or str(raw_half_day).strip().lower() in ("true", "1")
    half_day_session = parsed.get("half_day_session")
    raw_reason = parsed.get("reason")
    reason: Optional[str] = (
        raw_reason.strip() if isinstance(raw_reason, str) and raw_reason.strip() else None
    )
    reply = str(parsed.get("reply", "")).strip()

    # Combine current user turn + recent user turns in history for grounding checks
    recent_user_turns = [
        str(item.get("content", "")).strip()
        for item in (history or [])[-4:]
        if item.get("role") == "user" and str(item.get("content", "")).strip()
    ]
    recent_user_turns.append(message.strip())
    combined_user_text = " ".join(recent_user_turns)

    # Anti-Hallucination Guardrail: Strip invented dates & fake reasons on leave intents
    if intent in ("apply_leave", "need_more_info"):
        # Verify leave type is actually grounded in user's words (prevent LLM from guessing Casual Leave)
        user_mentioned_lt = _match_leave_type(combined_user_text, leave_types_list)
        if not user_mentioned_lt:
            matched_lt = None
            resolved_leave_type_name = None
            resolved_leave_type_id = None
            resolved_leave_type_code = None
        else:
            matched_lt = user_mentioned_lt
            resolved_leave_type_name = matched_lt["name"]
            resolved_leave_type_id = matched_lt.get("id")
            resolved_leave_type_code = matched_lt.get("code")

        if not _has_date_mention(combined_user_text):
            start_dt = None
            end_dt = None
        else:
            # Deterministic override for "day after tomorrow" to prevent small LLMs confusing it with "tomorrow"
            is_day_after = any(
                w in combined_user_text.lower()
                for w in ["day after tomorrow", "übermorgen", "uebermorgen", "паслязаўтра", "நாளை மறுநாள்", "நாளைமறுநாள்"]
            )
            if is_day_after:
                target_day_after = today + timedelta(days=2)
                if start_dt != target_day_after:
                    start_dt = target_day_after
                    if not end_dt or end_dt < start_dt or end_dt == (today + timedelta(days=1)):
                        end_dt = target_day_after
                    reply = ""  # Force clean regenerate below
            elif not start_dt:
                d1, d2 = _extract_date_range_from_text(combined_user_text, today)
                if d1:
                    start_dt = d1
                    end_dt = d2 or d1

            # Deterministic override for explicit "from X to Y" date ranges
            m_from_to = re.search(
                r"from\s+([a-zA-Z0-9\s]+?)\s+to\s+([a-zA-Z0-9\s]+?)(?:\s+and\s+the\s+reason|\s+reason|\s*$)",
                combined_user_text,
                re.IGNORECASE,
            )
            if m_from_to:
                fd1 = _extract_date_from_text(m_from_to.group(1), today)
                fd2 = _extract_date_from_text(m_from_to.group(2), today)
                if fd1:
                    start_dt = fd1
                    end_dt = fd2 or fd1

        if not _is_reason_grounded(reason, combined_user_text):
            reason = None
        if not reason:
            rm = re.search(
                r"(?:(?:the|my)\s+)?(?:reason|recent)\s+(?:is|to|:)\s*(.+?)(?:[.,\n]|$)",
                combined_user_text,
                re.IGNORECASE,
            )
            if not rm:
                rm = re.search(r"\b(?:due to|because of|because)\s+(.+?)(?:[.,\n]|$)", combined_user_text, re.IGNORECASE)
            if not rm:
                for med_kw in ["fever", "headache", "stomach pain", "cold", "flu", "cough", "infection", "food poison", "arzt", "fieber", "тэмпература", "галаўны боль", "хвароба", "кашаль", "насмарк", "temperatura", "காய்ச்சல்", "தலைவலி", "உடல்நிலை", "udambu"]:
                    if med_kw in combined_user_text.lower():
                        reason = med_kw
                        break
            if rm and not reason:
                cand = rm.group(1).strip()
                cand = re.sub(r"\s*(?:please|thanks|thank you|ok|okay)\s*$", "", cand, flags=re.IGNORECASE).strip()
                if cand:
                    reason = cand

    if start_dt and not end_dt:
        end_dt = start_dt
    if start_dt and end_dt and end_dt < start_dt:
        end_dt = start_dt

    if is_half_day:
        if start_dt:
            end_dt = start_dt
        if half_day_session not in ("FIRST_HALF", "SECOND_HALF"):
            half_day_session = "FIRST_HALF"
    else:
        half_day_session = None

    total_days: Optional[float] = None
    if start_dt and end_dt:
        total_days = 0.5 if is_half_day else float((end_dt - start_dt).days + 1)

    # Sanitize model reply: prevent model from pretending to be the employee ("I will be out sick")
    impersonation_cues = [
        "i will be out", "i'll be out", "i will be on leave", "i'll be on leave",
        "i will not be able to work", "i'll not be able to work", "i am taking leave",
        "i am sick", "i will be absent", "ich werde krank", "я буду на бальнічным"
    ]
    if any(cue in reply.lower() for cue in impersonation_cues):
        reply = ""

    if intent == "apply_leave":
        missing_type = not resolved_leave_type_name
        missing_date = start_dt is None
        missing_reason = reason is None
        if missing_type or missing_date or missing_reason:
            intent = "need_more_info"
            reply = _fallback_missing_info_reply(
                lang=lang,
                missing_type=missing_type,
                missing_date=missing_date,
                missing_reason=missing_reason,
                leave_type_name=resolved_leave_type_name,
            )
        else:
            # All 3 required details are present: Leave Type, Dates, and Reason!
            date_label = f" for {start_dt.strftime('%d %b %Y')}" if start_dt else ""
            if lang == "de":
                reply = f"Ich habe Ihren Urlaubsantrag ({resolved_leave_type_name or 'Urlaub'}){date_label} vorbereitet. Bitte überprüfen und bestätigen Sie ihn unten."
            elif lang == "ta":
                reply = f"உங்கள் {resolved_leave_type_name or 'விடுப்பு'} விண்ணப்பத்தை{date_label} தயார் செய்துள்ளேன். தயவுசெய்து கீழே சரிபார்த்து உறுதிப்படுத்தவும்."
            elif lang == "be":
                reply = f"Я падрыхтаваў вашу заяўку на {resolved_leave_type_name or 'водпуск'}{date_label}. Калі ласка, праверце і пацвердзіце ніжэй."
            else:
                reply = f"I've drafted your {resolved_leave_type_name or 'leave'} application{date_label}. Please review and confirm below."

    if intent == "update_draft":
        if updated_reason:
            reason = updated_reason

        # Recover leave type from history if not mentioned in current message
        if not matched_lt and history:
            for h in reversed(history):
                h_text = h.get("content", "")
                h_match = _match_leave_type(h_text, leave_types_list)
                if h_match:
                    matched_lt = h_match
                    resolved_leave_type_name = matched_lt["name"]
                    resolved_leave_type_id = matched_lt.get("id")
                    resolved_leave_type_code = matched_lt.get("code")
                    break

        # Recover date from history if not mentioned in current message
        if not start_dt:
            start_dt = _extract_date_from_text(message, today)
            if not start_dt and history:
                for h in reversed(history):
                    h_text = h.get("content", "")
                    h_dt = _extract_date_from_text(h_text, today)
                    if h_dt:
                        start_dt = h_dt
                        break
        if start_dt and not end_dt:
            end_dt = start_dt

        if start_dt and end_dt:
            total_days = 0.5 if is_half_day else float((end_dt - start_dt).days + 1)

        if lang == "de":
            reply = f"Aktualisiert! Ich habe Ihren Grund geändert auf: {reason}."
        elif lang == "ta":
            reply = f"புதுப்பிக்கப்பட்டது! உங்கள் காரணம் மாற்றப்பட்டது: {reason}."
        elif lang == "be":
            reply = f"Абноўлена! Я змяніў вашу прычыну на: {reason}."
        else:
            reply = f"Updated! I've changed your reason to: {reason}."

    if intent == "withdraw_leave":
        reason = None
        if not start_dt:
            start_dt = _extract_date_from_text(message, today)
            if start_dt and not end_dt:
                end_dt = start_dt
        if not matched_lt:
            matched_lt = _match_leave_type(message, leave_types_list)
            if matched_lt:
                resolved_leave_type_name = matched_lt["name"]
                resolved_leave_type_id = matched_lt.get("id")
                resolved_leave_type_code = matched_lt.get("code")
        if not reply or _reply_asks_for_info(reply) or "what is the reason" in reply.lower() or "got it —" in reply.lower():
            if lang == "de":
                reply = f"Gerne! Ich habe Ihren Antrag auf {resolved_leave_type_name or 'Urlaub'} zum Zurückziehen gefunden. Bitte unten bestätigen."
            elif lang == "be":
                reply = f"Зразумеў! Я знайшоў вашу заяўку на адпачынак для адклікання. Калі ласка, пацвердзіце ніжэй."
            elif lang == "ta":
                reply = f"புரிந்தது! உங்கள் விடுப்பு விண்ணப்பத்தை திரும்பப் பெறுவதற்கான கோரிக்கையைக் கண்டறிந்தேன். கீழே உறுதிப்படுத்தவும்."
            else:
                target_desc = f"{resolved_leave_type_name or 'leave'}"
                if start_dt:
                    target_desc += f" for {start_dt.strftime('%b %d, %Y')}"
                reply = f"I found your request to withdraw the {target_desc} application. Please confirm below."

    if intent == "check_balance":
        # Guard: if the user did NOT actually ask about balance or days left, and did not specify a leave type,
        # normalize hallucinated check_balance to general_help
        if not _has_balance_query(message) and not matched_lt:
            intent = "general_help"
            if not reply or _is_english_reply_for_non_english(reply, lang):
                if lang == "de":
                    reply = "Hallo! Wie kann ich Ihnen bei Ihren Urlaubs- oder Anwesenheitsfragen helfen?"
                elif lang == "ta":
                    reply = "வணக்கம்! உங்கள் விடுப்பு அல்லது வருகை தொடர்பான விவகாரங்களில் நான் எவ்வாறு உதவ வேண்டும்?"
                elif lang == "be":
                    reply = "Прывітанне! Чым я магу дапамагчы вам наконт адпачынку або наведвальнасці?"
                else:
                    reply = "Hello! How can I assist you with your leave or attendance today?"
        else:
            matched_bal = None
            if matched_lt and balances_list:
                target_id = str(matched_lt.get("id", "")).strip()
                target_name = str(matched_lt.get("name", "")).strip().lower()
                target_code = str(matched_lt.get("code", "")).strip().lower()
                for b in balances_list:
                    bid = str(b.get("leaveTypeId", "")).strip()
                    bname = str(b.get("leaveTypeName", "")).strip().lower()
                    bcode = str(b.get("leaveTypeCode", "")).strip().lower()
                    if (target_id and bid == target_id) or (target_code and bcode == target_code) or (target_name and bname == target_name):
                        matched_bal = b
                        break

            if matched_bal:
                rem = matched_bal.get("remainingDays", 0)
                alloc = matched_bal.get("allocatedDays", 0)
                lt_display = matched_bal.get("leaveTypeName", resolved_leave_type_name or "Leave")
                try:
                    rem_float = float(rem)
                    rem_str = f"{int(rem_float)}" if rem_float.is_integer() else f"{rem_float:.1f}"
                except Exception:
                    rem_str = str(rem)
                try:
                    alloc_float = float(alloc)
                    alloc_str = f"{int(alloc_float)}" if alloc_float.is_integer() else f"{alloc_float:.1f}"
                except Exception:
                    alloc_str = str(alloc)

                if lang == "de":
                    reply = f"Sie haben noch {rem_str} Tag(e) {lt_display} verfügbar (von {alloc_str} Tagen insgesamt)."
                elif lang == "ta":
                    reply = f"உங்களிடம் {rem_str} நாட்கள் {lt_display} இருப்பு உள்ளது (மொத்தம் ஒதுக்கப்பட்டது: {alloc_str} நாட்கள்)."
                elif lang == "be":
                    reply = f"У вас засталося {rem_str} дзён {lt_display} (выдзелена: {alloc_str} дзён)."
                else:
                    reply = f"You have {rem_str} day(s) of {lt_display} remaining (allocated: {alloc_str} days)."
            elif not reply or _is_english_reply_for_non_english(reply, lang):
                if lang == "de":
                    reply = "Hier ist Ihre aktuelle Urlaubsübersicht:"
                elif lang == "ta":
                    reply = "இதோ உங்கள் தற்போதைய விடுப்பு இருப்பு விவரம்:"
                elif lang == "be":
                    reply = "Вось ваш бягучы баланс адпачынкаў:"
                else:
                    reply = "Here is your current leave balance:"

    if intent == "leave_status" and (not reply or _is_english_reply_for_non_english(reply, lang)):
        if lang == "de":
            reply = "Hier sind Ihre aktuellen Urlaubsanträge:"
        elif lang == "ta":
            reply = "இதோ உங்கள் சமீபத்திய விடுப்பு விண்ணப்பங்களின் நிலை:"
        elif lang == "be":
            reply = "Вось стан вашых апошніх заявак на адпачынак:"
        else:
            reply = "Here is the status of your recent leave applications:"

    if intent == "today_attendance" and (not reply or _is_english_reply_for_non_english(reply, lang)):
        if lang == "de":
            reply = "Hier ist Ihr heutiger Anwesenheitsstatus:"
        elif lang == "ta":
            reply = "இதோ உங்கள் இன்றைய வருகைப் பதிவு விவரம்:"
        elif lang == "be":
            reply = "Вось ваш сённяшні стан наведвальнасці:"
        else:
            reply = "Here is your attendance status for today:"

    if intent == "general_help":
        if _is_leave_types_inquiry(message):
            lt_names = [lt.get("name") for lt in leave_types_list if lt.get("name")] or ["Casual Leave", "Paid Leave", "Sick Leave"]
            lt_str = ", ".join(lt_names)
            if lang == "de":
                reply = f"In BrandHRMS stehen folgende Urlaubsarten zur Verfügung: {lt_str}. Möchten Sie einen Urlaubsantrag stellen oder Ihr Guthaben prüfen?"
            elif lang == "ta":
                reply = f"BrandHRMS-ல் கிடைக்கும் விடுப்பு வகைகள்: {lt_str}. விடுப்பு விண்ணப்பிக்க அல்லது உங்கள் இருப்பைச் சரிபார்க்க வேண்டுமா?"
            elif lang == "be":
                reply = f"У BrandHRMS даступныя наступныя віды адпачынку: {lt_str}. Жадаеце падаць заяўку ці праверыць баланс?"
            else:
                reply = f"The available leave types in BrandHRMS are: {lt_str}. Would you like to apply for leave or check your balance?"
        elif not reply or _is_english_reply_for_non_english(reply, lang):
            if lang == "de":
                reply = "Hallo! Wie kann ich Ihnen bei Ihren Urlaubs- oder Anwesenheitsfragen helfen?"
            elif lang == "ta":
                reply = "வணக்கம்! உங்கள் விடுப்பு அல்லது வருகை தொடர்பான விவகாரங்களில் நான் எவ்வாறு உதவ வேண்டும்?"
            elif lang == "be":
                reply = "Прывітанне! Чым я магу дапамагчы вам наконт адпачынку або наведвальнасці?"
            else:
                reply = "Hello! How can I assist you with your leave or attendance today?"

    requires_attachment = False
    if intent == "apply_leave" and resolved_leave_type_name and total_days is not None:
        lt_lower = resolved_leave_type_name.lower()
        code_lower = (resolved_leave_type_code or "").lower()
        is_sick = "sick" in lt_lower or code_lower == "sl"
        if is_sick and total_days > 2.0:
            requires_attachment = True

    return {
        "success": True,
        "model": OLLAMA_MODEL,
        "intent": intent,
        "detected_language": lang,
        "leave_type": resolved_leave_type_name,
        "leave_type_id": resolved_leave_type_id,
        "leave_type_code": resolved_leave_type_code,
        "start_date": start_dt.isoformat() if start_dt else None,
        "end_date": end_dt.isoformat() if end_dt else None,
        "total_days": total_days,
        "is_half_day": is_half_day,
        "half_day_session": half_day_session,
        "reason": reason.strip() if isinstance(reason, str) and reason.strip() else None,
        "requires_attachment": requires_attachment,
        "reply": reply,
    }
