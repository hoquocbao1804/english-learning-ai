-- Harden password reset OTP flow.
-- Existing OTP rows are invalidated because V13 stores SHA-256 hashes instead of plaintext OTP values.
ALTER TABLE password_reset_tokens
    ADD COLUMN attempt_count INT NOT NULL DEFAULT 0 AFTER used;

UPDATE password_reset_tokens SET used = 1;
