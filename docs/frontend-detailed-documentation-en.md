# Lingora Frontend Detailed Documentation (English)

## 1. Purpose and Scope
This document describes the **frontend application in detail**:
- architecture
- screen flow
- API integration with backend
- language/localization behavior
- chatbot integration
- build and deployment workflow
- troubleshooting and extension guidelines

Project path:
- `frontend/`
- Main implementation: `frontend/lib/main.dart`

---

## 2. Technology Stack
- Framework: **Flutter**
- Language: **Dart**
- HTTP client: `http`
- UI assets: local image files under `assets/images/`

`pubspec.yaml` dependencies:
- `flutter`
- `http`
- `cupertino_icons`

---

## 3. Runtime Configuration

API base URL is configured by `dart-define`:
```dart
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8001',
);
```

Implication:
- If `API_BASE_URL` is not provided, app calls local backend at `127.0.0.1:8001`.
- For production, pass:
  - `https://lingoalearn.com`

---

## 4. High-Level App Flow

1. App starts at `LingoraApp`.
2. `AuthGate` decides whether user is authenticated.
3. User lands on:
- `LoginScreen` if not authenticated
- `OnboardingGate` if authenticated
4. `OnboardingGate` checks profile (`/auth/me`):
- if onboarding required -> `LanguageSetupScreen`
- otherwise -> `HomeScreen`
5. `HomeScreen` hosts core content (conversation topics, academic tabs, profile/general).

---

## 5. Core Screens and Responsibilities

## 5.1 `LoginScreen`
Responsibilities:
- login and register forms
- submit auth payload to backend
- receive access token and return to auth flow

Endpoints:
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/register`

Payloads:
- login: `{ username, password }`
- register: `{ username, email, password }`

---

## 5.2 `LanguageSetupScreen` (first-time onboarding)
Responsibilities:
- capture:
  - native language
  - target language
- submit language setup for authenticated user

Endpoint:
- `POST /api/v1/auth/language`

Headers:
- `Authorization: Bearer <token>`

Body:
- `native_language`
- `target_language`

---

## 5.3 `HomeScreen`
Responsibilities:
- render topic cards and navigation sections
- load user profile (`/auth/me`) and reflect language settings
- manage profile tabs:
  - General
  - Account

Important behavior:
- keeps `nativeLanguage` for UI text translation
- uses `targetLanguage` for learning/chat behavior

---

## 5.4 `TopicAllScreen`
Responsibilities:
- “Show all” topic listing for a category
- opens detail conversation screen for selected topic
- assigns speaker names from a fixed name pool by title hash

---

## 5.5 `ConversationDetailScreen` (chatbot lesson page)
Responsibilities:
- render intro lesson bubble
- collect user input
- call chat API
- render user and assistant bubbles with optional phonetic line

Endpoint:
- `POST /api/v1/chat`

Request body:
- `prompt`
- `history`
- `native_language`
- `target_language`

Headers:
- `Content-Type: application/json`
- `Authorization: Bearer <token>` when available

Response fields used:
- `translated_prompt`
- `translated_prompt_phonetic`
- `reply`
- `reply_phonetic`

Rendering behavior:
- user bubble uses translated prompt returned by backend
- assistant bubble uses `reply`
- HTML-like tags are stripped before display

---

## 5.6 Account and Settings in `HomeScreen`

### Account tab
- displays Personal Info:
  - username
  - email
- Security actions:
  - logout
  - reset password
  - delete account

### Reset password
Endpoint:
- `POST /api/v1/auth/change-password`

Payload:
- `current_password`
- `new_password`

Behavior:
- validates confirm password in frontend before request
- returns to Account section on success

### Delete account
Endpoint:
- `DELETE /api/v1/auth/delete`

Behavior:
- confirmation dialog
- on success -> forced logout

### General tab
Uses profile data:
- You are studying = target language
- Main language = native language

---

## 6. Localization System

Localization is implemented by in-file dictionary:
- `AppStrings._strings`
- key-based lookup: `AppStrings.of(lang, key)`

Currently includes multiple language tables (e.g. English, Traditional Chinese, Japanese, etc.).

Important concept:
- **UI language** follows `nativeLanguage`.
- **Learning/chat language** follows `targetLanguage`.

---

## 7. API Contract Map

| Feature | Endpoint | Method | Auth |
|---|---|---|---|
| Register | `/api/v1/auth/register` | POST | No |
| Login | `/api/v1/auth/login` | POST | No |
| Profile | `/api/v1/auth/me` | GET | Yes |
| Onboarding language | `/api/v1/auth/language` | POST | Yes |
| Change password | `/api/v1/auth/change-password` | POST | Yes |
| Delete account | `/api/v1/auth/delete` | DELETE | Yes |
| Chat | `/api/v1/chat` | POST | Yes |

---

## 8. State and Data Notes

- Token lifecycle is managed at app level and passed into screens.
- Profile data (`/auth/me`) is fetched to refresh:
  - username
  - email
  - native language
  - target language
- Conversation history sent to backend includes prior chat entries.

---

## 9. UI/UX Notes Implemented

- Responsive language selection rows (single language per row).
- Responsive General and Personal Info sections.
- Conversation topic cards with “Show all” navigation.
- Chat input zone with centered chat field and right-side action controls.
- User and bot bubbles with side-based alignment behavior.

---

## 10. Build and Run (Developer Guide)

## 10.1 Run web dev
```powershell
cd <repo>\frontend
flutter pub get
flutter run -d edge --dart-define=API_BASE_URL=http://127.0.0.1:8001
```

## 10.2 Build web release
```powershell
flutter build web --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

If Windows path has Unicode/OneDrive issues, build via virtual drive:
```powershell
subst L: "D:\OneDrive - ...\Lingora\frontend"
L:
Set-Location \
flutter build web --release --no-wasm-dry-run --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 10.3 Build APK
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

---

## 11. Deployment of Frontend Web Artifacts

Upload from Windows to EC2:
```powershell
scp -i "C:\Users\Admin\Downloads\<key>.pem" -r "L:\build\web\*" ubuntu@<EC2_IP>:/tmp/lingora-web/
```

On server:
```bash
sudo mkdir -p /var/www/lingora-web
sudo cp -r /tmp/lingora-web/* /var/www/lingora-web/
sudo chown -R www-data:www-data /var/www/lingora-web
sudo systemctl reload nginx
```

---

## 12. Troubleshooting

### 12.1 `ClientException: Failed to fetch`
Check:
- API_BASE_URL
- backend health endpoint
- CORS and ALB/Nginx routing

### 12.2 `JAVA_HOME is not set`
Install JDK 17 and set environment variables correctly.

### 12.3 Web build cannot write shader/font files
Cause: path encoding/permissions issue.
Fix: use ASCII path (`L:` virtual drive) and rebuild.

### 12.4 Chat returns 502/slow
Check backend logs and Ollama status.

---

## 13. Extension Guidelines

When adding new frontend feature:
1. define API contract first
2. implement UI state transitions
3. add error handling for network and auth
4. preserve `nativeLanguage`/`targetLanguage` semantics
5. test in both web and mobile form factors

---

## 14. Maintenance Checklist
- verify API endpoint constants after backend updates
- validate localization keys when adding new text
- keep assets listed in `pubspec.yaml`
- run regression on:
  - login/register
  - onboarding language
  - profile settings
  - chatbot send/receive
  - build web + apk

