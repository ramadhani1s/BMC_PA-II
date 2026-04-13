-- ==================== HAPUS TABLES LAMA ====================
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS payment_transactions CASCADE;
DROP TABLE IF EXISTS orang_tua CASCADE;
DROP TABLE IF EXISTS siswa CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

-- ==================== CREATE ROLES TABLE ====================
CREATE TABLE roles (
  id SERIAL PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO roles (name) VALUES 
  ('admin'),
  ('mentor'),
  ('siswa');

-- ==================== CREATE USERS TABLE (Login & Auth) ====================
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  id_role INTEGER NOT NULL REFERENCES roles(id),
  nama VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20),
  status VARCHAR(50) DEFAULT 'pending', -- pending, active, inactive
  
  -- Payment info
  va_number VARCHAR(50),
  payment_status VARCHAR(50) DEFAULT 'unpaid', -- unpaid, pending, paid
  payment_method VARCHAR(50),
  total_payment BIGINT,
  package_name VARCHAR(255),
  va_deadline TIMESTAMP,
  
  -- Verification tracking
  registration_verified BOOLEAN DEFAULT FALSE,
  verified_by_admin INTEGER REFERENCES users(id),
  verified_at TIMESTAMP,
  
  -- Additional fields
  subject VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE SISWA TABLE (Detail Siswa) ====================
CREATE TABLE siswa (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  
  -- Data pribadi siswa
  kelas VARCHAR(50),
  asal_sekolah VARCHAR(255),
  alamat_lengkap TEXT,
  foto_tanda_tangan VARCHAR(500), -- file path/URL
  
  -- Parent consent
  persetujuan_login BOOLEAN DEFAULT FALSE,
  tanda_tangan_orang_tua VARCHAR(500), -- file path/URL
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE ORANG_TUA TABLE (Ayah & Ibu) ====================
CREATE TABLE orang_tua (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  hubungan VARCHAR(50), -- 'ayah' atau 'ibu'
  
  -- Data orang tua
  nama_lengkap VARCHAR(255) NOT NULL,
  pekerjaan VARCHAR(255),
  phone_number VARCHAR(20),
  alamat_lengkap TEXT,
  
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE PAYMENT_TRANSACTIONS TABLE ====================
CREATE TABLE payment_transactions (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  va_number VARCHAR(50),
  amount BIGINT NOT NULL,
  payment_method VARCHAR(50),
  package_name VARCHAR(255),
  payment_status VARCHAR(50) DEFAULT 'pending', -- pending, success, failed
  verified_by INTEGER REFERENCES users(id),
  notes TEXT,
  transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  verified_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE NOTIFICATIONS TABLE ====================
CREATE TABLE notifications (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  message TEXT,
  status VARCHAR(50) DEFAULT 'pending', -- pending, sent, failed
  whatsapp_sent BOOLEAN DEFAULT FALSE,
  whatsapp_sent_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE INDEXES ====================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_id_role ON users(id_role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_siswa_user_id ON siswa(user_id);
CREATE INDEX idx_orang_tua_user_id ON orang_tua(user_id);
CREATE INDEX idx_payment_transactions_user_id ON payment_transactions(user_id);
CREATE INDEX idx_payment_transactions_status ON payment_transactions(payment_status);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);

-- ==================== INSERT INITIAL DATA ====================
-- Admin user ONLY (untuk login & verify pendaftaran siswa)
INSERT INTO users (id_role, nama, email, password, phone_number, status, registration_verified) 
VALUES (1, 'Admin', 'admin@gmail.com', 'admin123', '082200000001', 'active', TRUE);

-- CATATAN: Data siswa baru HARUS diinput melalui REGISTRATION FORM di aplikasi Flutter
-- Jangan di-hardcode di sini! Data yang di-input user via form akan:
-- 1. Dikirim ke backend API /api/register
-- 2. Backend insert ke tabel users, siswa, orang_tua
-- 3. Status siswa = 'pending' (menunggu verifikasi admin)

-- ==================== VERIFY STRUKTUR & DATA ====================
SELECT '====== ROLES (Data Awal) ======' as info;
SELECT * FROM roles;

SELECT '====== USERS (Seharusnya hanya Admin) ======' as info;
SELECT 
  id, 
  id_role,
  nama,
  email, 
  status,
  registration_verified
FROM users;

-- Tabel siswa & orang_tua akan terisi ketika siswa melakukan register melalui aplikasi
SELECT '====== SISWA (Akan terisi dari Registration Form) ======' as info;
SELECT * FROM siswa;

SELECT '====== ORANG_TUA (Akan terisi dari Registration Form) ======' as info;
SELECT * FROM orang_tua;

SELECT '====== PAYMENT TRANSACTIONS (Akan terisi saat siswa bayar) ======' as info;
SELECT * FROM payment_transactions;

SELECT '====== NOTIFICATIONS (Akan terisi saat pembayaran diverifikasi) ======' as info;
SELECT * FROM notifications;
