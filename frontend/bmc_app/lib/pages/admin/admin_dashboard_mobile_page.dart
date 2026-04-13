import 'package:flutter/material.dart';
import 'package:bmc_app/services/api_service.dart';
import 'package:bmc_app/services/session_service.dart';
import 'admin_verifikasi_pendaftaran_page.dart';

class AdminDashboardMobilePage extends StatefulWidget {
  @override
  State<AdminDashboardMobilePage> createState() =>
      _AdminDashboardMobilePageState();
}

class _AdminDashboardMobilePageState extends State<AdminDashboardMobilePage> {
  int _selectedMenuIndex = 0;

  // Stats
  int _menuggur_verifikasi = 0;
  int _disetujui = 0;
  int _ditolak = 0;
  int _total_siswa = 0;

  // Pending data
  List<dynamic> _pendingRegistrations = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      print("📊 Loading dashboard data...");

      // Get pending registrations
      final pendingRegs = await ApiService.getPendingRegistrations();

      // Calculate stats from pending registrations
      int pending = 0;
      int approved = 0;
      int rejected = 0;
      int total = 0;

      // Parse pending registrations
      List<dynamic> parsedRegs = [];
      if (pendingRegs is List) {
        parsedRegs = pendingRegs;
        for (var reg in parsedRegs) {
          total++;
          String status =
              reg['registration_verified']?.toString().toLowerCase() ?? 'false';
          if (status == 'false' || status == '0') {
            pending++;
          } else if (status == 'true' || status == '1') {
            approved++;
          }
        }
      }

      setState(() {
        _menuggur_verifikasi = pending;
        _disetujui = approved;
        _ditolak = rejected;
        _total_siswa = total;
        _pendingRegistrations = parsedRegs;
      });

      print(
        "✅ Dashboard loaded: Pending=$pending, Approved=$approved, Total=$total",
      );
    } catch (e) {
      print('❌ Error loading dashboard: $e');
      setState(() {
        _menuggur_verifikasi = 0;
        _disetujui = 0;
        _ditolak = 0;
        _total_siswa = 0;
        _pendingRegistrations = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String pageTitle = '';
    switch (_selectedMenuIndex) {
      case 0:
        pageTitle = 'Dashboard';
        break;
      case 1:
        pageTitle = 'Kelola Jadwal';
        break;
      case 2:
        pageTitle = 'Verifikasi Pendaftaran';
        break;
      case 3:
        pageTitle = 'Kelola Mentor';
        break;
      case 4:
        pageTitle = 'Kelola Absensi';
        break;
      case 5:
        pageTitle = 'Kelola Pengumuman';
        break;
      case 6:
        pageTitle = 'Kelola Paket Les';
        break;
      case 7:
        pageTitle = 'Kelola Profil Alumni';
        break;
      default:
        pageTitle = 'Dashboard';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 2,
        title: Row(
          children: [
            Icon(Icons.school, color: Colors.white, size: 24),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'BMC',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Bintang Muda Center',
                  style: TextStyle(color: Colors.blue[100], fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              child: CircleAvatar(
                backgroundColor: Colors.blue,
                child: Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _buildContent(),
    );
  }

  Widget _buildDrawer() {
    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.dashboard, 'label': 'Dashboard', 'index': 0},
      {'icon': Icons.schedule, 'label': 'Kelola Jadwal', 'index': 1},
      {
        'icon': Icons.verified_user,
        'label': 'Verifikasi Pendaftaran',
        'index': 2,
      },
      {'icon': Icons.people, 'label': 'Kelola Mentor', 'index': 3},
      {'icon': Icons.assignment, 'label': 'Kelola Absensi', 'index': 4},
      {'icon': Icons.notifications, 'label': 'Kelola Pengumuman', 'index': 5},
      {'icon': Icons.card_giftcard, 'label': 'Kelola Paket Les', 'index': 6},
      {'icon': Icons.person_4, 'label': 'Kelola Profil Alumni', 'index': 7},
    ];

    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue[700]!, Colors.blue[400]!],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: CircleAvatar(
                    backgroundColor: Colors.blue,
                    radius: 28,
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'admin@gmail.com',
                  style: TextStyle(color: Colors.blue[100], fontSize: 12),
                ),
              ],
            ),
          ),
          // Menu Items
          Expanded(
            child: ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final isSelected = _selectedMenuIndex == item['index'];

                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue[100] : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: Icon(
                      item['icon'] as IconData,
                      color: isSelected ? Colors.blue[700] : Colors.grey[600],
                      size: 24,
                    ),
                    title: Text(
                      item['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.blue[700] : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    selected: isSelected,
                    onTap: () {
                      setState(() => _selectedMenuIndex = item['index'] as int);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
          // Logout button
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red[600], size: 24),
            title: Text(
              'Keluar (Logout)',
              style: TextStyle(
                color: Colors.red[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              _showLogoutConfirmation();
            },
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Keluar'),
          content: Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              child: Text('Batal'),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text('Keluar', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                // Clear session (hapus data login admin)
                await SessionService.clearSession();

                // Close dialog
                Navigator.pop(context);

                // Close drawer
                Navigator.pop(context);

                // Navigate to login page with new design and clear navigation stack
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false, // Remove all previous routes
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent() {
    switch (_selectedMenuIndex) {
      case 0:
        return _buildDashboardContent();
      case 2:
        return _buildVerifikasiPendaftaranContent();
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.construction, size: 64, color: Colors.grey[300]),
              SizedBox(height: 16),
              Text(
                'Menu sedang dikembangkan',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'Silakan kembali ke dashboard',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildDashboardContent() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(
              'Selamat Datang, Admin! 👋',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Pantau dan kelola sistem BMC dari sini',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            SizedBox(height: 24),

            // Stats Grid (2 columns untuk mobile)
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard(
                  'Menunggu\nVerifikasi',
                  _menuggur_verifikasi.toString(),
                  Colors.orange,
                  Icons.pending_actions,
                ),
                _buildStatCard(
                  'Disetujui',
                  _disetujui.toString(),
                  Colors.green,
                  Icons.check_circle,
                ),
                _buildStatCard(
                  'Ditolak',
                  _ditolak.toString(),
                  Colors.red,
                  Icons.cancel,
                ),
                _buildStatCard(
                  'Total\nSiswa',
                  _total_siswa.toString(),
                  Colors.blue,
                  Icons.people,
                ),
              ],
            ),

            SizedBox(height: 24),

            // Quick Actions
            Text(
              'Aksi Cepat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            SizedBox(height: 12),
            _buildQuickActionButton(
              'Verifikasi Pendaftaran Siswa',
              Icons.verified_user,
              Colors.orange,
              () {
                setState(() => _selectedMenuIndex = 2);
              },
            ),
            SizedBox(height: 10),
            _buildQuickActionButton(
              'Lihat Dashboard Lengkap',
              Icons.dashboard,
              Colors.blue,
              () {
                _loadDashboardData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifikasiPendaftaranContent() {
    return AdminVerifikasiPendaftaranMobilePage(onRefresh: _loadDashboardData);
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
      ),
    );
  }
}
