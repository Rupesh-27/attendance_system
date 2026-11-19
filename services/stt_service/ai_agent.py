import json
import os
import re
import time
from datetime import date, datetime, timedelta
from typing import Any, Dict, List, Optional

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
            "sick", "six", "seek", "medical", "fever", "ill", "doctor", "hospital", "sl",
            "krank", "krankmeldung", "arzt",
            "бальнічн", "хвароб",
            "மருத்துவ", "காய்ச்சல்", "உடல்நிலை",
        ],
        "casual": [
            "casual", "cl", "personal", "urgent", "sonderurlaub", "gleittag",
            "адгул", "சாதாரண", "தனிப்பட்ட",
        ],
        "earned": [
            "earned", "annual", "vacation", "privilege", "el", "pl", "al",
            "urlaub", "erholungsurlaub", "jahresurlaub",
            "водпуск", "адпачынак",
            "ஈட்டிய", "விடுமுறை",
        ],
        "unpaid": [
            "unpaid", "lop", "loss of pay", "unbezahlt", "без захавання",
        ],
    }

    detected_category = None
    for category, keywords in category_keywords.items():
        if any(kw in normalized for kw in keywords):
            detected_category = category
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
        f"JSON keys: intent, leave_type, start_date, end_date, is_half_day, half_day_session, reason, reply.\n"
        f"Intents:\n"
        f"- apply_leave: ONLY when user gave leave_type AND start_date AND reason.\n"
        f"- update_draft: user wants to change, update, or edit the reason, date, or leave type of their current leave request (e.g. 'change my reason to...', 'update reason...', 'change date to...'). Identify updated reason, leave_type (or null), start_date (or null).\n"
        f"- withdraw_leave: user wants to withdraw, cancel, delete, drop, or revoke an already submitted/applied leave (e.g. 'withdraw my casual leave', 'cancel leave for Nov 20', 'cancel my leave application'). Identify start_date (or null) and leave_type (or null).\n"
        f"- need_more_info: user wants leave BUT did not give start_date, leave_type, or reason. Ask briefly for the missing details in reply.\n"
        f"- check_balance: asks remaining leave balance.\n"
        f"- leave_status: asks pending/approved leave requests.\n"
        f"- today_attendance: asks today's check-in/hours.\n"
        f"- general_help: greeting or other.\n"
        f"STRICT ANTI-HALLUCINATION RULES:\n"
        f"1. NEVER guess or invent start_date, end_date, or reason! If the user did NOT mention a date, set start_date=null and end_date=null.\n"
        f"2. If the user did NOT mention a reason (like fever, personal work, wedding), set reason=null. NEVER invent 'family emergency' or any fake reason.\n"
        f"3. Fix voice typos ('six leave'->Sick Leave). Map German/Tamil/Belarusian leave names to LeaveTypes.\n"
        f"4. Dates must be YYYY-MM-DD or null. 2 days from tomorrow = start tomorrow, end +1d.\n"
        f"5. half_day_session is FIRST_HALF, SECOND_HALF, or null. Write short friendly 'reply' in {lang_label}."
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
        # Tamil
        "இன்று", "இன்னைக்கு", "நாளை", "நாளைக்கு", "நேற்று",
        "திங்கள்", "செவ்வாய்", "புதன்", "வியாழன்", "வெள்ளி", "சனி", "ஞாயிறு", "வாரம்",
        "ஜனவரி", "பிப்ரவரி", "மார்ச்", "ஏப்ரல்", "ஜூன்", "ஜூலை", "ஆகஸ்ட்", "செப்டம்பர்", "அக்டோபர்", "நவம்பர்", "டிசம்பர்",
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


