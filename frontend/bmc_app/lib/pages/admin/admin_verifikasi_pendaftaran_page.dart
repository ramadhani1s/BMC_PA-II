import 'package:flutter/material.dart';
import 'package:bmc_app/services/api_service.dart';

class AdminVerifikasiPendaftaranMobilePage extends StatefulWidget {
  final Function? onRefresh;

  const AdminVerifikasiPendaftaranMobilePage({Key? key, this.onRefresh})
    : super(key: key);

  @override
  State<AdminVerifikasiPendaftaranMobilePage> createState() =>
      _AdminVerifikasiPendaftaranMobilePageState();
}

class _AdminVerifikasiPendaftaranMobilePageState
    extends State<AdminVerifikasiPendaftaranMobilePage> {
  List<dynamic> _pendingRegistrations = [];
  int _menunggu = 0;
  int _disetujui = 0;
  int _ditolak = 0;
  bool _isLoading = true;
  Map<int, bool> _paymentVerifying = {}; // Track payment verification per user
  Map<int, bool> _paymentVerified =
      {}; // Track payment verified status per user

  @override
  void initState() {
    super.initState();
    _loadPendingRegistrations();
  }

  Future<void> _loadPendingRegistrations() async {
    try {
      setState(() => _isLoading = true);

      final regs = await ApiService.getPendingRegistrations();

      print("📋 Loaded registrations: ${regs.length}");

      int menunggu = 0;
      int disetujui = 0;
      int ditolak = 0;

      for (var reg in regs) {
        print(
          "   User: ${reg['nama']}, Status: ${reg['status']}, Verified: ${reg['registration_verified']}",
        );

        String status = reg['status']?.toString().toLowerCase() ?? 'pending';
        bool verified =
            reg['registration_verified'] == true ||
            reg['registration_verified'] == 1 ||
            reg['registration_verified'].toString() == 'true' ||
            reg['registration_verified'].toString() == '1';

        if (verified) {
          disetujui++;
        } else {
          menunggu++;
        }
      }

      setState(() {
        _pendingRegistrations = regs;
        _menunggu = menunggu;
        _disetujui = disetujui;
        _ditolak = ditolak;
        _isLoading = false;
      });

      print(
        "✅ Stats: Menunggu=$menunggu, Disetujui=$disetujui, Ditolak=$ditolak",
      );
    } catch (e) {
      print("❌ Error loading registrations: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _approveRegistration(dynamic userId, String email) async {
    try {
      // Convert userId to string safely
      String userIdStr = userId.toString();
      print("✅ Approving user ID: $userIdStr");

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Memproses verifikasi..."),
              ],
            ),
          ),
        ),
      );

      final result = await ApiService.approveRegistration(userIdStr);

      Navigator.pop(context); // Close loading dialog

      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ Pendaftaran siswa $email berhasil disetujui!"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Reload data
        await _loadPendingRegistrations();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Gagal menyetujui pendaftaran"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog if still open
      print("❌ Error approving: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _verifyPayment(dynamic userId, String email, String nama) async {
    try {
      // Convert userId to string safely
      String userIdStr = userId.toString();
      print("💳 Verifying payment for user ID: $userIdStr");

      setState(() {
        _paymentVerifying[userIdStr.hashCode] = true;
      });

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Memverifikasi pembayaran..."),
              ],
            ),
          ),
        ),
      );

      // Call complete-payment endpoint
      final result = await ApiService.completePayment(userIdStr);

      Navigator.pop(context); // Close loading dialog

      if (result) {
        setState(() {
          _paymentVerified[userIdStr.hashCode] = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "✅ Pembayaran siswa $email berhasil diverifikasi!\n🔔 WhatsApp notifikasi sudah dikirim ke nomor terdaftar.",
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Reload data
        await _loadPendingRegistrations();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Gagal memverifikasi pembayaran"),
            backgroundColor: Colors.red,
          ),
        );
      }

      setState(() {
        _paymentVerifying[userIdStr.hashCode] = false;
      });
    } catch (e) {
      Navigator.pop(context); // Close loading dialog if still open
      print("❌ Error verifying payment: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
      setState(() {
        _paymentVerifying.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadPendingRegistrations,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Header
            Text(
              '📝 Verifikasi Pendaftaran',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Verifikasi pendaftaran siswa baru dan pembayaran',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            SizedBox(height: 16),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatBox('Menunggu', _menunggu, Colors.orange),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildStatBox('Disetujui', _disetujui, Colors.green),
                ),
                SizedBox(width: 12),
                Expanded(child: _buildStatBox('Ditolak', _ditolak, Colors.red)),
              ],
            ),

            SizedBox(height: 20),

            // Title
            Text(
              'Daftar Pendaftaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),

            // Loading or Empty State
            if (_isLoading)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_pendingRegistrations.isEmpty)
              Container(
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.checklist, size: 48, color: Colors.green),
                    SizedBox(height: 12),
                    Text(
                      'Tidak ada pendaftaran yang menunggu',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              )
            else
              // List of registrations
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _pendingRegistrations.length,
                itemBuilder: (context, index) {
                  final siswa = _pendingRegistrations[index];
                  bool isVerified =
                      siswa['registration_verified'] == true ||
                      siswa['registration_verified'] == 1 ||
                      siswa['registration_verified'].toString() == 'true';

                  return _buildRegistrationCard(siswa, isVerified);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, int value, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildRegistrationCard(Map<String, dynamic> siswa, bool isVerified) {
    String status = siswa['status'] ?? 'pending';
    bool isPending = status.toLowerCase() == 'pending' && !isVerified;
    dynamic userId = siswa['id'];
    String userIdStr = userId.toString();
    bool isVerifyingPayment = _paymentVerifying[userIdStr.hashCode] ?? false;
    bool isPaymentVerified = _paymentVerified[userIdStr.hashCode] ?? false;

    // Check if user status is 'active' (means payment verified from database)
    bool paymentVerifiedFromDB = status.toLowerCase() == 'active';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPending
              ? Colors.orange.withOpacity(0.3)
              : isVerified
              ? Colors.green.withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and status
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue[600]!, Colors.blue[400]!],
                    ),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Center(
                    child: Text(
                      (siswa['nama'] ?? 'S')[0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        siswa['nama'] ?? 'N/A',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        siswa['email'] ?? 'N/A',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPending ? Colors.orange[100] : Colors.green[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isPending ? 'Menunggu' : 'Disetujui',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isPending ? Colors.orange[700] : Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailRow('📱', siswa['phone_number'] ?? 'N/A'),
                      SizedBox(height: 4),
                      _detailRow('🏫', siswa['asal_sekolah'] ?? 'N/A'),
                      SizedBox(height: 4),
                      _detailRow('📚', siswa['kelas'] ?? 'N/A'),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),

            // Action Buttons
            if (isPending)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.check, size: 16),
                      label: Text('✓ Setuju'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () =>
                          _approveRegistration(siswa['id'], siswa['email']),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.close, size: 16),
                      label: Text('✕ Tolak'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        // TODO: Implement reject
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Fitur penolakan segera hadir"),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )
            else if (isVerified)
              // DUAL VERIFICATION STATUS - Registration & Payment
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step 1: Verifikasi Pendaftaran
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      border: Border.all(color: Colors.green[300]!, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Verifikasi Pendaftaran',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green[700],
                                ),
                              ),
                              Text(
                                'Telah disetujui',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.green[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '✓',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12),

                  // Step 2: Verifikasi Pembayaran Paket Les
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: paymentVerifiedFromDB || isPaymentVerified
                          ? Colors.green[50]
                          : Colors.blue[50],
                      border: Border.all(
                        color: paymentVerifiedFromDB || isPaymentVerified
                            ? Colors.green[300]!
                            : Colors.blue[300]!,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color:
                                    paymentVerifiedFromDB || isPaymentVerified
                                    ? Colors.green
                                    : Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                paymentVerifiedFromDB || isPaymentVerified
                                    ? Icons.check
                                    : Icons.payment,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Verifikasi Pembayaran Paket Les',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          paymentVerifiedFromDB ||
                                              isPaymentVerified
                                          ? Colors.green[700]
                                          : Colors.blue[700],
                                    ),
                                  ),
                                  Text(
                                    paymentVerifiedFromDB || isPaymentVerified
                                        ? 'Telah diverifikasi'
                                        : 'Menunggu verifikasi',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color:
                                          paymentVerifiedFromDB ||
                                              isPaymentVerified
                                          ? Colors.green[600]
                                          : Colors.blue[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (paymentVerifiedFromDB || isPaymentVerified)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[100],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '✓',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (!(paymentVerifiedFromDB || isPaymentVerified)) ...[
                          SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: isVerifyingPayment
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Icon(Icons.verified_user_rounded, size: 16),
                              label: Text(
                                isVerifyingPayment
                                    ? 'Memverifikasi...'
                                    : 'Verifikasi Sekarang',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[600],
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                disabledBackgroundColor: Colors.blue
                                    .withOpacity(0.5),
                              ),
                              onPressed: isVerifyingPayment
                                  ? null
                                  : () => _verifyPayment(
                                      siswa['id'],
                                      siswa['email'],
                                      siswa['nama'],
                                    ),
                            ),
                          ),
                          SizedBox(height: 8),
                        ] else ...[
                          SizedBox(height: 8),
                        ],
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: paymentVerifiedFromDB || isPaymentVerified
                                ? Colors.green[50]
                                : Colors.blue[50],
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: paymentVerifiedFromDB || isPaymentVerified
                                  ? Colors.green[200]!
                                  : Colors.blue[200]!,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                paymentVerifiedFromDB || isPaymentVerified
                                    ? Icons.check_circle
                                    : Icons.info_rounded,
                                size: 14,
                                color:
                                    paymentVerifiedFromDB || isPaymentVerified
                                    ? Colors.green[600]
                                    : Colors.blue[600],
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  paymentVerifiedFromDB || isPaymentVerified
                                      ? '✓ Siswa sudah menerima notifikasi WhatsApp'
                                      : '📲 Siswa akan menerima notifikasi WhatsApp setelah verifikasi',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color:
                                        paymentVerifiedFromDB ||
                                            isPaymentVerified
                                        ? Colors.green[600]
                                        : Colors.blue[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String icon, String value) {
    return Row(
      children: [
        Text(icon),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
