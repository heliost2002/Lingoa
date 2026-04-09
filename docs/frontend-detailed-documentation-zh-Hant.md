# Lingora 前端詳細文件（繁體中文）

## 1. 文件目標與範圍
本文件完整說明前端（Flutter）：
- 系統架構
- 畫面流程
- 與後端 API 串接
- 語言切換邏輯（native/target）
- Chatbot 資料流
- Build 與部署流程
- 常見問題排查

主要程式位置：
- `frontend/lib/main.dart`

---

## 2. 技術堆疊
- Flutter（Dart）
- `http` 套件（API 呼叫）
- 本地資源圖片（`assets/images/`）

`pubspec.yaml` 主要依賴：
- `flutter`
- `http`
- `cupertino_icons`

---

## 3. 執行期設定（API_BASE_URL）

前端透過 `dart-define` 注入 API 網址：
```dart
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8001',
);
```

重點：
- 未指定時會走本機 `127.0.0.1:8001`
- 正式環境請指定 `https://lingoalearn.com`

---

## 4. 主流程（App Flow）

1. `LingoraApp` 啟動
2. `AuthGate` 判斷登入狀態
3. 未登入 -> `LoginScreen`
4. 已登入 -> `OnboardingGate`
5. `OnboardingGate` 呼叫 `/auth/me` 判斷是否已完成語言設定
- 未完成 -> `LanguageSetupScreen`
- 已完成 -> `HomeScreen`

---

## 5. 主要畫面與職責

## 5.1 `LoginScreen`
功能：
- Login/Register 表單切換
- 呼叫登入/註冊 API
- 取得 token 後回傳上層流程

API：
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/register`

---

## 5.2 `LanguageSetupScreen`（首次註冊後顯示）
功能：
- 選擇母語（native）
- 選擇目標學習語言（target）
- 寫入後端使用者設定

API：
- `POST /api/v1/auth/language`
- Header 需帶 `Authorization: Bearer <token>`

---

## 5.3 `HomeScreen`
功能：
- 主頁內容與各主題入口
- 讀取 `/auth/me` 資訊同步帳號狀態
- 顯示 General / Account 分頁內容

語言行為：
- `nativeLanguage`：UI 顯示語言
- `targetLanguage`：學習/聊天語言

---

## 5.4 `TopicAllScreen`
功能：
- Show all 後顯示完整子題目清單
- 點擊子題目進入 `ConversationDetailScreen`
- 依標題 hash 從固定 speaker pool 取講者名稱

---

## 5.5 `ConversationDetailScreen`（聊天課程頁）
功能：
- 顯示課程引導內容
- 送出使用者訊息
- 呼叫聊天 API
- 顯示使用者與機器人對話泡泡

API：
- `POST /api/v1/chat`

送出欄位：
- `prompt`
- `history`
- `native_language`
- `target_language`

回傳欄位（前端使用）：
- `translated_prompt`
- `translated_prompt_phonetic`
- `reply`
- `reply_phonetic`

顯示規則：
- user bubble 用 `translated_prompt`
- bot bubble 用 `reply`
- 會先做 HTML tag 清理後再顯示

---

## 5.6 帳號與設定（Home 裡）

### Account 區
- Personal Info 顯示：
  - username
  - email
- Security 功能：
  - logout
  - reset password
  - delete account

### Change Password
API：
- `POST /api/v1/auth/change-password`

參數：
- `current_password`
- `new_password`

成功後：
- 回到 Account 區塊

### Delete Account
API：
- `DELETE /api/v1/auth/delete`

流程：
- 先彈出確認視窗
- 確認後刪除帳號並登出

### General 區
資料來源：
- `You are studying` <- target language
- `Main language` <- native language

---

## 6. 多語系（i18n）機制

前端在 `main.dart` 內建 `AppStrings` 字典：
- `AppStrings._strings`
- 透過 key 查字串：`AppStrings.of(lang, key)`

邏輯分工：
- UI 文案：看 `nativeLanguage`
- 學習與聊天內容：看 `targetLanguage`

---

## 7. 前後端 API 對照表

| 前端功能 | API | Method | 是否需登入 |
|---|---|---|---|
| 註冊 | `/api/v1/auth/register` | POST | 否 |
| 登入 | `/api/v1/auth/login` | POST | 否 |
| 讀取個人資料 | `/api/v1/auth/me` | GET | 是 |
| 儲存語言設定 | `/api/v1/auth/language` | POST | 是 |
| 變更密碼 | `/api/v1/auth/change-password` | POST | 是 |
| 刪除帳號 | `/api/v1/auth/delete` | DELETE | 是 |
| Chatbot | `/api/v1/chat` | POST | 是 |

---

## 8. 狀態管理重點
- token 由上層流程傳遞到需要授權的畫面
- `/auth/me` 用來同步 username/email/native/target
- chat history 會附在每次聊天請求中
- API 錯誤會在 UI 顯示錯誤訊息或 error bubble

---

## 9. Build 與執行

## 9.1 Web 開發模式
```powershell
cd <repo>\frontend
flutter pub get
flutter run -d edge --dart-define=API_BASE_URL=http://127.0.0.1:8001
```

## 9.2 Web Release Build
```powershell
flutter build web --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

若 Windows + OneDrive + Unicode 路徑出錯，改用虛擬磁碟：
```powershell
subst L: "D:\OneDrive - ...\Lingora\frontend"
L:
Set-Location \
flutter build web --release --no-wasm-dry-run --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 9.3 APK Build
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

---

## 10. 前端 Web 產物部署到 EC2

Windows 上傳：
```powershell
scp -i "C:\Users\Admin\Downloads\<key>.pem" -r "L:\build\web\*" ubuntu@<EC2_IP>:/tmp/lingora-web/
```

EC2 安裝：
```bash
sudo mkdir -p /var/www/lingora-web
sudo cp -r /tmp/lingora-web/* /var/www/lingora-web/
sudo chown -R www-data:www-data /var/www/lingora-web
sudo systemctl reload nginx
```

---

## 11. 常見問題排查

### 11.1 `ClientException: Failed to fetch`
檢查：
- `API_BASE_URL` 是否正確
- backend 是否存活
- Nginx/ALB 路由是否正確

### 11.2 `JAVA_HOME is not set`
代表 JDK 17 未正確安裝或環境變數未設好。

### 11.3 Web build 無法寫 shader/font
常見於 Unicode 路徑與 OneDrive 權限衝突。  
改用 `L:`（純 ASCII 路徑）重建。

### 11.4 Chatbot 502 或回覆很慢
檢查 backend + ollama logs，以及 LLM 資源狀態。

---

## 12. 前端擴充準則

新增功能建議流程：
1. 先定義 API contract
2. 再做 UI/狀態切換
3. 補齊錯誤與授權處理
4. 保持 native/target 語言邏輯一致
5. 同時測試 web 與 mobile

---

## 13. 回歸測試清單
- Login/Register 正常
- 首次語言設定正常儲存
- General/Account 顯示語言與個資正確
- Change Password / Delete Account 正常
- Chatbot 回覆語言符合目標語言
- Web 與 APK build 成功

