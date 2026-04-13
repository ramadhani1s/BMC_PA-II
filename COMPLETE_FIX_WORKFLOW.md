# 🎯 COMPLETE FIX WORKFLOW - STEP BY STEP

**Goal**: Dari registrasi → database punya data lengkap → siap untuk payment flow  
**Total Time**: ~60 menit  
**Status**: READY TO EXECUTE

---

## 🗺️ SYSTEM FLOW OVERVIEW

```
User Registration (Flutter App)
         ↓
   Fill Form (Nama, Email, Password, WhatsApp)
         ↓
   Click "Daftar" Button
         ↓
   Frontend: ApiService.register() ← SENDS JSON with phone_number
         ↓
   HTTP POST → http://10.0.2.2:8080/api/register
         ↓
   Backend: Receives request, validates, logs
         ↓
   Backend: INSERT INTO users(..., phone_number, ...) ← STORES phone_number
         ↓
   Database: user record created with phone_number filled
         ↓
   Backend: Response 200 OK
         ↓
   Frontend: Navigate to /packages → Ready for payment
```

---

## 📋 PRE-FLIGHT CHECKLIST

Before starting, verify:

- [ ] Go is installed (run: `go version`)
- [ ] Flutter is installed (run: `flutter --version`)
- [ ] PostgreSQL running locally
- [ ] Database `bmc_db` exists
- [ ] Backend code ready to edit
- [ ] Frontend code ready to edit

---

## 🔴 PHASE 1: DATABASE PREPARATION (5 minutes)

### 1.1 Verify Database Connection

**In Terminal**:
```bash
cd backend
go run main.go
```

**Expected Output**:
```
Connected to database successfully
```

**If error**: Check database is running, credentials correct

---

### 1.2 Check phone_number Column Exists

**In PgAdmin or Terminal**:
```sql
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'users' AND column_name = 'phone_number';
```

**Expected**: 1 row returned

**If no rows**: Run in PgAdmin:
```sql
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
```

---

### 1.3 Clear Old Test Data (Optional)

If you have old test users and want fresh test:

```sql
-- Delete test users
DELETE FROM users WHERE email LIKE '%test%' OR email LIKE '%siswa%';

-- Verify
SELECT COUNT(*) FROM users;
```

---

## 🟡 PHASE 2: BACKEND CODE CHANGES (10 minutes)

### 2.1 Add Missing Import

**File**: `backend/main.go`

**At top of file**, modify imports to:

```go
import (
	"bmc_backend/config"
	"database/sql"
	"fmt"         // ← ADD THIS IF MISSING
	"github.com/gin-gonic/gin"
	"log"
)
```

---

### 2.2 Replace Register Endpoint

**Find**: POST `/api/register` endpoint in `main.go`

**Replace entire function** with code from [EXACT_CODE_CHANGES_FOR_FIX.md](EXACT_CODE_CHANGES_FOR_FIX.md) → STEP 1 section

**Key changes**:
- ✅ Add `PhoneNumber` to input struct
- ✅ Add logging before/after INSERT
- ✅ Change INSERT to include phone_number column and $6 parameter
- ✅ Better error messages

---

### 2.3 Verify Backend Compiles

```bash
cd backend
go build -o main .
```

**Expected**: No output, or just warnings (OK)

**If error**: Check imports, syntax

---

## 🟠 PHASE 3: FRONTEND CODE CHANGES (10 minutes)

### 3.1 Update ApiService.register() Method

**File**: `lib/services/api_service.dart`

**Find**: `register()` method

**Replace** with code from [EXACT_CODE_CHANGES_FOR_FIX.md](EXACT_CODE_CHANGES_FOR_FIX.md) → STEP 2 section

**Key changes**:
- ✅ Add `phoneNumber` parameter
- ✅ Add "phone_number" to JSON payload
- ✅ Add detailed logging for debugging

---

### 3.2 Update _submitRegistration() Call

**File**: `lib/pages/siswa/siswa_register_new_page.dart`

**Find**: `_submitRegistration()` method

**Modify**: Add `_noWaController.text` as 4th parameter to `ApiService.register()`

**Before**:
```dart
final result = await ApiService.register(
  _namaController.text,
  _emailController.text,
  _passwordController.text,
);
```

