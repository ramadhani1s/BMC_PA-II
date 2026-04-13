-- ==================== COMPLETE AUTOMATIC PAYMENT FLOW ====================
-- Document: Siswa Register → Pilih Paket → Bayar → Admin Verify → WhatsApp

/*
FLOW OTOMATIS LENGKAP:

1. SISWA REGISTER (SiswaRegisterNewPage)
   ├─ Input 12 fields:
   │  ├─ Data Siswa: nama, kelas, sekolah, alamat, no WA, foto
   │  ├─ Data Ayah: nama, pekerjaan, no WA, alamat
   │  └─ Data Ibu: nama, pekerjaan, no WA, alamat
   │  └─ Auth: email, password, persetujuan orang tua
   ├─ Klik "Daftar"
   ├─ Backend POST /api/register:
   │  ├─ INSERT users (status='pending', registration_verified=FALSE)
   │  ├─ INSERT siswa (kelas, sekolah, alamat, etc)
   │  ├─ INSERT orang_tua (2x: ayah + ibu)
   │  └─ Return: success + user_id
   ├─ Frontend:
   │  ├─ Save userId + phoneNumber to SessionService
   │  ├─ Navigate → /register-success (dengan email)
   │  └─ Show success page

2. REGISTER SUCCESS PAGE (RegisSuccessPage)
   ├─ Display:
   │  ├─ ✅ Registrasi Berhasil
   │  ├─ Info: "Menunggu Verifikasi Pembayaran" (1×24 jam)
   │  ├─ Info: "Notifikasi Via WhatsApp"
   │  └─ "Langkah Selanjutnya" checklist
   ├─ Button: "Lanjut ke Pilih Paket"
   └─ Navigate → /packages

3. PACKAGE SELECTION PAGE (PackageSelectionPage)
   ├─ Display packages (6 options):
   │  ├─ Kelas 10 SMA - 1 Semester: Rp 4.250.000
   │  ├─ Kelas 10 SMA - 3 Semester: Rp 12.750.000
   │  ├─ Kelas 11 SMA - 1 Semester: Rp 5.000.000
   │  ├─ Kelas 11 SMA - 3 Semester: Rp 15.000.000
   │  ├─ Kelas 12 SMA - 1 Semester: Rp 5.500.000
   │  └─ Kelas 12 SMA + Super Intensive: Rp 6.000.000
   ├─ Select paket (tap card, highlight with border)
   ├─ Button: "Lanjut ke Konfirmasi Pembayaran"
   └─ Navigate → /payment-confirmation (dengan selected package data)

4. PAYMENT CONFIRMATION PAGE (PaymentConfirmationPage)
   ├─ Display package detail:
   │  ├─ Package name, date range, sessions
   │  ├─ Price (normal + promo jika ada)
   │  ├─ Features list
   │  └─ Total harga
   ├─ Choose payment method:
   │  └─ 2 options: BNI Virtual Account / QRIS
   ├─ Button: "Lanjut ke Metode Pembayaran"
   └─ Navigate → /virtual-account (dengan package + totalPrice + paymentMethod)

5. VIRTUAL ACCOUNT PAGE (VirtualAccountPage) - OTOMATIS!
   ├─ INITSTATE (AUTOMATICALLY):
   │  ├─ Get userId + phoneNumber from SessionService
   │  ├─ POST /api/generate-va dengan:
   │  │  ├─ userId
   │  │  ├─ amount (dari package)
   │  │  ├─ packageName
   │  │  ├─ paymentMethod (bni_va / qris)
   │  │  └─ phoneNumber
   │  ├─ Backend /api/generate-va:
   │  │  ├─ Generate VA number: 8008XXXXXXXXXXXX
   │  │  ├─ Set deadline: NOW + 24 jam
   │  │  ├─ UPDATE users table:
   │  │  │  ├─ va_number = generated VA
   │  │  │  ├─ payment_status = 'pending'
   │  │  │  ├─ total_payment = amount
   │  │  │  ├─ package_name = package
   │  │  │  ├─ payment_method = method
   │  │  │  └─ va_deadline = deadline
   │  │  ├─ INSERT payment_transactions:
   │  │  │  ├─ user_id
   │  │  │  ├─ va_number
   │  │  │  ├─ amount
   │  │  │  ├─ payment_method
   │  │  │  ├─ package_name
   │  │  │  └─ payment_status = 'pending'
   │  │  └─ Return: {va_number, deadline, amount}
   │  ├─ Frontend:
   │  │  ├─ Receive VA number dari API response
   │  │  ├─ Display VA number: 8008XXXXXXXXXXXX
   │  │  ├─ Start countdown timer (24 hours)
   │  │  └─ Show payment instructions (BNI Mobile Banking, ATM, etc)
   │  └─ UI Display:
   │     ├─ VA Number (copyable)
   │     ├─ Countdown timer
   │     ├─ Payment instructions for BNI/QRIS
   │     └─ Button: "Saya Sudah Transfer"
   ├─ User payment (external, manual di BNI/QRIS)
   └─ Button: "Saya Sudah Transfer"
       └─ Navigate → /waiting-payment

6. WAITING PAYMENT PAGE (WaitingPaymentPage)
   ├─ Display:
   │  ├─ ⏳ Loading animation + "Menunggu Konfirmasi Pembayaran"
   │  ├─ Info: "Pembayaran Anda sedang diverifikasi oleh Admin"
   │  ├─ Info: "Anda akan menerima notifikasi WhatsApp segera setelah disetujui"
   │  ├─ Info cards dengan timeline:
   │  │  ├─ Step 1: Tunggu konfirmasi pembayaran dari admin
   │  │  ├─ Step 2: Cek WhatsApp untuk notifikasi aktivasi akun
   │  │  ├─ Step 3: Login dengan email & password yang telah dibuat
   │  │  └─ Step 4: Mulai belajar di Bimbel Bintang Muda!
   │  └─ Button: "Lihat Notifikasi WhatsApp" (atau bisa auto refresh)
   └─ Waiting for admin verification...

7. ADMIN DASHBOARD - VERIFY PEMBAYARAN (AdminVerifikasiPembayaranMobilePage)
   ├─ Admin login (admin@gmail.com / admin123)
   ├─ Go to "Verifikasi Pembayaran" menu
   ├─ Load GET /api/pending-payments:
   │  ├─ Returns list dengan:
   │  │  ├─ Nama siswa
   │  │  ├─ Email
   │  │  ├─ Phone number
   │  │  ├─ Package name
   │  │  ├─ Amount
   │  │  ├─ VA number
   │  │  └─ Payment status (pending)
   │  └─ Display as cards/list
   ├─ Admin click "Berhasil" button
   ├─ Backend PUT /api/complete-payment/:user_id:
   │  ├─ UPDATE users:
   │  │  ├─ payment_status = 'paid'
   │  │  ├─ status = 'active' (IMPORTANT!)
   │  │  └─ verified_at = NOW
   │  ├─ UPDATE payment_transactions:
   │  │  ├─ payment_status = 'success'
   │  │  └─ verified_at = NOW
   │  ├─ INSERT notifications:
   │  │  ├─ user_id
   │  │  ├─ message = WhatsApp template
   │  │  └─ status = 'pending'
   │  ├─ SEND WhatsApp via Fonnte:
   │  │  ├─ GET user phone number
   │  │  ├─ Format message with nama, package, amount, email
   │  │  ├─ POST to Fonnte API
   │  │  └─ Update notifications: whatsapp_sent = true
   │  └─ Return: success message
   └─ Update notifications: status = 'sent'

8. SISWA RECEIVE WHATSAPP NOTIFICATION ✅
   ├─ WhatsApp message received:
   │  └─ "Halo [Nama], pembayaran Anda untuk [Package] 
   │      sebesar Rp [Amount] telah dikonfirmasi! 
   │      Akun Anda sudah aktif. 
   │      Silakan login dengan email [Email]. 
   │      Selamat belajar di Bimbel Bintang Muda Center!"
   └─ Siswa siap login!

9. SISWA LOGIN (LoginPage)
   ├─ Input: email + password (dari register)
   ├─ Backend POST /api/login:
   │  ├─ Query users WHERE email = input_email
   │  ├─ Check password match
   │  ├─ Check status (harus 'active')
   │  └─ Return: {id, nama, role, status, phone_number}
   ├─ Frontend:
   │  ├─ Save session: userId, nama, role, phoneNumber
   │  ├─ Check role → route ke siswa dashboard
   │  └─ Navigate → /siswa atau /home
   └─ ✅ LOGIN SUCCESSFUL!

==================== DATABASE STATE AFTER COMPLETE FLOW ====================

USERS TABLE:
- id: 2 (example)
- nama: Yohana Nababan
- email: yohana123@gmail.com
- password: hashed_password
- phone_number: 0813780809951
- id_role: 3 (siswa)
- status: 'active' ← IMPORTANT!
- registration_verified: TRUE ← IMPORTANT!
- va_number: 8008267692142738
- payment_status: 'paid' ← IMPORTANT!
- payment_method: 'bni_va'
- total_payment: 4250000
- package_name: 'Kelas 10 SMA - 1 Semester'
- va_deadline: 2026-04-10 10:00:00
- verified_at: 2026-04-09 14:30:00

SISWA TABLE:
- id: 1
- user_id: 2
- kelas: XI MIPA 1
- asal_sekolah: SMA Negeri 1 Medan
- alamat_lengkap: Jl. Raflesia No. 123
- persetujuan_login: TRUE

ORANG_TUA TABLE (2 RECORDS):
1. id: 1, user_id: 2, hubungan: 'ayah', nama_lengkap: Nababan Siregar, 
   pekerjaan: Wiraswasta, phone_number: 081234567890, alamat_lengkap: ...
2. id: 2, user_id: 2, hubungan: 'ibu', nama_lengkap: Siti Nurhaliza, 
   pekerjaan: Guru, phone_number: 081234567891, alamat_lengkap: ...

PAYMENT_TRANSACTIONS TABLE:
- id: 1
- user_id: 2
- va_number: 8008267692142738
- amount: 4250000
- payment_method: 'bni_va'
- package_name: 'Kelas 10 SMA - 1 Semester'
- payment_status: 'success' ← IMPORTANT!
- verified_by: 1 (admin user id)
- verified_at: 2026-04-09 14:30:00

NOTIFICATIONS TABLE:
- id: 1
- user_id: 2
- message: "Halo Yohana Nababan, pembayaran Anda untuk Kelas 10 SMA - 1 Semester..."
- status: 'sent'
- whatsapp_sent: TRUE
- whatsapp_sent_at: 2026-04-09 14:30:15

==================== TESTING SQL QUERIES ====================
*/

