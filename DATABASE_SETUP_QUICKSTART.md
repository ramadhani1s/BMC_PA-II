## 🚀 QUICK START - DATABASE SETUP

**Status: ✅ SQL Script Ready**  
**File: `backend/SQL_SCRIPT_FINAL.sql`**

---

## 📋 CHECKLIST (3 LANGKAH MUDAH)

### ✅ STEP 1: Copy Script (1 menit)
```
1. Open file: backend/SQL_SCRIPT_FINAL.sql (in VS Code)
2. Select all (Ctrl+A)
3. Copy (Ctrl+C)
```

### ✅ STEP 2: Paste to PgAdmin (2 menit)
```
1. Open PgAdmin → Right-click bmc_db → Query Tool
2. Paste (Ctrl+V)
3. Press F5 atau Click "Execute" button
4. Wait untuk execute (10-30 detik)
```

### ✅ STEP 3: Verify Success (1 menit)
```
Cek output di Results panel:
- Harus ada "BASE SETUP CHECK: roles table | 3"
- Harus ada "BASE SETUP CHECK: users table | 1"  
- Harus ada "PAYMENT SETUP CHECK: payment_transactions | 0"
- Harus ada "PAYMENT SETUP CHECK: notifications | 0"

Jika ada semua = ✅ SUCCESS!
```

---

## 🎯 YANG DIBUAT BY SCRIPT

### Tables:
✅ `roles` (admin, mentor, siswa)
✅ `users` (dengan 9 payment columns)
✅ `payment_transactions` (tracking pembayaran)
✅ `notifications` (WhatsApp/email logs)

### Indexes:
✅ idx_users_payment_status
✅ idx_users_va_number
✅ idx_payment_transactions_user_id
✅ idx_payment_transactions_status
✅ idx_notifications_user_id
✅ idx_notifications_is_sent

### Constraints:
✅ check_user_payment_status (users)
✅ check_transaction_payment_status (payment_transactions)
✅ Foreign keys (data integrity)
✅ Unique constraints

### Default Data:
✅ 3 roles: admin, mentor, siswa
✅ 1 admin user: admin@gmail.com / admin123 (status=active)

---

## 📊 COLUMNS YANG DITAMBAH KE USERS

| Column | Type | Purpose |
|--------|------|---------|
| va_number | VARCHAR(20) | Virtual Account number |
| payment_status | VARCHAR(50) | unpaid/pending/paid |
| payment_method | VARCHAR(50) | bni_va/qris |
| total_payment | BIGINT | Amount in Rp |
| payment_date | TIMESTAMP | When payment made |
| package_name | VARCHAR(200) | Which package |
| phone_number | VARCHAR(20) | For WhatsApp |
| verified_at | TIMESTAMP | When admin verified |
| va_deadline | TIMESTAMP | 24hr deadline |

---

## 🧪 TEST AFTER SETUP

Setelah script berhasil, coba queries ini di PgAdmin Query Tool:

```sql
-- Test 1: See admin user
SELECT id, nama, email, status FROM users WHERE email = 'admin@gmail.com';
-- Expected: 1 row dengan status='active'

-- Test 2: See all roles
SELECT * FROM roles ORDER BY id;
-- Expected: 3 rows (admin, mentor, siswa)

-- Test 3: See users table structure
SELECT column_name, data_type FROM information_schema.columns 
WHERE table_name = 'users' ORDER BY ordinal_position;
-- Expected: 24 columns including payment columns

-- Test 4: Check constraints
SELECT constraint_name FROM information_schema.table_constraints 
WHERE table_name = 'users' AND constraint_type = 'CHECK';
-- Expected: check_user_payment_status

-- Test 5: Count empty tables
SELECT 
  (SELECT COUNT(*) FROM payment_transactions) as pt_count,
  (SELECT COUNT(*) FROM notifications) as notif_count;
-- Expected: 0, 0 (empty tables ready for data)
```

---

## ✨ YANG BERUBAH DARI SQL-MU

**ORIGINAL Query Mu (dari user):**
- ✅ Correct syntax
- ✅ Good logic
- ✗ Tidak include payment tracking setup

**FINAL SQL_SCRIPT_FINAL.sql:**
- ✅ Include BOTH base tables + payment tracking
- ✅ Better structure (10 steps, jelas)
- ✅ Better constraint naming (check_user_ vs check_transaction_)
- ✅ Verification queries executable (not commented)
- ✅ Cleanup queries untuk development
- ✅ Step-by-step comments lebih detail

---

## 🎁 FILE STATUS

```
✅ SQL_SCRIPT_FINAL.sql      - READY (copy-paste to PgAdmin)
✅ payment.go                - READY (for backend)
✅ whatsapp.go               - READY (for backend)
✅ main.go                   - READY (updated with routes)
✅ .env.example              - READY (template)

📖 DOCUMENTATION:
✅ SQL_REVIEW_AND_CORRECTIONS.md (you are here)
✅ PAYMENT_INTEGRATION_GUIDE.md
✅ WHATSAPP_SETUP_GUIDE.md
✅ BACKEND_IMPLEMENTATION_CHECKLIST.md
✅ IMPLEMENTATION_READY.md
```

---

## ⏱️ TIME ESTIMATE

✅ Database Setup: 5 minutes
✅ Backend Setup: 10 minutes  
✅ WhatsApp Setup: 10-15 minutes (if using Twilio)
✅ Testing: 10 minutes

**Total: ~30-40 minutes from start to working system!**

---

## 🔥 NEXT AFTER DATABASE

```
1. ✅ Database setup (you are here)
   ↓
2. ⏳ Backend setup (payment.go, whatsapp.go)
   - Copy files ke backend/
   - go mod tidy
   - go build
   
3. ⏳ Test backend
   - go run main.go payment.go whatsapp.go config/db.go
   - curl test endpoints
   
4. ⏳ Update Flutter
   - Add API calls untuk payment flow
   - Connect ke backend
   
5. ⏳ Full Test
   - End-to-end: register → pay → verify → WhatsApp → login
   
6. 🚀 Deploy!
```

---

**Ready?** Copy script → PgAdmin → Execute → ✅ DONE!

Any questions? Check `SQL_REVIEW_AND_CORRECTIONS.md` untuk detail! 📚
