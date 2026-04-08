# 🧪 TESTING GUIDE - BMC APP

## ✅ PRE-TESTING CHECKLIST

Sebelum testing, pastikan:
- [ ] Backend Go sudah running di port 8080
- [ ] Database PostgreSQL sudah tersambung
- [ ] Flutter emulator/device sudah siap
- [ ] API baseUrl di `api_service.dart` sudah benar (`http://10.0.2.2:8080`)

---

## 🚀 SKENARIO TESTING #1: SISWA REGISTRASI LENGKAP

### Step 1: Splash Screen (Automatic)
```
✓ App dimulai
✓ Logo BMC ditampilkan
✓ Tunggu 3 detik
✓ Redirect ke /welcome (karena belum login)
```

### Step 2: Welcome Page
```
✓ Pilih "Buat Akun Baru" (siswa registration)
✓ Expected: Navigate ke /siswa-register
```

### Step 3: Siswa Registration Form
```
Input data:
- Nama: "Yohana Nababan"
- Email: "yohana@gmail.com"
- Password: "password123"
- Confirm Password: "password123"

✓ Check persetujuan orang tua
✓ Click "Daftar Sekarang"
✓ Expected: API call ke POST /api/register dengan status=pending
✓ Response handling: Success → Navigate ke /register-success
```

### Step 4: Registration Success
```
✓ Lihat success page dengan checkmark
✓ Info boxes tampil dengan benar
✓ Click "Lanjut ke Pilih Paket"
✓ Expected: Navigate ke /packages
```

### Step 5: Pilih Paket
```
✓ Scroll list paket
✓ Pilih paket: "Kelas 12 SMA + Super Intensive 2026"
✓ Button "Lanjut ke Konfirmasi Pembayaran" aktif
✓ Click button
✓ Expected: Navigate ke /payment-confirmation dengan data paket
```

### Step 6: Review Pembayaran
```
✓ Lihat detail paket
✓ Lihat breakdown harga:
  - Harga Normal: Rp 6.000.000
  - Diskon 25%: - Rp 1.500.000
  - Total: Rp 4.500.000
✓ Pilih metode: "BNI Virtual Account" (default telah dipilih)
✓ Click "Lanjut ke Metode Pembayaran"
✓ Expected: Navigate ke /virtual-account
```

### Step 7: Virtual Account Details
```
✓ Lihat VA Number: 8008267692142738
✓ Countdown timer countdown-ing
✓ Click "Salin Nomor VA"
✓ Expected: VA Number tersalin & notifikasi "Nomor VA berhasil disalin"
✓ Baca instruksi BNI Mobile Banking & ATM BNI
✓ Click "Saya Sudah Transfer"
✓ Expected: Navigate ke /waiting-payment
```

### Step 8: Waiting for Payment Verification
```
✓ Lihat loading spinner & pesan
✓ Lihat progress steps:
  Step 1: Pembayaran Diterima ✓
  Step 2: Verifikasi oleh Admin ✓ (in progress)
  Step 3: Notifikasi ke WhatsApp (pending)
  Step 4: Akun Diaktifkan (pending)
✓ Button "Hubungi Admin Via WhatsApp"
✓ Expected: Status staying until admin approves
```

### Step 9: Admin Verifies Payment
```
[Di Admin Side]
1. Admin login dengan email: admin@gmail.com, password: admin123
2. Navigate ke /admin dashboard
3. Lihat list siswa pending dengan email: yohana@gmail.com
4. Click "Approve" untuk yohana@gmail.com
5. Expected: 
   - API call ke PUT /api/users/approve/[user_id]
   - Siswa status berubah dari "pending" → "active"
   - [FUTURE] WhatsApp notifikasi dikirim ke siswa
```

### Step 10: Siswa Login & Access
```
[Di Siswa Side]
1. Kembali ke aplikasi / restart aplikasi
2. Tap "Sudah Punya Akun"
3. Navigate ke /login
4. Input:
   - Email: yohana@gmail.com
   - Password: password123
5. Click "Masuk Sekarang"
6. Expected:
   - API call ke POST /api/login
   - Session saved dengan nama & role
   - Check status → active
   - Navigate ke /siswa (Siswa Home)
7. Di Siswa Home:
   - ✓ Greeting message tampil dengan nama siswa
   - ✓ Profile card dengan progress learning
   - ✓ Bottom navigation menu
   - ✓ Tap menu notification → logout option
```

---

