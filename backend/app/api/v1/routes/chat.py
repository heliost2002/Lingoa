from typing import Literal
import re

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

from ....modules.auth.infrastructure.repo_sql import SqlUserRepository
from ....shared.auth import get_current_user
from ....shared.config import settings
from ....shared.db.session import get_db

router = APIRouter()

_LANG_LABELS = {
    "en": "English",
    "zh-Hant": "Traditional Chinese",
    "ja": "Japanese",
    "ko": "Korean",
    "fr": "French",
    "de": "German",
    "es": "Spanish",
}

_LANG_NORMALIZE = {
    "en": "en",
    "english": "en",
    "zh-hant": "zh-Hant",
    "traditional chinese": "zh-Hant",
    "chinese traditional": "zh-Hant",
    "ja": "ja",
    "japanese": "ja",
    "ko": "ko",
    "korean": "ko",
    "fr": "fr",
    "french": "fr",
    "de": "de",
    "german": "de",
    "deutsch": "de",
    "es": "es",
    "spanish": "es",
    "espanol": "es",
    "español": "es",
}

_CASUAL_STYLE_HINTS = {
    "zh-Hant": (
        "Use natural spoken Traditional Chinese used in daily conversation in Taiwan. "
        "Avoid stiff or textbook phrasing."
    ),
    "ja": (
        "Use natural spoken Japanese for daily conversation. "
        "Avoid overly formal or textbook expressions."
    ),
    "ko": (
        "Use natural spoken Korean for daily conversation. "
        "Avoid overly formal or textbook expressions."
    ),
}


def _strip_wrapping(text: str) -> str:
    t = text.strip()
    if t.startswith("(") and t.endswith(")"):
        t = t[1:-1].strip()
    if t.startswith("（") and t.endswith("）"):
        t = t[1:-1].strip()
    return t


def _normalize_lang(value: str | None, default_code: str = "en") -> str:
    if not value:
        return default_code
    key = value.strip().lower()
    return _LANG_NORMALIZE.get(key, value.strip())

_NATIVE_SCRIPT_HINTS = {
    "zh-Hant": (
        "The main output must use Traditional Chinese characters. "
        "Do not use pinyin in the main output."
    ),
    "ja": (
        "The main output must use Japanese script (kanji/kana). "
        "Do not use romaji in the main output."
    ),
    "ko": (
        "The main output must use Hangul. "
        "Do not use romanization in the main output."
    ),
}


class ChatMessage(BaseModel):
    role: Literal["user", "assistant", "system"]
    content: str


_LEVEL_HINTS = {
    "A1": "The learner is at CEFR A1 (Novice). Use very simple vocabulary and short sentences. Stick to present tense and the most common 500-1000 words. Avoid idioms and complex grammar.",
    "A2": "The learner is at CEFR A2 (Elementary). Use basic vocabulary and simple grammar. You may use past and future tenses but keep sentences short and concrete.",
    "B1": "The learner is at CEFR B1 (Intermediate). Use everyday language with moderate complexity. Include common connectors and subordinate clauses, but avoid rare vocabulary.",
    "B2": "The learner is at CEFR B2 (Upper-Intermediate). Use varied vocabulary and complex structures including conditionals, passive voice, and discourse markers.",
    "C1": "The learner is at CEFR C1 (Advanced). Use advanced vocabulary, nuanced expressions, idioms, and sophisticated grammar. Feel free to discuss abstract topics.",
    "C2": "The learner is at CEFR C2 (Mastery). Use native-like expressions, rare vocabulary, literary or technical language as appropriate. Do not simplify.",
}

