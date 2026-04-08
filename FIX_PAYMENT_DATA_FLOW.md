# 💰 FIX PAYMENT DATA FLOW - STEP BY STEP

## 🎯 The Core Issue

**Current Problem:**
- Siswa clicks "Lanjut ke Pembayaran"
- Gets VA number
- Completes payment
- ❌ **NO ENTRY in payment_transactions table**
- Admin dashboard shows "Tidak ada pembayaran pending"

**Why?** Payment record is never created in database!

---

## 📍 Current Payment Flow (WRONG)

```
Siswa Selects Package
    ↓
Payment Confirmation Page (shows total)
    ↓
Virtual Account Page (shows VA number)
    ↓
Click "Saya Sudah Transfer"
    ↓
Waiting Payment Page
    ↓
❌ No database entry created!
```

---

## ✅ Correct Payment Flow (NEEDED)

```
Siswa Selects Package
    ↓
Payment Confirmation Page
    ↓ [FIX 1] Call POST /api/payments ← CREATE RECORD
    ↓ Response: { va_number, payment_id }
Virtual Account Page (show VA + countdown)
    ↓
Click "Saya Sudah Transfer"
    ↓
Waiting Payment Page
    ✅ Database has payment_transactions entry
    ✅ Admin can see in Pembayaran tab
    ✅ Status shows "pending" for verification
    ```

---

## 🔧 FIX STEPS

### Step 1: Create Backend Endpoint

**File**: `backend/main.go`

**Add this endpoint**:

```go
// ================= CREATE PAYMENT RECORD =================
r.POST("/api/payments", func(c *gin.Context) {
    var input struct {
        UserId      int    `json:"user_id" binding:"required"`
        Amount      int    `json:"amount" binding:"required"`
        PackageName string `json:"package_name" binding:"required"`
        PaymentMethod string `json:"payment_method" binding:"required"`
    }

    if err := c.ShouldBindJSON(&input); err != nil {
        c.JSON(400, gin.H{"error": err.Error()})
        return
    }

    // Generate VA number (random for now, ideally from BNI API)
    vaNumber := "8008" + fmt.Sprintf("%010d", int64(time.Now().UnixNano()%10000000000))

    // Insert into payment_transactions
    var paymentID int
    err := db.QueryRow(
        `INSERT INTO payment_transactions (
            user_id, va_number, amount, payment_method, 
            payment_status, package_name, transaction_date
        ) VALUES ($1, $2, $3, $4, $5, $6, NOW())
        RETURNING id`,
        input.UserId,
        vaNumber,
        input.Amount,
        input.PaymentMethod,
        "pending",
        input.PackageName,
    ).Scan(&paymentID)

    if err != nil {
        log.Printf("Payment creation error: %v", err)
        c.JSON(500, gin.H{"error": "Gagal membuat transaksi pembayaran"})
        return
    }

    // Return VA number and payment ID
    c.JSON(200, gin.H{
        "success": true,
        "payment_id": paymentID,
        "va_number": vaNumber,
        "amount": input.Amount,
        "deadline": time.Now().Add(24 * time.Hour),
    })
})
```

**Add import di atas file**:
```go
import (
    "fmt"
    "time"
)
```

---

### Step 2: Update Frontend Payment Confirmation Page

**File**: `frontend/bmc_app/lib/pages/siswa/payment_confirmation_page.dart`

**Add method to create payment record**:

```dart
Future<void> _proceedToVA() async {
  setState(() => _isLoading = true);
  try {
    final userId = await SessionService.getUserId();
    
    // FIX: Create payment record in database
    final paymentResponse = await ApiService.post('/payments', {
      'user_id': userId,
      'amount': widget.package['price'] ?? 0,
      'package_name': widget.package['class'] ?? '',
      'payment_method': 'bni_va',
    });

    if (paymentResponse != null && paymentResponse['success'] == true) {
      // Navigate to VA page with payment data
      Navigator.pushNamed(
        context,
        '/virtual-account',
        arguments: {
          'package': widget.package,
          'vaNumber': paymentResponse['va_number'],
          'paymentId': paymentResponse['payment_id'],
          'amount': paymentResponse['amount'],
          'deadline': paymentResponse['deadline'],
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat transaksi'), backgroundColor: Colors.red),
      );
    }
  } catch (e) {
    print('Error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}
```

**Then modify button to call this**:
```dart
ElevatedButton(
  onPressed: _proceedToVA,
  // ... rest of button config
  child: const Text('Lanjut ke Pembayaran'),
),
```

---

### Step 3: Update API Service

**File**: `frontend/bmc_app/lib/services/api_service.dart`

**Add POST method if not exists**:

```dart
static Future<Map<String, dynamic>?> post(String endpoint, Map<String, dynamic> data) async {
  try {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8080/api$endpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      print('Error: ${response.statusCode} - ${response.body}');
      return null;
    }
  } catch (e) {
    print('Error: $e');
    return null;
  }
}
```

---

### Step 4: Test the Flow

**Testing Steps**:

1. **Start Backend**:
   ```bash
   cd backend
   go run main.go payment.go whatsapp.go
   ```

2. **Login as siswa**:
   - Email: siswa@gmail.com
   - Password: siswa123

3. **Select Package**:
   - Choose: Kelas 10 SMA - 1 Semester
   - Price: Rp 4.250.000

4. **Click Lanjut ke Pembayaran** ← Now it will create payment record!