## 🚀 SKENARIO TESTING #2: ADMIN LOGIN

### Step 1: Welcome & Login
```
✓ Di welcome page, pilih "Sudah Punya Akun"
✓ Navigate ke /login
```

### Step 2: Admin Credentials
```
Email: admin@gmail.com
Password: admin123
```

### Step 3: Login Process
```
✓ Click "Masuk Sekarang"
✓ API call ke POST /api/login
✓ Response: role=admin
✓ Check status → active (sudah aktif)
✓ Navigate ke /admin
```

### Step 4: Admin Dashboard
```
✓ Lihat greeting "Selamat datang, Admin"
✓ Lihat list siswa yang status=pending
✓ Untuk setiap siswa pending:
  - Approval buttons terlihat
  - Click "Approve" → siswa status → active
  - Click "Reject" → siswa status → rejected
✓ PopupMenu top-right:
  - "Tambah Mentor" option
  - "Refresh" option
  - "Logout" option (red text)
```

### Step 5: Tambah Mentor
```
✓ Click "Tambah Mentor" dari menu
✓ Navigate ke /add-mentor
✓ Input data:
  - Nama: "Kak Budi"
  - Email: "budi@gmail.com"
  - Password: "password123"
  - Subject: "Matematika"
✓ Click "Tambahkan Mentor"
✓ Expected:
  - API call ke POST /api/mentors
  - Status immediate = "active"
  - Success snackbar
  - [FUTURE] WhatsApp notifikasi ke mentor
✓ Kembali ke admin dashboard
```

### Step 6: Admin Logout
```
✓ Click PopupMenu button (top-right)
✓ Select "Logout"
✓ Confirmation dialog tampil
✓ Click "Logout"
✓ Expected:
  - Session cleared
  - Navigate ke /welcome
  - SharedPreferences dikosongkan
```

---

## 🚀 SKENARIO TESTING #3: MENTOR LOGIN

### Step 1: Welcome & Login
```
✓ Di welcome page, pilih "Sudah Punya Akun"
✓ Navigate ke /login
```

### Step 2: Mentor Credentials
```
Email: budi@gmail.com (mentor yang baru ditambahkan)
Password: password123
```

### Step 3: Login Process
```
✓ Click "Masuk Sekarang"
✓ API call ke POST /api/login
✓ Response: role=mentor
✓ Navigate ke /mentor
```

### Step 4: Mentor Dashboard
```
✓ Lihat "Mentor Dashboard" title
✓ Message "Selamat datang, Mentor!"
✓ PopupMenu dengan:
  - Logout option (red)
```

### Step 5: Mentor Logout
```
✓ Click menu → Logout
✓ Confirmation dialog
✓ Click "Logout"
✓ Navigate ke /welcome
```

---

## 🚀 SKENARIO TESTING #4: ADMIN INPUT MENTOR VIA WELCOME PAGE

### Step 1: Welcome Page
```
✓ Di welcome page, pilih "Input Mentor Baru (Admin)"
✓ Dialog login admin tampil
```

### Step 2: Admin Authentication
```
Input:
- Email: admin@gmail.com
- Password: admin123

✓ Click "Login"
✓ Expected:
  - Validate admin credentials (hardcoded check)
  - Navigate ke /add-mentor
```

### Step 3: Add Mentor Form
```
✓ Sama seperti skenario #2 step 5
```

---

## 🧪 TESTING EDGE CASES

### Invalid Inputs
```
1. Empty Fields
   ✓ Click register/login tanpa isi fields
   ✓ Expected: Validation error message

2. Wrong Email Format
   ✓ Input: "yohana" (tanpa @)
   ✓ Expected: Validation error

3. Password Mismatch
   ✓ Register:
     Password: "password123"
     Confirm: "password456"
   ✓ Expected: Error "Password tidak sama"

4. Duplicate Email
   ✓ Register dengan email yg sudah ada
   ✓ Expected: API error 500 → Snackbar error

5. Wrong Login Credentials
   ✓ Login dengan wrong password
   ✓ Expected: API error → "Email atau password salah"
```

### Session Management
```
1. Login & Close App
   ✓ Login sebagai siswa
   ✓ Close app completely
   ✓ Reopen app
   ✓ Expected: Splash page → Check session → Direct ke /siswa

2. Logout & Login Different Account
   ✓ Login sebagai siswa
   ✓ Logout
   ✓ Login sebagai admin
   ✓ Expected: Semua session clear, masuk ke admin dashboard

3. Manual Session Clear
   ✓ Hapus app data (Settings → Apps → BMC → Clear Data)
   ✓ Reopen app
   ✓ Expected: Back to /welcome
```

