## 📚 PEMBUATAN DATABASE DI PGADMIN - STEP BY STEP GUIDE

**Status: DETAILED WALKTHROUGH DENGAN SCREENSHOTS**

---

## 🎯 TUJUAN

Kita akan membuat:
1. ✅ Database `bmc_db` (sudah ada)
2. ✅ Table `roles` (3 roles)
3. ✅ Table `users` (dengan 9 payment columns)
4. ✅ Table `payment_transactions` (tracking pembayaran)
5. ✅ Table `notifications` (WhatsApp logs)
6. ✅ Index & Constraints (optimization & validation)

Hasilnya: **Siap untuk backend connect & frontend login!**

---

## 📋 TABLE YANG AKAN DIBUAT

### **Table 1: ROLES**
```
Column: id (PRIMARY KEY)
Column: name (VARCHAR 50, UNIQUE)

Data:
- id=1, name='admin'
- id=2, name='mentor'
- id=3, name='siswa'
```

### **Table 2: USERS** ⭐ (MAIN TABLE)
```
Column: id (PRIMARY KEY)
Column: id_role (FOREIGN KEY → roles)
Column: nama (VARCHAR 100)
Column: email (VARCHAR 100, UNIQUE)
Column: password (VARCHAR 255)
Column: status (pending/active/rejected)
Column: subject (for mentors)
Column: created_at (TIMESTAMP)

PAYMENT COLUMNS (akan ditambah):
Column: va_number (VARCHAR 20)
Column: payment_status (unpaid/pending/paid)
Column: payment_method (bni_va/qris)
Column: total_payment (BIGINT, in Rp)
Column: payment_date (TIMESTAMP)
Column: package_name (VARCHAR 200)
Column: phone_number (VARCHAR 20)
Column: verified_at (TIMESTAMP)
Column: va_deadline (TIMESTAMP)

Default Data:
- id=1, nama='Admin', email='admin@gmail.com', password='admin123', status='active', id_role=1
```

### **Table 3: PAYMENT_TRANSACTIONS**
```
Column: id (PRIMARY KEY)
Column: user_id (FOREIGN KEY → users)
Column: va_number (VARCHAR 20, UNIQUE)
Column: amount (BIGINT, amount in Rp)
Column: payment_method (VARCHAR 50)
Column: payment_status (pending/success/failed)
Column: package_name (VARCHAR 200)
Column: transaction_date (TIMESTAMP)
Column: verified_at (TIMESTAMP)
Column: verified_by (FOREIGN KEY → users, for admin)
Column: notes (TEXT)

Purpose: Track every payment transaction
```

### **Table 4: NOTIFICATIONS**
```
Column: id (PRIMARY KEY)
Column: user_id (FOREIGN KEY → users)
Column: type (VARCHAR 50: payment_success, registration_success, etc)
Column: message (TEXT)
Column: is_sent (BOOLEAN: true/false)
Column: sent_via (VARCHAR 50: whatsapp/email)
Column: phone_number (VARCHAR 20)
Column: created_at (TIMESTAMP)
Column: sent_at (TIMESTAMP)

Purpose: Log all notifications sent
```

---

## 📊 DIAGRAM RELASI (Relationships)

