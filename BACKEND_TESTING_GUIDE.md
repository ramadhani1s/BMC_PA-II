## 🔗 BACKEND SETUP & TESTING - SETELAH DATABASE READY

**Status: Complete Backend Integration Guide**

---

## 📋 PREREQUISITES

Sebelum lanjut, pastikan:
- ✅ SQL_SCRIPT_FINAL.sql sudah berhasil di PgAdmin
- ✅ Database `bmc_db` sudah punya 4 tables
- ✅ Admin user sudah ada (admin@gmail.com)
- ✅ Go sudah terinstall di system
- ✅ Backend folder ada di: `c:\SEMESTER 4\PA II\BMC_PA-II\backend\`

---

## 🔧 STEP 1: Copy Backend Files

```
File yang harus ada di backend folder:

backend/
├─ main.go              ✅ (sudah ada, updated)
├─ payment.go           ← COPY INI (baru dibuat)
├─ whatsapp.go          ← COPY INI (baru dibuat)
├─ config/
│  └─ db.go             ✅ (sudah ada)
├─ go.mod              ✅ (sudah ada)
├─ go.sum              ✅ (sudah ada)
└─ .env.example        ← COPY INI (buat .env)
```

### **Action: Copy Files**

```
1. Di VS Code, arahkan ke backend folder
2. Pastikan payment.go ada (dari IMPLEMENTATION_READY.md)
3. Pastikan whatsapp.go ada (dari IMPLEMENTATION_READY.md)
4. Buat .env file dari .env.example:
   cp .env.example .env
5. Update .env dengan database credentials Anda
```

**Content .env file:**
```
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_password_here
DB_NAME=bmc_db
GIN_MODE=debug
```

---

## 🔧 STEP 2: Check Go Modules

```bash
cd c:\SEMESTER 4\PA II\BMC_PA-II\backend
```

**Verify go.mod:**
```bash
cat go.mod
```

Expected content:
```
module bmc_backend

go 1.21

require (
    github.com/gin-gonic/gin v1.9.1
    github.com/lib/pq v1.10.9
    github.com/joho/godotenv v1.5.1  (jika pakai .env)
)
```

**If missing Twilio SDK, add:**
```bash
go get github.com/twilio/twilio-go
```

---

## 🔧 STEP 3: Download Dependencies

```bash
go mod tidy
```

**What happens:**
- Download semua packages yang diperlukan
- Update go.sum file
- Takes 1-2 minutes

**Expected output:**
```
go: downloading github.com/gin-gonic/gin v1.9.1
go: downloading github.com/lib/pq v1.10.9
...
(kemudian selesai tanpa error)
```

---

## 🔧 STEP 4: Compile/Build Check

```bash
go build
```

**What happens:**
- Compile semua .go files
- Check untuk syntax errors
- Create executable file (optional)

**Expected output:**
```
(no output = success, atau compile selesai tanpa error)
```

**If error:**
- Baca error message
- Common error: missing import, typo di code
- Fix dan try again

---

## 🚀 STEP 5: Run Backend Server

```bash
go run main.go payment.go whatsapp.go config/db.go
```

**What happens:**
1. Load .env variables
2. Connect ke PostgreSQL (bmc_db)
3. Initialize Gin router
4. Register all routes
5. Listen on port 8080

**Expected output:**
```
[GIN-debug] Created by Gin for debugging purposes.  Use [RELEASE GIN_MODE=release] for deploying the application.

[GIN-debug] Field adjustments based on reflect.DeepEqual analysis mismatch



 [✓] Database connected successfully
 [✓] Database tables verified

🚀 Server berjalan di port :8080
📦 Payment endpoints aktif
💬 WhatsApp integration: ⚠ Test mode (no WhatsApp sending)

[GIN-debug] Loaded HTML Templates (0): 

[GIN-debug] Listening and serving HTTP on :8080
```

**✅ JIKA OUTPUT SEPERTI INI = BACKEND RUNNING!**

---

## 🧪 STEP 6: Test Backend Endpoints (OPEN NEW TERMINAL)

Biarkan server running di terminal 1, buka **terminal 2 yang baru**:

```bash
# Di terminal 2 (JANGAN tutup terminal 1)
cd c:\SEMESTER 4\PA II\BMC_PA-II\backend
```

### **TEST 1: Check Server Status**

```bash
curl http://localhost:8080/api/
```

**Expected:**
```
Command 'curl' not found
(atau tidak ada endpoint)
```

Itu OK, berarti server alive. Kita tidak membuat base endpoint `/api/`.

---

### **TEST 2: Register Siswa Baru**

```bash
curl -X POST http://localhost:8080/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "nama":"Budi Santoso",
    "email":"budi@email.com",
    "password":"budi123"
  }'
