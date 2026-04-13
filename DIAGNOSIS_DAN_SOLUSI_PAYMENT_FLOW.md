# 🔍 DIAGNOSIS & SOLUSI LENGKAP - PAYMENT FLOW SYSTEM

**Status**: 🔴 CRITICAL ISSUES FOUND  
**Tanggal**: April 8, 2026  
**Prioritas**: URGENT (Blocking production)

---

## 📋 DAFTAR MASALAH YANG DITEMUKAN

### ❌ MASALAH 1: Nomor WhatsApp Tidak Tersimpan di Database
**Severity**: 🔴 CRITICAL  

**Root Cause**:
```
File: lib/pages/siswa/siswa_register_new_page.dart
└─ Frontend MENGUMPULKAN nomor WhatsApp di _noWaController
└─ Tapi tidak dikirim ke backend!

File: lib/services/api_service.dart
└─ Method register() HANYA mengirim: nama, email, password
└─ Nomor WhatsApp TIDAK ada di request body
```

**Alur yang SALAH**:
```
Frontend:
  Siswa Input WhatsApp (081378080951) → Disimpan di _noWaController
  Klik Button "Lanjut"
  → ApiService.register(nama, email, password)
  → NOMOR WHATSAPP TIDAK DIKIRIM ❌

Backend:
  Terima: {nama, email, password}
  INSERT users: (id_role, nama, email, password, status)
  phone_number COLUMN = NULL ❌
```

**Dampak**:
- ❌ Nomor WhatsApp siswa tidak ada di database
- ❌ Admin tidak bisa menghubungi siswa nanti
- ❌ Notifikasi WhatsApp tidak bisa terkirim (nomor tidak ada)
- ❌ Sistem tidak bisa tracking pembayaran per siswa

---

### ❌ MASALAH 2: Data Pembayaran Tidak Dibuat Saat Siswa Mulai Bayar
**Severity**: 🔴 CRITICAL (BLOCKING)

**Root Cause**:
```
File: lib/pages/siswa/payment_confirmation_page.dart
└─ Ketika user klik "Lanjut ke Metode Pembayaran"
└─ Hanya Navigator.pushNamed('/virtual-account')
└─ TIDAK ADA API CALL KE BACKEND ❌

Expected:
  Seharusnya ada: POST /api/generate-va
  Kirim: {user_id, amount, package_name, payment_method}
  Backend CREATE entry di payment_transactions
  Backend UPDATE users SET payment_status = 'pending'
```

**Alur yang SALAH**:
```
Step 1: Siswa register ✓
  └─ users table: status = 'pending', payment_status = NULL

Step 2: Siswa pilih paket ✓
  └─ Hanya pindah halaman, tidak ada data tersimpan

Step 3: Siswa klik "Lanjut ke Metode Pembayaran" ❌
  └─ TIDAK ADA API CALL
  └─ payment_transactions TABLE: KOSONG (no entry)
  └─ users: payment_status masih NULL
  └─ VA NUMBER: tidak di-generate

Step 4: Siswa lihat VA & transfer ✓
  └─ Hardcoded VA number: 8008267692142738
  └─ Siswa transfer ke rekening
  └─ Tapi DATABASE tidak tahu pembayaran telah dimulai ❌

Step 5: Admin cek dashboard ❌
  └─ Query: SELECT * FROM payment_transactions WHERE status='pending'
  └─ Result: EMPTY (tidak ada data)
  └─ Admin tidak bisa verify pembayaran
```

**Masalah Detail**:

| Step | Yang Seharusnya Terjadi | Yang Benar-benar Terjadi |
|------|------------------------|-----------------------|
| Pilih Paket | Simpan paket ke state | ✓ Simpan |
| Konfirmasi | Tidak perlu API lagi | ✓ Navigasi aja |
| Klik "Lanjut Bayar" | **POST /api/generate-va** | ❌ Tidak ada API call |
| Backend receive | INSERT payment_transactions | ❌ Tidak ada entry |
| Database | status='pending' di table payment_transactions | ❌ Table kosong |
| VA Number | Generate unik per siswa | ❌ Hardcoded: 8008... |
| Admin dashboard | SELECT ... WHERE status='pending' → ada 1 data | ❌ SELECT = 0 data |