```
┌──────────────────┐
│      ROLES       │
├──────────────────┤
│ id (PK)          │ ──────────┐
│ name             │           │
└──────────────────┘           │
                               │ 1:N
                               │
                   ┌───────────▼────────────────┐
                   │        USERS              │
                   ├──────────────────────────┤
                   │ id (PK)                  │
                   │ id_role (FK → roles)     │ ──────┐
                   │ nama                     │       │
                   │ email (UNIQUE)           │       │
                   │ password                 │       │
                   │ status                   │       │
                   │ subject                  │       │
                   │ created_at               │       │
                   │ + 9 payment columns      │       │
                   └──────────────────────────┘       │
                                                      │ 1:N
                            ┌─────────────────────────┘
                            │
                   ┌────────┴──────────────┐
                   │                       │
        ┌──────────▼─────────────┐  ┌──────▼──────────────────┐
        │ PAYMENT_TRANSACTIONS   │  │   NOTIFICATIONS        │
        ├────────────────────────┤  ├────────────────────────┤
        │ id (PK)                │  │ id (PK)                │
        │ user_id (FK)           │  │ user_id (FK)           │
        │ va_number (UNIQUE)     │  │ type                   │
        │ amount                 │  │ message                │
        │ payment_method         │  │ is_sent                │
        │ payment_status         │  │ sent_via               │
        │ package_name           │  │ phone_number           │
        │ transaction_date       │  │ created_at             │
        │ verified_at            │  │ sent_at                │
        │ verified_by (FK)       │  │                        │
        │ notes                  │  │                        │
        └────────────────────────┘  └────────────────────────┘
```

---

## 🔧 LANGKAH-LANGKAH PEMBUATAN (7 STEPS)

### **STEP 1: Buka PgAdmin**

```
1. Klik PgAdmin icon (biasanya di taskbar atau awal)
2. Browser akan open ke http://localhost/pgadmin4
3. Login dengan credential:
   - Email: postgres
   - Password: (password yang Anda set saat install PostgreSQL)
```

**Screenshot Expectation:**
```
Browser → PgAdmin Dashboard
Sidebar kiri: Servers → localhost → Databases
```

---

### **STEP 2: Lihat Database yang Sudah Ada**

```
1. Di sidebar kiri, klik: Servers
2. Klik: localhost (atau server name Anda)
3. Klik: Databases (expand folder)
4. Harusnya ada folder "bmc_db" sudah
```

**Expected:**
```
┌─ Servers
│  ├─ localhost
│  │  └─ Databases
│  │     ├─ postgres (default)
│  │     ├─ bmc_db    ← DATABASE KITA (sudah ada)
│  │     ├─ template0
│  │     └─ template1
```

---

### **STEP 3: Buka Query Tool**

```
1. Right-click pada "bmc_db" database
2. Click: Query Tool
3. Text editor akan muncul (white area)
```

**Screenshot:**
```
┌──────────────────────────────────────────────┐
│ PgAdmin Query Tool                           │
├──────────────────────────────────────────────┤
│ [▼] Database: bmc_db                         │
├──────────────────────────────────────────────┤
│                                              │
│  (empty editor area untuk paste SQL)         │
│                                              │
├──────────────────────────────────────────────┤
│ [F5 Execute]  [Save]  [Clear]  [History]    │
└──────────────────────────────────────────────┘
```

---

### **STEP 4: Copy & Paste SQL Script**

```
STEP 4A: Copy dari VS Code
─────────────────────────
1. Open file: backend/SQL_SCRIPT_FINAL.sql (in VS Code)
2. Select All: Ctrl+A
3. Copy: Ctrl+C

STEP 4B: Paste ke PgAdmin
──────────────────────────
1. Click di editor area (white space)
2. Paste: Ctrl+V
3. Script akan muncul di editor
```

**Screenshot:**
```
┌──────────────────────────────────────────────┐
│ [▼] Database: bmc_db                         │
├──────────────────────────────────────────────┤
│ -- ====================                      │
│ -- DATABASE EXTENSION                        │
│ -- ====================                      │
│ -- COPY-PASTE seluruh script...              │
│                                              │
│ CREATE TABLE IF NOT EXISTS roles (           │
│     id SERIAL PRIMARY KEY,                   │
│     name VARCHAR(50) UNIQUE NOT NULL         │
│ );                                           │
│                                              │
│ INSERT INTO roles (name) VALUES              │
│ ('admin'),                                   │
│ ... (400+ lines lebih)                       │
│                                              │
├──────────────────────────────────────────────┤
│ [F5 Execute]  [Save]                         │
└──────────────────────────────────────────────┘
```

