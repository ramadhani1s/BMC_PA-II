# 📱 WhatsApp Notifications Setup - Fonnte

**Status**: Ready for integration  
**Time to setup**: ~10 menit  
**Cost**: FREE (trial 50+ pesan)

---

## 🎯 WHAT IS FONNTE?

Fonnte adalah layanan WhatsApp API lokal Indonesia yang:
- ✅ **FREE trial** (50+ pesan gratis)
- ✅ **Mudah setup** (hanya butuh copy-paste token)
- ✅ **Instant delivery** (pesan langsung masuk)
- ✅ **Reliable** (99.9% uptime)
- ✅ **Cocok untuk Indonesia** (support nomor 0812xxxx)

---

## 🚀 STEP 1: BUAT AKUN FONNTE

### 1A: Daftar

Kunjungi: **https://fonnte.com/**

Klik **"DAFTAR"** atau **"SIGN UP"**

Isi:
```
📧 Email: (email Anda)
🔐 Password: (minimal 6 karakter)
👤 Nama: (nama Anda)
```

Tekan **"Daftar"**

---

### 1B: Verifikasi Email

1. Buka email Anda
2. Cari email dari Fonnte dengan subject "Verifikasi Email"
3. Klik link verifikasi
4. Kembali ke Fonnte, login dengan email + password

---

## 🔑 STEP 2: DAPATKAN API TOKEN

### 2A: Buka Dashboard

Setelah login, Anda akan di dashboard Fonnte.

---

### 2B: Cari Menu API Token

Biasanya ada di:
- **Menu Sidebar Kiri**: Cari "Setting", "API", atau "Integrasi"
- **Atau langsung buka**: https://fonnte.com/api/setting

---

### 2C: Copy Token

Anda akan lihat text panjang seperti:

```
ABC123DEF456GHI789JKL012MNO345PQR678STU901VWX234
```

**COPY SELURUH TOKEN INI** (jangan copy sebagian)

Simpan di tempat aman (Notepad sementara).

---

## ⚙️ STEP 3: SETUP BACKEND

### 3A: Set Environment Variable

Method 1: **Via Windows PowerShell** (Recommended)

```powershell
$env:FONNTE_API_TOKEN="ABC123DEF456GHI789JKL012MNO345PQR678STU901VWX234"
cd "c:\SEMESTER 4\PA II\BMC_PA-II\backend"
go run .
```

**GANTI** `ABC123DEF...` dengan token Anda yang sebenarnya!

---

Method 2: **Via .env file** (Alternative)

1. Buat file baru: `backend/.env`

2. Isi:
```
FONNTE_API_TOKEN=ABC123DEF456GHI789JKL012MNO345PQR678STU901VWX234
```

3. Install package untuk load .env:
```bash
cd backend
go get github.com/joho/godotenv
```

4. Update `main.go` untuk load `.env`:
```go
package main

import (
	"github.com/joho/godotenv"
	_ "os"
)

func init() {
	godotenv.Load()
}

// ... rest of code
```

5. Run:
```bash
go run .
```

---

### 3B: Verifikasi Setup Sukses

Setelah `go run .`, lihat log di console:

**JIKA FONNTE TERSETUIP**:
```
💬 WhatsApp integration: ✓ Fonnte configured (WhatsApp akan terkirim!)
🚀 Server berjalan di port :8080
```

**JIKA BELUM TERSETUIP** (test mode):
```
💬 WhatsApp integration: ⚠️ TEST MODE - Notifikasi belum terkirim
```

---

## ✅ STEP 4: TEST WHATSAPP NOTIFICATION

### 4A: Buat Pembayaran Test di Postman

**Request: Generate VA**

```
POST http://localhost:8080/api/generate-va

Body:
{
  "user_id": 1,
  "amount": 5000000,
  "package_name": "Premium 6 Bulan",
  "payment_method": "bni_va",
  "phone_number": "081378080951"
}
```

Klik **SEND**

---

### 4B: Verifikasi Pembayaran (Admin)

**Request: Complete Payment**

```
PUT http://localhost:8080/api/complete-payment/1

Body:
{
  "admin_id": 1,
  "notes": "Test verifikasi"
}
```

Klik **SEND**

---

### 4C: Lihat Backend Console

Backend logs akan menampilkan:

