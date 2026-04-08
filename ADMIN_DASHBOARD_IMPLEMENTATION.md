# 📊 ADMIN DASHBOARD - COMPLETE SYSTEM OVERHAUL

## 🎯 Current Issue Analysis

### Problems Identified:

1. ❌ **Dummy Mentor Data**
   - Hardcoded 3 mentors (Budi, Siti, Ahmad)
   - Not from database
   - User says: "tunggu saya buat dulu login baru data masuk"

2. ❌ **Dummy Siswa Data**
   - Hardcoded 5 siswa (Ahmad Fauzi, Sisca, Budi, Desi, Muhammad)
   - Names different from real registration
   - User says: "kenapa malah lain pula namanya di dashboard admin"

3. ❌ **Payment Data Not in Database**
   - When siswa transfers payment → data not saved to DB
   - Admin dashboard shows "Tidak ada pembayaran" even after transfer
   - User says: "siswa udah login gimana malah ga masuk database"

4. ❌ **No CRUD System**
   - No Create (add) siswa/verifikasi/jadwal
   - No Edit functionality
   - No Delete functionality
   - User wants full management system

5. ❌ **Desktop Design Only**
   - Current dashboard is desktop layout
   - No mobile-friendly version
   - Need separate mobile design

---

## ✅ What Was Fixed (Just Now)

1. ✅ **Removed Dummy Mentor Data**
   - Replaced hardcoded list with info message
   - Shows: "Mentor akan ditampilkan dari database setelah Anda menambahkan mentor baru"
   - Now shows "Tambah Mentor" button
   - Status: 0 compilation errors

2. ✅ **Removed Dummy Siswa Data**
   - Replaced hardcoded list withinfo message
   - Shows: "Siswa yang sudah diverifikasi akan ditampilkan di sini"
   - Explains workflow: register → pending → verify → active
   - Status: 0 compilation errors

---

## 📋 What Still Needs To Be Done

### Phase 1: Fix Payment Data Flow (CRITICAL)

**Issue**: When siswa transfer payment, data not saved to database

**Solution Steps**:

1. **Payment Creation in Backend**
   - When siswa clicks "Lanjut ke Pembayaran", create payment_transactions record
   - Current flow: Package → Confirmation → VA (no DB insert yet!)
   - Fix: Insert into payment_transactions at "Lanjut ke Pembayaran" step

2. **Backend Endpoint Needed**
   ```
   POST /api/payments
   {
     "user_id": 3,
     "package_id": 1,
     "amount": 4250000,
     "package_name": "Kelas 10 SMA - 1 Semester",
     "payment_method": "bni_va"
   }
   ```
   Response: 
   ```json
   {
     "success": true,
     "va_number": "8008267692142738",
     "payment_id": 1,
     "user_id": 3
   }
   ```

3. **Frontend Update**
   - Call POST /api/payments when siswa confirms package
   - GetVA number from response
   - Pass to virtual_account_page

4. **Database Check**
   - Verify payment_transactions has entry after transfer
   - Query: `SELECT * FROM payment_transactions WHERE user_id = 3;`

---

### Phase 2: Real Mentor Data

**Current State**: Shows "Tambah Mentor Pertama" message

**To Show Real Mentors**:

1. **API Endpoint**
   ```
   GET /api/users/mentor
   Response: [
     {
       "id": 2,
       "nama": "Budi Santoso",
       "email": "budi@gmail.com",
       "subject": "Matematika",
       "status": "active"
     }
   ]
   ```

2. **Frontend Load in initState()**
   ```dart
   Future<void> _loadMentors() async {
     final result = await ApiService.get('/users/mentor');
     setState(() => _mentors = result ?? []);
   }
   ```

3. **Test Steps**:
   - Login admin
   - Go to dropdown "Add Mentor"
   - Create new mentor account
   - Mentors tab should now show this mentor

---

### Phase 3: Real Siswa Data

**Current State**: Shows workflow explanation

**To Show Real Siswa**:

1. **Data Comes From**:
   - Siswa who registered (status = active)
   - After admin verified payment

2. **API Endpoint Needed**
   ```
   GET /api/users/siswa?status=active
   Response: [
     {
       "id": 3,
       "nama": "Siswa Name",
       "email": "siswa@gmail.com",
       "status": "active",
       "package_name": "Kelas 10 SMA - 1 Semester"
     }
   ]
   ```

3. **Process**:
   - Siswa register (status=pending)
   - Siswa pay via VA
   - Admin verifies payment
   - Siswa status changes to active
   - Siswa appears in Siswa tab

---

### Phase 4: Verifikasi Pendaftaran Tab (NEW)

