# 🛠️ IMPLEMENTATION ROADMAP - NEXT STEPS

## 🎯 Critical Path (Priority Order)

### PHASE 1: Fix Payment Persistence (HIGHEST PRIORITY) ✅
**Status**: Ready to implement
**Estimated Time**: 2-3 hours

#### 1.1 Backend: Add POST /api/payment-transaction Endpoint
**File**: `backend/payment.go`

Create new endpoint:
```go
// POST /api/payment-transaction
// Creates a payment transaction record when siswa initiates payment

router.POST("/api/payment-transaction", PaymentTransactionCreate)

func PaymentTransactionCreate(c *gin.Context) {
  type PaymentRequest struct {
    UserID       int    `json:"user_id" binding:"required"`
    PackageName  string `json:"package_name" binding:"required"`
    Amount       float64 `json:"amount" binding:"required"`
    VANumber     string `json:"va_number" binding:"required"`
  }
  
  var req PaymentRequest
  if err := c.BindJSON(&req); err != nil {
    c.JSON(400, gin.H{"error": "Invalid request"})
    return
  }
  
  // Insert into payment_transactions table
  stmt := `INSERT INTO payment_transactions 
           (user_id, amount, transaction_date, status, package_name, va_number)
           VALUES ($1, $2, NOW(), 'pending', $3, $4)`
  
  err := db.Exec(stmt, req.UserID, req.Amount, req.PackageName, req.VANumber).Error
  
  if err != nil {
    c.JSON(500, gin.H{"error": "Database error"})
    return
  }
  
  c.JSON(200, gin.H{
    "success": true,
    "message": "Payment transaction recorded"
  })
}
```

**What It Does**:
- Receives payment intent from frontend
- Stores in payment_transactions table
- Status starts as 'pending'
- Timestamp recorded automatically

**Database**: Writes to `payment_transactions` table

#### 1.2 Frontend: Call New Endpoint
**File**: `frontend/bmc_app/lib/pages/siswa/payment_confirmation_page.dart`

When user clicks "Lanjut ke Pembayaran" button, call API:
```dart
Future<void> _initiatePayment() async {
  try {
    final response = await http.post(
      Uri.parse('http://localhost:8000/api/payment-transaction'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'user_id': user.id,
        'package_name': selectedPackage.name,
        'amount': selectedPackage.amount,
        'va_number': generateVANumber(), // Generate unique VA
      }),
    );
    
    if (response.statusCode == 200) {
      // Success! Go to VA page
      Navigator.pushNamed(context, '/virtual-account', arguments: {
        'va_number': generatedVA,
        'amount': selectedPackage.amount,
      });
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e'))
    );
  }
}
```

**What It Does**:
- Captures payment initiation
- Sends to backend
- Stores in database immediately
- Prevents payment loss

**Test With**: Take siswa through registration → payment → check database

---

### PHASE 2: Create CRUD Pages (4-5 hours)

#### 2.1 Siswa Management Page
**File to Create**: `frontend/bmc_app/lib/pages/admin/siswa_management_page.dart`

**Features Needed**:
- List all siswa (from GET /api/siswa/all)
- Add siswa button → Create form
- Edit button on each siswa → Edit form
- Delete button → Confirmation dialog
- Search/filter by name or status
- Pagination if many siswa

**UI Layout** (Mobile):
```
[Search box]
[+ Tambah Siswa Button]

Card 1:
├─ Nama Siswa 1
├─ email@gmail.com
├─ Kelas 10
├─ Status: Active
└─ [Edit] [Hapus]

Card 2: ...
```

**API Calls Needed**:
- GET /api/siswa/all
- POST /api/siswa
- PUT /api/siswa/:id
- DELETE /api/siswa/:id

#### 2.2 Verifikasi Pendaftaran Page
**File to Create**: `frontend/bmc_app/lib/pages/admin/verifikasi_pendaftaran_page.dart`

**Features Needed**:
- List pending siswa only (status='pending')
- Show: Name, Email, Kelas, Registration date
- Approve button → Update status to 'verified'
- Reject button → Update status to 'rejected'
- View details modal
- Auto-refresh to load new pending registrations

**UI Layout** (Mobile):
```
Card 1 (Pending):
├─ Nama Siswa (NEW)
├─ email@gmail.com
├─ Kelas 10
├─ Registered: 2 hours ago
├─ [View Details]
└─ [Terima] [Tolak]

Card 2 (Pending): ...
```