_LEVEL_CURRICULUM = {
    "A1": (
        "A1 Novice curriculum, 10 sequential lessons:\n"
        "L1: Greetings (hello, goodbye, good morning, how are you, I'm fine thanks).\n"
        "L2: Self-introduction (my name is, I'm from, I'm X years old).\n"
        "L3: Numbers 0-20, age, phone numbers, time (o'clock).\n"
        "L4: Days of week, months, dates.\n"
        "L5: Verb 'to be' (am/is/are) in statements and questions.\n"
        "L6: Verb 'to have' (have/has), possessions and family members.\n"
        "L7: Colors and common objects (book, pen, house, car).\n"
        "L8: Basic questions (what, where, who) and short answers.\n"
        "L9: Simple food and drink, 'I like / I don't like'.\n"
        "L10: Weather and seasons (hot, cold, rainy, sunny).\n"
        "Use only the 500 most common words. No past or future tense."
    ),
    "A2": (
        "A2 Elementary curriculum, 10 sequential lessons:\n"
        "L1: Past simple (regular verbs and common irregulars).\n"
        "L2: Daily routines and adverbs of frequency.\n"
        "L3: Food, meals, and ordering at a restaurant.\n"
        "L4: Shopping for essentials, prices, asking for help.\n"
        "L5: Family and relationships, describing people.\n"
        "L6: Giving and following simple directions.\n"
        "L7: Present continuous for now/around now.\n"
        "L8: Quantifiers (some, any, much, many, a lot of).\n"
        "L9: Comparative adjectives (bigger, better).\n"
        "L10: Simple future with 'going to'.\n"
        "Use 1500 most common words. Short concrete sentences."
    ),
    "B1": (
        "B1 Intermediate curriculum, 10 sequential lessons:\n"
        "L1: Future plans with 'will' vs 'going to'.\n"
        "L2: Travel stories and past experiences.\n"
        "L3: Work and career vocabulary, job interviews basics.\n"
        "L4: Expressing opinions, agreeing and disagreeing.\n"
        "L5: First conditional (if-then for real situations).\n"
        "L6: Present perfect for experiences (have you ever...).\n"
        "L7: Comparatives and superlatives (more interesting, the best).\n"
        "L8: Modals for advice (should, ought to) and obligation (must, have to).\n"
        "L9: Relative clauses (who, which, that).\n"
        "L10: Phrasal verbs for daily life (get up, turn on, look for).\n"
        "Use 3000 most common words. Avoid rare vocabulary."
    ),
    "B2": (
        "B2 Upper-Intermediate curriculum, 10 sequential lessons:\n"
        "L1: Second conditional (hypothetical present).\n"
        "L2: Third conditional and mixed conditionals (past regrets).\n"
        "L3: Passive voice (all tenses).\n"
        "L4: Reported speech.\n"
        "L5: Modals of speculation (must have, might have, can't have).\n"
        "L6: Academic topics: environment, education, technology.\n"
        "L7: Arguing viewpoints, linkers (however, moreover, nevertheless).\n"
        "L8: Phrasal verbs in context (carry out, come up with, put off).\n"
        "L9: Gerunds vs infinitives.\n"
        "L10: Describing trends and data."
    ),
    "C1": (
        "C1 Advanced curriculum, 10 sequential lessons:\n"
        "L1: Abstract topics: ethics, philosophy, society.\n"
        "L2: Idiomatic expressions and fixed phrases.\n"
        "L3: Phrasal verbs in depth (less common ones).\n"
        "L4: Nuanced opinions, hedging language.\n"
        "L5: Professional contexts: negotiations, presentations.\n"
        "L6: Literary analysis, figurative language.\n"
        "L7: Inversion for emphasis (Never have I..., Not only...).\n"
        "L8: Cleft sentences (It was... that..., What I want is...).\n"
        "L9: Advanced discourse markers and connectors.\n"
        "L10: Subtle differences between similar words."
    ),
}


class ChatRequest(BaseModel):
    prompt: str
    history: list[ChatMessage] = []
    native_language: str | None = None
    target_language: str | None = None
    level: str | None = None
    topic: str | None = None


class ChatResponse(BaseModel):
    translated_prompt: str
    translated_prompt_phonetic: str
    reply: str
    reply_phonetic: str


class VocabRequest(BaseModel):
    text: str
    native_language: str | None = None
    target_language: str | None = None


class VocabExample(BaseModel):
    sentence: str
    translation: str


class VocabResponse(BaseModel):
    original: str
    translation: str
    part_of_speech: str
    examples: list[VocabExample] = []


class TranslateSentenceRequest(BaseModel):
    text: str
    native_language: str | None = None
    target_language: str | None = None


class TranslateSentenceResponse(BaseModel):
    original: str
    translation: str


class GrammarRequest(BaseModel):
    text: str
    native_language: str | None = None
    target_language: str | None = None


class GrammarResponse(BaseModel):
    original: str
    analysis: str