**Needed**: New tab for pending registrations

**Features**:
- Show siswa with status = "pending"
- Admin can approve (change status to active)
- Admin can reject (delete user)
- Shows: nama, email, created_at

**API**:
```
GET /api/users/pending
PUT /api/users/:id/approve
DELETE /api/users/:id/reject
```

---

### Phase 5: CRUD System for Jadwal

**Needed**: Manage schedule/jadwal for students

**Features**:
- Create jadwal (waktu, kelas, mata_pelajaran, mentor)
- Edit jadwal
- Delete jadwal
- List jadwal by date

**Tables Needed**:
```sql
CREATE TABLE jadwal (
  id SERIAL PRIMARY KEY,
  waktu TIME,
  kelas VARCHAR,
  mata_pelajaran VARCHAR,
  mentor_id INT REFERENCES users(id),
  tanggal DATE,
  created_at TIMESTAMP
);
```

---

## 📱 Mobile vs Desktop Layout

### Desktop Layout (Sidebar):
```
┌─────────────────────────────────────────────┐
│ BMC │ Admin Dashboard                    │⋮ │
├──────────┬──────────────────────────────────┤
│ Dashboard│                                   │
│ Verifikasi
│ Pembayaran│ [Active Content]                 │
│ Siswa    │                                   │
│ Mentor   │                                   │
│ Jadwal   │                                   │
│          │                                   │
│ [Logout] │                                   │
└──────────┴──────────────────────────────────┘
```

### Mobile Layout (Bottom Navigation):
```
┌──────────────────────┐
│ Admin Dashboard  │⋮ │
├──────────────────────┤
│                      │
│  [Active Content]    │
│                      │
├──────────────────────┤
│ 📊 📋 💰 👥 👨‍🏫 📅 │
│ D  V  P  S  M   J   │
└──────────────────────┘
```

**Design Recommendation**:
- Desktop: Sidebar (persistent)
- Mobile: Bottom navigation (swipeable)
- Responsive: Hide sidebar on width < 900px
- Use BottomNavigationBar for mobile

---

## 🔄 Complete User Journey

### Siswa Flow:
```
1. Siswa Register
   ├─ nama, email, password
   ├─ phone_number (for WhatsApp)
   └─ status = 'pending' in database

2. Select Package
   ├─ Choose Kelas 10 - 1 Semester
   └─ Click Lanjut

3. Payment Confirmation
   ├─ Confirm payment amount
   ├─ System creates payment_transactions record ← KEY!
   └─ Get VA number

4. Virtual Account
   ├─ Show countdown (24 hours)
   └─ Transfer to VA

5. Waiting Payment
   ├─ Show "Menunggu Konfirmasi"
   └─ Wait for admin approval

6. (Concurrent: Admin Approves)
   Admin flow:
   ├─ Login to dashboard
   ├─ Go to Pembayaran tab
   ├─ Click Verifikasi Pembayaran
   └─ Update user.status = 'active'
   └─ Send WhatsApp notification

7. Siswa Receives WhatsApp
   ├─ "Pembayaran diverifikasi!"
   └─ Can now login

8. Siswa Login Again
   └─ Redirect to Home Page ✅
```

### Admin Flow:
```
1. Login as admin@gmail.com

2. Dashboard Home
   └─ See stats (Siswa, Mentor, Pembayaran, Jadwal)

3. Tab: Verifikasi Pendaftaran
   ├─ See pending registrasi
   ├─ Approve (status=active)
   └─ Reject (delete user)

4. Tab: Pembayaran
   ├─ See pending payments
   ├─ Click Verifikasi
   └─ Update payment_status=success

5. Tab: Siswa
   ├─ See active siswa
   ├─ Edit siswa (name, class, package)
   ├─ Delete siswa
   └─ CRUD management

6. Tab: Mentor
   ├─ See mentors
   ├─ Click Tambah Mentor
   ├─ Edit/Delete
   └─ CRUD management

7. Tab: Jadwal
   ├─ See jadwal for today
   ├─ Create new jadwal
   ├─ Edit jadwal
   ├─ Delete jadwal
   └─ CRUD management
```

---

## 📊 Database Schema Needed

### payment_transactions (for siswa payment flow)
```sql
CREATE TABLE payment_transactions (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  va_number VARCHAR UNIQUE,
  amount INT,
  payment_method VARCHAR (bni_va, qris),
  payment_status VARCHAR (pending, success, failed),
  package_name VARCHAR,
  transaction_date TIMESTAMP,
  verified_at TIMESTAMP,
  verified_by INT REFERENCES users(id),
  notes TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);
```