-- 1. CEK PAYMENT TERINSERT OTOMATIS
SELECT * FROM payment_transactions WHERE user_id = 2;

-- 2. CEK USERS TABLE UPDATE
SELECT id, nama, email, status, payment_status, va_number, verified_at FROM users WHERE id = 2;

-- 3. CEK SISWA DATA
SELECT * FROM siswa WHERE user_id = 2;

-- 4. CEK ORANG TUA
SELECT * FROM orang_tua WHERE user_id = 2 ORDER BY hubungan;

-- 5. CEK NOTIFICATIONS
SELECT * FROM notifications WHERE user_id = 2;

-- 6. FULL FLOW STATUS
SELECT 
  u.id,
  u.nama,
  u.email,
  u.status,
  u.payment_status,
  pt.payment_status as transaction_status,
  n.whatsapp_sent,
  u.verified_at
FROM users u
LEFT JOIN payment_transactions pt ON u.id = pt.user_id
LEFT JOIN notifications n ON u.id = n.user_id
WHERE u.id = 2;

-- 7. ADMIN: CHECK PENDING PAYMENTS (sebelum verify)
SELECT 
  u.id,
  u.nama,
  u.email,
  pt.va_number,
  pt.amount,
  pt.package_name,
  pt.payment_status
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
WHERE pt.payment_status = 'pending';

-- 8. ADMIN: CHECK VERIFIED PAYMENTS (sesudah verify)
SELECT 
  u.id,
  u.nama,
  u.email,
  pt.va_number,
  pt.amount,
  pt.package_name,
  pt.payment_status,
  pt.verified_at,
  n.whatsapp_sent
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
LEFT JOIN notifications n ON u.id = n.user_id
WHERE pt.payment_status = 'success';
