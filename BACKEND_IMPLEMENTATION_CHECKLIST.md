## Backend & Payment Integration - Implementation Checklist

Complete checklist untuk implementasi payment dan WhatsApp backend.

---

## ✅ BACKEND SETUP CHECKLIST

### Phase 1: Database Setup
- [ ] Run database_extensions.sql di PgAdmin
  ```
  - ALTER TABLE users (add payment fields)
  - CREATE TABLE payment_transactions
  - CREATE TABLE notifications
  - CREATE INDEX untuk performance
  - ADD CONSTRAINT untuk validasi
  ```
- [ ] Verify kolom baru di users table:
  - va_number, payment_status, payment_method, total_payment
  - package_name, phone_number, verified_at, va_deadline
- [ ] Verify payment_transactions table exist
- [ ] Verify notifications table exist

### Phase 2: Backend API Setup
- [ ] Copy payment.go ke backend folder
- [ ] Copy whatsapp.go ke backend folder
- [ ] Update main.go dengan payment routes (sudah dilakukan)
- [ ] Go mod tidy: `go mod tidy`
- [ ] Test compile: `go build`

### Phase 3: Environment Configuration
- [ ] Copy .env.example → .env (di backend folder)
- [ ] Update .env dengan database credentials:
  ```
  DB_HOST=localhost
  DB_PORT=5432
  DB_USER=postgres
  DB_PASSWORD=your_password
  DB_NAME=bmc_db
  ```
- [ ] Set Twilio credentials (jika sudah punya):
  ```
  TWILIO_ACCOUNT_SID=ACxxxxx...
  TWILIO_AUTH_TOKEN=your_token...
  TWILIO_WHATSAPP_FROM=+14155238886
  ```
- [ ] Test run: `go run main.go payment.go whatsapp.go config/db.go`

### Phase 4: Test Endpoints (Postman / cURL)

**Test 1: Register Siswa**
```bash
curl -X POST http://localhost:8080/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "nama": "Test Siswa",
    "email": "test@email.com",
    "password": "test123"
  }'
# Expected: {"message":"Register berhasil..."}
```

**Test 2: Generate VA**
```bash
curl -X POST http://localhost:8080/api/generate-va \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 7,
    "amount": 6000000,
    "package_name": "Kelas 12 SMA Super Intensive",
    "payment_method": "bni_va",
    "phone_number": "62811234567"
  }'
# Expected: VA number generated, saved to DB
```

**Test 3: Check Payment Status**
```bash
curl http://localhost:8080/api/payment-status/7
# Expected: Payment details with VA number, amount, deadline
```

**Test 4: View Pending Payments (Admin)**
```bash
curl http://localhost:8080/api/pending-payments
# Expected: List of pending payments
```

**Test 5: Complete Payment (Admin Verify)**
```bash
curl -X PUT http://localhost:8080/api/complete-payment/7 \
  -H "Content-Type: application/json" \
  -d '{
    "admin_id": 1,
    "notes": "Transfer terverifikasi"
  }'
# Expected: User status=active, WhatsApp sent
# Check phone for WhatsApp message!
```

---

## ✅ WHATSAPP SETUP CHECKLIST

### If Using Twilio (Recommended):

**Step 1: Create & Get Credentials**
- [ ] Create Twilio account at https://twilio.com/try-twilio
- [ ] Get Account SID from console
- [ ] Get Auth Token from console
- [ ] Note WhatsApp From number (usually +14155238886)

**Step 2: Setup Sandbox**
- [ ] Go to Twilio Console → WhatsApp Sandbox
- [ ] Get join code (join XXXXX-XXXXX)
- [ ] Send message to Twilio WhatsApp number to join sandbox
- [ ] Wait for confirmation

**Step 3: Set Environment Variables**
- [ ] Add to .env file:
  ```
  TWILIO_ACCOUNT_SID=ACxxxxx...
  TWILIO_AUTH_TOKEN=your_token...
  TWILIO_WHATSAPP_FROM=+14155238886
  ```
- [ ] Or set via command line:
  ```
  set TWILIO_ACCOUNT_SID=ACxxxxx...
  set TWILIO_AUTH_TOKEN=...
  set TWILIO_WHATSAPP_FROM=+14155238886
  ```

**Step 4: Test WhatsApp**
- [ ] Run backend: `go run main.go payment.go whatsapp.go config/db.go`
- [ ] Call complete-payment endpoint
- [ ] Check phone for WhatsApp message
- [ ] Verify message contains correct data (nama, paket, amount)

### If Using Alternative (WhatsApp Business API):

- [ ] Setup WhatsApp Business API service
- [ ] Update WHATSAPP_API_URL in .env
- [ ] Change function call from SendWhatsAppNotification() → SendWhatsAppNotificationLocal()
- [ ] Test API connection

### If Development Mode (No WhatsApp):

- [ ] Don't set Twilio credentials
- [ ] Backend logs message to console
- [ ] Focus on testing other endpoints
- [ ] Setup WhatsApp later