class SuggestRequest(BaseModel):
    history: list[ChatMessage] = []
    native_language: str | None = None
    target_language: str | None = None


class SuggestResponse(BaseModel):
    suggestions: list[str]


async def _ollama_chat(messages: list[dict], max_tokens: int, retries: int = 2) -> str:
    base_url = settings.llm_base_url.rstrip("/")
    url = f"{base_url}/api/chat"
    body = {
        "model": settings.llm_model,
        "messages": messages,
        "stream": False,
        "options": {"num_predict": max_tokens},
    }

    last_exc: Exception | None = None
    for attempt in range(1, retries + 1):
        try:
            async with httpx.AsyncClient(timeout=settings.llm_timeout_seconds) as client:
                response = await client.post(url, json=body)
                response.raise_for_status()
                data = response.json()
        except httpx.HTTPError as exc:
            detail = str(exc)
            if isinstance(exc, httpx.HTTPStatusError):
                detail = exc.response.text or str(exc)
            last_exc = HTTPException(status_code=502, detail=f"LLM error: {detail}")
            continue

        content = data.get("message", {}).get("content") or data.get("response") or ""
        if content.strip():
            return content.strip()
        last_exc = HTTPException(status_code=502, detail="Empty LLM response")

    raise last_exc  # type: ignore[misc]


async def _to_phonetic(text: str, target_lang: str, target_label: str) -> str:
    if target_lang not in {"zh-Hant", "ja", "ko"}:
        return ""

    if target_lang == "zh-Hant":
        scheme = "Hanyu Pinyin with tone marks"
    elif target_lang == "ja":
        scheme = "romaji"
    else:
        scheme = "Revised Romanization"

    messages = [
        {
            "role": "system",
            "content": (
                "You are a transliteration engine. "
                f"Convert {target_label} text into {scheme}. "
                "Return only transliteration text in one line. No explanations."
            ),
        },
        {"role": "user", "content": text},
    ]
    return await _ollama_chat(messages, max_tokens=min(settings.llm_max_tokens, 128))


def _has_native_script(text: str, target_lang: str) -> bool:
    if target_lang == "ja":
        # Hiragana/Katakana/Kanji
        return bool(re.search(r"[\u3040-\u30FF\u4E00-\u9FFF]", text))
    if target_lang == "ko":
        # Hangul
        return bool(re.search(r"[\uAC00-\uD7AF\u1100-\u11FF]", text))
    if target_lang == "zh-Hant":
        # CJK ideographs
        return bool(re.search(r"[\u4E00-\u9FFF]", text))
    return True


async def _force_native_script(text: str, target_lang: str, target_label: str) -> str:
    if _has_native_script(text, target_lang):
        return text
    if target_lang not in {"zh-Hant", "ja", "ko"}:
        return text

    if target_lang == "ja":
        task_hint = (
            "Convert romanized Japanese to natural Japanese script (kanji/kana). "
            "Example input: watashi wa sushi ga suki desu. "
            "Example output: 私は寿司が好きです。"
        )
    elif target_lang == "ko":
        task_hint = (
            "Convert romanized Korean to natural Hangul text. "
            "Do not use romanization."
        )
    else:
        task_hint = (
            "Convert transliterated Chinese to natural Traditional Chinese characters. "
            "Do not use pinyin."
        )

    attempts = 0
    candidate = text
    while attempts < 3:
        attempts += 1
        messages = [
            {
                "role": "system",
                "content": (
                    f"Rewrite the text in natural {target_label} native script only. "
                    "Do not use romanization. "
                    f"{task_hint} "
                    "Return only the rewritten text."
                ),
            },
            {"role": "user", "content": candidate},
        ]
        converted = await _ollama_chat(
            messages, max_tokens=min(settings.llm_max_tokens, 160)
        )
        if _has_native_script(converted, target_lang):
            return converted
        candidate = converted

    return text


