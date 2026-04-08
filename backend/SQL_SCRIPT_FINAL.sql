-- =====================================================
-- DATABASE EXTENSION - PAYMENT TRACKING IMPLEMENTATION
-- =====================================================
-- COPY-PASTE seluruh script ini ke PgAdmin dan jalankan
-- Pastikan sudah connect ke database: bmc_db
-- =====================================================

-- ========== STEP 1: CREATE TABLE ROLES ==========
-- Table untuk menentukan role user (admin, mentor, siswa)

CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

INSERT INTO roles (name) VALUES 
('admin'), 
('mentor'), 
('siswa')
ON CONFLICT (name) DO NOTHING;

-- ========== STEP 2: CREATE TABLE USERS (BASE) ==========
-- Table user dengan informasi dasar (sebelum payment tracking)

CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    id_role INT NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
    nama VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'rejected')),
    subject VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========== STEP 3: INSERT DEFAULT ADMIN ==========
-- Default admin account untuk testing

INSERT INTO users (id_role, nama, email, password, status)
VALUES (1, 'Admin', 'admin@gmail.com', 'admin123', 'active')
ON CONFLICT (email) DO NOTHING;

-- ========== STEP 4: VERIFY BASE SETUP ==========
-- Jalankan queries ini untuk memastikan table base sudah benar

-- Verify roles
SELECT 'BASE SETUP CHECK: roles table' as check_type, COUNT(*) as total FROM roles;
SELECT * FROM roles ORDER BY id;

-- Verify users & default admin
SELECT 'BASE SETUP CHECK: users table' as check_type, COUNT(*) as total FROM users;
SELECT id, nama, email, id_role, status, subject FROM users ORDER BY id DESC;

-- ========== STEP 5: ADD PAYMENT COLUMNS TO USERS ==========
-- Menambahkan kolom-kolom untuk payment tracking

ALTER TABLE users ADD COLUMN IF NOT EXISTS va_number VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_status VARCHAR(50) DEFAULT 'unpaid';
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_method VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS total_payment BIGINT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_date TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS package_name VARCHAR(200);
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS verified_at TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS va_deadline TIMESTAMP;

-- ========== STEP 6: CREATE TABLE PAYMENT_TRANSACTIONS ==========
-- Table untuk tracking setiap transaksi pembayaran

CREATE TABLE IF NOT EXISTS payment_transactions (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    va_number VARCHAR(20) NOT NULL UNIQUE,
    amount BIGINT NOT NULL,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50) DEFAULT 'pending',
    package_name VARCHAR(200),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified_at TIMESTAMP,
    verified_by INT REFERENCES users(id) ON DELETE SET NULL,
    notes TEXT
);

-- ========== STEP 7: CREATE TABLE NOTIFICATIONS ==========
-- Table untuk tracking notifikasi yang dikirim (WhatsApp, Email)

CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50),
    message TEXT NOT NULL,
    is_sent BOOLEAN DEFAULT FALSE,
    sent_via VARCHAR(50),
    phone_number VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP
);

-- ========== STEP 8: CREATE INDEXES ==========
-- Index untuk optimize query performance

CREATE INDEX IF NOT EXISTS idx_users_payment_status ON users(payment_status);
CREATE INDEX IF NOT EXISTS idx_users_va_number ON users(va_number);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_user_id ON payment_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_payment_transactions_status ON payment_transactions(payment_status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_sent ON notifications(is_sent);

-- ========== STEP 9: ADD CONSTRAINTS FOR PAYMENT ==========
-- Constraint untuk validasi data integrity pada payment columns

ALTER TABLE users 
ADD CONSTRAINT check_user_payment_status CHECK (payment_status IN ('unpaid', 'pending', 'paid'));

ALTER TABLE payment_transactions 
ADD CONSTRAINT check_transaction_payment_status CHECK (payment_status IN ('pending', 'success', 'failed'));

-- ========== STEP 10: VERIFY PAYMENT SETUP ==========
-- Jalankan queries ini untuk verify database setup berhasil

-- Check 1: Lihat struktur table users dengan kolom baru
SELECT 'PAYMENT SETUP CHECK: users columns' as check_type, 
       COUNT(*) as total_users FROM users;
SELECT * FROM users LIMIT 1;

-- Check 2: Verify payment_transactions table exist
SELECT 'PAYMENT SETUP CHECK: payment_transactions' as check_type, 
       COUNT(*) as total_transactions FROM payment_transactions;

-- Check 3: Verify notifications table exist
SELECT 'PAYMENT SETUP CHECK: notifications' as check_type, 
       COUNT(*) as total_notifications FROM notifications;

-- ========== HELPFUL QUERIES FOR FUTURE USE (UNCOMMENT UNTUK JALANKAN) ==========

-- CEK USER DENGAN STATUS PENDING (belum bayar)
-- SELECT id, nama, email, status, payment_status FROM users 
-- WHERE status = 'pending' AND payment_status = 'unpaid'
-- ORDER BY created_at DESC;

-- CEK USER DENGAN PAYMENT PENDING (sudah input VA, pending verifikasi admin)
-- SELECT id, nama, email, va_number, payment_status FROM users
-- WHERE payment_status = 'pending'
-- ORDER BY created_at DESC;

-- CEK USER YANG SUDAH VERIFIED (pembayaran dikonfirmasi, sudah active)
-- SELECT id, nama, email, payment_status, verified_at FROM users
-- WHERE payment_status = 'paid' AND status = 'active'
-- ORDER BY verified_at DESC;

-- CEK SEMUA TRANSAKSI PEMBAYARAN
-- SELECT * FROM payment_transactions ORDER BY transaction_date DESC;

-- CEK NOTIFIKASI YANG BELUM TERKIRIM
-- SELECT * FROM notifications WHERE is_sent = false;

-- CEK NOTIFIKASI PER USER
-- SELECT * FROM notifications WHERE user_id = 5 ORDER BY created_at DESC;

-- ========== CLEANUP JIKA NEEDED ==========
-- Uncomment jika ingin reset (HATI-HATI!)
-- DROP TABLE IF EXISTS notifications CASCADE;
-- DROP TABLE IF EXISTS payment_transactions CASCADE;
-- DELETE FROM users WHERE id > 1;
-- DELETE FROM roles;
