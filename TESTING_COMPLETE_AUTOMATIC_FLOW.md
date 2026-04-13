<!-- COMPREHENSIVE TESTING CHECKLIST FOR COMPLETE AUTOMATIC PAYMENT FLOW -->

# 🔄 COMPLETE WORKFLOW TESTING CHECKLIST

> **Objective**: Verify that siswa registration → payment → admin verification → WhatsApp notification is **COMPLETELY AUTOMATIC** without manual SQL inserts.

---

## ✅ PHASE 1: SYSTEM PREPARATION (Before Testing)

- [ ] Backend running on `localhost:8080`
- [ ] PostgreSQL database `bmc_db` running
- [ ] Frontend running on device/emulator
- [ ] FONNTE_API_TOKEN set in `.env` (for WhatsApp)
- [ ] Admin user exists: `admin@gmail.com` / `admin123`
- [ ] Database tables created: users, siswa, orang_tua, payment_transactions, notifications

**Terminal Commands**:
```bash
# Terminal 1: Backend
cd backend
go run main.go

# Terminal 2: Frontend (Flutter)
cd frontend/bmc_app
flutter run
```

---

## ✅ PHASE 2: SISWA REGISTRATION (SiswaRegisterNewPage)

### 2.1 - Fill Registration Form

- [ ] Click "Daftar Siswa" button
- [ ] Fill Step 1 - Data Siswa:
  - Nama: `Yohana Nababan`
  - Email: `yohana@test.com`
  - Password: `yohana123`
  - Kelas: `XI MIPA 1`
  - Asal Sekolah: `SMA Negeri 1 Medan`
  - Alamat Lengkap: `Jl. Raflesia No. 123, Medan`
  - No. WhatsApp: `0813780809951`
  - Continue → Step 2

- [ ] Fill Step 2 - Data Ayah:
  - Nama: `Nababan Siregar`
  - Pekerjaan: `Wiraswasta`
  - No. WhatsApp: `081234567890`
  - Alamat: `Jl. Raflesia No. 123`
  - Continue → Step 3

- [ ] Fill Step 3 - Data Ibu:
  - Nama: `Siti Nurhaliza`
  - Pekerjaan: `Guru`
  - No. WhatsApp: `081234567891`
  - Alamat: `Jl. Raflesia No. 123`
  - Continue → Step 4

- [ ] Step 4 - Persetujuan & Konfirmasi:
  - Check "Saya setuju dengan kebijakan..."
  - Check "Saya setuju data di atas sudah benar"
  - Click "Daftar"

### 2.2 - Verify Backend Request

**✅ Check Backend Logs**:
```
Output expected:
[✓] POST /api/register (200 OK)
[✓] INSERT users table (status = 'pending')
[✓] INSERT siswa table (kelas, sekolah, alamat)
[✓] INSERT orang_tua table (2 records: ayah + ibu)
```

### 2.3 - Verify Success Page Appears

- [ ] Page shows "Registrasi Berhasil" ✅
- [ ] Display: Success icon + "Data pendaftaran Anda telah berhasil dikirim"
- [ ] Info box: "Menunggu Verifikasi Pembayaran"
- [ ] Info box: "Notifikasi Via WhatsApp"
- [ ] Button visible: "Lanjut ke Pilih Paket"
- [ ] No errors displayed

### 2.4 - Verify Database After Registration

**Run SQL on PostgreSQL**:
```sql
-- Check siswa exists in users table
SELECT id, nama, email, status, registration_verified FROM users WHERE email = 'yohana@test.com';

-- Check siswa record
SELECT * FROM siswa WHERE nama_lengkap = 'Yohana Nababan';

-- Check orang_tua records (should be 2)
SELECT hubungan, nama_lengkap, pekerjaan, phone_number FROM orang_tua 
WHERE user_id = (SELECT id FROM users WHERE email = 'yohana@test.com');
```

