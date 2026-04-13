# ✅ DATABASE VERIFICATION & FIX GUIDE

**Purpose**: Pastikan database structure benar, data bisa masuk  
**Time**: 15-30 menit

---

## 📋 DATABASE STRUCTURE CHECK

### STEP 1: Verify Tabel USERS Sudah Lengkap

**Buka PgAdmin → bmc_db → Tables → users → Right-click → Properties**

Atau jalankan query di PgAdmin Query Tool:

```sql
-- Check exact column structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'users'
ORDER BY ordinal_position;
```

**Expected Output** (kurang lebih seperti ini):

```
column_name              | data_type           | is_nullable
─────────────────────────┼─────────────────────┼────────────
id                       | integer             | NO
id_role                  | integer             | YES
nama                     | character varying   | YES
email                    | character varying   | YES
password                 | character varying   | YES
status                   | character varying   | YES
subject                  | character varying   | YES
created_at               | timestamp w/o tz    | YES
updated_at               | timestamp w/o tz    | YES
phone_number             | character varying   | YES  ← MUST EXIST
va_number                | character varying   | YES
payment_status           | character varying   | YES
payment_method           | character varying   | YES
total_payment            | bigint              | YES
payment_date             | timestamp w/o tz    | YES
package_name             | character varying   | YES
verified_at              | timestamp w/o tz    | YES
va_deadline              | timestamp w/o tz    | YES
```

---

### STEP 2: Jika phone_number Column Belum Ada

**Run this query di PgAdmin**:

```sql
-- Add missing column
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);

-- Verify it was added
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'users' AND column_name = 'phone_number';
```

**Expected**: Harus ada 1 row dengan column_name = 'phone_number'

---

### STEP 3: Verify All Columns for Payment Tracking

**Run this**:

```sql
-- Check if all payment columns exist
SELECT 
  column_name
FROM information_schema.columns
WHERE table_name = 'users' 
  AND column_name IN (
    'va_number', 'payment_status', 'payment_method', 
    'total_payment', 'package_name', 'va_deadline', 
    'phone_number'
  )
ORDER BY column_name;
```

**Expected**: 7 rows (all columns present)

**If missing any**, run:
```sql
ALTER TABLE users ADD COLUMN IF NOT EXISTS va_number VARCHAR(20);
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_status VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS payment_method VARCHAR(50);
ALTER TABLE users ADD COLUMN IF NOT EXISTS total_payment BIGINT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS package_name VARCHAR(200);
ALTER TABLE users ADD COLUMN IF NOT EXISTS va_deadline TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
```

---

## 🔧 BACKEND FIX

### Add Detailed Error Logging to Register Endpoint

**File**: `backend/main.go`

**Find the register endpoint**. Should look like:

```go
r.POST("/api/register", func(c *gin.Context) {
  var input struct {
    Nama     string `json:"nama" binding:"required"`
    Email    string `json:"email" binding:"required,email"`
    Password string `json:"password" binding:"required"`
  }
  // ... rest of code
})
```

**Replace ENTIRE function with**:

```go
r.POST("/api/register", func(c *gin.Context) {
  var input struct {
    Nama        string `json:"nama" binding:"required"`
    Email       string `json:"email" binding:"required,email"`
    Password    string `json:"password" binding:"required"`
    PhoneNumber string `json:"phone_number"`
  }

  log.Println("═══════════════════════════════════════════")
  log.Println("📥 REGISTER REQUEST RECEIVED")
  log.Println("═══════════════════════════════════════════")

  // Parse JSON
  if err := c.ShouldBindJSON(&input); err != nil {
    log.Printf("❌ JSON BIND ERROR: %v", err)
    log.Printf("❌ Error Type: %T", err)
    c.JSON(400, gin.H{"error": "Invalid request: " + err.Error()})
    return
  }

  log.Printf("✅ JSON Parsed Successfully")
  log.Printf("   Nama: %s", input.Nama)
  log.Printf("   Email: %s", input.Email)
  log.Printf("   Password: %s", "***")
  log.Printf("   Phone: %s", input.PhoneNumber)

  // Prepare data
  role := 3  // 3 = siswa
  status := "pending"

  log.Printf("📝 Preparing INSERT with:")
  log.Printf("   id_role: %d", role)
  log.Printf("   status: %s", status)

  // Try INSERT
  log.Println("🔄 Executing INSERT query...")

  result, err := db.Exec(
    `INSERT INTO users (id_role, nama, email, password, status, phone_number) 
     VALUES ($1, $2, $3, $4, $5, $6)`,
    role,
    input.Nama,
    input.Email,
    input.Password,
    status,
    input.PhoneNumber,
  )

  if err != nil {
    log.Println("═══════════════════════════════════════════")
    log.Printf("❌ DATABASE ERROR!")
    log.Printf("❌ Error: %v", err)
    log.Printf("❌ Error Type: %T", err)
    log.Printf("❌ Error String: %s", err.Error())
    log.Println("═══════════════════════════════════════════")
    
    // Return user-friendly error
    c.JSON(500, gin.H{
      "error": fmt.Sprintf("Registration failed: %v", err),
      "debug": err.Error(),
    })
    return
  }

  // Check rows affected
  rows, err := result.RowsAffected()
  if err != nil {
    log.Printf("⚠️ Cannot get rows affected: %v", err)
  } else {
    log.Printf("✅ Rows inserted: %d", rows)
  }

  log.Println("═══════════════════════════════════════════")
  log.Println("✅ REGISTER SUCCESS")
  log.Println("═══════════════════════════════════════════")

  c.JSON(200, gin.H{
    "message": "Register berhasil, tunggu verifikasi admin",
  })
})
```