---

### ❌ MASALAH 3: Admin Dashboard Tidak Bisa Melihat Pending Payments
**Severity**: 🔴 CRITICAL

**Root Cause**:
```
payment_transactions table KOSONG
└─ Karena API call tidak pernah dibuat (Masalah 2)
```

**Alur Query Admin**:
```sql
-- Query yang dijalankan:
SELECT pt.id, u.id, u.nama, u.email, 
       pt.va_number, pt.amount, pt.package_name, 
       pt.payment_status, pt.transaction_date
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
WHERE pt.payment_status = 'pending'
ORDER BY pt.transaction_date DESC;

-- Result: 0 BARIS ❌ (karena table kosong)
```

**Dampak**:
- ❌ Admin tidak bisa lihat pending payments
- ❌ Admin tidak bisa verifikasi pembayaran
- ❌ Siswa stuck di halaman "Menunggu Verifikasi"
- ❌ Sistem tidak progress

---

### ❌ MASALAH 4: Notifikasi WhatsApp Tidak Terkirim
**Severity**: 🟠 HIGH

**Root Cause**:
```
Ada 3 alasan:

1. Nomor WhatsApp tidak tersimpan (Masalah 1)
   └─ phone_number column = NULL

2. Tidak ada endpoint untuk kirim notifikasi WhatsApp
   └─ Backend tidak ada integration dengan WhatsApp gateway
   └─ Tidak ada POST /api/send-whatsapp endpoint

3. Tidak ada trigger untuk kirim notifikasi
   └─ Ketika pembayaran dicatat, seharusnya trigger kirim wa
   └─ Ketika verifikasi selesai, seharusnya trigger kirim wa
   └─ Tapi logic ini tidak ada
```

**Alur WhatsApp Flow yang SEHARUSNYA**:
```
Siswa register
  ↓ (dengan nomor WhatsApp) → Kirim WA: "Halo, terima kasih daftar..."
  
Siswa mulai pembayaran
  ↓ → Kirim WA: "Silakan transfer ke VA xxxxx..."
  
Admin verifikasi pembayaran
  ↓ → Kirim WA: "Pembayaran Anda telah dikonfirmasi, akun activated"

Siswa login
  ↓ → Sudah bisa akses sistem
```

**Yang BENAR-BENAR TERJADI**:
```
Siswa register → Tidak ada WA (nomor kosong)
Siswa bayar → Tidak ada WA (nomor kosong)
Admin verify → Tidak ada WA (nomor kosong)
Siswa stuck → Tidak bisa login
```

---

## 🔧 SOLUSI LENGKAP (5 BAGIAN)

### SOLUSI BAGIAN 1: Kirim Nomor WhatsApp ke Backend Saat Register

**File**: `lib/services/api_service.dart`

Ubah method `register`:

```dart
// SEBELUM (SALAH):
static Future<bool> register(String nama, String email, String password) async {
  // ... hanya kirim nama, email, password
}

// SESUDAH (BENAR):
static Future<bool> register(
  String nama, 
  String email, 
  String password,
  String phoneNumber,  // ← TAMBAH PARAMETER INI
) async {
  try {
    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama": nama,
        "email": email,
        "password": password,
        "phone_number": phoneNumber,  // ← TAMBAH FIELD INI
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

**File**: `lib/pages/siswa/siswa_register_new_page.dart`

Ubah method `_submitRegistration`:

```dart
// SEBELUM (SALAH):
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
      // ❌ NOMOR WA TIDAK DIKIRIM!
    );
    // ...
  }
}