**Expected Results**:
```
✅ users table:
   id: 2 (example)
   nama: Yohana Nababan
   email: yohana@test.com
   status: 'pending' ← MUST BE PENDING (not 'active' yet)
   registration_verified: FALSE

✅ siswa table:
   user_id: 2
   kelas: XI MIPA 1
   asal_sekolah: SMA Negeri 1 Medan
   alamat_lengkap: Jl. Raflesia No. 123, Medan

✅ orang_tua table:
   Record 1: hubungan='ayah', nama_lengkap='Nababan Siregar'
   Record 2: hubungan='ibu', nama_lengkap='Siti Nurhaliza'
```

---

## ✅ PHASE 3: PACKAGE SELECTION (PackageSelectionPage)

### 3.1 - Navigate to Package Selection

- [ ] Click "Lanjut ke Pilih Paket" button on success page
- [ ] Route to `/packages` page
- [ ] Display all 6 paket options visible

### 3.2 - Select Package

- [ ] Click package card: `Kelas 10 SMA - 1 Semester`
- [ ] Card highlighted/selected (border/color change)
- [ ] Display:
  - [x] Paket: Kelas 10 SMA - 1 Semester
  - [x] Jenis: Semesteran
  - [x] Durasi: 3 bulan efektif (Sep - Nov)
  - [x] Total sessions: 36 kali
  - [x] Jadwal: Senin-Jumat 15:00-16:00
  - [x] Harga: **Rp 4.250.000**

- [ ] Button "Lanjut ke Konfirmasi Pembayaran" appears
- [ ] Click button → Navigate to payment confirmation

---

## ✅ PHASE 4: PAYMENT CONFIRMATION (PaymentConfirmationPage)

### 4.1 - Confirm Payment Details

- [ ] Page displays selected package summary:
  - Package: "Kelas 10 SMA - 1 Semester"
  - Amount: "Rp 4.250.000"
  - Features listed

### 4.2 - Select Payment Method

- [ ] Option 1: BNI Virtual Account (selected by default)
- [ ] Option 2: QRIS (toggle available)
- [ ] Keep BNI VA selected
- [ ] Button: "Lanjut ke Metode Pembayaran" visible

### 4.3 - Proceed to VA

- [ ] Click "Lanjut ke Metode Pembayaran"
- [ ] Navigate to `/virtual-account` page

---

## ✅ PHASE 5: VIRTUAL ACCOUNT PAGE (VirtualAccountPage) - AUTO GENERATE VA!

### 5.1 - Auto-Generate VA (AUTOMATIC on initState)

**✅ Check Frontend Logs**:
```
Output expected:
[init] Virtual Account Page starting...
[debug] User ID: 2
[debug] Phone: 0813780809951
[send] POST /api/generate-va with userId, amount, packageName, paymentMethod, phone
[✓] VA generated: 8008XXXXXXXXXX
[✓] Deadline: 2026-04-09 14:30:00
```

**✅ Check Backend Logs**:
```
Output expected:
[✓] POST /api/generate-va (200 OK)
[✓] UPDATE users: va_number, payment_status='pending', deadline
[✓] INSERT payment_transactions record
[✓] VA Number created: 8008XXXXXXXXXX
```

### 5.2 - Verify VA Display

- [ ] Page shows loading briefly then displays:
  - **VA Number**: `8008XXXXXXXX` (8 digits visible)
  - **Countdown Timer**: 24:00:00 (starts countdown)
  - **Payment Instructions** card visible
- [ ] No errors displayed
- [ ] Button: "Saya Sudah Transfer" present

### 5.3 - Verify Database After VA Generation

**Run SQL on PostgreSQL**:
```sql
-- Check users table updated
SELECT id, va_number, payment_status, total_payment, package_name, va_deadline 
FROM users WHERE email = 'yohana@test.com';

-- Check payment_transactions created
SELECT user_id, va_number, amount, payment_method, payment_status, created_at 
FROM payment_transactions 
WHERE user_id = (SELECT id FROM users WHERE email = 'yohana@test.com');
```