### Verify users table has necessary fields:
```sql
-- Should already exist:
- id
- id_role
- nama
- email
- password
- status (pending, active, inactive)
- phone_number (for WhatsApp)
- package_name (current package)
- payment_status

-- Missing? Add these:
ALTER TABLE users ADD COLUMN kelas VARCHAR;
ALTER TABLE users ADD COLUMN subject VARCHAR (for mentor);
ALTER TABLE users ADD COLUMN payment_method VARCHAR;
ALTER TABLE users ADD COLUMN total_payment INT;
```

### jadwal table (new)
```sql
CREATE TABLE jadwal (
  id SERIAL PRIMARY KEY,
  waktu TIME NOT NULL,
  kelas VARCHAR NOT NULL,
  mata_pelajaran VARCHAR NOT NULL,
  mentor_id INT REFERENCES users(id),
  tanggal DATE NOT NULL,
  ruangan VARCHAR,
  created_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🛠️ Backend API Endpoints Needed

| Endpoint | Method | Purpose | Status |
|----------|--------|---------|--------|
| /api/payments | POST | Create payment record | ❌ NEEDED |
| /api/payments | GET | Get all payments | ❌ NEEDED |
| /api/pending-payments | GET | Get pending only | ✅ EXISTS |
| /api/users/pending | GET | Get pending registrations | ❌ NEEDED |
| /api/users/:id/approve | PUT | Approve registration | ❌ NEEDED |
| /api/users/:id/reject | DELETE | Reject registration | ❌ NEEDED |
| /api/users/siswa | GET | Get all siswa (active) | ❌ NEEDED |
| /api/users/mentor | GET | Get all mentors | ❌ NEEDED |
| /api/users/:id | PUT | Edit user | ❌ NEEDED |
| /api/users/:id | DELETE | Delete user | ❌ NEEDED |
| /api/jadwal | GET | Get all jadwal | ❌ NEEDED |
| /api/jadwal | POST | Create jadwal | ❌ NEEDED |
| /api/jadwal/:id | PUT | Edit jadwal | ❌ NEEDED |
| /api/jadwal/:id | DELETE | Delete jadwal | ❌ NEEDED |

---

## 📋 Implementation Roadmap

### Week 1: Fix Data Flow
- [ ] Fix payment insertion to database
- [ ] Test siswa payment → saved to DB
- [ ] Admin see payment in Pembayaran tab

### Week 2: Add Real Data
- [ ] Create mentor fetch from DB
- [ ] Create siswa fetch from DB
- [ ] Test workflow end-to-end

### Week 3: CRUD System
- [ ] Build Verifikasi Pendaftaran tab (CRUD)
- [ ] Build Jadwal management (CRUD)
- [ ] Add Edit/Delete for Siswa tab

### Week 4: Mobile Design
- [ ] Implement responsive layout
- [ ] Bottom navigation for mobile
- [ ] Test on actual devices

### Week 5: Testing & Polish
- [ ] End-to-end testing
- [ ] Bug fixes
- [ ] Performance optimization

---

## 🔑 Critical Success Factors

1. ✅ **Payment Data Must Be Saved** (CRITICAL!)
   - Without this, admin can't see pending payments
   - User can't verify payment flow works

2. ✅ **Real Data From Database** (CRITICAL!)
   - No more dummy data
   - Users see in database what they registered

3. ✅ **CRUD Complete** (HIGH)
   - Admin must manage all data
   - No hardcoded lists

4. ✅ **Mobile Responsive** (HIGH)
   - Works on phones
   - Proper navigation for small screens

5. ✅ **WhatsApp Integration** (MEDIUM)
   - Notification after payment verified
   - Triggered by admin action

---

## 📞 Next Steps

1. **Immediate**: Fix payment data insertion
   - Create POST /api/payments endpoint
   - Verify data saves to database
   - Admin sees it in Pembayaran tab

2. **This Week**: Load real mentor/siswa data
   - Create GET endpoints
   - Test with real database records

3. **Next Week**: CRUD management pages
   - Verifikasi Pendaftaran tab
   - Jadwal management
   - Edit/Delete functionality

4. **Following Week**: Mobile responsive design
   - Bottom navigation
   - Responsive grid

---

**Status**: 
- ✅ Dummy data removed
- ✅ 0 compilation errors
- ❌ Payment flow not integrated
- ❌ Real data endpoints not created
- ❌ CRUD system not built
- ❌ Mobile design not done

**Ready for**: Next phase of implementation

---

**File Modified**: `admin_dashboard_page.dart`
**Last Updated**: April 15, 2026