---

## ✅ FLUTTER FRONTEND UPDATES NEEDED

### Update 1: SiswaRegisterNewPage
- [ ] After successful register, navigate to /register-success
- [ ] Show success message dengan kesiapan pembayaran

### Update 2: PackageSelectionPage
- [ ] On "Lanjut Pembayaran" button:
  ```dart
  ElevatedButton(
    onPressed: () async {
      // Call POST /api/generate-va
      final response = await ApiService.generateVA(
        userID: userId,
        amount: selectedPackage['price'],
        packageName: selectedPackage['name'],
        paymentMethod: 'bni_va', // atau dari UI selection
        phoneNumber: phoneNumber, // ambil dari session atau form
      );
      
      // Navigate dengan VA data
      Navigator.pushNamed(
        context,
        '/virtual-account',
        arguments: response,
      );
    },
  )
  ```

### Update 3: VirtualAccountPage
- [ ] Display actual VA number dari API response
- [ ] Show actual deadline
- [ ] Periodically check payment status:
  ```dart
  Future<void> checkPaymentStatus() async {
    final status = await ApiService.getPaymentStatus(userId);
    if (status['payment_status'] == 'paid') {
      // Show success, navigate to siswa home
    }
  }
  ```

### Update 4: WaitingPaymentPage
- [ ] Poll payment status setiap 5 detik
- [ ] Show progress indicator sampe paid
- [ ] Success message when paid
- [ ] Auto-navigate to /siswa after 10 detik

### Update 5: AdminPage
- [ ] Load pending payments:
  ```dart
  Future<void> loadPendingPayments() async {
    final payments = await ApiService.getPendingPayments();
    setState(() => pendingList = payments);
  }
  ```
- [ ] Add "Verify Payment" button untuk setiap pending:
  ```dart
  ElevatedButton(
    onPressed: () async {
      await ApiService.completePayment(
        userId: payment['user_id'],
        adminId: adminId,
        notes: notesController.text,
      );
      // Refresh list
      loadPendingPayments();
    },
  )
  ```

---

## ✅ API SERVICE (DART) UPDATES

Tambahkan fungsi-fungsi baru di services/api_service.dart:

```dart
// Generate VA
static Future<Map> generateVA({
  required int userID,
  required int amount,
  required String packageName,
  required String paymentMethod,
  required String phoneNumber,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/api/generate-va'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'user_id': userID,
      'amount': amount,
      'package_name': packageName,
      'payment_method': paymentMethod,
      'phone_number': phoneNumber,
    }),
  );
  return jsonDecode(response.body);
}

// Get payment status
static Future<Map> getPaymentStatus(int userID) async {
  final response = await http.get(
    Uri.parse('$baseUrl/api/payment-status/$userID'),
  );
  return jsonDecode(response.body);
}

// Get pending payments (admin)
static Future<List> getPendingPayments() async {
  final response = await http.get(
    Uri.parse('$baseUrl/api/pending-payments'),
  );
  final data = jsonDecode(response.body);
  return data['payments'] ?? [];
}

// Complete payment (admin)
static Future<Map> completePayment({
  required int userId,
  required int adminId,
  required String notes,
}) async {
  final response = await http.put(
    Uri.parse('$baseUrl/api/complete-payment/$userId'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'admin_id': adminId,
      'notes': notes,
    }),
  );
  return jsonDecode(response.body);
}
```

---

## ✅ FULL END-TO-END TEST SCENARIO

### Scenario: Siswa Register → Pay → Admin Verify → WhatsApp Received

**Step 1: Siswa Register**
- [ ] Open Flutter app
- [ ] Click "Daftar Sebagai Siswa"
- [ ] Fill form (nama, email, password, confirm password)
- [ ] Upload parent signature (dummy file)
- [ ] Click "Daftar"
- [ ] See success page

**Step 2: Choose Package**
- [ ] Click "Lanjut ke Pilih Paket"
- [ ] Select one package (e.g., Kelas 12, Rp 6.000.000)
- [ ] Click "Lanjut Pembayaran"
- [ ] (Backend: POST /api/generate-va)

**Step 3: Virtual Account**
- [ ] See VA number displayed
- [ ] See deadline (24 hours)
- [ ] See payment instructions
- [ ] Click "Saya Sudah Transfer"

**Step 4: Waiting Payment**
- [ ] See loading spinner
- [ ] See "Step 1: Tunggu Verifikasi Admin" (checked)
- [ ] See "Step 2: Pembayaran Dikonfirmasi" (pending)
- [ ] See WhatsApp info

**Step 5: Admin Side**
- [ ] Open app dengan admin account
- [ ] Go to Admin Dashboard
- [ ] See pending payment list (siswa yang baru daftar)
- [ ] Click "Verify Payment" button
- [ ] Add notes: "Transfer terverifikasi"
- [ ] Click "Approve"
- [ ] (Backend: PUT /api/complete-payment/user_id)