### Payment Flow Edge Cases
```
1. Cancel Registration
   ✓ Di package selection, press back
   ✓ Expected: Back to success page atau home

2. Change Package
   ✓ Select paket A → go to payment
   ✓ Press back → select paket B
   ✓ Expected: Previous paket data cleared, new paket data loaded

3. VA Number Copy
   ✓ Click "Salin Nomor VA" multiple times
   ✓ Expected: Consistent behavior, notification shown once
```

---

## 📊 TESTING CHECKLIST

### UI/UX Testing
- [ ] Semua colors sesuai desain
- [ ] Font sizes consistent
- [ ] Buttons responsive & touchable (min 48dp)
- [ ] Forms mudah di-input di mobile
- [ ] Scrolling smooth untuk list
- [ ] Loading indicators visible
- [ ] Error messages jelas
- [ ] Success messages informative

### Navigation Testing
- [ ] Semua routes accessible
- [ ] Back button working (except /admin, /mentor, /siswa)
- [ ] No dead ends
- [ ] Deep linking working (if implemented)

### API Integration Testing
- [ ] POST /api/register returns 200 on success
- [ ] POST /api/login validates credentials correctly
- [ ] PUT /api/users/approve/:id updates status
- [ ] Session saved after login
- [ ] Logout clears session

### Database Testing
- [ ] User created with status=pending setelah register
- [ ] User status=active setelah admin approve
- [ ] Admin table tetap unchanged
- [ ] Mentor langsung status=active

### Performance Testing
- [ ] App doesn't crash on quick navigation
- [ ] Large lists (6+ packages) scroll smoothly
- [ ] No memory leaks after multiple logins
- [ ] Images load without lag

---

## 🐛 COMMON ISSUES & FIXES

### Issue 1: API Connection Error
```
Error: "Failed to connect to http://10.0.2.2:8080"
Fix:
1. Pastikan backend Go running
2. Check baseUrl di api_service.dart
3. On Android emulator: 10.0.2.2 = localhost
4. On physical device: gunakan actual IP address
```

### Issue 2: Session Not Persisting
```
Error: After login, app goes back to /welcome on restart
Fix:
1. Check SharedPreferences initialization
2. Verify session_service.dart methods
3. Check permissions di AndroidManifest.xml
```

### Issue 3: Package Selection Not Saving
```
Error: Selected package data lost
Fix:
1. Pass package data via arguments to route
2. Verify _selectedPackageId state management
3. Debug: Print selected package ID
```

### Issue 4: VA Number Not Copyable
```
Error: Copy to clipboard not working
Fix:
1. Check `import 'package:flutter/services.dart';`
2. Verify Clipboard.setData() call
3. Check permissions for clipboard access
```

---

## 📈 LOAD TESTING (Optional)

Untuk live deployment:
```
1. Test dengan 10 concurrent registrations
2. Test dengan 5 concurrent logins
3. Monitor API response times
4. Check database query performance
5. Verify WhatsApp rate limits
```

---

## ✅ FINAL SIGN-OFF

Ketika semua testing selesai dan PASSED:

- [ ] Register siswa → success → packages → payment → waiting ✅
- [ ] Admin approve → siswa bisa login ✅
- [ ] Admin login → dashboard → approve siswa ✅
- [ ] Admin input mentor → mentor created ✅
- [ ] Mentor login → access dashboard ✅
- [ ] Logout semua roles ✅
- [ ] Session management working ✅
- [ ] No crashes / errors ✅
- [ ] UI matches design ✅
- [ ] Performance acceptable ✅

**Status**: READY FOR PRODUCTION? 🚀

---

## 📞 BUG REPORT TEMPLATE

```
## Bug Title
[Deskripsi singkat masalah]

## Steps to Reproduce
1. [Step 1]
2. [Step 2]
3. [Step 3]

## Expected Result
[Apa yang seharusnya terjadi]

## Actual Result
[Apa yang sebenarnya terjadi]

## Screenshots
[Attach if possible]

## Environment
- Device: [Emulator/Physical]
- OS: [Android/iOS]
- Version: 1.0.0
- Flutter Version: [version]

## Logs
[Paste error logs if any]
```

---

Happy Testing! 🎉
