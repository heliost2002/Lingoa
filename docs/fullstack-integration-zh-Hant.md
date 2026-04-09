# Lingora 前後端整合文件（繁體中文）

## 1. 文件目的
本文件用來說明 Lingora 專案中：
- Frontend（Flutter）與 Backend（FastAPI）如何串接
- API 對應關係
- 語言流程（native/target language）
- Chatbot 與 LLM（Ollama）互動流程
- 部署與驗證步驟（EC2 + Docker + ALB + Nginx）

## 2. 系統架構總覽
### 2.1 Frontend
- 技術：Flutter
- 主要程式：`frontend/lib/main.dart`
- API Base URL 來源：
  - `String.fromEnvironment('API_BASE_URL')`
  - 未指定時預設 `http://127.0.0.1:8001`

### 2.2 Backend
- 技術：FastAPI + SQLAlchemy
- 啟動入口：`backend/app/main.py`
- API 主前綴：`/api/v1`
- 健康檢查：
  - `/health`
  - `/health/db`

### 2.3 資料與 AI
- DB：PostgreSQL（Docker）
- LLM：Ollama（Docker）
- Chat route：`POST /api/v1/chat`

## 3. 前後端 API 對照
## 3.1 Auth 模組
- Frontend 呼叫：
  - `POST /api/v1/auth/register`
  - `POST /api/v1/auth/login`
  - `GET /api/v1/auth/me`
  - `POST /api/v1/auth/language`
  - `POST /api/v1/auth/change-password`
  - `DELETE /api/v1/auth/delete`
- Backend 實作檔案：
  - `backend/app/modules/auth/interfaces/http.py`

## 3.2 Lessons 模組
- Frontend（課程資料）呼叫：
  - `GET /api/v1/lessons/`
  - `GET /api/v1/lessons/{lesson_id}`
- Backend 實作檔案：
  - `backend/app/modules/lessons/interfaces/http.py`

## 3.3 Chat 模組
- Frontend 呼叫：
  - `POST /api/v1/chat`
- Request（主要欄位）：
  - `prompt`
  - `history`
  - `native_language`
  - `target_language`
- Response（主要欄位）：
  - `translated_prompt`
  - `translated_prompt_phonetic`
  - `reply`
  - `reply_phonetic`
- Backend 實作檔案：
  - `backend/app/api/v1/routes/chat.py`

## 4. 語言邏輯（最重要）
## 4.1 兩種語言角色
- `native_language`：使用者介面語言（UI 文案）
- `target_language`：使用者想學的語言（聊天輸出、翻譯方向）

## 4.2 後端權限與語言來源優先序
`/api/v1/chat` 在後端會優先讀取目前登入者（token 對應 user）的 DB 語言設定，
不是只看前端 payload。

實際上，後端會：
1. 先把使用者輸入翻成 `target_language`
2. 再請 tutor 角色用 `target_language` 回答
3. 若目標語言是 `zh-Hant` / `ja` / `ko`，強化 native script 輸出
4. 另外產生對應拼音/羅馬拼音欄位（phonetic）

## 5. Chatbot 串接流程
1. Frontend 送出 `prompt + history + language info` 到 `/api/v1/chat`
2. Backend 驗證 token 取得 current user
3. Backend 呼叫 Ollama：
   - translate user input -> target language
   - generate tutor reply in target language
4. Backend 回傳翻譯後的 user 句與 tutor 回覆（含 phonetic）
5. Frontend 更新 bubble（user 在右、bot 在左；行為依 UI 設計）

## 6. 環境變數與設定
## 6.1 Backend（`backend/app/shared/config.py`）
主要參數：
- `database_url`
- `jwt_secret`
- `llm_base_url`（預設 `http://ollama:11434`）
- `llm_model`（預設 `llama3`）
- `llm_timeout_seconds`
- `llm_max_tokens`

建議用 `.env` 注入，不要把真實密鑰推到 GitHub。

## 6.2 Frontend（dart-define）
建議在不同環境指定：
- 開發：`http://127.0.0.1:8001`（或你的 dev API）
- 正式：`https://lingoalearn.com`

範例：
```powershell
flutter run -d edge --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 7. 部署架構（你目前的方式）
## 7.1 正式架構建議
- 使用者 -> ALB (443, ACM SSL)
- ALB -> EC2:80 (HTTP)
- Nginx（EC2）：
  - `/` 提供 Flutter web 靜態檔
  - `/api/` 反向代理到 backend `127.0.0.1:8000`
- backend 容器連 DB + Ollama 容器

## 7.2 Nginx 與 ACM 注意
如果 SSL 在 ALB（ACM）終止，Nginx 不需要 `ssl_certificate` 檔案。
Nginx 只需 HTTP server block 即可。

## 8. Web / APK Build 指南
## 8.1 Web build（Windows）
由於 OneDrive + Unicode 路徑容易讓 Flutter build web 寫檔失敗，建議：
```powershell
subst L: "D:\OneDrive - 國立臺中科技大學\文件\Language learning\Lingora\frontend"
L:
Set-Location \
flutter clean
flutter pub get
flutter build web --release --no-wasm-dry-run --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 8.2 APK build
條件：
- JDK 17
- Android SDK 可用
- `flutter doctor` 的 Android toolchain 為綠色

命令：
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 9. 重要驗證清單
## 9.1 Backend
- `curl http://127.0.0.1:8000/health` 回 `{"status":"ok"}`
- `docker ps` 三個主要服務都 Up（backend/db/ollama）

## 9.2 ALB / Target Group
- Listener 80 -> redirect 443
- Listener 443 -> forward 正確 target group
- Target group 狀態為 Healthy（不是 Unused）
- health check path 為 `/health`

## 9.3 Frontend
- 註冊/登入/登出流程正常
- onboarding 語言設定可寫入 DB
- chatbot 回覆語言符合 target language
- web 與 APK 都能成功呼叫 `/api/v1/...`

## 10. 常見問題（FAQ）
## 10.1 為什麼會 503 Service Temporarily Unavailable？
常見是 ALB 或 target group 問題，不一定是程式壞：
- target group `Unused`：listener 沒有 forward 到該 group
- target `Unhealthy`：health check path/port/security group 錯

## 10.2 為什麼會 405 Method Not Allowed？
代表 endpoint 存在，但你用錯 HTTP 方法（例如應該 GET 你卻 POST）。

## 10.3 為什麼 Flutter build web 會寫檔失敗？
多半是 Windows 路徑編碼/權限問題（OneDrive + Unicode 路徑）。  
使用 `subst L:` 或搬到純 ASCII 路徑可解決。

## 10.4 為什麼 Nginx 提示 cert 檔不存在？
你用的是 ACM（在 ALB），不是 Let’s Encrypt 本機檔。  
因此 Nginx 不應配置 `/etc/letsencrypt/...` 檔案路徑。

## 11. 建議 Git 流程
- 開發在 `master`
- 驗證完成再 merge 到 `main`

命令範例：
```bash
git checkout main
git pull origin main
git merge master
git push origin main
```

---
如需，我可以再補一份「API Schema 文件（request/response JSON 範例）」與「Dev/Prod 操作手冊（Runbook）」，讓新成員可以直接照表操作。
