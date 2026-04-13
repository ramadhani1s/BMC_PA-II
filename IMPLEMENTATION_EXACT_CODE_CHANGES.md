# 🔧 PRACTICAL IMPLEMENTATION GUIDE - EXACT CODE CHANGES

**Quick Reference**: Salin-paste kode di bawah untuk fix setiap masalah
**Waktu**: ~2-3 jam untuk implement semua

---

## FIX #1: Send WhatsApp Number During Registration

### STEP 1A: Update Backend Register Endpoint

**File**: `backend/main.go`

**Find** (baris ~15):
```go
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

**Replace with**:
```go
r.POST("/api/register", func(c *gin.Context) {
  var input struct {
    Nama        string `json:"nama" binding:"required"`
    Email       string `json:"email" binding:"required,email"`
    Password    string `json:"password" binding:"required"`
    PhoneNumber string `json:"phone_number" binding:"required"`  // ← TAMBAH
  }

  if err := c.ShouldBindJSON(&input); err != nil {
    c.JSON(400, gin.H{"error": err.Error()})
    return
  }

  // Validate phone number
  if !strings.HasPrefix(input.PhoneNumber, "0") && !strings.HasPrefix(input.PhoneNumber, "62") {
    c.JSON(400, gin.H{"error": "Nomor harus dimulai dengan 0 atau 62"})
    return
  }

  _, err := db.Exec(
    `INSERT INTO users (id_role, nama, email, password, status, phone_number) 
     VALUES ($1, $2, $3, $4, $5, $6)`,  // ← TAMBAH $6
    3,
    input.Nama,
    input.Email,
    input.Password,
    "pending",
    input.PhoneNumber,  // ← TAMBAH SIMPAN NOMOR
  )

  if err != nil {
    log.Printf("Register error: %v", err)
    c.JSON(500, gin.H{"error": "Gagal mendaftar"})
    return
  }

  c.JSON(200, gin.H{
    "message": "Register berhasil, tunggu verifikasi admin",
  })
})
```

**Don't forget to add import**: Di paling atas file `main.go`, pastikan ada:
```go
import (
  "bmc_backend/config"
  "database/sql"
  "github.com/gin-gonic/gin"
  "log"
  "strings"  // ← TAMBAH INI
)
```

---

### STEP 1B: Update Frontend API Service

**File**: `lib/services/api_service.dart`

**Find** (method register):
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

    print("🔹 REGISTER STATUS CODE: ${response.statusCode}");
    print("🔹 REGISTER RESPONSE: ${response.body}");

    return response.statusCode == 200;
  } catch (e) {
    print("🚨 EXCEPTION saat register: $e");
    return false;
  }
}
```

**Replace with**:
```dart
static Future<bool> register(
  String nama,
  String email,
  String password,
  String phoneNumber,  // ← TAMBAH PARAMETER
) async {
  try {
    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama": nama,
        "email": email,
        "password": password,
        "phone_number": phoneNumber,  // ← TAMBAH FIELD
      }),
    );

    print("🔹 REGISTER STATUS CODE: ${response.statusCode}");
    print("🔹 REGISTER RESPONSE: ${response.body}");

    return response.statusCode == 200;
  } catch (e) {
    print("🚨 EXCEPTION saat register: $e");
    return false;
  }
}
```

---

### STEP 1C: Update Frontend Register Submission

**File**: `lib/pages/siswa/siswa_register_new_page.dart`

**Find** (method _submitRegistration):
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

**Replace with**:
```dart
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
      _noWaController.text,  // ← TAMBAH PARAMETER (nomor WA)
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

---

## FIX #2: Create Payment Transaction When Payment Starts

### STEP 2A: Add Backend Handler for Generate VA

**File**: `backend/payment.go`

**Add this function** (anywhere di file):
```go
// ================= ENDPOINT: GENERATE VA NUMBER =================
// POST /api/generate-va
// Dibuat saat siswa klik "Lanjut ke Metode Pembayaran"

