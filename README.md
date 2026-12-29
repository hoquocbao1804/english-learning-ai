# EnglishAI – Web học tiếng Anh tích hợp AI

## Tính năng
- Đăng ký, đăng nhập bằng JWT; đăng nhập Google/Facebook; đặt lại mật khẩu bằng OTP email
- Phân quyền User/Admin và trang quản trị
- Bài kiểm tra đầu vào, bài học, từ vựng, bài tập, theo dõi tiến độ
- Hỏi đáp trên tài liệu (RAG) với Ollama, OCR bằng Tesseract

## Công nghệ
Java 17, Spring Boot, Spring Security, JPA, Flyway, MySQL, HTML/CSS/JavaScript, Vite

## Yêu cầu
JDK 17, Maven, MySQL 8, Node.js 20.19+ hoặc 22.12+, Ollama, Tesseract (gói `eng`, `vie`)

## Cài đặt
1. Tạo database và import dữ liệu:
   ```bash
   mysql -u root -p -e "CREATE DATABASE web_english_learning_ai CHARACTER SET utf8mb4"
   mysql -u root -p web_english_learning_ai < Mysql/web_english_learning_ai.sql
   ```
2. Sao chép `backend/.env.example` thành `backend/.env` rồi điền giá trị (bắt buộc: `DB_PASSWORD`, `JWT_SECRET`).
3. Tải model: `ollama pull qwen2.5:3b` và `ollama pull nomic-embed-text`
4. Chạy backend (cổng 8080):
   ```bash
   cd backend
   mvn spring-boot:run
   ```
5. Chạy frontend (cổng 5173):
   ```bash
   cd frontend
   npm install
   npm run dev
   ```

## Tạo tài khoản admin
Đăng ký một tài khoản trên web, sau đó chạy:
```sql
UPDATE users SET role_id = (SELECT id FROM roles WHERE name = 'ADMIN') WHERE email = 'email-cua-ban';
```

Cấu hình đăng nhập Google/Facebook: xem `backend/OAUTH_SETUP.md`.
