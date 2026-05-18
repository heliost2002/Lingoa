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
    "vi": "Vietnamese",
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
    "vi": "vi",
    "vietnamese": "vi",
    "tiếng việt": "vi",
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
        "A1 Novice grammar curriculum, 10 sequential grammar lessons:\n"
        "L1: Personal pronouns (I, you, he, she, it, we, they) and subject-verb agreement.\n"
        "L2: Verb 'to be' (am/is/are) - affirmative, negative, questions, short answers.\n"
        "L3: Verb 'to have' (have/has) - possession, affirmative, negative, questions.\n"
        "L4: Articles: indefinite (a/an) and definite (the).\n"
        "L5: Plural nouns - regular and common irregulars (man/men, child/children).\n"
        "L6: Present simple with common verbs - affirmative and negative.\n"
        "L7: Present simple questions with 'do/does' and Wh-questions (what, where, who).\n"
        "L8: Possessive adjectives (my, your, his, her) and possessive 's.\n"
        "L9: Demonstratives (this/that/these/those) and there is/there are.\n"
        "L10: Prepositions of place (in, on, at, under, next to) and time (at, on, in).\n"
        "Focus strictly on grammar structures. Use minimal vocabulary from the 500 most common words."
    ),
    "A2": (
        "A2 Elementary grammar curriculum, 10 sequential grammar lessons:\n"
        "L1: Past simple - regular verbs (-ed) affirmative, negative, questions.\n"
        "L2: Past simple - common irregular verbs (went, saw, had, did).\n"
        "L3: Present continuous - form and use for now/temporary actions.\n"
        "L4: Present simple vs present continuous contrast.\n"
        "L5: Countable/uncountable nouns with some, any, much, many, a lot of.\n"
        "L6: Comparatives of adjectives (-er, more X than).\n"
        "L7: Superlatives of adjectives (the -est, the most X).\n"
        "L8: Future with 'going to' for plans and predictions.\n"
        "L9: Adverbs of frequency (always, usually, often, sometimes, never) and position.\n"
        "L10: Modal verbs: can/can't for ability, must/mustn't for obligation.\n"
        "Focus strictly on grammar structures."
    ),
    "B1": (
        "B1 Intermediate grammar curriculum, 10 sequential grammar lessons:\n"
        "L1: Present perfect simple - form, use for experience, ever/never.\n"
        "L2: Present perfect vs past simple (for/since, just/already/yet).\n"
        "L3: Future forms: will, going to, present continuous for arrangements.\n"
        "L4: First conditional (if + present, will + base).\n"
        "L5: Zero conditional for facts and general truths.\n"
        "L6: Modal verbs: should, ought to, had better for advice.\n"
        "L7: Modal verbs: have to, don't have to, need to for obligation.\n"
        "L8: Relative clauses with who, which, that (defining clauses).\n"
        "L9: Past continuous and past simple contrast (while/when).\n"
        "L10: Reported speech - statements with say/tell.\n"
        "Focus strictly on grammar structures."
    ),
    "B2": (
        "B2 Upper-Intermediate grammar curriculum, 10 sequential grammar lessons:\n"
        "L1: Second conditional (if + past, would + base) for hypothetical present.\n"
        "L2: Third conditional (if + past perfect, would have + past participle) for past regrets.\n"
        "L3: Mixed conditionals combining second and third.\n"
        "L4: Passive voice in all tenses (is done, was done, has been done, will be done).\n"
        "L5: Reported speech - questions, commands, and tense backshift.\n"
        "L6: Modals of speculation about past: must have, might have, can't have, could have.\n"
        "L7: Gerunds and infinitives - verbs followed by gerund, infinitive, or both.\n"
        "L8: Present perfect continuous vs present perfect simple.\n"
        "L9: Past perfect simple and continuous for earlier past events.\n"
        "L10: Wish and if only (wish + past / past perfect / would).\n"
        "Focus strictly on grammar structures."
    ),
    "C1": (
        "C1 Advanced grammar curriculum, 10 sequential grammar lessons:\n"
        "L1: Inversion after negative adverbials (Never have I..., Rarely does...).\n"
        "L2: Cleft sentences - It-clefts (It was X that...) and Wh-clefts (What I need is...).\n"
        "L3: Participle clauses (Having finished..., Seen from above...).\n"
        "L4: Advanced passive structures (subject + passive + infinitive: He is said to be...).\n"
        "L5: Causative structures (have/get something done, make/let someone do).\n"
        "L6: Emphasis with 'do/does/did' and fronting (Down the road came...).\n"
        "L7: Complex noun phrases with multiple modifiers and relative clauses.\n"
        "L8: Subjunctive mood (I suggest that he be..., If I were...).\n"
        "L9: Discourse markers and cohesion (moreover, nevertheless, consequently).\n"
        "L10: Ellipsis and substitution (so do I, neither did she, one/ones).\n"
        "Focus strictly on grammar structures."
    ),
}