**After**:
```dart
final result = await ApiService.register(
  _namaController.text,
  _emailController.text,
  _passwordController.text,
  _noWaController.text,  // ← ADD THIS
);
```

---

### 3.3 Verify Frontend Compiles

```bash
cd frontend
flutter pub get
flutter analyze
```

**Expected**: 0 errors

---

## 🟢 PHASE 4: TESTING WITH POSTMAN (10 minutes)

### 4.1 Start Backend Server

```bash
cd backend
go run main.go
```

**Watch console for**:
```
Connected to database successfully
```

Keep this running in terminal, **don't close**

---

### 4.2 Open Postman

Create new POST request:

**URL**: 
```
http://localhost:8080/api/register
```

**Headers**:
```
Content-Type: application/json
```

**Body** (Raw JSON):
```json
{
  "nama": "Test Postman",
  "email": "testpostman@gmail.com",
  "password": "password123",
  "phone_number": "081234567890"
}
```

---

### 4.3 Send Request

**Click Send**

**Watch Backend Console** - should see:

```
═══════════════════════════════════════════
📥 REGISTER REQUEST RECEIVED
═══════════════════════════════════════════
✅ JSON Parsed Successfully
   Nama: Test Postman
   Email: testpostman@gmail.com
   Password: ***
   Phone: 081234567890
📝 Preparing INSERT with:
   id_role: 3
   status: pending
🔄 Executing INSERT query...
✅ Rows inserted: 1
═══════════════════════════════════════════
✅ REGISTER SUCCESS
═══════════════════════════════════════════
```

---

### 4.4 Verify in Database

**In PgAdmin**:

```sql
SELECT * FROM users WHERE email = 'testpostman@gmail.com';
```

**Expected**: See row with:
- nama = "Test Postman"
- email = "testpostman@gmail.com"
- phone_number = "081234567890" ← **MUST NOT BE NULL**
- status = "pending"

---

### 4.5 Success Indicators

✅ All 3 items must be true:
1. Backend console shows "✅ REGISTER SUCCESS"
2. Database shows phone_number filled (not NULL)
3. Postman response status 200

