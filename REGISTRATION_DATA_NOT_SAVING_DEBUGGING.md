# 🔍 DEBUGGING REGISTRATION DATA NOT SAVING TO DATABASE

**Problem**: Siswa registrasi tapi data tidak masuk ke database  
**Status**: Data ada di screenshot, tapi phone_number NULL - ada 2 kemungkinan issue  
**Tanggal**: April 8, 2026

---

## 🎯 DIAGNOSIS

Dari screenshot database Anda, saya bisa lihat:

✅ **Ada**:
- Data users sudah ada (id 1-9)
- Struktur table lengkap
- Fields untuk payment tracking sudah ada

❌ **Missing**:
- phone_number: ALL NULL (tidak tersimpan saat registrasi)
- payment_status: ALL NULL
- payment_method: ALL NULL
- va_number: ALL NULL

---

## 🔴 MASALAH UTAMA: 2 Skenario

### SKENARIO 1: Registrasi Baru Tidak Masuk Sama Sekali
**Tanda-tanda**:
- Registrasi berhasil di frontend (tidak ada error)
- Tapi data tidak ada di database (tidak ada row baru)
- Query: `SELECT COUNT(*) FROM users;` tidak bertambah

**Possible Root Causes**:
1. Backend endpoint error (exception tidak ditampilkan)
2. Database connection error
3. SQL syntax error
4. Constraint violation
5. Request tidak sampai ke backend

### SKENARIO 2: Registrasi Masuk tapi Incomplete (seperti screenshot)
**Tanda-tanda**:
- Data siswa masuk (nama, email, password ada)
- Tapi phone_number NULL (tidak dikirim dari frontend)
- payment_status NULL (belum diset)

---

## 🔧 STEP-BY-STEP DEBUGGING

### STEP 1: Check Backend Error Logs

**File**: `backend/main.go`

Saat siswa registrasi, lihat output console untuk error message.

**Tambahkan detailed logging**:

```go
r.POST("/api/register", func(c *gin.Context) {
  var input struct {
    Nama        string `json:"nama" binding:"required"`
    Email       string `json:"email" binding:"required,email"`
    Password    string `json:"password" binding:"required"`
    PhoneNumber string `json:"phone_number"`  // OPTIONAL dulu untuk debug
  }

  // Log incoming request
  log.Printf("📥 REGISTER REQUEST RECEIVED")
  
  if err := c.ShouldBindJSON(&input); err != nil {
    log.Printf("❌ BIND ERROR: %v", err)  // ← LIHAT INI
    c.JSON(400, gin.H{"error": err.Error()})
    return
  }

  log.Printf("✅ Data diterima - Nama: %s, Email: %s, Phone: %s", 
    input.Nama, input.Email, input.PhoneNumber)

  // Try insert with very detailed error logging
  result, err := db.Exec(
    `INSERT INTO users (id_role, nama, email, password, status, phone_number) 
     VALUES ($1, $2, $3, $4, $5, $6)`,
    3,
    input.Nama,
    input.Email,
    input.Password,
    "pending",
    input.PhoneNumber,
  )

  if err != nil {
    // 🔴 TAMPILKAN ERROR DETAIL
    log.Printf("❌ DATABASE ERROR: %v", err)
    log.Printf("❌ Error Type: %T", err)
    c.JSON(500, gin.H{
      "error": fmt.Sprintf("Database error: %v", err),
    })
    return
  }

  // Check inserted rows
  rows, err := result.RowsAffected()
  if err == nil {
    log.Printf("✅ Rows inserted: %d", rows)
  }

  log.Printf("✅ REGISTER SUCCESS")
  c.JSON(200, gin.H{
    "message": "Register berhasil, tunggu verifikasi admin",
  })
})
```

**Setelah update, jalankan backend dan coba registrasi**. Lihat console output - cari pattern:
```
📥 REGISTER REQUEST RECEIVED
✅ Data diterima - Nama: ...
❌ DATABASE ERROR: ... ← INI YANG PENTING
```

**Catat error message-nya dan cek di list bawah**.

---

### STEP 2: Check Frontend adalah Benar Mengirim Request

**File**: `lib/services/api_service.dart`

Update method `register` untuk log lebih detail:

```dart
static Future<bool> register(
  String nama,
  String email,
  String password,
  String? phoneNumber,  // Optional
) async {
  try {
    final payload = {
      "nama": nama,
      "email": email,
      "password": password,
      "phone_number": phoneNumber ?? "",  // Kirim kosong jika null
    };

    print("📤 SENDING REQUEST:");
    print("   URL: $baseUrl/api/register");
    print("   Payload: $payload");

    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print("⏱️ TIMEOUT: Request took > 10 seconds");
        throw Exception("Request timeout");
      },
    );

    print("📥 RESPONSE STATUS: ${response.statusCode}");
    print("📥 RESPONSE BODY: ${response.body}");

    if (response.statusCode == 200) {
      print("✅ REGISTER SUCCESS");
      return true;
    } else {
      print("❌ REGISTER FAILED");
      return false;
    }
  } catch (e) {
    print("🚨 EXCEPTION: $e");
    return false;
  }
}
```

**Setelah update, jalankan flutter dan coba registrasi**. Di console lihat:
```
📤 SENDING REQUEST:
   URL: http://10.0.2.2:8080/api/register
   Payload: {...}
📥 RESPONSE STATUS: 200 ← SHOULD BE THIS
❌ REGISTER FAILED ← OR THIS?
🚨 EXCEPTION: ... ← OR THIS?
```

---

### STEP 3: Verify Backend Connection

**Test di Postman**:

1. **Open Postman**
2. **Create POST request**:
   ```
   URL: http://localhost:8080/api/register
   (atau gunakan IP Anda jika di network lain)
   
   Headers:
   Content-Type: application/json
   
   Body (raw JSON):
   {
     "nama": "Test Siswa",
     "email": "test@gmail.com",
     "password": "password123",
     "phone_number": "081234567890"
   }
   ```

3. **Click Send**

**Expected Response**:
```json
{
  "message": "Register berhasil, tunggu verifikasi admin"
}
```

**If Error, note the response** - bisa jadi SQL error, constraint error, dll.

---

## 🐛 COMMON ERRORS & SOLUTIONS

### ERROR 1: "column 'phone_number' does not exist"

**Cause**: Column belum ditambah ke table

**Solution**:
```sql
-- Run di PgAdmin:
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);

-- Verify:
SELECT * FROM users LIMIT 1;
-- Harus ada column 'phone_number'
```

---

### ERROR 2: "ERROR: column 'id_role' does NOT exist"

**Cause**: Nama column salah

**Solution**: 
```sql
-- Check actual column names
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'users';

-- Update INSERT statement dengan nama column yang BENAR
-- Jika column name-nya beda, sesuaikan
```

---

### ERROR 3: "ERROR: duplicate key value violates unique constraint 'users_email_key'"

**Cause**: Email sudah terdaftar

**Solution**:
```sql
-- Check existing email
SELECT * FROM users WHERE email = 'test@gmail.com';

-- Gunakan email baru saat test registrasi
```

---

### ERROR 4: "ERROR: NOT NULL constraint violation on column 'password'"

**Cause**: PASSWORD field tidak boleh NULL, tapi kode mengirim NULL

**Solution**:
- Frontend: Pastikan password tidak kosong
- Backend: Validate password di `binding:"required"`

---

### ERROR 5: "connection refused" atau "cannot reach server"

**Cause**: Backend tidak running atau URL salah

**Solution**:
```bash
# Check backend running
netstat -an | findstr 8080  # Windows
# atau
lsof -i :8080  # Mac/Linux

# Harus ada:
LISTENING on 0.0.0.0:8080

# Check frontend URL
# File: lib/services/api_service.dart
# Pastikan:
static const String baseUrl = "http://10.0.2.2:8080";
  # JANGAN: http://localhost:8080 (itu loopback, tidak reach backend)
  # JANGAN: http://127.0.0.1:8080 (itu loopback)
  # GUNAKAN: http://10.0.2.2:8080 (Android emulator special IP)
```

---

## ✅ QUICK VERIFICATION CHECKLIST

### Before Testing Registration:

- [ ] Backend running? `go run main.go`
- [ ] Check port 8080 active? `netstat -an | findstr 8080`
- [ ] Frontend URL correct? `baseUrl = "http://10.0.2.2:8080"`
- [ ] Database connected? Check `config/db.go` connection string
- [ ] phone_number column exists? `ALTER TABLE users ADD COLUMN ...`
- [ ] All tables have required columns?

### Database Check:

```sql
-- Run this to verify your users table EXACT structure:
\d users

-- Should show all columns including:
- id (serial)
- nama (varchar)
- email (varchar)
- password (varchar)
- status (varchar)
- phone_number (varchar) -- MUST EXIST
- created_at (timestamp)
- updated_at (timestamp)
```

---

