## Payment Integration - Backend Guide

![Payment Flow Diagram](payment_flow.txt)

```
┌─────────────────────────────────────────────────────────────────┐
│                    ALUR PEMBAYARAN LENGKAP                      │
└─────────────────────────────────────────────────────────────────┘

1. SISWA REGISTRATION FLOW
   Siswa Register → POST /api/register → status='pending'

2. PACKAGE SELECTION
   Pilih Paket → POST /api/generate-va
   Backend: Generate VA number, simpan di users table & payment_transactions

3. SISWA LIHAT VA NUMBER
   Siswa lihat di Virtual Account page
   GET /api/payment-status/:user_id → Dapat VA number, deadline, amount

4. SISWA TRANSFER KE VA
   Siswa transfer via BNI ATM/Mobile (atau QRIS)
   Payment status: 'pending'

5. ADMIN VERIFIKASI PEMBAYARAN
   Admin login → Lihat daftar pending di GET /api/pending-payments
   Admin lihat bukti transfer (dari siswa atau notification)
   Admin klik "Approve Payment" → PUT /api/complete-payment/:user_id
   Backend:
   - Update users: status='active', payment_status='paid'
   - Update payment_transactions: payment_status='success'
   - Create notification record: type='payment_success'
   - Send WhatsApp notification (async)

6. SISWA TERIMA NOTIFIKASI
   Sistem kirim WhatsApp: "Pembayaran dikonfirmasi, akun aktif"
   Siswa bisa login dengan status='active'

┌─────────────────────────────────────────────────────────────────┐
│                      PAYMENT ENDPOINTS                          │
└─────────────────────────────────────────────────────────────────┘

### 1. POST /api/generate-va
Generate VA number untuk siswa

**Request:**
```json
{
  "user_id": 5,
  "amount": 6000000,
  "package_name": "Kelas 12 SMA Super Intensive 2026",
  "payment_method": "bni_va",
  "phone_number": "62811234567"
}
```

**Response (Success):**
```json
{
  "message": "VA number berhasil dibuat",
  "va_number": "8008234567891234",
  "amount": 6000000,
  "deadline": "2026-04-07 10:30:45",
  "payment_method": "bni_va"
}
```

**Curl:**
```bash
curl -X POST http://localhost:8080/api/generate-va \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 5,
    "amount": 6000000,
    "package_name": "Kelas 12 SMA Super Intensive 2026",
    "payment_method": "bni_va",
    "phone_number": "62811234567"
  }'
```

---

### 2. GET /api/payment-status/:user_id
Check status pembayaran siswa

**Response:**
```json
{
  "user_id": 5,
  "nama": "Budi Santoso",
  "va_number": "8008234567891234",
  "amount": 6000000,
  "payment_status": "pending",
  "payment_method": "bni_va",
  "package_name": "Kelas 12 SMA Super Intensive 2026",
  "deadline": "2026-04-07T10:30:45Z",
  "created_at": "2026-04-06T10:30:45Z"
}
```

**Curl:**
```bash
curl http://localhost:8080/api/payment-status/5
```

---

### 3. GET /api/pending-payments
Admin view daftar pembayaran yang pending

**Response:**
```json
{
  "total": 3,
  "payments": [
    {
      "transaction_id": 1,
      "user_id": 5,
      "nama": "Budi Santoso",
      "email": "budi@email.com",
      "phone_number": "62811234567",
      "va_number": "8008234567891234",
      "amount": 6000000,
      "package_name": "Kelas 12 SMA Super Intensive 2026",
      "payment_status": "pending",
      "created_at": "2026-04-06T10:30:45Z"
    },
    {
      "transaction_id": 2,
      "user_id": 6,
      "nama": "Siti Nurhaliza",
      "email": "siti@email.com",
      "phone_number": "62812345678",
      "va_number": "8008345678901234",
      "amount": 5000000,
      "package_name": "Kelas 11 SMA Standard 2026",
      "payment_status": "pending",
      "created_at": "2026-04-06T11:00:00Z"
    }
  ]
}
```

**Curl:**
```bash
curl http://localhost:8080/api/pending-payments
```

---

### 4. PUT /api/complete-payment/:user_id
Admin verify pembayaran → Siswa jadi active, kirim WhatsApp

**Request:**
```json
{
  "admin_id": 1,
  "notes": "Transfer terverifikasi dari BNI 1234 a/n Budi Santoso"
}
```

**Response:**
```json
{
  "message": "Pembayaran berhasil dikonfirmasi dan notifikasi WhatsApp akan dikirim",
  "user_id": 5,
  "status": "active",
  "payment_status": "paid"
}
```

**What Happens:**
- users table: status='active', payment_status='paid', verified_at=now
- payment_transactions: payment_status='success', verified_by=admin_id
- notifications: type='payment_success', message=..., is_sent=... (pending)
- WhatsApp: Send message to phone_number (async, non-blocking)

**Curl:**
```bash
curl -X PUT http://localhost:8080/api/complete-payment/5 \
  -H "Content-Type: application/json" \
  -d '{
    "admin_id": 1,
    "notes": "Transfer terverifikasi dari BNI 1234"
  }'
```

---

### 5. POST /api/send-notification
Manual resend notifikasi jika ada yang gagal

**Request:**
```json
{
  "user_id": 5
}
```

**Response:**
```json
{
  "message": "Notifikasi berhasil dikirim ke WhatsApp",
  "phone_number": "62811234567"
}
```

**Curl:**
```bash
curl -X POST http://localhost:8080/api/send-notification \
  -H "Content-Type: application/json" \
  -d '{"user_id": 5}'