**API Calls Needed**:
- GET /api/siswa/pending (or filter from /api/siswa/all)
- PUT /api/siswa/:id/status (update to verified/rejected)

#### 2.3 Jadwal Management Page
**File to Create**: `frontend/bmc_app/lib/pages/admin/jadwal_management_page.dart`

**Features Needed**:
- Show jadwal for today (from GET /api/jadwal/today)
- Create jadwal → Form with time, kelas, mentor, subject
- Edit jadwal → Modify time, mentor, etc
- Delete jadwal → Remove from schedule
- Search by mentor or kelas
- Color-coded by mentor or subject

**UI Layout** (Mobile):
```
[Search/Filter box]
[+ Tambah Jadwal Button]

Card 1:
├─ 08:00 - 10:00
├─ Matematika (Kelas 10A)
├─ Mentor: Budi Santoso
└─ [Edit] [Hapus]

Card 2: ...
```

**API Calls Needed**:
- GET /api/jadwal/today (or all jadwal)
- POST /api/jadwal
- PUT /api/jadwal/:id
- DELETE /api/jadwal/:id

---

### PHASE 3: Create Backend CRUD Endpoints (3-4 hours)

#### 3.1 Siswa Endpoints
**File**: `backend/main.go`

Add these endpoints:

```go
// GET /api/siswa/all - List all siswa
router.GET("/api/siswa/all", GetAllSiswa)

// POST /api/siswa - Create new siswa
router.POST("/api/siswa", CreateSiswa)

// PUT /api/siswa/:id - Edit siswa
router.PUT("/api/siswa/:id", UpdateSiswa)

// DELETE /api/siswa/:id - Delete siswa (soft delete)
router.DELETE("/api/siswa/:id", DeleteSiswa)
```

#### 3.2 Verifikasi Endpoints
**File**: `backend/main.go`

Add verification endpoints:

```go
// GET /api/siswa/pending - Get siswa pending verification
router.GET("/api/siswa/pending", GetPendingSiswa)

// PUT /api/siswa/:id/verify - Verify siswa
router.PUT("/api/siswa/:id/verify", VerifySiswa)

// PUT /api/siswa/:id/reject - Reject siswa
router.PUT("/api/siswa/:id/reject", RejectSiswa)
```

#### 3.3 Jadwal Endpoints
**File**: `backend/main.go`

Add schedule endpoints:

```go
// GET /api/jadwal - Get all schedules
router.GET("/api/jadwal", GetJadwal)

// GET /api/jadwal/today - Get today's schedule
router.GET("/api/jadwal/today", GetJadwalToday)

// POST /api/jadwal - Create schedule
router.POST("/api/jadwal", CreateJadwal)

// PUT /api/jadwal/:id - Edit schedule
router.PUT("/api/jadwal/:id", UpdateJadwal)

// DELETE /api/jadwal/:id - Delete schedule
router.DELETE("/api/jadwal/:id", DeleteJadwal)
```

**Database Schema Needed**:
```sql
CREATE TABLE jadwal (
  id SERIAL PRIMARY KEY,
  mentor_id INT REFERENCES users(id),
  kelas_name VARCHAR(50),
  subject VARCHAR(100),
  start_time TIME,
  end_time TIME,
  jadwal_date DATE,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

---

### PHASE 4: Connect Dashboard to APIs (2-3 hours)

#### 4.1 Update Mentors Tab
**File**: `frontend/bmc_app/lib/pages/admin/admin_dashboard_page.dart`

Replace `_buildMentorsTab()`:

```dart
Future<List<Mentor>> _loadMentors() async {
  final response = await http.get(
    Uri.parse('http://localhost:8000/api/mentors/all'),
    headers: {'Authorization': 'Bearer $token'},
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body) as List;
    return data.map((m) => Mentor.fromJson(m)).toList();
  }
  throw Exception('Failed to load mentors');
}

