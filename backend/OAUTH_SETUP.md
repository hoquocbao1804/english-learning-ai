# 🔐 Hướng dẫn Setup OAuth2 (Google & Facebook)

## ⚠️ Vấn đề hiện tại
Lỗi "The OAuth client was not found (401: invalid_client)" xảy ra vì:
- Client ID / Secret của Facebook chưa được thiết lập
- Client ID / Secret của Google bị hardcoded (không an toàn)

## 🔧 Cách Fix

### 1. Setup Google OAuth
1. Truy cập: https://console.cloud.google.com
2. Tạo Project mới (hoặc chọn project hiện tại)
3. Bật API "Google+ API"
4. Tạo "OAuth 2.0 Client ID" (Web Application)
5. Thêm Authorized redirect URIs:
   - `http://localhost:8080/login/oauth2/code/google` (dev)
   - `https://yourdomain.com/login/oauth2/code/google` (production)
6. Copy Client ID & Client Secret

### 2. Setup Facebook OAuth
1. Truy cập: https://developers.facebook.com/apps
2. Tạo ứng dụng mới (hoặc chọn app hiện tại)
3. Thêm "Facebook Login" product
4. Trong Settings > Basic, copy App ID & App Secret
5. Trong Facebook Login > Settings, thêm:
   - Valid OAuth Redirect URIs:
     - `http://localhost:8080/login/oauth2/code/facebook` (dev)
     - `https://yourdomain.com/login/oauth2/code/facebook` (production)
6. Trong App Roles, thêm email scope permission

### 3. Setup Gmail SMTP cho Password Reset
1. Đi tới: https://myaccount.google.com/apppasswords
2. Chọn "Mail" và "Windows Computer" (hoặc ứng dụng của bạn)
3. Google sẽ sinh một **App Password** (16 ký tự)
4. Copy App Password này (không phải regular Gmail password)
5. Cấu hình biến môi trường:
   ```
   MAIL_USERNAME=your-gmail-email@gmail.com
   MAIL_PASSWORD=your-app-password-16-chars
   ```

### 4. Cấu hình biến môi trường

#### Cách A: Sử dụng file .env (Dev)
```bash
# Sao chép .env.example thành .env
cp .env.example .env

# Sửa .env với thông tin thực của bạn
GOOGLE_CLIENT_ID=your-actual-google-client-id
GOOGLE_CLIENT_SECRET=your-actual-google-client-secret
FACEBOOK_CLIENT_ID=your-actual-facebook-app-id
FACEBOOK_CLIENT_SECRET=your-actual-facebook-app-secret
MAIL_USERNAME=your-gmail-email@gmail.com
MAIL_PASSWORD=your-app-password-from-step-3
```

#### Cách B: Sử dụng System Environment Variables (Production)
```bash
# Linux/Mac
export GOOGLE_CLIENT_ID="..."
export GOOGLE_CLIENT_SECRET="..."
export FACEBOOK_CLIENT_ID="..."
export FACEBOOK_CLIENT_SECRET="..."
export MAIL_USERNAME="..."
export MAIL_PASSWORD="..."

# Windows
set GOOGLE_CLIENT_ID=...
set GOOGLE_CLIENT_SECRET=...
set FACEBOOK_CLIENT_ID=...
set FACEBOOK_CLIENT_SECRET=...
set MAIL_USERNAME=...
set MAIL_PASSWORD=...
```

#### Cách C: Sử dụng application-{profile}.properties
Tạo file `application-prod.properties`:
```properties
spring.security.oauth2.client.registration.google.client-id=your-actual-id
spring.security.oauth2.client.registration.google.client-secret=your-actual-secret
spring.security.oauth2.client.registration.facebook.client-id=your-actual-id
spring.security.oauth2.client.registration.facebook.client-secret=your-actual-secret
spring.mail.username=your-gmail-email@gmail.com
spring.mail.password=your-app-password
```

Run: `java -jar app.jar --spring.profiles.active=prod`

### 5. Xác minh cấu hình
- Truy cập: `http://localhost:8080/oauth2/authorization/google`
- Bạn sẽ được redirect tới Google login page (nếu đúng)
- Sau khi login thành công, sẽ redirect về app
- Kiểm tra email password reset hoạt động bằng cách test forgot-password

## 📝 Ghi chú bảo mật
- ❌ Không bao giờ commit .env file vào git
- ✅ Thêm `.env` vào `.gitignore`
- ✅ Sử dụng environment variables cho production
- ✅ Rotate OAuth credentials định kỳ
- ✅ MAIL_PASSWORD phải là App Password từ Google, không phải regular Gmail password