**Step 6: Check WhatsApp**
- [ ] Open personal WhatsApp
- [ ] Check message from Twilio/WhatsApp:
    ```
    "Halo [Nama Siswa], pembayaran Anda untuk [Package] 
    sebesar Rp [Amount] telah dikonfirmasi! Akun Anda sudah 
    aktif. Silakan login dengan email [email]. Selamat belajar 
    di Bimbel Bintang Muda Center!"
    ```
- [ ] Verify all data is correct

**Step 7: Siswa Login**
- [ ] Go back to siswa side
- [ ] Refresh page / wait for polling to finish
- [ ] See "Pembayaran Dikonfirmasi" (checked)
- [ ] Click "Lanjut ke Dashboard"
- [ ] Login dengan email yang sama
- [ ] See siswa home page
- [ ] ✅ SUCCESS!

---

## ✅ DATABASE VERIFICATION QUERIES

Jalankan queries ini di PgAdmin untuk verify data:

```sql
-- Check user payment status
SELECT id, nama, email, status, payment_status, va_number, total_payment 
FROM users 
WHERE id = 7;

-- Check payment transaction
SELECT * FROM payment_transactions WHERE user_id = 7;

-- Check notifications
SELECT * FROM notifications WHERE user_id = 7;

-- Check all pending payments
SELECT pt.user_id, u.nama, u.email, pt.va_number, pt.amount 
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
WHERE pt.payment_status = 'pending';

-- Check completed payments
SELECT pt.user_id, u.nama, pt.amount, pt.verified_at 
FROM payment_transactions pt
JOIN users u ON pt.user_id = u.id
WHERE pt.payment_status = 'success'
ORDER BY pt.verified_at DESC;
```

---

## ⚠️ COMMON ISSUES & SOLUTIONS

### Issue 1: "VA number gagal di-generate"
**Cause:** Database payment_transactions table tidak ada
**Solution:** Run database_extensions.sql di PgAdmin

### Issue 2: "WhatsApp message tidak terkirim"
**Cause:** Twilio credentials tidak set
**Solution:** 
1. Check .env file, pastikan credentials set
2. Verify credentials di Twilio console
3. Check sandbox status
4. Look at backend logs untuk error detail

### Issue 3: "Foreign key error saat complete payment"
**Cause:** admin_id tidak valid atau user_id tidak exist di users table
**Solution:** Verify user dan admin exist di database

### Issue 4: "Phone number format Error"
**Cause:** Frontend kirim nomor dengan format salah
**Solution:** 
- Frontend validate phone number
- Backend auto-convert (code sudah ada)
- Test dengan 62811234567 format

### Issue 5: "Duplicate va_number error"
**Cause:** Generate VA pakai logic yang sama (collision)
**Solution:** Sudah handle dengan UNIQUE constraint di DB, retry automatically

---

## 📊 TESTING SUMMARY

Total test cases: 15+

**Backend Tests:**
✓ POST /api/register
✓ POST /api/generate-va
✓ GET /api/payment-status/:id
✓ GET /api/pending-payments
✓ PUT /api/complete-payment/:id
✓ POST /api/send-notification

**Frontend Tests:**
✓ Siswa register flow
✓ Package selection
✓ VA display & countdown
✓ Payment status polling
✓ Admin verify payment
✓ WhatsApp message received
✓ Siswa login after payment

**Database Tests:**
✓ Tables created
✓ Constraints working
✓ Data integrity
✓ Indexes exist

**WhatsApp Tests:**
✓ Message format correct
✓ Phone number formatting
✓ Sandbox working
✓ Production ready (jika sudah)

---

## 🚀 DEPLOYMENT CHECKLIST

Before Production:

- [ ] All database migrations run
- [ ] Backend compiled without errors
- [ ] All endpoints tested with Postman
- [ ] WhatsApp sandbox verified
- [ ] Frontend updated dengan API calls
- [ ] End-to-end test scenario passed (register → pay → verify → message → login)
- [ ] Error handling implemented
- [ ] Logging setup
- [ ] Rate limiting added (optional)
- [ ] Database backup configured
- [ ] Monitoring setup
- [ ] Documentation complete

---

## 📞 SUPPORT & DEBUGGING

**If you encounter issues:**

1. Check backend logs: `go run main.go 2>&1 | tee logs.txt`
2. Check database: Run verification queries above
3. Check Twilio logs: https://console.twilio.com/messaging/logs
4. Check Flutter errors: Look at Flutter console in VS Code
5. Check network: Use Postman to test API directly

**Contact Points:**
- Twilio Support: https://support.twilio.com
- Go Documentation: https://golang.org/doc
- Flutter Docs: https://flutter.dev/docs
- PostgreSQL Docs: https://www.postgresql.org/docs

---

Next Steps:
1. ✅ Complete database setup (SQL)
2. ✅ Complete backend implementation (Go)
3. ✅ Setup WhatsApp (Twilio)
4. ⏳ Update Flutter frontend (API calls)
5. ⏳ Full test scenario
6. ⏳ Deploy to production

Ready? Let's go! 🚀
