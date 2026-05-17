# Lingora
[![Flutter](https://img.shields.io/badge/Flutter-3.7.0%2B-blue.svg)](https://flutter.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.68.0%2B-green.svg)](https://fastapi.tiangolo.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%2B-blue.svg)](https://www.postgresql.org/)
[![Ollama](https://img.shields.io/badge/Ollama-0.1%2B-orange.svg)](https://ollama.com/)

## 1) Run PostgreSQL

`.env` file's config
```env
DATABASE_URL=postgresql://postgres:your_password@db:5432/lingora
JWT_SECRET=your_secret_key_here
POSTGRES_DB=lingora
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_password
```

### remove volumes and data
```bash
docker compose -f docker-compose.dev.yml down -v
```

### start PostgreSQL with Docker Compose
```bash
docker compose -f docker-compose.dev.yml up -d --force-recreate
```

## 1.5) Run Ollama (No Docker)
Powershell:
```powershell
$env:OLLAMA_KEEP_ALIVE = "-1"
$env:OLLAMA_NUM_PARALLEL = "1"
ollama serve
ollama pull llama3
```

backend/.env:
```env
LLM_BASE_URL=http://127.0.0.1:11434
LLM_MODEL=llama3
DATABASE_URL=postgresql://postgres:your_password@db:5432/lingora
```

Verify Ollama is listening:

-  `http://127.0.0.1:11434/api/tags`

## 2) Run backend (FastAPI)

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8001
```

Health check:
- `http://127.0.0.1:8001/health`
- `http://127.0.0.1:8001/health/db`

Lesson API (example module):
- `http://127.0.0.1:8001/api/v1/lessons`
- `http://127.0.0.1:8001/api/v1/lessons/1`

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

## CI/CD (GitHub Actions)

This repository now includes:
- `.github/workflows/ci.yml`:
  - backend dependency install + syntax/import smoke checks
  - frontend `flutter analyze` + web release build
  - docker compose config validation (`dev` and `prod`)
- `.github/workflows/cd.yml`:
  - deploy backend to EC2 via SSH
  - build frontend web release
  - upload and deploy static files to Nginx web root

### Required GitHub Secrets

Set these in **Settings -> Secrets and variables -> Actions -> Secrets**:
- `EC2_HOST`: EC2 public IP or domain
- `EC2_USER`: SSH user (for example `ubuntu`)
- `EC2_SSH_KEY`: private key content (PEM)
- `EC2_PORT`: SSH port (`22`)

### Optional GitHub Variables

Set these in **Settings -> Secrets and variables -> Actions -> Variables**:
- `APP_DIR`: project path on EC2 (default `/home/ubuntu/Lingora`)
- `WEB_ROOT`: Nginx static root (default `/var/www/lingora-web`)
- `API_BASE_URL`: frontend API endpoint for build-time define (default `https://lingoalearn.com`)

### Branch Trigger

- CI runs on push/PR
- CD runs on push to `main` and manual run (`workflow_dispatch`)
