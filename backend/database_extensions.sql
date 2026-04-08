-- ================= UPDATE QUERIES UNTUK DATABASE =================
-- Jalankan queries ini di PostgreSQL untuk menambahkan fields payment tracking
-- COPY-PASTE ke PgAdmin dan jalankan

-- 1. UPDATE TABLE USERS - Tambah fields untuk tracking payment
ALTER TABLE users ADD COLUMN IF NOT EXISTS va_number VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_status VARCHAR(50) DEFAULT 'unpaid'; -- unpaid, pending, paid
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_method VARCHAR(50); -- bni_va, qris
ALTER TABLE users ADD COLUMN IF NOT EXISTS total_payment BIGINT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_date TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS package_name VARCHAR(200);
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS verified_at TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS va_deadline TIMESTAMP;

-- 2. CREATE TABLE UNTUK TRACKING PEMBAYARAN
CREATE TABLE IF NOT EXISTS payment_transactions (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    va_number VARCHAR(20) NOT NULL,
    amount BIGINT NOT NULL,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50) DEFAULT 'pending', -- pending, success, failed
    package_name VARCHAR(200),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified_at TIMESTAMP,
    verified_by INT REFERENCES users(id) ON DELETE SET NULL,
    notes TEXT,
    UNIQUE(va_number)
);

-- 3. CREATE TABLE UNTUK NOTIFIKASI
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50), -- payment_success, registration_success, account_activated, payment_pending
    message TEXT NOT NULL,
    is_sent BOOLEAN DEFAULT FALSE,
    sent_via VARCHAR(50), -- whatsapp, email, both
    phone_number VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP
);

-- 4. CREATE INDEX UNTUK QUERY PERFORMANCE
CREATE INDEX IF NOT EXISTS idx_users_payment_status ON users(payment_status);
CREATE INDEX IF NOT EXISTS idx_users_va_number ON users(va_number);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_user_id ON payment_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_status ON payment_transactions(payment_status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_sent ON notifications(is_sent);

-- 5. TAMBAH CONSTRAINT UNTUK VALIDASI
ALTER TABLE users 
ADD CONSTRAINT check_payment_status CHECK (payment_status IN ('unpaid', 'pending', 'paid'));

ALTER TABLE payment_transactions 
ADD CONSTRAINT check_transaction_status CHECK (payment_status IN ('pending', 'success', 'failed'));

-- ================= HELPFUL QUERIES =================

-- CEK USER DENGAN STATUS PENDING (belum bayar)
-- SELECT id, nama, email, status, payment_status FROM users 
-- WHERE status = 'pending' AND payment_status = 'unpaid'
-- ORDER BY created_at DESC;

-- CEK USER DENGAN PAYMENT PENDING (sudah input VA tapi belum dikonfirmasi)
-- SELECT id, nama, email, va_number, payment_status FROM users
-- WHERE payment_status = 'pending'
-- ORDER BY created_at DESC;

-- CEK USER YANG SUDAH VERIFIED (pembayaran dikonfirmasi)
-- SELECT id, nama, email, payment_status, verified_at FROM users
-- WHERE payment_status = 'paid' AND status = 'active'
-- ORDER BY verified_at DESC;