**Expected Results**:
```
✅ users table UPDATED:
   va_number: 8008XXXXXXXXXX ← JUST CREATED!
   payment_status: 'pending'
   total_payment: 4250000
   package_name: 'Kelas 10 SMA - 1 Semester'
   va_deadline: 2026-04-09 14:30:00 (NOW + 24 hours)

✅ payment_transactions CREATED:
   user_id: 2
   va_number: 8008XXXXXXXXXX
   amount: 4250000
   payment_method: 'bni_va'
   payment_status: 'pending'
   created_at: 2026-04-09 14:30:00
```

### 5.4 - Confirm Countdown Timer Works

- [ ] Timer displays: 23:59:XX and counting down
- [ ] Timer decreases every second
- [ ] No errors in countdown

---

## ✅ PHASE 6: WAITING PAYMENT PAGE (WaitingPaymentPage)

### 6.1 - Navigate to Waiting Page

- [ ] Click "Saya Sudah Transfer" button
- [ ] Route to `/waiting-payment` page
- [ ] Display: ⏳ Menunggu Konfirmasi Pembayaran

### 6.2 - Verify Waiting Page Content

- [ ] Show loading animation
- [ ] Display message: "Pembayaran Anda sedang diverifikasi oleh Admin"
- [ ] Display timeline with 4 steps
- [ ] Button: "Lihat Notifikasi WhatsApp" present
- [ ] No errors

---

## ✅ PHASE 7: ADMIN DASHBOARD - VERIFY PAYMENT

### 7.1 - Admin Login

- [ ] Open login page
- [ ] Email: `admin@gmail.com`
- [ ] Password: `admin123`
- [ ] Click "Login"
- [ ] Admin dashboard loads

### 7.2 - Check Pending Payments Stat

- [ ] Dashboard shows stat card: "Pembayaran Pending"
- [ ] Number displayed: `1` (for our test payment)
- [ ] Count updated automatically from API

**✅ Check Backend Logs**:
```
Output expected:
[✓] GET /api/admin/dashboard/stats (200 OK)
[✓] pembayaran_pending: 1
```

### 7.3 - Navigate to Payment Verification

- [ ] Click menu: "Verifikasi Pembayaran" (or stat card click)
- [ ] Route to `/admin/verifikasi-pembayaran` page

### 7.4 - Verify Payment List

- [ ] Page displays pending payments list
- [ ] Shows payment card with:
  - Nama Siswa: Yohana Nababan
  - Email: yohana@test.com
  - No. WhatsApp: 0813780809951
  - Paket: Kelas 10 SMA - 1 Semester
  - Amount: Rp 4.250.000
  - VA Number: 8008XXXXXXXXXX
  - Status: PENDING

**✅ Check Backend Logs**:
```
Output expected:
[✓] GET /api/pending-payments (200 OK)
[✓] Returns: [{user_id: 2, nama, email, va_number, amount, ...}]
```

### 7.5 - Click Detail/Verify

- [ ] Click payment card or "Detail" button
- [ ] Show full payment information dialog
- [ ] Buttons visible: "✓ Berhasil" | "✕ Gagal"

---

## ✅ PHASE 8: COMPLETE PAYMENT (Admin Clicks "Berhasil")

### 8.1 - Admin Verifies Payment

- [ ] Click "✓ Berhasil" button
- [ ] Confirmation dialog appears (optional)
- [ ] Admin confirms

### 8.2 - Verify Complete Payment Backend (AUTOMATIC)

**✅ Check Backend Logs** (MOST IMPORTANT):
```
Output expected:
[✓] PUT /api/complete-payment/2 (200 OK)
[✓] UPDATE users: status='active', payment_status='paid', verified_at=NOW
[✓] UPDATE payment_transactions: payment_status='success', verified_at=NOW
[✓] INSERT notifications record
[✓] Transaction COMMITTED successfully
[✓] SendWhatsApp ASYNC function started
[✓] Fonnte: Format nomor → 628137808099951
[✓] Fonnte: POST https://api.fonnte.com/send
[✓] Fonnte Response Status: 200
[✓] Fonnte: WhatsApp sent successfully
```