---

### **STEP 5: Jalankan Script (Execute)**

```
OPTION A: Keyboard shortcut
───────────────────────────
Press: F5

OPTION B: Click Execute button
───────────────────────────────
Click: [Execute] button atau ▶ icon

Wait 10-30 seconds...
```

**What happens:**
```
1. Script dikompilasi
2. Tables dibuat satu-satu
3. Data inserted
4. Indexes created
5. Constraints added
6. Verification queries dijalankan
```

---

### **STEP 6: Lihat Output/Results**

```
Harusnya ada panel "Results" di bawah editor
dengan output seperti ini:

────────────────────────────────────────────
Query returned successfully:  3 rows
CREATE TABLE
────────────────────────────────────────────

Query returned successfully: 3 rows
INSERT 0 3
────────────────────────────────────────────

Query returned successfully: 3 rows
CREATE TABLE
────────────────────────────────────────────

Query returned successfully: 1 row  
INSERT 0 1
────────────────────────────────────────────

BASE SETUP CHECK: roles table
│ 3

 id │ name
────┼────────
  1 │ admin
  2 │ mentor
  3 │ siswa
(3 rows)

BASE SETUP CHECK: users table
│ 1

 id │ nama  │ email            │ id_role │ status │ subject
────┼───────┼──────────────────┼─────────┼────────┼─────────
  1 │ Admin │ admin@gmail.com  │       1 │ active │ (null)
(1 row)

CREATE TABLE
────────────────────────────────────────────

CREATE TABLE
────────────────────────────────────────────

CREATE INDEX
CREATE INDEX
CREATE INDEX
...

PAYMENT SETUP CHECK: payment_transactions
│ 0

PAYMENT SETUP CHECK: notifications
│ 0
```

**✅ JIKA OUTPUT SEPERTI INI = BERHASIL!**

---

### **STEP 7: Verify Database di Sidebar**

```
1. Di sidebar kiri, lihat: bmc_db
2. Klik panah untuk expand struktur
3. Harusnya bisa lihat:
   ├─ Schemas
   │  └─ public
   │     ├─ Tables
   │     │  ├─ roles
   │     │  ├─ users
   │     │  ├─ payment_transactions
   │     │  └─ notifications
   │     └─ Indexes (6 items)
```

**Screenshot:**
```
┌─ Servers
│  ├─ localhost
│  │  └─ Databases (choose)
│  │     └─ bmc_db
│  │        └─ Schemas
│  │           └─ public
│  │              ├─ Tables
│  │              │  ├─ roles ✅
│  │              │  ├─ users ✅
│  │              │  ├─ payment_transactions ✅
│  │              │  └─ notifications ✅
│  │              ├─ Indexes (6)
│  │              └─ Constraints (2)
```

---

## 🧪 VERIFICATION QUERIES (Cek Hasilnya)

Setelah script berhasil, jalankan queries ini satu-satu untuk verify:

### **Query 1: Lihat semua roles**
```sql
SELECT * FROM roles ORDER BY id;
```

**Expected Output:**
```
 id │  name
────┼────────
  1 │ admin
  2 │ mentor
  3 │ siswa
(3 rows)
```

---

### **Query 2: Lihat admin user**
```sql
SELECT id, nama, email, id_role, status FROM users WHERE email = 'admin@gmail.com';
```

**Expected Output:**
```
 id │ nama  │      email       │ id_role │ status
────┼───────┼──────────────────┼─────────┼────────
  1 │ Admin │ admin@gmail.com  │       1 │ active
(1 row)
```

---

### **Query 3: Lihat semua columns di users table**
```sql
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'users'
ORDER BY ordinal_position;
```