## 🚀 STEP-BY-STEP FIX (No Coding Yet, Just Debugging)

### Phase 1: Verify Backend is Working

1. **Start backend**:
   ```bash
   cd backend
   go run main.go
   ```

2. **Check output**, should see:
   ```
   ✅ Berhasil terhubung ke database bmc_db
   Server running on port :8080
   ```

3. **In another terminal, test with curl**:
   ```bash
   curl -X POST http://localhost:8080/api/register \
     -H "Content-Type: application/json" \
     -d '{
       "nama": "Test User",
       "email": "test@gmail.com",
       "password": "pass123",
       "phone_number": "081234567890"
     }'
   ```

4. **Check response** - should be 200 with message

5. **Check database**:
   ```sql
   SELECT * FROM users WHERE email = 'test@gmail.com';
   ```

---

### Phase 2: Verify Frontend Can Reach Backend

1. **Update api_service with logging** (from above)
2. **Run flutter**: `flutter run`
3. **In app, do registration**
4. **Check Flutter console** for:
   ```
   📤 SENDING REQUEST:
   📥 RESPONSE STATUS: 200
   ✅ REGISTER SUCCESS
   ```

---

### Phase 3: Verify Database Stores Data

1. **After registration, check database**:
   ```sql
   SELECT COUNT(*) FROM users;  -- Should increase by 1
   SELECT * FROM users ORDER BY created_at DESC LIMIT 1;  -- Latest record
   ```

---

## 📊 TROUBLESHOOTING DECISION TREE

```
Registrasi Diklik
    ↓
[Q] Ada error di frontend?
├─ YES → Error message apa? Lihat console flutter
│         └─ "Cannot connect to server" → Backend not running
│         └─ "Invalid JSON" → Phone number format salah
│         └─ "Email already exists" → Gunakan email baru
└─ NO → Lanjut ke Q2

[Q2] Backend console menampilkan request?
├─ NO → Frontend tidak mengirim request
│        └─ Check: baseUrl di api_service.dart = "http://10.0.2.2:8080"?
│        └─ Check: Network connectivity
│        └─ Check: Firewall blocking port 8080
└─ YES → Lanjut ke Q3

[Q3] Backend error saat INSERT?
├─ YES → Lihat error message:
│        └─ Column doesn't exist? → ALTER TABLE ADD COLUMN
│        └─ Constraint violation? → Data tidak valid
│        └─ Connection error? → Database down?
└─ NO → Insert berhasil, lanjut ke Q4

[Q4] Database ada data baru?
├─ YES → ✅ SUKSES! Sistem berjalan normal
└─ NO → Data hilang entah kemana
        └─ Check: Transaction rolled back?
        └─ Check: Autocommit enabled?
        └─ Run: db.Exec() mengembalikan error?
```

---

## 🎯 MOST LIKELY CAUSES (for your situation)

Dari screenshot yang Anda tunjukkan, data sudah ada di database. Jadi kemungkinannya:

### Possibility 1: PHONE_NUMBER tidak dikirim dari frontend
- ✅ Data siswa masuk (nama, email, password)
- ❌ Phone number NULL (tidak dikirim)

**Fix**: Update registration flow untuk kirim phone_number

### Possibility 2: REGISTRASI BARU tidak masuk (but OLD data exists)
- Data lama (dari screenshot) masuk OK
- Registrasi BARU tidak masuk

**Fix**: Check error logs saat baru registrasi, cari apa yang beda

### Possibility 3: Database Connection Lost
- Registrasi berjalan tanpa error di frontend
- Tapi INSERT gagal di backend (error tidak ditampilkan)

**Fix**: Add error logging di backend, cek error message

---

## ✨ NEXT STEPS

1. **Add logging ke backend** (dari STEP 1 di atas)
2. **Add logging ke frontend** (dari STEP 2 di atas)
3. **Try registration 1 kali**
4. **Collect logs** dari beide backend dan frontend console
5. **Share logs dengan saya** - saya bisa identifikasi eksak masalahnya

Kirim:
```
Backend console output:
📥 REGISTER REQUEST RECEIVED
...
❌ DATABASE ERROR: [ERROR MESSAGE]
```

Dan:
```
Frontend (Flutter) console output:
📤 SENDING REQUEST:
...
📥 RESPONSE STATUS: [STATUS CODE]
```

Dengan info ini saya bisa fix masalahnya dengan presisi 100!

---

**Ready untuk debug? Mulai dari STEP 1, add logging, then share output!** 🔍
