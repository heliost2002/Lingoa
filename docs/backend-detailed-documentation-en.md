# Lingora Backend Detailed Documentation (English)

## 1. Purpose and Scope
This document provides a **detailed backend reference** for Lingora:
- architecture and module layout
- environment and runtime configuration
- authentication and security model
- API contract details
- chatbot/LLM pipeline behavior
- deployment and operations runbook
- troubleshooting guidance

Backend root:
- `backend/`

Main entrypoint:
- `backend/app/main.py`

---

## 2. Technology Stack
- Python 3.12
- FastAPI
- SQLAlchemy ORM
- Pydantic + pydantic-settings
- passlib (bcrypt)
- JWT (PyJWT)
- httpx (LLM HTTP client)

---

## 3. Source Layout

Key folders:
- `app/main.py` -> app bootstrap, routers, health endpoints
- `app/shared/config.py` -> environment-driven settings
- `app/shared/auth.py` -> password hash + JWT creation/validation
- `app/shared/db/session.py` -> DB engine/session management
- `app/modules/auth/` -> auth domain/application/infrastructure/interfaces
- `app/modules/lessons/` -> lessons module
- `app/api/v1/routes/chat.py` -> chatbot route and LLM logic

---

## 4. Runtime Configuration

Defined in `app/shared/config.py`:
- `app_name`
- `debug`
- `database_url`
- `jwt_secret`
- `jwt_algorithm`
- `jwt_expires_minutes`
- `llm_base_url`
- `llm_model`
- `llm_timeout_seconds`
- `llm_system_prompt`
- `llm_max_tokens`

Settings source:
- `.env` file (`env_file=".env"`)

Important defaults:
- `llm_base_url = http://ollama:11434`
- `llm_model = llama3`

---

## 5. App Startup and Initialization

In `app/main.py`:
1. FastAPI app is created with title and debug from settings
2. CORS middleware is enabled (`allow_origins=["*"]`)
3. Routers are mounted under `/api/v1`
4. On startup:
   - DB connectivity test (`SELECT 1`)
   - table creation via SQLAlchemy metadata
   - defensive `ALTER TABLE` for user language fields:
     - `native_language`
     - `target_language`
     - `is_onboarded`

Health endpoints:
- `GET /health`
- `GET /health/db`

---

## 6. Data Model

Primary SQL model: `UserModel` (`modules/auth/infrastructure/models.py`)
- `username` (primary key)
- `email` (unique, required)
- `password_hash` (required)
- `native_language` (nullable)
- `target_language` (nullable)
- `is_onboarded` (boolean, default false)

Lessons module currently serves from in-memory repository.

---

## 7. Authentication and Security Model

Implemented in `app/shared/auth.py`:
- Password hash: `hash_password()`
- Password verify: `verify_password()`
- JWT issue: `create_access_token(subject)`
- JWT decode: `decode_token(token)`
- Auth dependency: `get_current_user()`

Request protection:
- Protected routes require `Authorization: Bearer <token>`

Token payload:
- `sub`: username
- `exp`: expiration timestamp

---

## 8. API Endpoints (v1)

Base prefix: `/api/v1`

## 8.1 Auth endpoints (`modules/auth/interfaces/http.py`)
- `POST /auth/register`
- `POST /auth/login`
- `GET /auth/me`
- `POST /auth/change-password`
- `POST /auth/language`
- `DELETE /auth/delete`

Behavior summary:
- register creates user and returns token
- login validates credentials and returns token
- me returns profile + language + onboarding flag
- change-password validates old password then updates hash
- language stores native/target selection
- delete removes account

## 8.2 Lessons endpoints
- `GET /lessons/`
- `GET /lessons/{lesson_id}`

## 8.3 Chat endpoint (`api/v1/routes/chat.py`)
- `POST /chat`
- returns structured translated prompt + tutor reply + phonetics

---

## 9. Chatbot and LLM Pipeline

## 9.1 Request/response schemas
Request:
- `prompt: str`
- `history: list[ChatMessage]`
- `native_language: optional`
- `target_language: optional`

Response:
- `translated_prompt`
- `translated_prompt_phonetic`
- `reply`
- `reply_phonetic`

## 9.2 Language resolution logic
The route resolves current user from JWT and loads DB profile.  
Language source priority is user profile first, payload fallback second.