---

### Add Import at Top of main.go

Make sure these imports exist:

```go
import (
  "bmc_backend/config"
  "database/sql"
  "fmt"  // ← MAKE SURE THIS EXISTS
  "github.com/gin-gonic/gin"
  "log"
  "strings"
)
```

---

## 🎯 FRONTEND FIX

### Update ApiService with Better Logging

**File**: `lib/services/api_service.dart`

**Find and replace** the `register` method:

```dart
// OLD VERSION (remove this):
static Future<bool> register(String nama, String email, String password) async {
  // ...
}

// NEW VERSION (replace with this):
static Future<bool> register(
  String nama,
  String email,
  String password,
  String phoneNumber,  // ← ADD THIS PARAMETER
) async {
  try {
    final payload = {
      "nama": nama,
      "email": email,
      "password": password,
      "phone_number": phoneNumber,  // ← ADD THIS LINE
    };

    print("═══════════════════════════════════════════");
    print("📤 SENDING REGISTER REQUEST");
    print("═══════════════════════════════════════════");
    print("🌐 URL: $baseUrl/api/register");
    print("📦 Payload:");
    print("   - nama: $nama");
    print("   - email: $email");
    print("   - password: ***");
    print("   - phone_number: $phoneNumber");

    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print("❌ TIMEOUT: No response after 10 seconds");
        throw Exception("Request timed out - backend may be unreachable");
      },
    );

    print("═══════════════════════════════════════════");
    print("📥 RESPONSE RECEIVED");
    print("═══════════════════════════════════════════");
    print("📊 Status Code: ${response.statusCode}");
    print("📝 Body: ${response.body}");

    if (response.statusCode == 200) {
      print("✅ REGISTER SUCCESS");
      print("═══════════════════════════════════════════");
      return true;
    } else if (response.statusCode == 400) {
      print("⚠️ BAD REQUEST (400)");
      print("   Response: ${response.body}");
      return false;
    } else if (response.statusCode == 500) {
      print("❌ SERVER ERROR (500)");
      print("   Response: ${response.body}");
      return false;
    } else {
      print("❌ UNKNOWN ERROR (${response.statusCode})");
      print("   Response: ${response.body}");
      return false;
    }
  } catch (e) {
    print("═══════════════════════════════════════════");
    print("🚨 EXCEPTION CAUGHT");
    print("═══════════════════════════════════════════");
    print("🔴 Error: $e");
    print("🔴 Type: ${e.runtimeType}");
    print("═══════════════════════════════════════════");
    return false;
  }
}
```

---

### Update Registration Form to Send Phone Number

**File**: `lib/pages/siswa/siswa_register_new_page.dart`

**Find method `_submitRegistration`**:

```dart
// OLD (don't send phone):
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
      // ❌ MISSING _noWaController.text
    );
    // ...
  }
}

// NEW (send phone):
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    print("\n📋 SUBMITTING REGISTRATION FORM");
    print("✏️ Nama: ${_namaController.text}");
    print("✏️ Email: ${_emailController.text}");
    print("✏️ WhatsApp: ${_noWaController.text}");

    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
      _noWaController.text,  // ← ADD THIS LINE
    );

    if (result) {
      if (!mounted) return;
      print("✅ Navigating to /packages");
      Navigator.pushReplacementNamed(context, '/packages');
    } else {
      _showSnackBar('Registrasi gagal. Silakan coba lagi');
    }
  } catch (e) {
    _showSnackBar('Error: $e');
    print("❌ Exception: $e");
  }

  setState(() => _isLoading = false);
}
```

