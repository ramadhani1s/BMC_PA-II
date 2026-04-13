# 🔧 EXACT CODE CHANGES - COPY & PASTE READY

**Purpose**: Step-by-step code replacement to fix registration phone_number issue  
**Time**: 10-15 minutes  
**Risk**: None - only adding fields, no breaking changes

---

## STEP 1️⃣: Update backend/main.go (REGISTER ENDPOINT)

### Check Current Imports

At the **very top** of `backend/main.go`, make sure you have:

```go
package main

import (
	"bmc_backend/config"
	"database/sql"
	"fmt"         // ← ADD THIS LINE IF MISSING
	"github.com/gin-gonic/gin"
	"log"
)
```

If `"fmt"` is NOT in your imports, add it now.

---

### Replace Register Endpoint

**FIND** this code in `backend/main.go` (around line 13-45):

```go
// ================= REGISTER (Siswa Only - Pending) =================
r.POST("/api/register", func(c *gin.Context) {
	var input struct {
		Nama     string `json:"nama" binding:"required"`
		Email    string `json:"email" binding:"required,email"`
		Password string `json:"password" binding:"required"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(400, gin.H{"error": err.Error()})
		return
	}

	_, err := db.Exec(
		`INSERT INTO users (id_role, nama, email, password, status) 
		 VALUES ($1, $2, $3, $4, $5)`,
		3, // 3 = siswa
		input.Nama,
		input.Email,
		input.Password,
		"pending",
	)

	if err != nil {
		log.Printf("Register error: %v", err)
		c.JSON(500, gin.H{"error": "Gagal mendaftar. Email mungkin sudah digunakan."})
		return
	}

	c.JSON(200, gin.H{
		"message": "Register berhasil, tunggu verifikasi admin",
	})
})
```

**REPLACE** with this:

```go
// ================= REGISTER (Siswa Only - Pending) =================
r.POST("/api/register", func(c *gin.Context) {
	var input struct {
		Nama        string `json:"nama" binding:"required"`
		Email       string `json:"email" binding:"required,email"`
		Password    string `json:"password" binding:"required"`
		PhoneNumber string `json:"phone_number"`  // ← ADD THIS LINE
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
		// ← CHANGE: Added phone_number to VALUES and parameters
		`INSERT INTO users (id_role, nama, email, password, status, phone_number) 
		 VALUES ($1, $2, $3, $4, $5, $6)`,
		role,
		input.Nama,
		input.Email,
		input.Password,
		status,
		input.PhoneNumber,  // ← ADD THIS PARAMETER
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
			"error": fmt.Sprintf("Registrasi gagal: %v", err),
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

## STEP 2️⃣: Update frontend/lib/services/api_service.dart

### Find and Replace `register` Method

**FIND** this method (probably around line 20-50):

```dart
static Future<bool> register(String nama, String email, String password) async {
  try {
    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama": nama,
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  } catch (e) {
    return false;
  }
}
```

**REPLACE** with:

```dart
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

## STEP 3️⃣: Update frontend/lib/pages/siswa/siswa_register_new_page.dart

### Find and Replace `_submitRegistration` Method

**FIND** this method (probably around line 170-200):

```dart
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
    );

    if (result) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/packages');
    } else {
      _showSnackBar('Registrasi gagal. Silakan coba lagi');
    }
  } catch (e) {
    _showSnackBar('Error: $e');
  }

  setState(() => _isLoading = false);
}
```

**REPLACE** with:

```dart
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
      _noWaController.text,  // ← ADD THIS LINE (pass phone number)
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

## 📝 SUMMARY OF CHANGES

| File | Change | Lines |
|------|--------|-------|
| `backend/main.go` | Add `fmt` import | Line 6 |
| `backend/main.go` | Add `PhoneNumber` to input struct | Line 18 |
| `backend/main.go` | Add detailed logging | Lines 22-65 |
| `backend/main.go` | Change INSERT to include phone_number | Line 62 |
| `api_service.dart` | Add `phoneNumber` parameter | Line 1 |
| `api_service.dart` | Add logging | Lines 5-30 |
| `api_service.dart` | Add phone_number to payload | Line 9 |
| `siswa_register_new_page.dart` | Add `_noWaController.text` to function call | Line 150 |

---

## ✅ APPLY STEPS

1. **Backup** your code (git commit, copy to drive, etc.)
2. **Apply changes in this order**:
   - ✅ backend/main.go (import + endpoint)
   - ✅ frontend/api_service.dart (method)
   - ✅ frontend/siswa_register_new_page.dart (call)
3. **Save all files**
4. **Restart backend**: `go run main.go`
5. **Restart flutter**: `flutter run`

---

## 🧪 IMMEDIATE TEST

After applying changes:

1. Fill registration form with test data including WhatsApp number
2. **Watch backend console** - should show all logging messages
3. **Watch flutter console** - should show request/response details
4. **Check database**:
   ```sql
   SELECT nama, email, phone_number FROM users ORDER BY id DESC LIMIT 1;
   ```
   Should show the phone_number filled!

---

## ⚠️ COMMON ISSUES

**Q: "fmt is not imported" error in VS Code?**
A: Add missing import at top of file

**Q: function has wrong number of parameters?**
A: Make sure you updated BOTH the method signature AND all calls to it

**Q: Phone number still NULL in database after test?**
A: Check console logs - error should be visible there

---

**READY TO APPLY? Start with backend/main.go!** ✅