### 8.3 - Verify Database After Complete Payment

**Run SQL on PostgreSQL**:
```sql
-- Check users table updated (status = active!)
SELECT id, nama, email, status, payment_status, verified_at 
FROM users WHERE email = 'yohana@test.com';

-- Check payment_transactions marked success
SELECT user_id, va_number, payment_status, verified_at, verified_by 
FROM payment_transactions 
WHERE user_id = (SELECT id FROM users WHERE email = 'yohana@test.com');

-- Check notification created
SELECT user_id, message, whatsapp_sent 
FROM notifications 
WHERE user_id = (SELECT id FROM users WHERE email = 'yohana@test.com');
```

**Expected Results**:
```
✅ users table UPDATED (CRITICAL!):
   status: 'active' ← STATUS IS NOW ACTIVE!
   payment_status: 'paid'
   verified_at: 2026-04-09 14:35:00

✅ payment_transactions UPDATED:
   payment_status: 'success' ← PAYMENT SUCCESS!
   verified_at: 2026-04-09 14:35:00
   verified_by: 1 (admin user id)

✅ notifications CREATED:
   message: "Halo Yohana Nababan, pembayaran Anda untuk Kelas 10 SMA - 1 Semester..."
   whatsapp_sent: TRUE
```

### 8.4 - Payment List Refreshes

- [ ] Payment disappears from "Pembayaran Pending" list (or shows PAID status)
- [ ] Admin dashboard stat: "Pembayaran Pending" count decreases to 0
- [ ] No errors displayed

---

## ✅ PHASE 9: SISWA RECEIVES WHATSAPP NOTIFICATION

### 9.1 - Verify WhatsApp Sent

**Option A - Manual Check**:
- [ ] Open WhatsApp on phone with number `0813780809951`
- [ ] Check for notification from system:
  ```
  Halo Yohana Nababan, pembayaran Anda untuk Kelas 10 SMA - 1 Semester 
  sebesar Rp 4.250.000 telah dikonfirmasi! Akun Anda sudah aktif. 
  Silakan login dengan email yohana@test.com. 
  Selamat belajar di Bimbel Bintang Muda Center!
  ```