---

## 🧪 TESTING PROCEDURE

### Test 1: Test Backend with Postman

1. **Start backend**:
   ```bash
   cd backend
   go run main.go
   ```

2. **Watch console for**:
   ```
   ═══════════════════════════════════════════
   📥 REGISTER REQUEST RECEIVED
   ═══════════════════════════════════════════
   ```

3. **Open Postman, create POST request**:
   ```
   URL: http://localhost:8080/api/register
   
   Headers:
   Content-Type: application/json
   
   Body (raw):
   {
     "nama": "Test User",
     "email": "testuser@gmail.com",
     "password": "password123",
     "phone_number": "081234567890"
   }
   ```

4. **Click Send**

5. **Check backend console** - should show:
   ```
   ═══════════════════════════════════════════
   📥 REGISTER REQUEST RECEIVED
   ═══════════════════════════════════════════
   ✅ JSON Parsed Successfully
   📝 Preparing INSERT...
   🔄 Executing INSERT query...
   ✅ Rows inserted: 1
   ✅ REGISTER SUCCESS
   ═══════════════════════════════════════════
   ```

6. **Check database**:
   ```sql
   SELECT * FROM users WHERE email = 'testuser@gmail.com';
   ```

   Should see the data with phone_number filled!

---

### Test 2: Test Frontend (Flutter)

1. **Update frontend code** (from above)

2. **Run flutter**:
   ```bash
   flutter run
   ```

3. **Fill registration form**:
   - Nama: Test Siswa
   - Email: testsiswa@gmail.com
   - WhatsApp: 081987654321
   - (other fields)

4. **Check Flutter console** - should show:
   ```
   ═══════════════════════════════════════════
   📤 SENDING REGISTER REQUEST
   ═══════════════════════════════════════════
   🌐 URL: http://10.0.2.2:8080/api/register
   📦 Payload:
      - nama: Test Siswa
      - email: testsiswa@gmail.com
      - phone_number: 081987654321
   ```

5. **Check backend console** - should show same output as Test 1

6. **Check database** - should have new row with phone_number!

---

## 🐛 ERROR SCENARIOS & SOLUTIONS

### Scenario A: "column 'phone_number' does not exist"

**In Backend Console**:
```
❌ DATABASE ERROR!
❌ Error: ERROR: column "phone_number" does not exist
```

**Solution**: Run this in PgAdmin:
```sql
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
```

---

### Scenario B: "connection refused"

**In Frontend Console**:
```
❌ EXCEPTION CAUGHT
🔴 Error: Connection refused
```

**Solution**:
```
1. Check backend is running on port 8080
2. Check your API URL: lib/services/api_service.dart
   - Should be: http://10.0.2.2:8080 (NOT localhost!)
3. Check firewall not blocking port 8080
```

---

### Scenario C: Email already exists

**In Backend Console**:
```
❌ DATABASE ERROR!
❌ Error: ERROR: duplicate key value violates...
```

**Solution**:
```sql
-- Use different email for testing
-- Or delete the duplicate:
DELETE FROM users WHERE email = 'duplicate@gmail.com';
```

---

### Scenario D: JSON parsing error

**In Backend Console**:
```
❌ JSON BIND ERROR: Key: 'nama' Error:Field validation...
```

**Solution**: Make sure phone_number is being sent (can be empty string, not missing):
```json
{
  "nama": "Test",
  "email": "test@gmail.com",
  "password": "pass123",
  "phone_number": ""  // Can be empty, but MUST be included
}
```

---

## ✅ FINAL VERIFICATION

After all fixes, run this checklist:

- [ ] Database has phone_number column
- [ ] Backend has detailed logging (can see all messages)
- [ ] Frontend sends phone_number in JSON
- [ ] Test with Postman → data appears in database
- [ ] Test with Flutter → data appears in database
- [ ] Dashboard admin can see the data

---

## 📝 COMMON QUESTIONS

**Q: Berapa lama setup ini?**  
A: ~15-30 menit

**Q: Apakah ada breaking changes?**  
A: Tidak, hanya menambah column dan logging

**Q: Apakah data lama akan hilang?**  
A: Tidak, ADD COLUMN IF NOT EXISTS aman untuk data lama

**Q: Bagaimana jika masih error?**  
A: Search error message di SCENARIO section, atau share logs dengan saya

---

**Siap? Mulai dari DATABASE CHECK (STEP 1) sekarang!** ✅