func GenerateVAHandler(db *sql.DB) gin.HandlerFunc {
  return func(c *gin.Context) {
    var input struct {
      UserID        int    `json:"user_id" binding:"required"`
      Amount        int64  `json:"amount" binding:"required"`
      PackageName   string `json:"package_name" binding:"required"`
      PaymentMethod string `json:"payment_method" binding:"required"`
    }

    if err := c.ShouldBindJSON(&input); err != nil {
      c.JSON(400, gin.H{"error": "Invalid request"})
      return
    }

    // Check user exists
    var userExists bool
    err := db.QueryRow("SELECT EXISTS(SELECT 1 FROM users WHERE id = $1)", input.UserID).Scan(&userExists)
    if err != nil || !userExists {
      c.JSON(404, gin.H{"error": "User not found"})
      return
    }

    // Generate VA: 8008 + 12 random digits
    vaNumber := fmt.Sprintf("8008%012d", rand.Intn(999999999999))

    // Deadline: 24 jam dari sekarang
    deadline := time.Now().Add(24 * time.Hour)

    // Create payment transaction
    var transactionID int
    err = db.QueryRow(`
      INSERT INTO payment_transactions 
      (user_id, va_number, amount, payment_method, payment_status, package_name, transaction_date)
      VALUES ($1, $2, $3, $4, $5, $6, NOW())
      RETURNING id
    `,
      input.UserID,
      vaNumber,
      input.Amount,
      input.PaymentMethod,
      "pending",
      input.PackageName,
    ).Scan(&transactionID)

    if err != nil {
      log.Printf("Create transaction error: %v", err)
      c.JSON(500, gin.H{"error": "Gagal membuat transaction"})
      return
    }

    // Update user
    _, err = db.Exec(`
      UPDATE users 
      SET va_number = $1, payment_status = $2, payment_method = $3, 
          total_payment = $4, package_name = $5, va_deadline = $6
      WHERE id = $7
    `,
      vaNumber,
      "pending",
      input.PaymentMethod,
      input.Amount,
      input.PackageName,
      deadline,
      input.UserID,
    )

    if err != nil {
      log.Printf("Update user error: %v", err)
      c.JSON(500, gin.H{"error": "Gagal update user"})
      return
    }

    // Get phone for notification
    var phoneNumber string
    db.QueryRow("SELECT phone_number FROM users WHERE id = $1", input.UserID).Scan(&phoneNumber)

    // Create notification
    if phoneNumber != "" {
      db.Exec(`
        INSERT INTO notifications 
        (user_id, type, message, phone_number, is_sent, sent_via)
        VALUES ($1, $2, $3, $4, $5, $6)
      `,
        input.UserID,
        "payment_initiated",
        fmt.Sprintf("Silakan transfer ke VA: %s sebesar Rp %d", vaNumber, input.Amount),
        phoneNumber,
        false,
        "whatsapp",
      )
    }

    c.JSON(200, gin.H{
      "success": true,
      "message": "VA number berhasil dibuat",
      "transaction_id": transactionID,
      "va_number": vaNumber,
      "amount": input.Amount,
      "deadline": deadline.Format("2006-01-02 15:04:05"),
      "payment_method": input.PaymentMethod,
    })
  }
}
```

**Then, register di main() function**. Find the section di main.go yang ada routes (cari `r.POST`, `r.GET`), tambahkan:

```go
// Tambahkan line ini di antara routes lainnya
r.POST("/api/generate-va", GenerateVAHandler(db))
```

---

### STEP 2B: Update Frontend Payment Confirmation Page

**File**: `lib/pages/siswa/payment_confirmation_page.dart`

**Add at the top of class**:
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
```

**Add this state variable** (di dalam `_PaymentConfirmationPageState` class):
```dart
bool _isLoading = false;
```

**Replace the button** (find `// BUTTON LANJUT` section):
```dart
// SEBELUM - JANGAN DIHAPUS DULU, LIHAT STRUKTUR:
if (_selectedPackageId != null)
  Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(
        top: BorderSide(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
    ),
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/virtual-account',
            arguments: {
              'package': widget.package,
              'totalPrice': totalPrice,
              'paymentMethod': _selectedPaymentMethod,
            },
          );
        },

// DIGANTI DENGAN INI:
if (_selectedPackageId != null)
  Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border(
        top: BorderSide(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
    ),
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _initiatePayment,  // ← UBAH
```

**Add these methods** (di dalam `_PaymentConfirmationPageState` class, sebelum closing brace):
```dart
Future<void> _initiatePayment() async {
  setState(() => _isLoading = true);

  try {
    // Get user ID
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      _showSnackBar('User ID tidak ditemukan. Silakan login kembali');
      setState(() => _isLoading = false);
      return;
    }

    // Extract price
    String priceStr = widget.package['price'];
    String priceAmount = priceStr.replaceAll('Rp ', '').replaceAll('.', '').trim();
    int amount = int.tryParse(priceAmount) ?? 0;

    // Call API
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8080/api/generate-va'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'amount': amount,
        'package_name': widget.package['class'],
        'payment_method': _selectedPaymentMethod,
      }),
    );

    print("🔹 GENERATE VA STATUS: ${response.statusCode}");
    print("🔹 GENERATE VA RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (mounted) {
        Navigator.pushNamed(
          context,
          '/virtual-account',
          arguments: {
            'package': widget.package,
            'totalPrice': amount,
            'paymentMethod': _selectedPaymentMethod,
            'vaNumber': data['va_number'],
            'deadline': data['deadline'],
            'transactionId': data['transaction_id'],
          },
        );
      }
    } else {
      _showSnackBar('Gagal membuat VA. Coba lagi');
    }
  } catch (e) {
    _showSnackBar('Error: $e');
    print("🚨 ERROR initiatePayment: $e");
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

void _showSnackBar(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
```

---

### STEP 2C: Update Virtual Account Page (Use Real VA from API)

**File**: `lib/pages/siswa/virtual_account_page.dart`

