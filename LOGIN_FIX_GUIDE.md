# 🔧 GUIDE MEMPERBAIKI LOGIN SISWA

## 📋 Masalah yang Terjadi

✅ Status akun belum jelas, hubungi admin
- Backend login return response tanpa `status` field
- Frontend tidak bisa cek status dengan benar
- User di database mungkin punya status NULL

## 🛠️ SOLUSI - 3 LANGKAH

### STEP 1: Update Database (PgAdmin)

1. Buka **PgAdmin** → Connect ke database **bmc_db**
2. Buka **Query Editor** 
3. **Copy-Paste** seluruh script ini:

```sql
-- Update semua user dengan status NULL menjadi 'pending'
UPDATE users SET status = 'pending' WHERE status IS NULL;

-- Pastikan default admin adalah active
UPDATE users SET status = 'active' WHERE email = 'admin@gmail.com';

-- Verify hasilnya
SELECT id, nama, email, status FROM users ORDER BY id;
```

4. Klik **Execute** (Ctrl+Enter)
5. Lihat hasil: Semua user harus punya status = 'pending' atau 'active'

**Expected Result:**
```
id | nama                    | email                          | status
1  | Admin                   | admin@gmail.com                | active
2  | yeyes                   | yeyes123@gmail.com             | pending
3  | Yohana Nababan          | yohananababan885@gmail.com     | pending
4  | Yohana Febryana Nababan | yoyohnaban123@gmail.com        | pending
```

---

### STEP 2: Restart Go Backend Server

1. Stop Go server (Ctrl+C di terminal Go)
2. Rebuild project:
```bash
cd c:\SEMESTER 4\PA II\BMC_PA-II\backend
go run main.go payment.go whatsapp.go

# atau jika ada error:
go mod tidy
go run main.go payment.go whatsapp.go
```

3. Pastikan muncul:
```
🚀 Server berjalan di port :8080
📦 Payment endpoints aktif
```

---

### STEP 3: Test Login Flow

**Test Case 1: Login sebagai SISWA (Status Pending)**
```
Email: yohananababan885@gmail.com
Password: yohana123
```

Expected: ✅ 
- Login berhasil
- Redirect ke **Waiting Payment Page** (karena status = pending)
- User harus bayar untuk bisa lanjut ke home

**Test Case 2: Approve Siswa via Admin**

1. Login as **Admin**:
   ```
   Email: admin@gmail.com
   Password: admin123
   ```
   
2. Dashboard → Tab **Pembayaran** → Klik "Verifikasi Pembayaran"
3. Atau, direct update di PgAdmin:
   ```sql
   UPDATE users SET status = 'active' 
   WHERE email = 'yohananababan885@gmail.com';
   ```

**Test Case 3: Login sesudah Admin Approve**
```
Email: yohananababan885@gmail.com
Password: yohana123
```

Expected: ✅
- Login berhasil
- Redirect ke **Siswa Home Page** (karena status = active)
- User bisa akses dashboard

**Test Case 4: Login sebagai MENTOR**
```
Email: Buat akun mentor via Admin → Add Mentor
```

Expected: ✅
- Login berhasil
- Redirect ke **Mentor Dashboard**

**Test Case 5: Login sebagai ADMIN**
```
Email: admin@gmail.com
Password: admin123
```

Expected: ✅
- Login berhasil
- Redirect ke **Admin Dashboard**
- Bisa manage mentors & verify payments

---

## 📝 Backend Changes Made

**File: `main.go`** - POST /api/login endpoint

✅ **Changes:**
1. Added `id_role` ke SELECT query
2. Return `status` dalam JSON response
3. Allow siswa login meskipun pending (akan di-check di frontend)
4. Block mentor & admin login jika status pending/rejected

✅ **Response Format:**
```json
{
  "success": true,
  "message": "Login berhasil",
  "nama": "Yohana Nababan",
  "role": "siswa",
  "status": "pending",
  "id": 3
}
```

---

## 📱 Frontend Changes Made

**File: `login_page.dart`** - LoginPage logic

✅ **Changes:**
1. Check `status` dari login response langsung
2. Jika siswa + status "pending" → Waiting Payment Page
3. Jika siswa + status "active"/"approved" → Siswa Home
4. Jika admin → Admin Dashboard
5. Jika mentor → Mentor Dashboard

✅ **Decision Tree:**
```
Login Success?
├─ role = admin → /admin-dashboard ✅
├─ role = mentor → /mentor ✅
└─ role = siswa
   ├─ status = pending → /waiting-payment ⏳
   ├─ status = active → /siswa ✅
   └─ status = unknown → Error message ❌
```

---

## 📦 File Updated

```
frontend/bmc_app/lib/pages/login_page.dart ✅
frontend/bmc_app/lib/pages/admin_login_page.dart ✅
backend/main.go ✅
backend/FIX_DATABASE_STATUS.sql ✅ (NEW)
```

---

## 🎯 Summary Login Flow Sekarang

```
User Register Siswa
    ↓ status = 'pending'
    
User Login
    ↓ credentials check
    
Backend returns status
    ↓
Frontend routing decision:
├─ pending → WaitingPaymentPage
│  └─ User tunggu admin verifikasi
│     └─ Setelah bayar & admin approve
│        └─ status = 'active'
│           └─ Login lagi → Siswa Home ✅
│
├─ active → Siswa Home ✅
│
└─ rejected → Show error ❌
```

---

## ⚠️ Troubleshooting

**Problem: Masih "Status akun belum jelas"**
- ✅ Pastikan database sudah di-run FIX_DATABASE_STATUS.sql
- ✅ Check status di PgAdmin: `SELECT * FROM users;`
- ✅ Restart Go server
- ✅ Clear Flutter cache: `flutter clean && flutter pub get`

**Problem: Redirect error ke path yang tidak ada**
- ✅ Pastikan main.dart punya semua routes: `/admin-dashboard`, `/waiting-payment`, `/siswa`
- ✅ Check jika ada typo di route name

**Problem: Backend tidak return status**
- ✅ Check Go server sudah restart dengan code terbaru
- ✅ Check network logs di DevTools untuk lihat response

---

## ✨ Next Steps Setelah Login Fix

1. ✅ Payment flow integration
2. ✅ WhatsApp notification ke parent setelah admin approve
3. ✅ Package selection & payment confirmation
4. ✅ Virtual Account (VA) generation
5. ✅ Admin dashboard untuk verify pembayaran

---

**Status: ✅ READY TO TEST**

Semua code sudah fix dan siap! Silakan test dengan mengikuti langkah di atas.