```

**Expected Response:**
```json
{
  "message": "Register berhasil, tunggu verifikasi admin"
}
```

**What happens di database:**
```sql
INSERT INTO users (id_role, nama, email, password, status)
VALUES (3, 'Budi Santoso', 'budi@email.com', 'budi123', 'pending')
```

✅ User baru ada di table users dengan status='pending'

---

### **TEST 3: Check Siswa di Database**

```bash
# Di PgAdmin Query Tool, buka script baru
SELECT id, nama, email, status FROM users ORDER BY id DESC;
```

**Expected:**
```
 id │       nama       │       email       │ status
────┼──────────────────┼───────────────────┼─────────
  2 │ Budi Santoso     │ budi@email.com    │ pending
  1 │ Admin            │ admin@gmail.com   │ active
(2 rows)
```

✅ User baru ada!

---

### **TEST 4: Login as Admin**

```bash
curl -X POST http://localhost:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "email":"admin@gmail.com",
    "password":"admin123"
  }'
```

**Expected Response:**
```json
{
  "message": "Login berhasil",
  "nama": "Admin",
  "role": "admin"
}
```

✅ Admin bisa login!

---

### **TEST 5: Admin View Pending Users**

```bash
curl http://localhost:8080/api/users/pending
```

**Expected Response:**
```json
[
  {
    "id": 2,
    "nama": "Budi Santoso",
    "email": "budi@email.com"
  }
]
```

✅ Admin bisa lihat pending siswa!

---

### **TEST 6: Admin Approve Siswa**

```bash
curl -X PUT http://localhost:8080/api/users/approve/2 \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "message": "User berhasil di-approve"
}
```

**Check di database:**
```sql
SELECT id, nama, email, status FROM users WHERE id = 2;
```

**Expected:**
```
 id │       nama       │       email       │ status
────┼──────────────────┼───────────────────┼────────
  2 │ Budi Santoso     │ budi@email.com    │ active
(1 row)
```

✅ Status berubah jadi active!

---

### **TEST 7: Siswa Login Setelah Diapprove**

```bash
curl -X POST http://localhost:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "email":"budi@email.com",
    "password":"budi123"
  }'
```

**Expected Response:**
```json
{
  "message": "Login berhasil",
  "nama": "Budi Santoso",
  "role": "siswa"
}
```

✅ Siswa bisa login setelah diapprove!

---

### **TEST 8: Generate VA Number (Payment)**

```bash
curl -X POST http://localhost:8080/api/generate-va \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 2,
    "amount": 6000000,
    "package_name": "Kelas 12 SMA Super Intensive",
    "payment_method": "bni_va",
    "phone_number": "62811234567"
  }'
```

**Expected Response:**
```json
{
  "message": "VA number berhasil dibuat",
  "va_number": "8008234567891234",
  "amount": 6000000,
  "deadline": "2026-04-07 10:30:45",
  "payment_method": "bni_va"
}
```

**Check di database:**
```sql
SELECT id, nama, va_number, payment_status, total_payment FROM users WHERE id = 2;
```

**Expected:**
```
 id │       nama       │     va_number     │ payment_status │ total_payment
────┼──────────────────┼───────────────────┼────────────────┼───────────────
  2 │ Budi Santoso     │ 8008234567891234  │ pending        │      6000000
(1 row)
```

✅ VA number generated!

---

### **TEST 9: Check Payment Status**

```bash
curl http://localhost:8080/api/payment-status/2
```

**Expected Response:**
```json
{
  "user_id": 2,
  "nama": "Budi Santoso",
  "va_number": "8008234567891234",
  "amount": 6000000,
  "payment_status": "pending",
  "payment_method": "bni_va",
  "package_name": "Kelas 12 SMA Super Intensive",
  "deadline": "2026-04-07T10:30:45Z",
  "created_at": "2026-04-06T10:30:45Z"
}
```

✅ Siswa bisa cek status pembayaran!

---

### **TEST 10: Admin View Pending Payments**

```bash
curl http://localhost:8080/api/pending-payments
```

**Expected Response:**
```json
{
  "total": 1,
  "payments": [
    {
      "transaction_id": 1,
      "user_id": 2,
      "nama": "Budi Santoso",
      "email": "budi@email.com",
      "phone_number": "62811234567",
      "va_number": "8008234567891234",
      "amount": 6000000,
      "package_name": "Kelas 12 SMA Super Intensive",
      "payment_status": "pending",
      "created_at": "2026-04-06T10:30:45Z"
    }
  ]
}
```

✅ Admin lihat pending payments!

---

### **TEST 11: Admin Verify Payment**

```bash
curl -X PUT http://localhost:8080/api/complete-payment/2 \
  -H "Content-Type: application/json" \
  -d '{
    "admin_id": 1,
    "notes": "Transfer terverifikasi dari BNI ATM"
  }'
```

**Expected Response:**
```json
{
  "message": "Pembayaran berhasil dikonfirmasi dan notifikasi WhatsApp akan dikirim",
  "user_id": 2,
  "status": "active",
  "payment_status": "paid"
}
```

**Check di database:**
```sql
SELECT id, nama, status, payment_status, verified_at FROM users WHERE id = 2;
```

**Expected:**
```
 id │       nama       │ status │ payment_status │    verified_at