Widget _buildMentorsTab() {
  return FutureBuilder<List<Mentor>>(
    future: _loadMentors(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return Center(child: CircularProgressIndicator());
      }
      
      if (snapshot.hasError) {
        return Center(child: Text('Error: ${snapshot.error}'));
      }
      
      final mentors = snapshot.data ?? [];
      
      return ListView.builder(
        itemCount: mentors.length,
        itemBuilder: (context, index) {
          final mentor = mentors[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(mentor.name),
              subtitle: Text(mentor.subject),
              trailing: PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(child: Text('Edit')),
                  PopupMenuItem(child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
```

#### 4.2 Update Siswa Tab
**File**: `frontend/bmc_app/lib/pages/admin/admin_dashboard_page.dart`

Replace `_buildSiswaTab()` similarly

#### 4.3 Add Bottom Navigation
**File**: `frontend/bmc_app/lib/pages/admin/admin_dashboard_page.dart`

Add bottom nav bar for mobile:

```dart
@override
Widget build(BuildContext context) {
  return WillPopScope(
    onWillPop: () async => false,
    child: Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _buildContent(), // Content based on selected tab
      bottomNavigationBar: MediaQuery.of(context).size.width <= 900
        ? BottomNavigationBar(
            currentIndex: _selectedTabIndex,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
              BottomNavigationBarItem(icon: Icon(Icons.check), label: 'Verifikasi'),
              BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Pembayaran'),
              BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Siswa'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Mentor'),
              BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Jadwal'),
            ],
            onTap: (index) {
              setState(() => _selectedTabIndex = index);
            },
          )
        : null,
    ),
  );
}
```

---

### PHASE 5: Add Desktop Sidebar (1-2 hours)

**File**: `frontend/bmc_app/lib/pages/admin/admin_dashboard_page.dart`

Wrap content in ResponsiveLayout:

```dart
@override
Widget build(BuildContext context) {
  final isMobile = MediaQuery.of(context).size.width <= 900;
  
  if (isMobile) {
    // Mobile: Use bottom nav (PHASE 4)
    return MobileLayout();
  } else {
    // Desktop: Use sidebar
    return DesktopLayout();
  }
}

Widget DesktopLayout() {
  return Row(
    children: [
      // Sidebar (250px)
      NavigationRail(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (value) {
          setState(() => _selectedTabIndex = value);
        },
        destinations: [
          NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Dashboard')),
          NavigationRailDestination(icon: Icon(Icons.check), label: Text('Verifikasi')),
          // ... more items
        ],
      ),
      // Main content
      Expanded(child: _buildContent()),
    ],
  );
}
```

---

## 📊 Timeline & Effort

| Phase | Task | Time | Priority |
|-------|------|------|----------|
| 1 | Fix Payment Persistence | 2-3h | 🔴 CRITICAL |
| 2 | Create CRUD Pages | 4-5h | 🟠 IMPORTANT |
| 3 | Backend CRUD Endpoints | 3-4h | 🟠 IMPORTANT |
| 4 | Connect Dashboard APIs | 2-3h | 🟡 NEEDED |
| 5 | Desktop Sidebar | 1-2h | 🟢 NICE-TO-HAVE |
| | **TOTAL** | **12-17h** | |

---

## 🎯 Recommended Implementation Order

1. **Start**: Phase 1 (Payment fix) - UNBLOCKS TESTING
2. **Parallel**: Phase 3 (Backend endpoints) - NEEDED FOR PAGES
3. **Then**: Phase 2 (CRUD pages) - USERS NEED FUNCTIONALITY
4. **Polish**: Phase 4 (Dashboard APIs) - QUALITY IMPROVEMENT
5. **Last**: Phase 5 (Sidebar) - NICE-TO-HAVE

---

## 📋 Success Criteria

**Phase 1 ✅**:
- [ ] POST /api/payment-transaction endpoint created
- [ ] Frontend calls it when siswa clicks "Lanjut"
- [ ] Database shows entry in payment_transactions
- [ ] Admin can see new pending payments in dashboard

**Phase 2 ✅**:
- [ ] Siswa management page creatable/editable/deletable
- [ ] Verifikasi page shows pending, can approve/reject
- [ ] Jadwal page shows schedule, can CRUD

**Phase 3 ✅**:
- [ ] All 8 CRUD endpoints implemented
- [ ] Error handling with proper status codes
- [ ] Authorization checks (admin only)

**Phase 4 ✅**:
- [ ] Mentors tab shows real data from API
- [ ] Siswa tab shows real data from API
- [ ] Dashboard stats update automatically

**Phase 5 ✅**:
- [ ] Desktop layout responsive and usable
- [ ] Mobile layout clean and fast
- [ ] All transitions smooth

---

## 🚀 Start Now

**First action**: 
1. Read this document
2. Implement Phase 1 (payment endpoint)
3. Test with Postman
4. Verify database entry
5. Move to Phase 3 (endpoints)
6. Build Phase 2 (pages)
7. Polish Phase 4 (APIs)
8. Add Phase 5 (sidebar)

**Ask for help at each phase!**
