# Lingora Frontend Documentation

## 1. Tổng quan
Frontend của Lingora dùng Flutter, chạy được:
- Web (Chrome/Edge)
- Android (APK)
- iOS (nếu cấu hình thêm signing)

Code chính hiện nằm trong:
- `frontend/lib/main.dart`

Thư viện chính:
- `http` để gọi backend API
- `cupertino_icons`

## 2. Cấu trúc thư mục
- `frontend/lib/`: mã nguồn Flutter
- `frontend/assets/images/`: toàn bộ ảnh UI
- `frontend/android/`: cấu hình Android build
- `frontend/web/`: web entry + static web config

## 3. Cấu hình API
Frontend đọc API URL từ `dart-define`:
- `kApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8001')`

Nếu không truyền `--dart-define`, app sẽ mặc định gọi local `8001`.

Ví dụ chạy web dùng domain production:
```powershell
flutter run -d edge --dart-define=API_BASE_URL=https://lingoalearn.com
```

Ví dụ build APK production:
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

## 4. Luồng auth và onboarding
Các API chính:
- `GET /api/v1/auth/me`
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/register`
- `POST /api/v1/auth/language`
- `POST /api/v1/auth/change-password`
- `POST /api/v1/auth/delete`

Hành vi:
- User đăng ký mới sẽ đi qua bước chọn ngôn ngữ native/target.
- User đăng nhập sẽ vào app chính trực tiếp.
- Token được gửi khi gọi API cần auth.

## 5. i18n và ngôn ngữ người dùng
App có 2 ngữ cảnh ngôn ngữ:
- `nativeLanguage`: ngôn ngữ giao diện
- `targetLanguage`: ngôn ngữ muốn học

UI text dùng hàm dịch theo `nativeLanguage`.
Chatbot và nội dung bài học dùng `targetLanguage` cho phần học.

## 6. Chatbot flow
Màn chatbot gọi:
- `POST /api/v1/chat`

Payload có gửi:
- `prompt`
- `history`
- `native_language`
- `target_language`

Kết quả backend trả về đã gồm phần dịch/phản hồi theo target language, frontend render vào bubble hội thoại.

## 7. Build và chạy local
## 7.1 Chạy web local
```powershell
cd "<repo>\\frontend"
flutter pub get
flutter run -d edge --dart-define=API_BASE_URL=http://127.0.0.1:8001
```

## 7.2 Build web release
Do project nằm trong OneDrive + path Unicode, nên build qua ổ ảo ASCII:
```powershell
subst L: "D:\OneDrive - 國立臺中科技大學\文件\Language learning\Lingora\frontend"
L:
Set-Location \
flutter clean
flutter pub get
flutter build web --release --no-wasm-dry-run --dart-define=API_BASE_URL=https://lingoalearn.com
```

Output:
- `L:\build\web`

## 7.3 Build APK
Yêu cầu:
- JDK 17
- Android SDK đầy đủ
- `flutter doctor` xanh Android toolchain

Build:
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://lingoalearn.com
```

Output:
- `frontend/build/app/outputs/flutter-apk/app-release.apk`

## 8. Deploy frontend web lên EC2
Upload build web:
```powershell
scp -i "C:\Users\Admin\Downloads\<key>.pem" -r "L:\build\web\*" ubuntu@<EC2_IP>:/tmp/lingora-web/
```

Trên EC2:
```bash
sudo mkdir -p /var/www/lingora-web
sudo cp -r /tmp/lingora-web/* /var/www/lingora-web/
sudo chown -R www-data:www-data /var/www/lingora-web
sudo systemctl reload nginx
```

Lưu ý:
- Với kiến trúc hiện tại, SSL terminate ở ALB (ACM), Nginx trên EC2 chạy HTTP nội bộ.

## 9. Checklist trước khi release
- `flutter analyze` không có lỗi quan trọng
- Đăng nhập/đăng ký hoạt động
- Onboarding ngôn ngữ lưu đúng DB
- Chatbot phản hồi đúng target language
- General/Account/Change Password/Delete Account hoạt động
- Build web và APK thành công
- API base URL đúng môi trường

## 10. Troubleshooting nhanh
- `ClientException Failed to fetch`: kiểm tra `API_BASE_URL`, CORS, backend port/health
- `JAVA_HOME is not set`: cài JDK 17 và set env
- Web build lỗi ghi file shader/font: build qua `L:` path ASCII
- 503 trên domain: kiểm tra ALB listener -> target group -> health check
- 405 Method Not Allowed: gọi sai HTTP method endpoint

## 11. Git workflow đề xuất
- Dev trên `master`
- Chỉ merge vào `main` sau khi test pass

Ví dụ:
```bash
git checkout master
git pull
# code + test
git checkout main
git pull
git merge master
git push origin main
```