**Expected Output:**
```
        column_name        │       data_type
───────────────────────────┼──────────────────
 id                        │ integer
 id_role                   │ integer
 nama                      │ character varying
 email                     │ character varying
 password                  │ character varying
 status                    │ character varying
 subject                   │ character varying
 created_at                │ timestamp
 va_number                 │ character varying
 payment_status            │ character varying
 payment_method            │ character varying
 total_payment             │ bigint
 payment_date              │ timestamp
 package_name              │ character varying
 phone_number              │ character varying
 verified_at               │ timestamp
 va_deadline               │ timestamp
(17 columns)
```

---

### **Query 4: Cek index**
```sql
SELECT indexname FROM pg_indexes WHERE tablename IN ('users', 'payment_transactions', 'notifications')
ORDER BY indexname;
```

**Expected Output:**
```
              indexname
────────────────────────────────────────
 idx_notifications_is_sent
 idx_notifications_user_id
 idx_payment_transactions_status
 idx_payment_transactions_user_id
 idx_users_payment_status
 idx_users_va_number
 pg_toast_... (ignore ini)
(7 rows)
```

---

### **Query 5: Cek constraints**
```sql
SELECT constraint_name, constraint_type 
FROM information_schema.table_constraints 
WHERE table_name = 'users'
ORDER BY constraint_name;
```

**Expected Output:**
```
       constraint_name        │ constraint_type
─────────────────────────────┼──────────────────
 check_user_payment_status   │ CHECK
 pk_users                    │ PRIMARY KEY
 uq_users_email              │ UNIQUE
 fk_users_id_role            │ FOREIGN KEY
(4 rows)
```

✅ Jika semua output sesuai = Database setup **BERHASIL!**

---

## 📊 DATA YANG SUDAH ADA

Setelah script selesai, database Anda punya:

### **ROLES** (3 data)
```
ID │ NAME
───┼────────
 1 │ admin       (dapat mengatur siswa & mentor)
 2 │ mentor      (mengajar)
 3 │ siswa       (belajar & bayar)
```

### **USERS** (1 data - admin)
```
ID │ NAMA  │ EMAIL           │ PASSWORD │ STATUS │ ROLE
───┼───────┼─────────────────┼──────────┼────────┼──────
 1 │ Admin │ admin@gmail.com │ admin123 │ active │ admin
```

### **PAYMENT_TRANSACTIONS** (0 data - akan bertambah saat siswa bayar)
```
(kosong, akan terisi saat ada pembayaran)
```

### **NOTIFICATIONS** (0 data - akan bertambah saat ada WhatsApp)
```
(kosong, akan terisi saat ada notifikasi)
```

---

## 🎯 STRUKTUR TABLE YANG DIHASILKAN

```
TABLE users (17 columns):
┌────┬────────┬──────────┬────────┬──────────┬────────┬────────────┬───────────┬──────────┬─────────────┬────────────┬──────────────┬────────────┬──────────────┬──────────────┬────────────┬────────────┐
│ id │id_role │  nama    │ email  │ password │ status │  subject   │created_at │va_number │payment_status│payment_meth│total_payment │payment_date│package_name │phone_number│verified_at │va_deadline │
├────┼────────┼──────────┼────────┼──────────┼────────┼────────────┼───────────┼──────────┼─────────────┼────────────┼──────────────┼────────────┼──────────────┼──────────────┼────────────┼────────────┤
│ 1  │   1    │  Admin   │admin@..│admin123  │ active │   NULL     │ 2026-04.. │  NULL    │   unpaid    │   NULL     │    NULL      │   NULL     │    NULL      │    NULL     │   NULL     │   NULL     │
└────┴────────┴──────────┴────────┴──────────┴────────┴────────────┴───────────┴──────────┴─────────────┴────────────┴──────────────┴────────────┴──────────────┴──────────────┴────────────┴────────────┘

TABLE payment_transactions (11 columns):
(empty, ready untuk data)

TABLE notifications (9 columns):
(empty, ready untuk data)
```

---

## ⚡ APA YANG TERJADI NEXT

Setelah database setup selesai:

### **Phase 1: Backend Setup** (10 menit)
```
1. Copy payment.go & whatsapp.go ke backend/
2. go mod tidy
3. go build (compile)
4. Run: go run main.go payment.go whatsapp.go config/db.go
5. Backend akan connect ke database ini
```

### **Phase 2: Test Backend** (5 menit)
```
Backend akan:
- Connect ke bmc_db ✅
- Register endpoint ready ✅
- Login endpoint ready ✅
- Payment endpoints ready ✅
- Listen di port 8080 ✅
```

### **Phase 3: Connect Frontend** (30 menit)
```
Flutter app akan:
1. Register siswa → INSERT ke users table
2. Admin approve → UPDATE users.status='active'
3. Choose package → POST /api/generate-va
4. Backend create → INSERT ke payment_transactions
5. Admin verify → UPDATE payment_status='paid'
6. Notification → INSERT ke notifications
7. WhatsApp send → is_sent=true
8. Siswa login → SELECT * FROM users WHERE email=...
```

### **Phase 4: Full Flow** (testing)
```
Alur lengkap:
Register siswa
    ↓
Admin approve
    ↓
Pilih package
    ↓
Generate VA
    ↓
Admin verify pembayaran
    ↓
WhatsApp notifikasi
    ↓
Siswa login ✅ SUCCESS!
```

---

## 🔑 CREDENTIALS YANG BISA DIPAKAI

Setelah database ready, Anda bisa login dengan:

```
EMAIL: admin@gmail.com
PASSWORD: admin123
ROLE: admin

Akses:
- Admin dashboard (lihat pending siswa)
- Approve/reject siswa
- Add mentor
- Verify payment
```

---

## ⚠️ JIKA ADA ERROR

### **Error 1: "Permission denied"**
```
Cause: PgAdmin tidak connect ke PostgreSQL
Solution:
1. Pastikan PostgreSQL service running
2. Restart PostgreSQL service
3. Atau buat user baru di PostrgreSQL
```

### **Error 2: "Database bmc_db does not exist"**
```
Cause: Database belum dibuat
Solution: Harus create database dulu:
  - PgAdmin → Right-click Databases → Create
  - Name: bmc_db
  - Click Save
  - Lalu jalankan script
```

### **Error 3: "constraint already exists"**
```
Cause: Script sudah run sebelumnya
Solution: Normal, script pakai "IF NOT EXISTS"
  Bisa jalankan ulang tanpa masalah
```

### **Error 4: "Duplicate key value"**
```
Cause: Admin email sudah ada
Solution: Normal, ON CONFLICT DO NOTHING handle ini
  Data tidak duplicate, all good!
```

---

## ✅ FINAL CHECKLIST

Sebelum melanjut ke backend:

- [ ] PgAdmin sudah open & connect
- [ ] Run SQL_SCRIPT_FINAL.sql
- [ ] Tidak ada error di output
- [ ] Bisa lihat 4 tables di sidebar (roles, users, payment_transactions, notifications)
- [ ] Query 1-5 verification semuanya return expected output
- [ ] Admin user ada di users table
- [ ] Payment columns ada di users table (17 columns total)

Jika semua ✅ = Database setup **100% SUCCESS!**

---

## 🚀 NEXT COMMAND

Setelah database ready, lanjut ke **Backend Setup**:

```bash
1. CD ke backend folder:
   cd c:\SEMESTER 4\PA II\BMC_PA-II\backend

2. Update dependencies:
   go mod tidy

3. Check compile:
   go build

4. Run server:
   go run main.go payment.go whatsapp.go config/db.go

Expected output:
  🚀 Server berjalan di port :8080
  📦 Payment endpoints aktif
  💬 WhatsApp integration: ✓ Ready
```

---

**Ready?** Mulai dari STEP 1, ikuti setiap langkah! Kalau stuck, refer ke section "VERIFICATION QUERIES" atau "ERROR HANDLING" 👆

Good luck! 🎉