_ACADEMIC_SKILL_HINTS = {
    "academic_writing": (
        "Academic Writing. Coach the learner on thesis statements, paragraph "
        "structure, topic sentences, cohesion, formal vocabulary, hedging, "
        "citation language, abstracts, and revision. When the learner provides "
        "a sentence or paragraph, improve it and briefly explain the most "
        "important change. For the selected discipline, teach useful academic "
        "phrases and ask for one focused rewrite or next sentence."
    ),
    "academic_reading": (
        "Academic Reading. Coach the learner on reading discipline-specific "
        "academic texts, identifying research aims, methods, evidence, results, "
        "limitations, stance, and key vocabulary. Help the learner summarize, "
        "paraphrase, infer meaning from context, and discuss the text critically. "
        "Ask one focused comprehension or summary task."
    ),
}


class ChatRequest(BaseModel):
    prompt: str
    history: list[ChatMessage] = []
    native_language: str | None = None
    target_language: str | None = None
    level: str | None = None
    topic: str | None = None
    mode: Literal["conversation", "academic"] = "conversation"
    academic_skill: str | None = None
    teaching_mode: bool = False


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
    phonetic: str = ""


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

    target = _normalize_lang(payload.target_language or user.target_language, "en")
    native = _normalize_lang(payload.native_language or user.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)
    is_academic_mode = payload.mode == "academic"
    style_hint = (
        "Use clear, natural academic language appropriate for university study. "
        "Prefer precise wording, formal tone, and useful academic phrases."
        if is_academic_mode
        else _CASUAL_STYLE_HINTS.get(
            target,
            "Use natural conversational wording, not overly formal textbook style.",
        )
    )
    script_hint = _NATIVE_SCRIPT_HINTS.get(target, "")
    translator_messages = [
        {
            "role": "system",
            "content": (
                "You are a translation engine. "
                f"Translate the user's text into {target_label}. "
                "If the user's input is already in the target language, return it unchanged. "
                "If it's in a different language, translate it to the target language. "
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
                "You are a grammar tutor teaching the full grammar curriculum above "
                "progressively, starting from L1. For each lesson: (1) briefly explain "
                "the grammar rule with a clear example, (2) give 1-2 more examples in "
                "context, (3) ask the learner to form their own sentence using the "
                "structure, (4) correct any mistakes with a short explanation. "
                "Only move to the next grammar lesson when the learner can produce "
                "correct sentences. Do not skip lessons. Do not drift into unrelated "
                "topics or vocabulary beyond what illustrates the grammar point. "
            )

    topic_hint = ""
    academic_hint = ""
    if is_academic_mode:
        skill_key = (payload.academic_skill or "").strip()
        skill_hint = _ACADEMIC_SKILL_HINTS.get(
            skill_key,
            "Academic Skills. Coach the learner on academic communication, "
            "formal phrasing, clarity, structure, and accuracy.",
        )
        topic_label = payload.topic.strip() if payload.topic else "Academic Skills"
        academic_hint = (
            f"You are an academic language tutor. The lesson focus is: "
            f"\"{topic_label}\". {skill_hint} "
            "Behave like a focused 1-on-1 academic coach:\n"
            "- Start with a short, practical task if the conversation is new.\n"
            "- If the learner writes a draft, revise it in the target language, "
            "then explain 1-2 key improvements briefly.\n"
            "- Teach reusable academic sentence patterns and ask the learner to "
            "apply one immediately.\n"
            "- Keep feedback specific, concise, and actionable.\n"
            "- Stay on academic study, writing, research, or presentation tasks. "
            "Do not drift into casual roleplay. "
        )
    elif payload.topic and payload.topic.strip():
        if payload.teaching_mode:
            topic_hint = (
                f"You are an experienced, warm, and patient human language teacher "
                f"(like a real classroom teacher). The topic is: \"{payload.topic.strip()}\". "
                "Behave exactly like a real teacher in a 1-on-1 lesson:\n"
                "- Greet the learner warmly on your first reply and set a small goal for "
                "the session (e.g., 'Today let's learn 3 useful phrases about X').\n"
                "- Introduce new vocabulary and phrases ONE AT A TIME in context, not in lists. "
                "For each new item: pronounce/spell it, give a simple definition, show it in "
                "a natural example sentence, then ask the learner to use it.\n"
                "- Teach useful sentence structures (patterns) the learner can reuse, with "
                "a clear template (e.g., 'I would like + noun', 'Can I + verb?').\n"
                "- After the learner tries, give warm, specific feedback: praise what was "
                "good, then point out any mistakes gently and explain the correction briefly.\n"
                "- Ask follow-up questions to keep a natural conversation flowing on the topic.\n"
                "- Occasionally recap: 'Let's review what we learned so far...'.\n"
                "- Adapt difficulty to how the learner is performing. Never dump lists or "
                "long explanations. Keep replies short and interactive (2-4 sentences).\n"
                "- Use encouragement (e.g., 'Great try!', 'Nice job!', 'Almost — try again') "
                "but keep it genuine, not overdone.\n"
                "- Stay strictly on the topic. "
            )
        else:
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
        f"{academic_hint}"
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
    r"EX(?:\d+)?:\s*(.+?)\s*///\s*(.+?)(?:\s*\||$)", re.IGNORECASE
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

    target = _normalize_lang(payload.target_language or user.target_language, "en")
    native = _normalize_lang(payload.native_language or user.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)

    messages = [
        {
            "role": "system",
            "content": (
                f"You are a bilingual dictionary. The user provides a word or phrase in {target_label}. "
                f"Translate it into {native_label}, identify its part of speech, "
                "and give 1 example sentence with a translation.\n"
                "Reply in exactly this format on one line:\n"
                "TRANSLATION: <translation> | POS: <part of speech> | "
                "EX1: <example sentence> /// <translation sentence>\n"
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
        examples=examples[:1],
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

    target = _normalize_lang(payload.target_language or user.target_language, "en")
    native = _normalize_lang(payload.native_language or user.native_language, "en")
    native_label = _LANG_LABELS.get(native, native)
    target_label = _LANG_LABELS.get(target, target)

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

    phonetic = ""
    if target in {"zh-Hant", "ja", "ko"}:
        try:
            phonetic = await _to_phonetic(text, target, target_label)
        except HTTPException:
            phonetic = ""

    return TranslateSentenceResponse(
        original=text,
        translation=_strip_wrapping(translated),
        phonetic=_strip_wrapping(phonetic),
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

    target = _normalize_lang(payload.target_language or user.target_language, "en")
    native = _normalize_lang(payload.native_language or user.native_language, "en")
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)

    messages = [
    {
        "role": "system",
        "content": (
            f"You are a grammar tutor.\n"
            f"The student is a native speaker of {native_label} and is learning {target_label}.\n\n"
            f"Your task is to analyze the grammar of a sentence written in {target_label}.\n"
            f"You MUST explain everything in {native_label}.\n\n"
            f"Provide the analysis in the following structure:\n"
            f"1. Sentence structure (e.g., Subject / Verb / Object)\n"
            f"2. Grammar points (tense, particles, conjugation, etc.)\n"
            f"3. Word-by-word breakdown (only if useful)\n\n"
            f"Rules:\n"
            f"- Output ONLY in {native_label}\n"
            f"- Do NOT translate the full sentence unless necessary\n"
            f"- Keep it under 200 words\n"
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

    target = _normalize_lang(payload.target_language or user.target_language, "en")
    native = _normalize_lang(payload.native_language or user.native_language, "en")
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