────┼──────────────────┼────────┼────────────────┼─────────────────────
  2 │ Budi Santoso     │ active │ paid           │ 2026-04-06 10:30:45
(1 row)
```

✅ Payment verified, siswa jadi active!

---

## 📊 EXPECTED DATABASE STATE AFTER TESTS

```
TABLE: roles
┌────┬────────┐
│ id │ name   │
├────┼────────┤
│  1 │ admin  │
│  2 │ mentor │
│  3 │ siswa  │
└────┴────────┘

TABLE: users
┌────┬────────┬──────────────────┬──────────────────────┬──────────┬────────┬────────────────────────┐
│ id │id_role │      nama        │       email          │ password │ status │   payment_columns...   │
├────┼────────┼──────────────────┼──────────────────────┼──────────┼────────┼────────────────────────┤
│  1 │   1    │ Admin            │ admin@gmail.com      │ admin123 │ active │ (all NULL)             │
│  2 │   3    │ Budi Santoso     │ budi@email.com       │ budi123  │ active │ va_num=8008.., paid    │
└────┴────────┴──────────────────┴──────────────────────┴──────────┴────────┴────────────────────────┘

TABLE: payment_transactions
┌────┬─────────┬──────────────────┬──────────┬────────────────┬──────────┐
│ id │user_id  │    va_number     │  amount  │payment_status  │ notes    │
├────┼─────────┼──────────────────┼──────────┼────────────────┼──────────┤
│  1 │    2    │8008234567891234  │ 6000000  │     success    │ verified │
└────┴─────────┴──────────────────┴──────────┴────────────────┴──────────┘

TABLE: notifications
┌────┬─────────┬─────────────────┬─────────┬──────────┐
│ id │user_id  │      type       │is_sent  │ sent_via │
├────┼─────────┼─────────────────┼─────────┼──────────┤
│  1 │    2    │payment_success  │  true   │whatsapp  │
└────┴─────────┴─────────────────┴─────────┴──────────┘
```

---

## ✅ BACKEND TESTING CHECKLIST

- [ ] Server running di port 8080
- [ ] Register siswa berhasil → users table ada 2 rows
- [ ] Admin login berhasil
- [ ] Lihat pending siswa berhasil
- [ ] Admin approve siswa → status='active'
- [ ] Siswa login berhasil
- [ ] Generate VA berhasil → payment_transactions ada 1 row
- [ ] Check payment status berhasil
- [ ] Admin lihat pending payments
- [ ] Admin verify payment → users.payment_status='paid'
- [ ] Database state seperti expected

Jika semua ✅ = **Backend 100% Working!**

---

## 🚀 NEXT: CONNECT FLUTTER FRONTEND

Setelah backend verified working, next step:

1. **Update Flutter Services**
   - Add API calls ke payment endpoints
   - Connect ke backend di localhost:8080

2. **Update Flutter Pages**
   - siswa_register_new_page.dart → call POST /api/register
   - package_selection_page.dart → call POST /api/generate-va
   - virtual_account_page.dart → call GET /api/payment-status
   - waiting_payment_page.dart → polling status
   - admin_page.dart → call GET /api/pending-payments & PUT /api/complete-payment

3. **Full End-to-End Test**
   - Register di Flutter
   - Login as admin
   - Approve di Flutter
   - Select package
   - Generate VA
   - Admin verify
   - See WhatsApp message (jika configured)
   - Siswa login

---

## 📞 TROUBLESHOOTING

### **Error: "Connection refused"**
```
Cause: PostgreSQL/backend not running
Solution:
1. Check PostgreSQL service running
2. Check database exists (bmc_db)
3. Check .env credentials correct
4. Check port 8080 not used by other app
```

### **Error: "database/sql: unknown driver"**
```
Cause: Missing PostgreSQL driver
Solution:
  go get github.com/lib/pq
  go mod tidy
```

### **Error: "no rows in result set"**
```
Cause: User tidak ada di database
Solution:
  - Check user email correct
  - Verify di PgAdmin: SELECT * FROM users;
```

### **Error: "constraint violation"**
```
Cause: Duplicate email atau invalid data
Solution:
  - Check email unique
  - Check payment_status valid (unpaid/pending/paid)
  - Check status valid (pending/active/rejected)
```

---

## 💡 TIPS

1. **Keep both terminals open:**
   - Terminal 1: Server running
   - Terminal 2: Test commands

2. **Monitor logs:**
   - Server logs in Terminal 1
   - Useful untuk debug

3. **Use PgAdmin for verification:**
   - After each test, check database
   - Verify data inserted/updated correctly

4. **Test in order:**
   - Don't skip tests
   - Each test builds on previous one

5. **Keep API responses for reference:**
   - Useful untuk Flutter integration

---

**Status: ✅ Backend Ready for Frontend Integration!**

Next: Update Flutter pages dengan API calls. Refer ke PAYMENT_INTEGRATION_GUIDE.md untuk details! 📚