```
═══════════════════════════════════════════
📋 VERIFIKASI PEMBAYARAN DIMULAI
   User ID: 1
   Admin ID: 1
   Catatan: Test verifikasi
═══════════════════════════════════════════
✅ User status updated: 1 rows affected
✅ Notification record created
✅ Transaksi BERHASIL di-commit
═══════════════════════════════════════════
📲 KIRIM WhatsApp NOTIFICATION
   Nomor: 081378080951
   Pesan: Halo Siswa, pembayaran Anda...
═══════════════════════════════════════════
📲 Fonnte: Format nomor → 6281378080951
📲 Menggunakan Fonnte API
📨 Fonnte Response Status: 200
📨 Fonnte Response Body: {"status":true,"data":{"id":"...","message":"Message queued"}}
✅ Fonnte: WhatsApp sent successfully to 6281378080951
═══════════════════════════════════════════
```

---

### 4D: Cek WhatsApp

**Buka WhatsApp di nomor 081378080951**

Harus ada pesan:

```
Selamat! 🎉

Pembayaran Anda untuk Premium 6 Bulan sebesar Rp 5000000 
telah dikonfirmasi! 

Akun Anda sudah AKTIF ✅

Silakan login menggunakan:
📧 Email: (email yang didaftarkan)
🔐 Password: (password yang dibuat saat registrasi)

Selamat bergabung di Bimbel Bintang Muda Center! 🎓

Mari kita raih prestasi bersama! 💪📚
```

✅ **Jika ada pesan, FONNTE BERHASIL!**

---

## 🎯 INTEGRATION IN SYSTEM

Sekarang flow lengkap sistem:

```
1. Siswa register
   ↓
2. Siswa generate VA payment
   ↓
3. Admin lihat di dashboard (tab Pembayaran)
   ↓
4. Admin klik "Verifikasi Pembayaran"
   ↓
5. Status berubah dari PENDING → VERIFIED
   ↓
6. Notifikasi WhatsApp OTOMATIS dikirim ke siswa
   ↓
7. Siswa dapat pesan di WhatsApp
   ↓
8. Status di admin dashboard update
   ↓
✅ SELESAI - SISTEM FULLY AUTOMATED!
```

---

## 📊 TROUBLESHOOTING

### Problem: "Token not working"

**Solusi**:
1. Copy ulang token dari Fonnte (jangan ada space)
2. Pastikan set environment variable dengan benar
3. Restart Go server (kill `go run .` dan run ulang)

---

### Problem: "Notifikasi tidak masuk"

**Cek**:
1. Backend console menunjukkan "Fonnte: WhatsApp sent successfully"?
   - Jika YES: Token bekerja, masalah di Fonnte (cek balance/limit)
   - Jika NO: Token tidak bekerja, setup ulang

2. Nomor WhatsApp benar?
   - Format: 081378080951 (bukan +62...)
   - Nomor harus aktif dan punya WhatsApp

3. Pesan terlalu panjang?
   - Fonnte limit 1000 karakter per pesan
   - Potong pesan jika perlu

---

### Problem: "Fonnte: API error"

**Response bisa**: error API Fonnte (balance habis, limit exceeded)

**Solusi**:
1. Cek balance di https://fonnte.com/dashboard
2. Beli kredit atau tunggu trial reset
3. Atau setup Twilio sebagai fallback

---

## 🔄 FALLBACK: SETUP TWILIO (OPSIONAL)

Jika Fonnte tidak bisa, bisa setup Twilio:

1. Daftar: https://www.twilio.com/
2. Setup WhatsApp sandbox
3. Dapatkan credentials
4. Set environment variables:

```powershell
$env:TWILIO_ACCOUNT_SID="AC..."
$env:TWILIO_AUTH_TOKEN="..."
$env:TWILIO_WHATSAPP_FROM="+14155238886"
go run .
```

Backend akan otomatis gunakan Twilio jika Fonnte tidak ada.

---

## ✅ FINAL CHECKLIST

- [ ] Fonnte account sudah dibuat?
- [ ] API Token sudah di-copy?
- [ ] Environment variable `FONNTE_API_TOKEN` sudah di-set?
- [ ] Backend menampilkan status "Fonnte configured"?
- [ ] Test payment verification dilakukan?
- [ ] Pesan WhatsApp masuk ke nomor?
- [ ] Backend console menunjukkan "WhatsApp sent successfully"?

**Semua checked?** 🎉 **WhatsApp notifications sudah active!**

---

## 📞 NEXT STEPS

Sekarang sistem sudah:
1. ✅ Registrasi siswa dengan phone_number
2. ✅ Generate VA payment
3. ✅ Admin verify pembayaran
4. ✅ Notifikasi WhatsApp otomatis
5. ✅ Status dashboard update

Apa lagi yang mau diimprove?

---

**Questions?** Cek backend console logs - semua ada di sana! 📝
