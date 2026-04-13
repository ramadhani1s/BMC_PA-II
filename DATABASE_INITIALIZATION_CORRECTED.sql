-- ==================== HAPUS TABLES LAMA ====================
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS payment_transactions CASCADE;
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

-- ==================== CREATE USERS TABLE ====================
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  id_role INTEGER NOT NULL REFERENCES roles(id),
  nama VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone_number VARCHAR(20),
  status VARCHAR(50) DEFAULT 'active',
  
  -- Payment info (untuk siswa)
  va_number VARCHAR(50),
  payment_status VARCHAR(50) DEFAULT 'unpaid',
  payment_method VARCHAR(50),
  total_payment BIGINT,
  package_name VARCHAR(255),
  va_deadline TIMESTAMP,
  
  -- Additional fields
  subject VARCHAR(255),
  verified_at TIMESTAMP,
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
  payment_status VARCHAR(50) DEFAULT 'pending',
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
  status VARCHAR(50) DEFAULT 'pending',
  whatsapp_sent BOOLEAN DEFAULT FALSE,
  whatsapp_sent_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==================== CREATE INDEXES ====================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_id_role ON users(id_role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_payment_transactions_user_id ON payment_transactions(user_id);
CREATE INDEX idx_payment_transactions_status ON payment_transactions(payment_status);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);

-- ==================== INSERT INITIAL DATA ====================
-- Admin user
INSERT INTO users (id_role, nama, email, password, phone_number, status) 
VALUES (1, 'Admin', 'admin@gmail.com', 'admin123', '082200000001', 'active');

-- Mentor user
INSERT INTO users (id_role, nama, email, password, phone_number, status, subject) 
VALUES (2, 'Mentor Matematika', 'mentor@bmc.com', 'mentor123', '082200000002', 'active', 'Matematika');

-- Siswa user (untuk testing registration flow)
INSERT INTO users (id_role, nama, email, password, phone_number, status) 
VALUES (3, 'Adi Pratama', 'adi@bmc.com', 'adi123', '081234567890', 'active');

-- ==================== VERIFY DATA ====================
-- Tampilkan ROLES
SELECT * FROM roles;

-- Tampilkan USERS (semua kolom penting)
SELECT 
  id, 
  id_role, 
  nama, 
  email, 
  phone_number, 
  status,
  va_number,
  payment_status,
  package_name
FROM users;

-- Tampilkan PAYMENT_TRANSACTIONS
SELECT * FROM payment_transactions;

-- Tampilkan NOTIFICATIONS
SELECT * FROM notifications;

-- Verify count
SELECT COUNT(*) as "Total Users" FROM users;
SELECT COUNT(*) as "Total Roles" FROM roles;