5. **Check Database**:
   ```sql
   SELECT * FROM payment_transactions 
   WHERE user_id = 3 
   ORDER BY created_at DESC;
   ```
   
   Should show:
   ```
   id  | user_id | va_number      | amount    | status  | created_at
   1   | 3       | 80080...       | 4250000   | pending | 2026-04-15 10:30:00
   ```

6. **Admin Dashboard**:
   - Login as admin: admin@gmail.com
   - Go to Pembayaran tab
   - ✅ Should now show pending payment!

---

## 🔄 Data Validation

### Client-side (Flutter)
```dart
// Before sending to backend, validate:
if (amount <= 0) throw Exception('Amount must be > 0');
if (userId <= 0) throw Exception('Invalid user');
if (packageName.isEmpty) throw Exception('Package required');

// Then send POST /api/payments
```

### Server-side (Go)
```go
// Backend validates:
if input.Amount <= 0 {
    c.JSON(400, gin.H{"error": "Invalid amount"})
    return
}

// Check user exists
var userStatusExists bool
db.QueryRow("SELECT EXISTS(SELECT 1 FROM users WHERE id = $1)", input.UserId).Scan(&userStatusExists)
if !userStatusExists {
    c.JSON(400, gin.H{"error": "User not found"})
    return
}

// Then insert
```

---

## 🗄️ Database Verification

### Before Implementing Fix:
```sql
-- Check if payment_transactions table exists
SELECT * FROM information_schema.tables 
WHERE table_name = 'payment_transactions';

-- Check structure
\d payment_transactions

-- Should have these columns:
-- id, user_id, va_number, amount, payment_method, 
-- payment_status, package_name, transaction_date, verified_at, verified_by
```

### After Implementation:
```sql
-- Verify data inserted
SELECT COUNT(*) FROM payment_transactions;

--Query by user
SELECT * FROM payment_transactions WHERE user_id = 3;

-- Check status
SELECT va_number, amount, payment_status FROM payment_transactions WHERE user_id = 3;
```

---

## ⚠️ Common Issues & Solutions

### Issue 1: "Payment created but doesn't show in admin dashboard"
**Cause**: `getPendingPayments()` query wrong
**Solution**: Check query in `payment.go` - must join with users table:
```go
SELECT 
    pt.id, pt.user_id, pt.va_number, pt.amount,
    pt.payment_status, pt.package_name, pt.transaction_date,
    u.nama, u.email
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
WHERE pt.payment_status = 'pending'
```

### Issue 2: "POST /api/payments returns 400 error"
**Cause**: Bad request format or missing fields
**Solution**: Check request body:
```dart
{
  "user_id": 3,
  "amount": 4250000,
  "package_name": "Kelas 10 SMA - 1 Semester",
  "payment_method": "bni_va"
}
```

### Issue 3: "Database doesn't have payment_transactions table"
**Solution**: Run migration:
```sql
CREATE TABLE payment_transactions (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  va_number VARCHAR UNIQUE NOT NULL,
  amount INT NOT NULL,
  payment_method VARCHAR,
  payment_status VARCHAR DEFAULT 'pending',
  package_name VARCHAR,
  transaction_date TIMESTAMP DEFAULT NOW(),
  verified_at TIMESTAMP,
  verified_by INT,
  notes TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🎯 Success Criteria

✅ **Payment Fixed When**:
1. Siswa clicks "Lanjut ke Pembayaran"
2. Backend creates payment_transactions entry
3. Admin sees payment in Pembayaran tab
4. Admin can click "Verifikasi"
5. Dialog shows correct payment details
6. After verification, payment_status = 'success'

✅ **Test Checklist**:
- [ ] Backend endpoint /api/payments created
- [ ] Siswa can select package → proceed to payment
- [ ] Database has new payment_transactions entry
- [ ] Admin can see payment in Pembayaran tab
- [ ] Admin can verify payment
- [ ] Payment status changes to "success"
- [ ] User status changes to "active"
- [ ] WhatsApp notification sent (optional)

---

## 🧪 Quick Test Command

After implementing, test with curl:

```bash
curl -X POST http://localhost:8080/api/payments \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "user_id": 3,
    "amount": 4250000,
    "package_name": "Kelas 10 SMA - 1 Semester",
    "payment_method": "bni_va"
  }'
```

Expected response:
```json
{
  "success": true,
  "payment_id": 1,
  "va_number": "8008XXXXX",
  "amount": 4250000,
  "deadline": "2026-04-16T10:30:00Z"
}
```

Then check database:
```sql
SELECT * FROM payment_transactions WHERE id = 1;
```

---

## 📊 Timeline

| Step | Time | Priority |
|------|------|----------|
| Create /api/payments endpoint | 15 min | 🔴 CRITICAL |
| Update payment_confirmation_page.dart | 10 min | 🔴 CRITICAL |
| Update api_service.dart | 5 min | 🔴 CRITICAL |
| Test siswa flow | 10 min | 🔴 CRITICAL |
| Test admin sees payment | 5 min | 🔴 CRITICAL |
| **TOTAL** | **45 min** | |

---

**Once This Is Fixed**:
- ✅ Siswa payment data saved to database
- ✅ Admin dashboard shows pending payments
- ✅ Payment verification flow works
- ✅ Ready for WhatsApp integration
- ✅ Ready for verifikasi tab (pending registrations)

**This is the FOUNDATION for everything else!**

---

**File References**:
- Backend: `backend/main.go` (add POST /api/payments)
- Frontend: `frontend/bmc_app/lib/pages/siswa/payment_confirmation_page.dart`
- API: `frontend/bmc_app/lib/services/api_service.dart` (ensure POST method exists)
