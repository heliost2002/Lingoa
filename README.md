# Lingora

Stack:
- Frontend: Flutter
- Backend: FastAPI
- Database: PostgreSQL

## Project structure

```text
Lingora/
  frontend/         # Flutter app (UI clone)
  backend/          # FastAPI service (modular monolith)
  docker-compose.yml
```

## 1) Run PostgreSQL

```bash
docker compose -f docker-compose.dev.yml up -d
```

PostgreSQL config:
- host: `localhost`
- port: `5432`
- db: `lingora`
- user: `lingora`
- password: `lingora`

## 2) Run backend (FastAPI)

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload --port 8000
```

Health check:
- `http://127.0.0.1:8000/health`
- `http://127.0.0.1:8000/health/db`

Lesson API (example module):
- `http://127.0.0.1:8000/api/v1/lessons`
- `http://127.0.0.1:8000/api/v1/lessons/1`

## 3) Run frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```

Frontend UI in `frontend/lib/main.dart` was implemented to match the provided screenshot layout:
- top greeting row + PRO button
- blue coach card
- Vocadaily card
- lesson intro section
- bottom CTA + tab bar