@router.post("/chat", response_model=ChatResponse)
async def chat(
    payload: ChatRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatResponse:
    if not payload.prompt.strip():
        raise HTTPException(status_code=400, detail="Prompt is empty")

    messages = []
    if settings.llm_system_prompt.strip():
        messages.append(
            {"role": "system", "content": settings.llm_system_prompt.strip()}
        )

    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = _normalize_lang(user.target_language or payload.target_language, "en")
    native = _normalize_lang(user.native_language or payload.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)
    style_hint = _CASUAL_STYLE_HINTS.get(
        target,
        "Use natural conversational wording, not overly formal textbook style.",
    )
    script_hint = _NATIVE_SCRIPT_HINTS.get(target, "")
    translator_messages = [
        {
            "role": "system",
            "content": (
                "You are a translation engine. "
                f"Translate the user's text into {target_label}. "
                f"{style_hint} "
                f"{script_hint} "
                "Return only one translated line. No explanations. "
                "Do not wrap the output in parentheses or brackets."
            ),
        },
        {"role": "user", "content": payload.prompt},
    ]
    translated_user_text = await _ollama_chat(
        translator_messages, max_tokens=min(settings.llm_max_tokens, 128)
    )
    translated_user_text = await _force_native_script(
        translated_user_text, target, target_label
    )

    level_hint = ""
    curriculum_hint = ""
    if payload.level:
        code = payload.level.upper().strip()
        level_hint = _LEVEL_HINTS.get(code, "") + " "
        curric = _LEVEL_CURRICULUM.get(code, "")
        if curric:
            curriculum_hint = (
                f"{curric}\n"
                "You are teaching the full curriculum above progressively, starting from L1. "
                "Cover each lesson thoroughly before moving on. At the start of each new "
                "lesson, briefly introduce what the learner will learn. "
                "Within a lesson, give examples, ask the learner to produce sentences, and "
                "correct mistakes gently. Only move to the next lesson when the learner "
                "seems comfortable. Do not skip lessons or teach anything outside this curriculum. "
            )

    topic_hint = ""
    if payload.topic and payload.topic.strip():
        topic_hint = (
            f"The conversation topic is strictly: \"{payload.topic.strip()}\". "
            "Stay on this topic. If the learner drifts off-topic, gently redirect "
            "back with a question related to the topic. "
            "Ask questions and create scenarios related to this topic. "
        )

    tutor_prompt = (
        "You are a language tutor. "
        f"The learner native language is '{native_label}'. "
        f"The learner target language is '{target_label}'. "
        f"Always answer only in {target_label}. "
        f"{level_hint}"
        f"{curriculum_hint}"
        f"{topic_hint}"
        f"{style_hint} "
        f"{script_hint} "
        "Keep the reply short and natural (1-3 sentences). "
        "Do not wrap the reply in parentheses or brackets. "
        "Do not use any other language."
    )
    messages.append({"role": "system", "content": tutor_prompt})
    messages.extend([m.model_dump() for m in payload.history])
    messages.append({"role": "user", "content": translated_user_text})
    tutor_reply = await _ollama_chat(messages, max_tokens=settings.llm_max_tokens)
    tutor_reply = await _force_native_script(tutor_reply, target, target_label)

    translated_prompt_phonetic = await _to_phonetic(
        translated_user_text, target, target_label
    )
    reply_phonetic = await _to_phonetic(tutor_reply, target, target_label)

    return ChatResponse(
        translated_prompt=_strip_wrapping(translated_user_text),
        translated_prompt_phonetic=_strip_wrapping(translated_prompt_phonetic),
        reply=_strip_wrapping(tutor_reply),
        reply_phonetic=_strip_wrapping(reply_phonetic),
    )


_VOCAB_PARSE_RE = re.compile(
    r"TRANSLATION:\s*(.+?)\s*\|\s*POS:\s*(.+?)(?:\s*\|\s*EX1:|$)",
    re.IGNORECASE,
)
_VOCAB_EX_RE = re.compile(
    r"EX\d+:\s*(.+?)\s*///\s*(.+?)(?:\s*\||$)", re.IGNORECASE
)


@router.post("/vocab", response_model=VocabResponse)
async def vocab_lookup(
    payload: VocabRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> VocabResponse:
    text = payload.text.strip()
    if not text:
        raise HTTPException(status_code=400, detail="Text is empty")

    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = _normalize_lang(user.target_language or payload.target_language, "en")
    native = _normalize_lang(user.native_language or payload.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)

    messages = [
        {
            "role": "system",
            "content": (
                f"You are a bilingual dictionary. The user provides a word or phrase in {target_label}. "
                f"Translate it into {native_label}, identify its part of speech, "
                "and give 2 example sentences with translations.\n"
                "Reply in exactly this format on one line:\n"
                "TRANSLATION: <translation> | POS: <part of speech> | "
                "EX1: <example sentence> /// <translation> | "
                "EX2: <example sentence> /// <translation>\n"
                "Part of speech must be one of: noun, noun phrase, verb, verb phrase, "
                "adjective, adjective phrase, adverb, adverb phrase, preposition, "
                "conjunction, interjection, pronoun, particle, other.\n"
                "Do not add any other text."
            ),
        },
        {"role": "user", "content": text},
    ]
    raw = await _ollama_chat(messages, max_tokens=256)

    m = _VOCAB_PARSE_RE.search(raw)
    if m:
        translation = m.group(1).strip()
        pos = m.group(2).strip()
    else:
        translation = _strip_wrapping(raw)
        pos = "unknown"

    examples: list[VocabExample] = []
    for ex_match in _VOCAB_EX_RE.finditer(raw):
        examples.append(
            VocabExample(
                sentence=ex_match.group(1).strip(),
                translation=ex_match.group(2).strip(),
            )
        )

    return VocabResponse(
        original=text,
        translation=translation,
        part_of_speech=pos,
        examples=examples[:2],
    )


@router.post("/translate-sentence", response_model=TranslateSentenceResponse)
async def translate_sentence(
    payload: TranslateSentenceRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TranslateSentenceResponse:
    text = payload.text.strip()
    if not text:
        raise HTTPException(status_code=400, detail="Text is empty")

    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = _normalize_lang(user.target_language or payload.target_language, "en")
    native = _normalize_lang(user.native_language or payload.native_language, "en")
    native_label = _LANG_LABELS.get(native, native)

    messages = [
        {
            "role": "system",
            "content": (
                "You are a translation engine. "
                f"Translate the text into {native_label}. "
                "Return only the translated text. No explanations. "
                "Do not wrap the output in parentheses or brackets."
            ),
        },
        {"role": "user", "content": text},
    ]
    translated = await _ollama_chat(messages, max_tokens=256)

    return TranslateSentenceResponse(
        original=text, translation=_strip_wrapping(translated)
    )


@router.post("/grammar", response_model=GrammarResponse)
async def grammar_analysis(
    payload: GrammarRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> GrammarResponse:
    text = payload.text.strip()
    if not text:
        raise HTTPException(status_code=400, detail="Text is empty")

    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = _normalize_lang(user.target_language or payload.target_language, "en")
    native = _normalize_lang(user.native_language or payload.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)

    messages = [
        {
            "role": "system",
            "content": (
                f"You are a language grammar tutor. The student speaks {native_label} "
                f"and is learning {target_label}. "
                f"Analyze the grammar structure of the following {target_label} sentence. "
                f"Explain in {native_label}. Include:\n"
                "- Sentence structure (e.g., Subject + Verb + Object)\n"
                "- Key grammar points (tense, particles, conjugation, etc.)\n"
                "- Word-by-word breakdown if helpful\n"
                "Keep the explanation clear and concise (under 200 words)."
            ),
        },
        {"role": "user", "content": text},
    ]
    analysis = await _ollama_chat(messages, max_tokens=512)

    return GrammarResponse(original=text, analysis=_strip_wrapping(analysis))


@router.post("/suggest", response_model=SuggestResponse)
async def suggest(
    payload: SuggestRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> SuggestResponse:
    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = _normalize_lang(user.target_language or payload.target_language, "en")
    native = _normalize_lang(user.native_language or payload.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)

    messages = [
        {
            "role": "system",
            "content": (
                f"You are a conversation coach for a {native_label} speaker learning {target_label}. "
                "Based on the conversation so far, suggest 3 short sentences the learner could say next. "
                f"Write each suggestion in {target_label}. "
                "Return exactly 3 lines, one suggestion per line. "
                "No numbering, no explanations, no extra text."
            ),
        },
    ]
    messages.extend([m.model_dump() for m in payload.history])
    if not payload.history:
        messages.append({"role": "user", "content": "Start of conversation."})

    raw = await _ollama_chat(messages, max_tokens=200)
    lines = [_strip_wrapping(line.strip()) for line in raw.strip().splitlines() if line.strip()]

    return SuggestResponse(suggestions=lines[:3])
