# Lingora 後端詳細文件（繁體中文）

## 1. 文件目標與範圍
本文件完整說明 Lingora 後端：
- 架構與模組分層
- 設定與執行行為
- 認證與授權機制
- API 介面細節
- Chatbot/LLM 流程
- Docker 與部署操作
- 常見問題排查

後端根目錄：
- `backend/`

入口檔案：
- `backend/app/main.py`

---

## 2. 技術堆疊
- Python 3.12
- FastAPI
- SQLAlchemy
- Pydantic / pydantic-settings
- passlib（bcrypt）
- JWT（PyJWT）
- httpx（呼叫 Ollama）

---

## 3. 程式結構

重點目錄：
- `app/main.py`：啟動、路由掛載、health API
- `app/shared/config.py`：環境變數設定
- `app/shared/auth.py`：密碼雜湊與 JWT
- `app/shared/db/session.py`：DB engine/session
- `app/modules/auth/`：auth 模組
- `app/modules/lessons/`：lessons 模組
- `app/api/v1/routes/chat.py`：聊天與 LLM 邏輯

---

## 4. 設定管理（config）

`app/shared/config.py` 主要參數：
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

設定來源：
- `.env`（`env_file=".env"`）

預設值重點：
- `llm_base_url = http://ollama:11434`
- `llm_model = llama3`

---

## 5. 啟動流程

`app/main.py` 啟動時會：
1. 建立 FastAPI app
2. 掛載 CORS（目前允許全部來源）
3. 掛載 `/api/v1` 路由
4. `startup` 事件中：
   - 測試 DB 連線
   - 建立資料表
   - 對 `users` 表補欄位（若不存在）：
     - `native_language`
     - `target_language`
     - `is_onboarded`

健康檢查：
- `GET /health`
- `GET /health/db`

---

## 6. 資料模型

使用者模型（`modules/auth/infrastructure/models.py`）：
- `username`（主鍵）
- `email`（唯一）
- `password_hash`
- `native_language`
- `target_language`
- `is_onboarded`

Lessons 目前使用 in-memory repository。

---

## 7. 認證與授權

`app/shared/auth.py` 提供：
- `hash_password()`
- `verify_password()`
- `create_access_token()`
- `decode_token()`
- `get_current_user()`

保護路由方式：
- 需要 `Authorization: Bearer <token>`

JWT 內容重點：
- `sub`：username
- `exp`：過期時間

---

## 8. API 清單（v1）

前綴：`/api/v1`

## 8.1 Auth（`modules/auth/interfaces/http.py`）
- `POST /auth/register`
- `POST /auth/login`
- `GET /auth/me`
- `POST /auth/change-password`
- `POST /auth/language`
- `DELETE /auth/delete`

行為：
- register：建立帳號並回傳 token
- login：驗證後回傳 token
- me：回傳個人資料與語言設定
- change-password：驗證舊密碼後更新
- language：儲存 native/target language
- delete：刪除帳號

## 8.2 Lessons
- `GET /lessons/`
- `GET /lessons/{lesson_id}`

## 8.3 Chat
- `POST /chat`
- 回傳翻譯後 user 句、bot 回覆、以及拼音欄位

---

## 9. Chatbot + LLM 詳細流程

實作位置：`app/api/v1/routes/chat.py`

## 9.1 Request/Response
Request：
- `prompt`
- `history`
- `native_language`
- `target_language`

Response：
- `translated_prompt`
- `translated_prompt_phonetic`
- `reply`
- `reply_phonetic`

## 9.2 語言來源優先序
後端會先用 token 找到目前 user，
優先使用 DB 內 `native_language`/`target_language`，
payload 僅作 fallback。

## 9.3 兩階段生成
1. 把 user 輸入翻譯成 target language
2. 讓 tutor 角色用 target language 產生短回覆