## 9.3 Processing stages
1. Normalize language code/value
2. Translate user prompt to target language
3. Enforce native script for CJK targets when needed
4. Build tutor system prompt with style hints
5. Generate assistant reply in target language
6. Generate phonetic lines for CJK targets

## 9.4 CJK handling strategy
For `zh-Hant`, `ja`, `ko`:
- style hint encourages conversational output
- script hint forbids romanized main output
- retry loop attempts native-script conversion if output is romanized

## 9.5 Error handling
Ollama HTTP failures are mapped to:
- `HTTP 502` with detail `LLM error: ...`

---

## 10. Database Access Layer

DB session management in `shared/db/session.py`:
- SQLAlchemy engine created from `database_url`
- `get_db()` dependency yields per-request session
- `ping_db()` helper for health checks

Repository pattern:
- Auth uses `SqlUserRepository`
- Lessons currently use in-memory repository

---

## 11. Local Run Modes

## 11.1 Local Python mode
```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload --port 8000
```

## 11.2 Docker dev mode
Using `docker-compose.dev.yml`:
- backend: `lingora-backend-dev`
- db: `lingora-db`
- backend mapped: `8001:8000`
- hot reload enabled

Command:
```bash
docker compose -f docker-compose.dev.yml up -d --build
```

## 11.3 Docker prod mode
Using `docker-compose.prod.yml`:
- backend: `lingora-backend`
- db: `lingora-db`
- ollama: `lingora-ollama`
- backend mapped: `8000:8000`
- ollama mapped: `11434:11434`

Command:
```bash
docker compose -f docker-compose.prod.yml up -d --build
```

---

## 12. Deployment Integration (Nginx + ALB)

Recommended production pattern:
- ALB terminates TLS with ACM cert
- ALB forwards HTTP to EC2 Nginx (port 80)
- Nginx proxies `/api/` to backend `127.0.0.1:8000`

Notes:
- If using ACM at ALB, do not configure local SSL certificate files in Nginx.
- Target group should typically be:
  - Type: Instance
  - Protocol: HTTP
  - Port: 80
  - Health check path: `/health`

---

## 13. Operational Runbook

## 13.1 Verify backend health
```bash
docker ps
curl http://127.0.0.1:8000/health
curl http://127.0.0.1:8000/health/db
docker logs lingora-backend --tail 200
```

## 13.2 Verify LLM availability
```bash
curl http://127.0.0.1:11434/api/tags
docker logs lingora-ollama --tail 200
```

## 13.3 Update backend in production
```bash
cd ~/Lingora
git pull origin main
docker compose -f docker-compose.prod.yml up -d --build backend
docker logs lingora-backend --tail 100
```

---

## 14. Security Guidance

- Never commit real `.env`, `.pem`, or PAT values.
- Use strong `JWT_SECRET` and DB password.
- Restrict SSH ingress to admin IP.
- Keep backend behind ALB/Nginx where possible.
- Rotate secrets periodically.

---

## 15. Troubleshooting Guide

### 15.1 502 from `/api/v1/chat`
Likely cause: Ollama unreachable or response error.
Check:
- `LLM_BASE_URL`
- `docker logs lingora-ollama`
- connectivity from backend container to Ollama

### 15.2 DB not ready warning on startup
Message: `DB not ready: ...`
Usually DB is not available yet at startup race condition.
If app later serves traffic and `/health/db` is OK, service is functional.

### 15.3 401 invalid token
Check:
- bearer header exists
- token expiry
- `JWT_SECRET` consistency between issue/verify environment

### 15.4 503 at domain
If response server is `awselb/2.0`, inspect ALB listener and target group health.

### 15.5 405 method not allowed
Endpoint exists but request method is incorrect.

---

## 16. API Usage Examples

## 16.1 Login
```bash
curl -X POST https://lingoalearn.com/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin2","password":"<password>"}'
```

## 16.2 Me
```bash
curl https://lingoalearn.com/api/v1/auth/me \
  -H "Authorization: Bearer <token>"
```

## 16.3 Chat
```bash
curl -X POST https://lingoalearn.com/api/v1/chat \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "prompt":"Hello",
    "history":[],
    "native_language":"en",
    "target_language":"ja"
  }'
```

---

## 17. Backend Change Checklist

Before releasing backend updates:
- validate endpoint contracts with frontend
- test auth flow (register/login/me/change-password/delete)
- test onboarding language save and retrieval
- test chatbot for:
  - target language output
  - CJK script output
  - phonetic line generation
- run health checks and inspect logs