// SESUDAH (BENAR):
Future<void> _submitRegistration() async {
  setState(() => _isLoading = true);

  try {
    final result = await ApiService.register(
      _namaController.text,
      _emailController.text,
      _passwordController.text,
      _noWaController.text,  // ← TAMBAH PARAMETER INI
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

**File**: `backend/main.go`

Update endpoint `/api/register`:

```go
// SEBELUM (SALAH):
r.POST("/api/register", func(c *gin.Context) {
  var input struct {
    Nama     string `json:"nama" binding:"required"`
    Email    string `json:"email" binding:"required,email"`
    Password string `json:"password" binding:"required"`
    // ❌ phone_number tidak ada
  }

  // ...
  db.Exec(
    `INSERT INTO users (id_role, nama, email, password, status) 
     VALUES ($1, $2, $3, $4, $5)`,
    3, input.Nama, input.Email, input.Password, "pending",
  )
  // ...
})

// SESUDAH (BENAR):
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

  // Validate phone number format
  if !strings.HasPrefix(input.PhoneNumber, "62") && !strings.HasPrefix(input.PhoneNumber, "0") {
    c.JSON(400, gin.H{"error": "Format nomor WhatsApp harus dimulai dengan 0 atau 62"})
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
    input.PhoneNumber,  // ← SIMPAN NOMOR WA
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

---

### SOLUSI BAGIAN 2: Create Payment Transaction Saat Siswa Mulai Bayar

**File**: `backend/payment.go`

Tambah endpoint baru POST /api/generate-va:

```go
// ================= ENDPOINT: GENERATE VA NUMBER (NEW) =================
// POST /api/generate-va
// Request: {user_id, amount, package_name, payment_method}
// Response: {va_number, deadline, transaction_id}

func GenerateVAHandler(db *sql.DB) gin.HandlerFunc {
  return func(c *gin.Context) {
    var input struct {
      UserID      int    `json:"user_id" binding:"required"`
      Amount      int64  `json:"amount" binding:"required"`
      PackageName string `json:"package_name" binding:"required"`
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

    // Generate VA number: 8008 + 12 random digits
    vaNumber := fmt.Sprintf("8008%012d", rand.Intn(999999999999))
    
    // Set deadline: 24 jam dari sekarang
    deadline := time.Now().Add(24 * time.Hour)

    // Create payment transaction record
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

    // Update user payment status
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

    // Get phone number for notification
    var phoneNumber string
    err = db.QueryRow("SELECT phone_number FROM users WHERE id = $1", input.UserID).Scan(&phoneNumber)

    // Create notification record (untuk WhatsApp nanti)
    if phoneNumber != "" {
      _, err = db.Exec(`
        INSERT INTO notifications 
        (user_id, type, message, phone_number, is_sent, sent_via)
        VALUES ($1, $2, $3, $4, $5, $6)
      `,
        input.UserID,
        "payment_initiated",
        fmt.Sprintf("Silakan transfer ke VA: %s sebesar Rp %d. Deadline: %s", vaNumber, input.Amount, deadline.Format("02-01-2006 15:04")),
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

// Daftarkan di main()
r.POST("/api/generate-va", GenerateVAHandler(db))
```

**File**: `lib/pages/siswa/payment_confirmation_page.dart`

Ubah button "Lanjut ke Metode Pembayaran" untuk call API:

```dart
// SEBELUM (SALAH):
child: ElevatedButton(
  onPressed: () {
    // Hanya navigasi tanpa API call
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
  // ...
)

// SESUDAH (BENAR):
child: ElevatedButton(
  onPressed: _isLoading ? null : _initiatePayment,
  // ...
)

// Tambah method:
bool _isLoading = false;

Future<void> _initiatePayment() async {
  setState(() => _isLoading = true);

  try {
    // Get user ID dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      _showSnackBar('User ID tidak ditemukan. Silakan login kembali');
      return;
    }

    // Extract price
    String priceStr = widget.package['price'];
    String priceAmount = priceStr.replaceAll('Rp ', '').replaceAll('.', '').trim();
    int amount = int.tryParse(priceAmount) ?? 0;

    // Call API generate VA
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
      
      // Navigate ke virtual account dengan data dari API
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/virtual-account',
          arguments: {
            'package': widget.package,
            'totalPrice': amount,
            'paymentMethod': _selectedPaymentMethod,
            'vaNumber': data['va_number'],
            'transactionId': data['transaction_id'],
            'deadline': data['deadline'],
          },
        );
      }
    } else {
      _showSnackBar('Gagal membuat VA Number. Silakan coba lagi');
    }
  } catch (e) {
    _showSnackBar('Error: $e');
  } finally {
    setState(() => _isLoading = false);
  }
}

void _showSnackBar(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
```

---

### SOLUSI BAGIAN 3: Update Virtual Account Page untuk Gunakan Real VA dari API

**File**: `lib/pages/siswa/virtual_account_page.dart`

```dart
// SEBELUM (SALAH):
@override
void initState() {
  super.initState();
  // Hardcoded VA number
  _vaNumber = '8008267692142738';  // ❌ HARDCODED
  _deadlineTime = DateTime.now().add(const Duration(hours: 24));
  // ...
}

// SESUDAH (BENAR):
@override
void initState() {
  super.initState();
  
  // Ambil dari arguments (dari API)
  _vaNumber = widget.data['vaNumber'] ?? '8008000000000000';  // ← Dari API
  
  // Ambil deadline dari API
  String? deadlineStr = widget.data['deadline'];
  if (deadlineStr != null) {
    _deadlineTime = DateTime.parse(deadlineStr);
  } else {
    _deadlineTime = DateTime.now().add(const Duration(hours: 24));
  }
  
  _remainingDuration = _deadlineTime.difference(DateTime.now());
  
  // Start countdown timer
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

### SOLUSI BAGIAN 4: Create Endpoint Admin untuk Verifikasi Pembayaran

**File**: `backend/payment.go`

```go
// ================= ENDPOINT: COMPLETE PAYMENT (ADMIN VERIFY) =================
// PUT /api/complete-payment/:user_id
// Admin verify pembayaran → set status = active + payment_status = paid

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

    // Get user info untuk notifikasi
    var user struct {
      Nama       string
      Email      string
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

    // Update user status = active + payment_status = paid
    _, err = db.Exec(
      `UPDATE users 
       SET status = $1, payment_status = $2, verified_at = NOW()
       WHERE id = $3`,
      "active",  // Aktifkan akun
      "paid",
      userID,
    )

    if err != nil {
      log.Printf("Update user error: %v", err)
      c.JSON(500, gin.H{"error": "Gagal update status user"})
      return
    }

    // Update payment transaction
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

    // Create notification untuk WhatsApp
    if user.PhoneNumber != "" {
      _, err = db.Exec(`
        INSERT INTO notifications 
        (user_id, type, message, phone_number, is_sent, sent_via)
        VALUES ($1, $2, $3, $4, $5, $6)
      `,
        userID,
        "payment_verified",
        fmt.Sprintf("Pembayaran Anda telah dikonfirmasi oleh admin. Akun Anda sudah aktif. Silakan login untuk mulai belajar!"),
        user.PhoneNumber,
        false,
        "whatsapp",
      )
    }

    c.JSON(200, gin.H{
      "success": true,
      "message": "Pembayaran berhasil diverifikasi, akun siswa sudah aktif",
      "user_name": user.Nama,
    })
  }
}

// Daftarkan di main()
r.PUT("/api/complete-payment/:user_id", CompletePaymentHandler(db))
```

---

### SOLUSI BAGIAN 5: Create WhatsApp Integration (Simple Implementation)

**File**: `backend/whatsapp.go`

```go
package main

import (
  "bytes"
  "encoding/json"
  "fmt"
  "io"
  "log"
  "net/http"
)

// WhatsApp Gateway Configuration
const (
  WHATSAPP_API_URL = "https://api.whatsapp.com/send"  // Ganti dengan provider real: Fonnte, Twilio, dll
  WHATSAPP_API_KEY = "your_api_key_here"
)

// Send WhatsApp notification
func SendWhatsAppNotification(phoneNumber string, message string) error {
  // Validate phone number
  if phoneNumber == "" {
    return fmt.Errorf("phone number is empty")
  }

  // Format: +628xxx or 0822xxx
  if len(phoneNumber) < 10 {
    return fmt.Errorf("invalid phone number format")
  }

  // Normalize phone: 0822xxx → 62822xxx
  if string(phoneNumber[0]) == "0" {
    phoneNumber = "62" + phoneNumber[1:]
  }

  // Gunakan provider WhatsApp API (contoh menggunakan Fonnte)
  // Link registrasi: https://fonnte.com (free tier untuk development)

  payload := map[string]string{
    "target":  phoneNumber,
    "message": message,
  }

  body, _ := json.Marshal(payload)

  req, err := http.NewRequest("POST", WHATSAPP_API_URL, bytes.NewBuffer(body))
  if err != nil {
    return err
  }

  req.Header.Set("Authorization", WHATSAPP_API_KEY)
  req.Header.Set("Content-Type", "application/json")

  client := &http.Client{}
  resp, err := client.Do(req)
  if err != nil {
    log.Printf("WhatsApp send error: %v", err)
    return err
  }
  defer resp.Body.Close()

  respBody, _ := io.ReadAll(resp.Body)
  
  if resp.StatusCode != 200 && resp.StatusCode != 201 {
    log.Printf("WhatsApp API error: %s", string(respBody))
    return fmt.Errorf("failed to send message")
  }

  log.Printf("✅ WhatsApp message sent to %s", phoneNumber)
  return nil
}

// Endpoint untuk send pending notifications (cron job)
func SendPendingNotificationsHandler(db *sql.DB) gin.HandlerFunc {
  return func(c *gin.Context) {
    // Get all unsent notifications
    rows, err := db.Query(`
      SELECT id, user_id, message, phone_number
      FROM notifications
      WHERE is_sent = FALSE
      LIMIT 100
    `)

    if err != nil {
      c.JSON(500, gin.H{"error": err.Error()})
      return
    }
    defer rows.Close()

    sentCount := 0
    for rows.Next() {
      var notifID int
      var userID int
      var message, phoneNumber string

      err := rows.Scan(&notifID, &userID, &message, &phoneNumber)
      if err != nil {
        log.Printf("Scan notification error: %v", err)
        continue
      }

      // Send WhatsApp
      err = SendWhatsAppNotification(phoneNumber, message)
      if err != nil {
        log.Printf("Failed to send WhatsApp to %s: %v", phoneNumber, err)
        continue
      }

      // Mark as sent
      _, err = db.Exec(
        "UPDATE notifications SET is_sent = TRUE, sent_at = NOW() WHERE id = $1",
        notifID,
      )

      if err != nil {
        log.Printf("Update notification error: %v", err)
        continue
      }

      sentCount++
    }

    c.JSON(200, gin.H{
      "message": fmt.Sprintf("Sent %d notifications", sentCount),
    })
  }
}

// Daftarkan di main()
// r.POST("/api/send-pending-notifications", SendPendingNotificationsHandler(db))
// NOTE: Jalankan endpoint ini setiap 1 menit via cron job atau timer
```

---

## 📊 DATABASE DIAGRAM (RELATIONSHIPS)

```
┌─────────────┐
│   USERS     │
├─────────────┤
│ id (PK)     │
│ nama        │
│ email       │
│ password    │
│ id_role     │
│ status      │ ← 'pending', 'active', 'rejected'
│ phone_number│ ← PENTING: Nomor WhatsApp
│ va_number   │ ← Virtual Account number
│ payment_status│ ← 'unpaid', 'pending', 'paid'
│ total_payment│
│ package_name│
│ va_deadline │
└─────────────┘
      │
      │ (1:M)
      ├─────────────────────────────────────┐
      │                                     │
      ▼                                     ▼
┌────────────────────────┐       ┌──────────────────────┐
│ PAYMENT_TRANSACTIONS   │       │  NOTIFICATIONS       │
├────────────────────────┤       ├──────────────────────┤
│ id (PK)                │       │ id (PK)              │
│ user_id (FK) ──────────┼──────→│ user_id (FK)         │
│ va_number              │       │ type                 │
│ amount                 │       │ message              │
│ payment_method         │       │ phone_number         │
│ payment_status         │       │ is_sent              │
│ package_name           │       │ sent_via ('whatsapp')│
│ transaction_date       │       │ created_at           │
│ verified_at            │       │ sent_at              │
│ verified_by (FK→USERS) │       └──────────────────────┘
│ notes                  │
└────────────────────────┘
```

---

## ✅ CHECKLIST: VERIFICATION SETELAH IMPLEMENT

Setelah implement semua solusi, jalankan test ini:

### Test 1: Nomor WhatsApp Tersimpan
```sql
-- Query di PostgreSQL
SELECT id, nama, email, phone_number, status 
FROM users 
WHERE email = 'test@gmail.com';

-- Expected: phone_number tidak NULL, berisi '081378080951' atau '62811234567'
```

### Test 2: Payment Transaction Dibuat
```sql
-- Setelah siswa klik "Lanjut ke Metode Pembayaran"
SELECT id, user_id, va_number, amount, payment_status, transaction_date
FROM payment_transactions
WHERE user_id = 2  -- ganti dengan ID siswa test
ORDER BY transaction_date DESC;

-- Expected: 1 ROW dengan status='pending'
```

### Test 3: Admin Bisa Lihat di Dashboard
```sql
-- Query yang dijalankan admin dashboard
SELECT COUNT(*) as total_pending
FROM payment_transactions
WHERE payment_status = 'pending';

-- Expected: ≥ 1 (ada pending payment)
```

### Test 4: Notifikasi Tersimpan
```sql
SELECT id, user_id, type, message, phone_number, is_sent
FROM notifications
WHERE user_id = 2
ORDER BY created_at DESC;

-- Expected: ada beberapa record dengan type='payment_initiated'
```

### Test 5: End-to-End Flow
```
1. Siswa register dengan nomor WhatsApp
   → Check: phone_number ada di users table ✓

2. Siswa pilih paket & klik "Lanjut ke Metode Pembayaran"
   → Check: payment_transactions table ada 1 entry ✓
   → Check: va_number di-generate ✓
   → Check: notifications ada untuk WhatsApp ✓

3. Admin masuk dashboard
   → Check: Pending payments tab menampilkan 1 data ✓
   → Check: Admin bisa klik "Verifikasi" ✓

4. Admin klik verify pembayaran
   → Check: users.status menjadi 'active' ✓
   → Check: notifications ada untuk verification success ✓
   → Check: notification.is_sent = FALSE (menunggu dipush ke WhatsApp)

5. Jalankan cron job send WhatsApp (atau manual: POST /api/send-pending-notifications)
   → Check: WhatsApp terkirim ke siswa ✓
   → Check: notification.is_sent = TRUE, sent_at terisi ✓

6. Siswa login
   → Check: Bisa login (status=active) ✓
   → Check: Bisa akses dashboard siswa ✓

SUCCESS! ✅
```

---

## 🚀 IMPLEMENTASI STEP-BY-STEP

### URUTAN IMPLEMENTASI (PENTING):

```
STEP 1: Update Backend Register Endpoint
  └─ File: backend/main.go
  └─ Tambah field phone_number di paramater
  └─ Simpan ke database

STEP 2: Update Frontend Register Method
  └─ File: lib/pages/siswa/siswa_register_new_page.dart
  └─ Kirim phone_number ke ApiService.register()
  └─ File: lib/services/api_service.dart
  └─ Update method register() untuk menerima phone_number

STEP 3: Create Payment Transaction Endpoint
  └─ File: backend/payment.go
  └─ Tambah GenerateVAHandler() function
  └─ Daftarkan route di main.go

STEP 4: Update Payment Confirmation Page
  └─ File: lib/pages/siswa/payment_confirmation_page.dart
  └─ Tambah _initiatePayment() method
  └─ Call API /api/generate-va sebelum navigate

STEP 5: Update Virtual Account Page
  └─ File: lib/pages/siswa/virtual_account_page.dart
  └─ Gunakan va_number dari API, bukan hardcoded

STEP 6: Create Complete Payment Endpoint
  └─ File: backend/payment.go
  └─ Tambah CompletePaymentHandler() function
  └─ Test: Admin klik verify di dashboard

STEP 7: Create WhatsApp Notification System
  └─ File: backend/whatsapp.go (NEW FILE)
  └─ Create SendWhatsAppNotification() function
  └─ Create SendPendingNotificationsHandler() endpoint
  └─ Integrate dengan WhatsApp API provider

STEP 8: Testing
  └─ Test registration dengan nomor WA
  └─ Test payment flow
  └─ Test admin verify
  └─ Test WhatsApp notifications
```

---

## 💡 TIPS IMPLEMENTASI

### Tips 1: Phone Number Format Validation
```go
// Validasi nomor WhatsApp format:
// Acceptable: 081234567890, 0811234567890, 6281234567890, 628111234567890

func IsValidPhoneNumber(phone string) bool {
  // Remove spaces
  phone = strings.TrimSpace(phone)
  
  // Must start with 0 or 62
  if !strings.HasPrefix(phone, "0") && !strings.HasPrefix(phone, "62") {
    return false
  }
  
  // Must be 10-15 characters
  if len(phone) < 10 || len(phone) > 15 {
    return false
  }
  
  return true
}
```

### Tips 2: VA Number Generation
```go
// Generate unique VA per siswa:
// Format: 8008 + 12 random digits = 16 digits total
// Example: 8008267692142738

func GenerateVANumber() string {
  return fmt.Sprintf("8008%012d", rand.Int63n(999999999999))
}

// Untuk production: 
// Integrate dengan actual bank API (e.g., BNI API untuk create VA)
```

### Tips 3: WhatsApp Integration (Development)
```
Untuk testing, gunakan:
1. Fonnte.com (Free tier, Indonesian provider)
   - Daftar: https://fonnte.com
   - Dapat API key + WhatsApp business number
   - Test dengan nomor WhatsApp pribadi Anda

2. atau Twilio WhatsApp API
   - Setup lebih kompleks, tapi production-ready
   - URL: https://www.twilio.com/whatsapp

3. atau Infobip
   - Juga production-ready
   - Good documentation

Untuk development pertama, gunakan Fonnte saja.
```

### Tips 4: Create Cron Job untuk Send WhatsApp
```go
// Di main.go, tambah:

import "time"

// Jalankan setiap 1 menit
go func() {
  ticker := time.NewTicker(1 * time.Minute)
  defer ticker.Stop()

  for range ticker.C {
    // Send pending notifications
    client := &http.Client{}
    req, _ := http.NewRequest("POST", "http://localhost:8080/api/send-pending-notifications", nil)
    client.Do(req)
  }
}()
```

---

## 🎯 HASIL AKHIR YANG DIHARAPKAN

Setelah semua solusi diimplementasikan:

```
✅ Siswa register dengan nomor WhatsApp
   └─ Database: users.phone_number = '081378080951'

✅ Siswa pilih paket & mulai bayar
   └─ Database: payment_transactions entry created
   └─ Database: users.payment_status = 'pending'
   └─ Notification: record created for WhatsApp

✅ Admin bisa lihat pending payments di dashboard
   └─ Dashboard: menampilkan 1 pending payment
   └─ Admin bisa klik "Verifikasi Pembayaran"

✅ Admin verifikasi pembayaran
   └─ Database: users.status = 'active'
   └─ Database: payment_transactions.payment_status = 'success'
   └─ Notification: record created for verification success

✅ System kirim WhatsApp ke siswa
   └─ Setelah register: "Terima kasih daftar..."
   └─ Setelah payment: "Silakan transfer ke VA xxxxx..."
   └─ Setelah verify: "Pembayaran dikonfirmasi, akun aktif!"

✅ Siswa bisa login & akses sistem
   └─ Masuk halaman siswa dashboard
   └─ Bisa akses semua fitur

✅ Zero errors, semua berjalan smooth
   └─ Production ready ✨
```

---

**Dokumentasi ini lengkap. Mulai implement dari STEP 1!**