```

┌─────────────────────────────────────────────────────────────────┐
│                   DATABASE CHANGES NEEDED                       │
└─────────────────────────────────────────────────────────────────┘

Jalankan file database_extensions.sql di PgAdmin:

ALTER TABLE users ADD COLUMN va_number VARCHAR(20);
ALTER TABLE users ADD COLUMN payment_status VARCHAR(50) DEFAULT 'unpaid';
ALTER TABLE users ADD COLUMN payment_method VARCHAR(50);
ALTER TABLE users ADD COLUMN total_payment BIGINT;
ALTER TABLE users ADD COLUMN payment_date TIMESTAMP;
ALTER TABLE users ADD COLUMN package_name VARCHAR(200);
ALTER TABLE users ADD COLUMN phone_number VARCHAR(20);
ALTER TABLE users ADD COLUMN verified_at TIMESTAMP;
ALTER TABLE users ADD COLUMN va_deadline TIMESTAMP;

CREATE TABLE payment_transactions (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  va_number VARCHAR(20) NOT NULL UNIQUE,
  amount BIGINT NOT NULL,
  payment_method VARCHAR(50),
  payment_status VARCHAR(50) DEFAULT 'pending',
  package_name VARCHAR(200),
  transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  verified_at TIMESTAMP,
  verified_by INT REFERENCES users(id),
  notes TEXT
);

CREATE TABLE notifications (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  type VARCHAR(50),
  message TEXT NOT NULL,
  is_sent BOOLEAN DEFAULT FALSE,
  sent_via VARCHAR(50),
  phone_number VARCHAR(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  sent_at TIMESTAMP
);

┌─────────────────────────────────────────────────────────────────┐
│                      TESTING CHECKLIST                          │
└─────────────────────────────────────────────────────────────────┘

✓ Test 1: Generate VA Number
  1. Siswa register dan dapat user_id
  2. Call POST /api/generate-va dengan data siswa
  3. Verify: VA number generated, saved di DB, response OK

✓ Test 2: Check Payment Status
  1. Call GET /api/payment-status/:user_id
  2. Verify: VA number visible, amount correct, deadline 24 jam

✓ Test 3: View Pending Payments (Admin)
  1. Admin call GET /api/pending-payments
  2. Verify: List semua pending payments, sorted by date

✓ Test 4: Complete Payment (Admin Verify)
  1. Admin call PUT /api/complete-payment/:user_id
  2. Verify: 
     - User status jadi 'active'
     - Payment status jadi 'paid'
     - Transaction verified_at updated
     - WhatsApp notification sent (check logs or phone)

✓ Test 5: Resend Notification
  1. Call POST /api/send-notification dengan user_id
  2. Verify: Notification sent ke WhatsApp

✓ Test 6: Full Flow
  1. Register siswa → POST /api/register
  2. Select package → POST /api/generate-va
  3. Check status → GET /api/payment-status/:user_id
  4. Admin verify → PUT /api/complete-payment/:user_id
  5. Check WhatsApp message received on phone

┌─────────────────────────────────────────────────────────────────┐
│                   INTEGRATION NOTES                             │
└─────────────────────────────────────────────────────────────────┘

** Flutter Frontend Changes Needed:

1. Update SiswaRegisterNewPage:
   - After register successful, navigate to /register-success
   - Then user goes to /packages to select package

2. Update PackageSelectionPage:
   - On "Lanjut Pembayaran" button click:
     - Call POST /api/generate-va with package data
     - Get VA number back
     - Navigate to /virtual-account with VA data

3. Update VirtualAccountPage:
   - Display actual VA number from POST /api/generate-va
   - Call GET /api/payment-status/:user_id to check status
   - Show countdown until deadline
   - After "Saya Sudah Transfer", go to /waiting-payment

4. Update WaitingPaymentPage:
   - Periodically call GET /api/payment-status/:user_id
   - When payment_status changes to 'paid', show success
   - Allow user to proceed to /siswa (home page)

5. Update AdminPage:
   - Call GET /api/pending-payments to list pending
   - Add "Verify Payment" button → PUT /api/complete-payment/:user_id
   - Show vi transfer proof / notes field before approval

** Error Handling:

- VA number already exists: Retry with different random number
- Phone number invalid: Add validation on frontend before sending
- WhatsApp send fails: Log to DB, allow manual resend via UI
- Transaction not found: Return 404
- Duplicate approval: Check payment_status == 'pending' before verify

┌─────────────────────────────────────────────────────────────────┐
│               PRODUCTION DEPLOYMENT CHECKLIST                   │
└─────────────────────────────────────────────────────────────────┘

Before deploying to production:

☐ Set TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN in environment
☐ Test WhatsApp messages send to real phone number
☐ Setup database backup strategy
☐ Add payment amount validation (min/max limits)
☐ Add rate limiting to endpoints
☐ Add logging for all payment transactions
☐ Monitor WhatsApp delivery failure rate
☐ Setup email notifications as backup to WhatsApp
☐ Create admin UI for manual payment verification
☐ Document refund process (if needed)
☐ Setup alerts for failed payments / timeouts
☐ Regular database cleanup of old transactions

*/