**Find initState** dan replace:
```dart
// SEBELUM:
@override
void initState() {
  super.initState();
  _vaNumber = '8008267692142738';
  _deadlineTime = DateTime.now().add(const Duration(hours: 24));
  _remainingDuration = _deadlineTime.difference(DateTime.now());
  
  _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
    setState(() {
      _remainingDuration = _deadlineTime.difference(DateTime.now());
      if (_remainingDuration.isNegative) {
        _countdownTimer.cancel();
        _remainingDuration = Duration.zero;
      }
    });
  });
}

// SESUDAH:
@override
void initState() {
  super.initState();
  
  // Ambil dari API
  _vaNumber = widget.data['vaNumber'] ?? '8008000000000000';  // ← DARI API
  
  // Parse deadline
  String? deadlineStr = widget.data['deadline'];
  if (deadlineStr != null) {
    _deadlineTime = DateTime.parse(deadlineStr);
  } else {
    _deadlineTime = DateTime.now().add(const Duration(hours: 24));
  }
  
  _remainingDuration = _deadlineTime.difference(DateTime.now());
  
  _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
    setState(() {
      _remainingDuration = _deadlineTime.difference(DateTime.now());
      if (_remainingDuration.isNegative) {
        _countdownTimer.cancel();
        _remainingDuration = Duration.zero;
      }
    });
  });
}
```

---

## FIX #3: Create Complete Payment Endpoint (Admin Verify)

### STEP 3: Add Backend Handler for Complete Payment

**File**: `backend/payment.go`

**Add this function**:
```go
// ================= ENDPOINT: COMPLETE PAYMENT (ADMIN VERIFY) =================
// PUT /api/complete-payment/:user_id

func CompletePaymentHandler(db *sql.DB) gin.HandlerFunc {
  return func(c *gin.Context) {
    userID := c.Param("user_id")

    var input struct {
      AdminID int    `json:"admin_id" binding:"required"`
      Notes   string `json:"notes"`
    }

    if err := c.ShouldBindJSON(&input); err != nil {
      c.JSON(400, gin.H{"error": err.Error()})
      return
    }

    // Get user info
    var user struct {
      Nama        string
      Email       string
      PhoneNumber string
      PackageName string
    }

    err := db.QueryRow(
      "SELECT nama, email, phone_number, package_name FROM users WHERE id = $1",
      userID,
    ).Scan(&user.Nama, &user.Email, &user.PhoneNumber, &user.PackageName)

    if err != nil {
      c.JSON(404, gin.H{"error": "User not found"})
      return
    }

    // Update user: active + paid
    _, err = db.Exec(
      `UPDATE users 
       SET status = $1, payment_status = $2, verified_at = NOW()
       WHERE id = $3`,
      "active",
      "paid",
      userID,
    )

    if err != nil {
      log.Printf("Update user error: %v", err)
      c.JSON(500, gin.H{"error": "Gagal update status"})
      return
    }

    // Update transaction
    _, err = db.Exec(
      `UPDATE payment_transactions 
       SET payment_status = $1, verified_at = NOW(), verified_by = $2, notes = $3
       WHERE user_id = $4`,
      "success",
      input.AdminID,
      input.Notes,
      userID,
    )

    if err != nil {
      log.Printf("Update transaction error: %v", err)
    }

    // Create notification
    if user.PhoneNumber != "" {
      db.Exec(`
        INSERT INTO notifications 
        (user_id, type, message, phone_number, is_sent, sent_via)
        VALUES ($1, $2, $3, $4, $5, $6)
      `,
        userID,
        "payment_verified",
        "Pembayaran Anda telah dikonfirmasi! Akun Anda sudah aktif. Silakan login untuk mulai belajar.",
        user.PhoneNumber,
        false,
        "whatsapp",
      )
    }

    c.JSON(200, gin.H{
      "success": true,
      "message": "Pembayaran berhasil diverifikasi",
      "user_name": user.Nama,
    })
  }
}
```

**Register di main.go**:
```go
r.PUT("/api/complete-payment/:user_id", CompletePaymentHandler(db))
```

---

## ✅ TESTING CHECKLIST

Setelah semua kode di-update, jalankan test ini:

### Test 1: Cek Phone Number Disimpan
```sql
SELECT id, nama, email, phone_number FROM users 
WHERE email = 'test@gmail.com';
```
**Harusnya**: phone_number tidak NULL ✓

### Test 2: Cek Payment Transaction Created
```sql
SELECT id, va_number, amount, payment_status
FROM payment_transactions
WHERE user_id = 2
ORDER BY transaction_date DESC LIMIT 1;
```
**Harusnya**: 1 row dengan status='pending' ✓

### Test 3: Cek Admin Bisa Lihat di Dashboard
```sql
SELECT COUNT(*) FROM payment_transactions WHERE payment_status='pending';
```
**Harusnya**: ≥ 1 ✓

### Test 4: Test End-to-End
1. Siswa register dengan WhatsApp ✓
2. Klik "Lanjut ke Metode Pembayaran" ✓
3. Lihat VA number real dari API (bukan hardcoded) ✓
4. Admin masuk dashboard, lihat pending payment ✓
5. Admin klik verify ✓
6. Cek: users.status = 'active', payment_status = 'paid' ✓

---

**Selesai! Semua kode siap di-implement.**