**If any fail**: Check [ERROR SCENARIOS](#error-scenarios) below

---

## 🟡 PHASE 5: TESTING WITH FLUTTER (15 minutes)

### 5.1 Clear Old App Data (Android Emulator)

```bash
flutter clean
```

---

### 5.2 Run Flutter App

```bash
cd frontend
flutter run
```

**Wait for app to start** (usually 30-60 seconds)

---

### 5.3 Fill Registration Form

In app:
1. Tap "Daftar" button
2. Fill form:
   - Nama: `Test Flutter`
   - Email: `flutter@gmail.com`
   - Password: `password123`
   - WhatsApp Number: `089988776655`
3. Tap "Daftar" button

---

### 5.4 Watch Consoles (IMPORTANT!)

**Backend Console** should show:
```
═══════════════════════════════════════════
📥 REGISTER REQUEST RECEIVED
═══════════════════════════════════════════
✅ JSON Parsed Successfully
   Nama: Test Flutter
   Email: flutter@gmail.com
   Password: ***
   Phone: 089988776655
[... rest of logging ...]
✅ REGISTER SUCCESS
═══════════════════════════════════════════
```

**Flutter Console** should show:
```
═══════════════════════════════════════════
📤 SENDING REGISTER REQUEST
═══════════════════════════════════════════
🌐 URL: http://10.0.2.2:8080/api/register
📦 Payload:
   - nama: Test Flutter
   - email: flutter@gmail.com
   - password: ***
   - phone_number: 089988776655
[...]
═══════════════════════════════════════════
📥 RESPONSE RECEIVED
═══════════════════════════════════════════
📊 Status Code: 200
[...]
✅ REGISTER SUCCESS
═══════════════════════════════════════════
```

---

### 5.5 Verify in Database

```sql
SELECT * FROM users WHERE email = 'flutter@gmail.com';
```

**Expected**: Row with phone_number = `089988776655` (NOT NULL!)

---

## ✅ PHASE 6: FINAL VERIFICATION (5 minutes)

### 6.1 Database Test

```sql
-- Should return users with phone_number NOT NULL
SELECT nama, email, phone_number FROM users 
WHERE phone_number IS NOT NULL 
ORDER BY id DESC LIMIT 5;
```

**Expected**: Multiple rows (Test Postman + Test Flutter)

---

### 6.2 Registration Works End-to-End

Checklist:
- [ ] Backend receives request with phone_number
- [ ] Database stores phone_number (not NULL)
- [ ] Frontend shows success message
- [ ] User can proceed to /packages

---

### 6.3 System Ready for Next Phase

After passing verification above, you're ready for:
- ✅ Payment flow implementation
- ✅ Admin verification system
- ✅ WhatsApp integration

---

## 🚨 ERROR SCENARIOS

### Error 1: "column 'phone_number' does not exist"

**Symptoms**:
```
❌ DATABASE ERROR!
❌ Error: ERROR: column "phone_number" does not exist
```

**Solution**:
```sql
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone_number VARCHAR(20);
```

Retry registration → should work now

---

### Error 2: "Connection refused"

**Symptoms**:
```
❌ EXCEPTION CAUGHT
🔴 Error: Connection refused
```

**Solution**:
1. Check backend is running: `go run main.go` should show "Connected to database"
2. Check URL in api_service.dart is `http://10.0.2.2:8080` (Android emulator special IP)
3. Check port 8080 is not blocked by firewall

---

### Error 3: "Email already exists"

**Symptoms**:
```
❌ DATABASE ERROR!
❌ Error: ERROR: duplicate key value violates unique constraint...
```

**Solution**:
- Use different email for testing, OR
- Delete old test user:
  ```sql
  DELETE FROM users WHERE email = 'testpostman@gmail.com';
  ```

---

### Error 4: "Timeout - backend may be unreachable"

**Symptoms**:
```
❌ TIMEOUT: No response after 10 seconds
```

**Solution**:
1. Check backend is running and listening on 8080
2. Check firewall allows port 8080
3. Try Postman test first (Error Scenario 2)

---

### Error 5: Status Code 400 (Bad Request)

**Symptoms**:
```
⚠️ BAD REQUEST (400)
Response: {"error":"Key: 'nama' Error:Field validation for 'nama' failed..."}
```

**Solution**:
- Make sure all REQUIRED fields are filled:
  - nama (required)
  - email (required, must be valid email)
  - password (required)
  - phone_number (optional but should be sent)

---

## 📊 SUCCESS CHECKLIST

- [ ] Database has phone_number column
- [ ] Backend code updated (import + endpoint)
- [ ] Frontend code updated (ApiService + method call)
- [ ] Postman test successful (phone_number in DB)
- [ ] Flutter test successful (phone_number in DB)
- [ ] New registration flows through: App → Backend → Database
- [ ] Frontend console shows status 200
- [ ] Backend console shows all logging steps
- [ ] Database query confirms phone_number is populated

---

## 🎉 WHAT'S NEXT?

Once all tests pass:

### Immediately Available
- ✅ Users can register
- ✅ Phone numbers are saved
- ✅ Admin can see siswa data with contact info
- ✅ Ready for WhatsApp integration

### Next Phase (PAYMENT FLOW)
- [ ] Payment transaction creation
- [ ] Virtual account generation
- [ ] Admin payment verification
- [ ] Siswa payment status tracking

---

## 📞 SUPPORT

If you encounter issues:

1. **Check error message** against scenarios above
2. **Share backend console output** (copy full error)
3. **Share Flutter console output** (copy full error)
4. **Share database screenshot** showing the issue
5. **Share HTTP status code** from response

---

**🚀 Ready to execute? Start with PHASE 1!**

Estimated total time: **60 minutes**

---

## 📝 COMMAND REFERENCE

```bash
# Backend
cd backend
go run main.go          # Start server
go build -o main .      # Compile check

# Frontend
cd frontend
flutter clean           # Clean build
flutter pub get         # Get dependencies
flutter run             # Start app
flutter analyze         # Check for errors

# Database (PgAdmin or psql)
\c bmc_db               # Connect to database
SELECT version();       # Check connection
```

---

**LET'S GO! 🎯**