**Option B - Check Fonnte Dashboard**:
- [ ] Login to [fonnte.com](https://fonnte.com)
- [ ] Check Sent Messages history
- [ ] Verify WhatsApp delivered to `08137808099951`
- [ ] Status: DELIVERED or SENT

### 9.2 - Verify Notification Record (Database)

**Run SQL on PostgreSQL**:
```sql
SELECT * FROM notifications 
WHERE user_id = (SELECT id FROM users WHERE email = 'yohana@test.com')
ORDER BY created_at DESC LIMIT 1;
```

**Expected Results**:
```
✅ notification record:
   type: 'payment_success'
   message: [WhatsApp message text]
   sent_via: 'whatsapp'
   whatsapp_sent: TRUE
   is_sent: TRUE
   created_at: 2026-04-09 14:35:00
```

---

## ✅ PHASE 10: SISWA LOGIN & ACTIVATION

### 10.1 - Siswa Receives WhatsApp

- [ ] Siswa checks WhatsApp ✅
- [ ] Sees payment confirmation message
- [ ] Reads: "Akun Anda sudah aktif"

### 10.2 - Siswa Login

- [ ] Open login page (or navigate from waiting page)
- [ ] Email: `yohana@test.com`
- [ ] Password: `yohana123` (from registration)
- [ ] Click "Login"

### 10.3 - Verify Successful Login

**✅ Check Backend Logs**:
```
Output expected:
[✓] POST /api/login (200 OK)
[✓] User found: yohana@test.com
[✓] Password matched
[✓] Check status = 'active' ✓
[✓] Return: {id, nama, role, phone_number}
```

- [ ] Login successful ✅
- [ ] Redirect to siswa dashboard/home
- [ ] Display: "Selamat datang, Yohana Nababan"
- [ ] No errors

### 10.4 - Verify Session Saved

- [ ] Session shows:
  - User ID: 2
  - Nama: Yohana Nababan
  - Role: siswa
  - Phone: 0813780809951
- [ ] Can access siswa menu items

---

## ✅ FINAL VERIFICATION CHECKLIST

**Complete Flow - No Manual SQL!** ✅

- [ ] **Registration**: Siswa fills form → Data stored in users + siswa + orang_tua (AUTO)
- [ ] **Package Selection**: Clicks package → Stored in memory/session (AUTO)
- [ ] **Payment Confirmation**: Selects BNI VA → Routes to VA page (AUTO)
- [ ] **VA Generation**: VirtualAccountPage calls generateVA on initState (AUTO)
- [ ] **Backend VA Creation**: /api/generate-va creates payment_transactions record (AUTO)
- [ ] **Waiting Payment**: Siswa waits for admin verification (AUTO)
- [ ] **Admin Verification**: Admin clicks "Berhasil" (MANUAL BY ADMIN)
- [ ] **Payment Completion**: Backend updates users status to 'active' + payment_status to 'paid' (AUTO)
- [ ] **WhatsApp Sent**: Backend calls Fonnte API, sends WhatsApp (AUTO)
- [ ] **Siswa Login**: Can login with credentials (AUTO)

**🎉 ZERO MANUAL SQL INSERTS ANYWHERE! ALL AUTOMATIC!**

---

## 📊 SUMMARY TABLE

| Step | Action | Automatic? | Database Change |
|------|--------|-----------|-----------------|
| 1 | Register Siswa | ✅ AUTO | INSERT users + siswa + orang_tua |
| 2 | Package Selection | ✅ AUTO | (session only) |
| 3 | Payment Confirmation | ✅ AUTO | (no change) |
| 4 | GenerateVA | ✅ AUTO | UPDATE users + INSERT payment_transactions |
| 5 | Waiting Payment | ✅ AUTO | (no change) |
| 6 | Admin Verify | ❌ MANUAL | (admin clicks button) |
| 7 | Complete Payment | ✅ AUTO | UPDATE users + UPDATE payment_transactions + INSERT notifications |
| 8 | Send WhatsApp | ✅ AUTO | UPDATE notifications.whatsapp_sent |
| 9 | Sisya Login | ✅ AUTO | (session) |

---

## 🔧 TROUBLESHOOTING

### Issue: VA Number Not Generating
```
❌ Solution: Check backend logs for /api/generate-va errors
- Verify user exists with status = 'active' in users table
- Check if database connection working
- Check if VirtualAccountPage calling initState
```

### Issue: WhatsApp Not Sending
```
❌ Solution: Check backend logs for Fonnte errors
- Verify FONNTE_API_TOKEN set correctly
- Check phone number format (should convert to 62xx)
- Check Fonnte dashboard for failed messages
- Verify phone number has WhatsApp
```

### Issue: Admin Payment Verification Button Not Working
```
❌ Solution:
- Check AdminVerifikasiPembayaranMobilePage loads correctly
- Verify GET /api/pending-payments returns data
- Check if PUT /api/complete-payment/:user_id endpoint exists
- Check backend logs for errors
```

### Issue: Siswa Can't Login After Payment Verified
```
❌ Solution:
- Check users table: status MUST be 'active' (check Phase 8)
- Check password hashing matches registration
- Verify /api/login endpoint working correctly
```

---

## 📝 NOTES

- **ALL steps are AUTOMATIC** - no manual SQL INSERT/UPDATE needed
- Backend handles all database operations via API endpoints  
- Frontend just displays data and calls APIs
- Fonnte API sends WhatsApp asynchronously (non-blocking)
- Database transactions ensure consistency
- Logs are verbose for debugging - check them first if anything fails

---

**Ready to test!** 🚀