## 9.4 CJK 特殊處理
對 `zh-Hant` / `ja` / `ko`：
- 風格提示：口語、自然、不僵硬
- 腳本提示：主輸出必須是原生文字，不要羅馬拼音
- 若回覆仍非原生文字，觸發強制轉換重試

## 9.5 拼音欄位
會額外生成：
- 繁中 -> 漢語拼音
- 日文 -> romaji
- 韓文 -> Revised Romanization

## 9.6 失敗處理
Ollama 呼叫異常會轉成：
- `HTTP 502`，detail 包含 `LLM error`

---

## 10. 資料庫存取層

`shared/db/session.py`：
- 用 `database_url` 建 engine
- `get_db()` 提供 request-scope session
- `ping_db()` 用於健康檢查

Auth 使用 SQL repository（`SqlUserRepository`）。

---

## 11. 執行模式

## 11.1 本機 Python 模式
```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload --port 8000
```

## 11.2 Docker 開發模式
`docker-compose.dev.yml`：
- backend: `lingora-backend-dev`
- db: `lingora-db`
- 對外 port：`8001:8000`
- 開啟 reload

```bash
docker compose -f docker-compose.dev.yml up -d --build
```

## 11.3 Docker 正式模式
`docker-compose.prod.yml`：
- backend: `lingora-backend`
- db: `lingora-db`
- ollama: `lingora-ollama`
- backend 對外 `8000:8000`
- ollama 對外 `11434:11434`

```bash
docker compose -f docker-compose.prod.yml up -d --build
```

---

## 12. 部署整合（Nginx + ALB）

建議正式架構：
- ALB + ACM 負責 HTTPS
- ALB 轉發 HTTP 到 EC2 Nginx（80）
- Nginx `/api/` 轉發 backend `127.0.0.1:8000`

注意：
- 若 SSL 在 ALB，不要在 Nginx 寫本機 cert 檔案路徑。
- Target Group 建議：
  - Type: Instance
  - Protocol: HTTP
  - Port: 80
  - Health check: `/health`

---

## 13. 運維 Runbook

## 13.1 後端健康檢查
```bash
docker ps
curl http://127.0.0.1:8000/health
curl http://127.0.0.1:8000/health/db
docker logs lingora-backend --tail 200
```

## 13.2 LLM 狀態檢查
```bash
curl http://127.0.0.1:11434/api/tags
docker logs lingora-ollama --tail 200
```

## 13.3 正式環境更新 backend
```bash
cd ~/Lingora
git pull origin main
docker compose -f docker-compose.prod.yml up -d --build backend
docker logs lingora-backend --tail 100
```

---

## 14. 安全建議

- 不要提交 `.env`、`.pem`、PAT
- 強化 `JWT_SECRET` 與 DB 密碼
- SSH port 22 只開 admin IP
- 儘量讓 backend 走內網路徑（ALB/Nginx）
- 定期 rotate 密鑰

---

## 15. 常見問題排查

### 15.1 `/api/v1/chat` 回 502
常見原因：Ollama 不可達或回傳異常。  
檢查：
- `LLM_BASE_URL`
- `docker logs lingora-ollama`
- backend 容器到 ollama 的連通性

### 15.2 啟動時 DB not ready warning
可能是啟動競態（DB 比 backend 慢）。  
若後續 `/health/db` 正常，服務通常可用。

### 15.3 401 Invalid token
檢查：
- Bearer token 是否有帶
- token 是否過期
- `JWT_SECRET` 是否一致

### 15.4 Domain 503
若 response header 顯示 `awselb/2.0`，優先查 ALB / target group。

### 15.5 405 Method Not Allowed
表示 endpoint 存在但 HTTP method 用錯。

---

## 16. API 呼叫範例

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

## 17. 後端發布前檢查清單

- API contract 與前端一致
- auth 流程（register/login/me/change-password/delete）正常
- onboarding 語言設定可寫回 DB
- chatbot 能按 target language 回覆
- CJK 腳本輸出與 phonetic 正常
- health endpoint 全部正常
- 主要 logs 無致命錯誤