def _extract_date_from_text(text: str, today: date) -> Optional[date]:
    """Helper to deterministically extract date from phrases like 'November 20' or '20th Nov'."""
    t = text.lower()
    if "today" in t or "heute" in t:
        return today
    if "tomorrow" in t or "morgen" in t:
        return today + timedelta(days=1)
    if "yesterday" in t or "gestern" in t:
        return today - timedelta(days=1)

    months = {
        "jan": 1, "january": 1, "januar": 1,
        "feb": 2, "february": 2, "februar": 2,
        "mar": 3, "march": 3, "märz": 3, "maerz": 3,
        "apr": 4, "april": 4,
        "may": 5, "mai": 5,
        "jun": 6, "june": 6, "juni": 6,
        "jul": 7, "july": 7, "juli": 7,
        "aug": 8, "august": 8,
        "sep": 9, "september": 9,
        "oct": 10, "october": 10, "oktober": 10,
        "nov": 11, "november": 11,
        "dec": 12, "december": 12, "dezember": 12,
    }
    m1 = re.search(r"\b([a-z]+)\s+(\d{1,2})(?:st|nd|rd|th)?\b", t)
    if m1 and m1.group(1) in months:
        m_num = months[m1.group(1)]
        d_num = int(m1.group(2))
        try:
            return date(today.year, m_num, d_num)
        except ValueError:
            pass

    m2 = re.search(r"\b(\d{1,2})(?:st|nd|rd|th)?\s+([a-z]+)\b", t)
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


def _extract_reason_update(text: str) -> Optional[str]:
    """Detect if user asks to change/update their leave reason, cleanly stripping context/preambles."""
    t = text.strip()

    # Priority 1: Check for direct reason anchor inside the sentence (e.g. "...the reason is going to the temple")
    direct_m = re.search(
        r"(?:(?:the|my)\s+)?(?:reason|recent)\s+(?:is|to|should be|will be|:)\s*(.+)$",
        t,
        re.IGNORECASE,
    )
    if direct_m:
        raw = direct_m.group(1).strip()
    else:
        # Priority 2: Standard modification phrases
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
    lang = (language or "en").strip().lower()
    leave_types_list = leave_types or []
    balances_list = balances or []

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
        elif any(w in msg_l for w in ["balance", "remaining", "left", "guthaben", "உரிமம்"]):
            parsed["intent"] = "check_balance"
        elif any(w in msg_l for w in ["status", "request", "history", "antrag", "விண்ணப்ப"]):
            parsed["intent"] = "leave_status"
        elif any(w in msg_l for w in ["attendance", "present", "check in", "anwesenheit", "வருகை"]):
            parsed["intent"] = "today_attendance"
        elif any(w in msg_l for w in ["leave", "urlaub", "விடுப்பு"]):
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
    if updated_reason:
        intent = "update_draft"
    elif _is_withdrawal_request(message):
        intent = "withdraw_leave"
    elif intent not in valid_intents:
        intent = "general_help"

    raw_leave_type = parsed.get("leave_type")
    matched_lt = _match_leave_type(raw_leave_type, leave_types_list)

    resolved_leave_type_name = matched_lt["name"] if matched_lt else raw_leave_type
    resolved_leave_type_id = matched_lt.get("id") if matched_lt else None
    resolved_leave_type_code = matched_lt.get("code") if matched_lt else None

    start_dt = _parse_iso_date(parsed.get("start_date"))
    end_dt = _parse_iso_date(parsed.get("end_date"))
    is_half_day = bool(parsed.get("is_half_day", False))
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
        if not _has_date_mention(combined_user_text):
            start_dt = None
            end_dt = None
        if not _is_reason_grounded(reason, combined_user_text):
            reason = None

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

    if intent == "apply_leave":
        missing_type = not resolved_leave_type_name
        missing_date = start_dt is None
        missing_reason = reason is None
        if missing_type or missing_date or missing_reason or _reply_asks_for_info(reply):
            intent = "need_more_info"
            reply = _fallback_missing_info_reply(
                lang=lang,
                missing_type=missing_type,
                missing_date=missing_date,
                missing_reason=missing_reason,
                leave_type_name=resolved_leave_type_name,
            )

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
