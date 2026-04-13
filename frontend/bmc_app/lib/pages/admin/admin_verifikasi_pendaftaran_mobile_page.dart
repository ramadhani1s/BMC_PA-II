import 'package:flutter/material.dart';
import 'package:bmc_app/services/api_service.dart';

class AdminVerifikasiPendaftaranMobilePage extends StatefulWidget {
  @override
  State<AdminVerifikasiPendaftaranMobilePage> createState() =>
      _AdminVerifikasiPendaftaranMobilePageState();
}

class _AdminVerifikasiPendaftaranMobilePageState
    extends State<AdminVerifikasiPendaftaranMobilePage> {
  List<dynamic> _pendingRegistrations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingRegistrations();
  }

  Future<void> _loadPendingRegistrations() async {
    try {
      setState(() => _isLoading = true);
      final data = await ApiService.getPendingRegistrations();
      setState(() => _pendingRegistrations = data);
      print("✅ Loaded ${data.length} pending registrations");
    } catch (e) {
      print('❌ Error loading registrations: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Verifikasi Pendaftaran'),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _pendingRegistrations.isEmpty
          ? _buildEmptyState()
          : _buildRegistrationList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, size: 64, color: Colors.green),
          SizedBox(height: 16),
          Text(
            '✅ Semua pendaftaran sudah diverifikasi!',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Tidak ada siswa baru yang menunggu verifikasi',
            style: TextStyle(color: Colors.grey, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationList() {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: _pendingRegistrations.length,
      itemBuilder: (context, index) {
        final registration = _pendingRegistrations[index];
        return _buildRegistrationCard(registration);
      },
    );
  }

  Widget _buildRegistrationCard(dynamic registration) {
    return GestureDetector(
      onTap: () {
        _showDetailDialog(registration);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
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
              // Header row: Name + Status badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          registration['nama'] ?? 'Nama Tidak Tersedia',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          registration['email'] ?? '',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '⏳ Menunggu',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              // Info: Sekolah + Kelas
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${registration['kelas'] ?? 'Kelas'} • ${registration['sekolah'] ?? 'Sekolah'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'No. WA: ${registration['phone_number'] ?? '-'}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.check, size: 16),
                      label: Text('Setuju'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        _approveRegistration(registration);
                      },
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.close, size: 16),
                      label: Text('Tolak'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        _rejectRegistration(registration);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailDialog(dynamic registration) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Pendaftaran',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),

                  // Data Siswa
                  _buildDetailSection(
                    title: '👤 Data Siswa',
                    items: [
                      {'label': 'Nama', 'value': registration['nama'] ?? '-'},
                      {'label': 'Email', 'value': registration['email'] ?? '-'},
                      {
                        'label': 'No. WhatsApp',
                        'value': registration['phone_number'] ?? '-',
                      },
                      {'label': 'Kelas', 'value': registration['kelas'] ?? '-'},
                      {
                        'label': 'Sekolah',
                        'value': registration['sekolah'] ?? '-',
                      },
                      {
                        'label': 'Alamat',
                        'value': registration['alamat_siswa'] ?? '-',
                      },
                    ],
                  ),
                  SizedBox(height: 16),

                  // Data Ayah
                  _buildDetailSection(
                    title: '👨‍💼 Data Ayah',
                    items: [
                      {
                        'label': 'Nama',
                        'value': registration['nama_ayah'] ?? '-',
                      },
                      {
                        'label': 'Pekerjaan',
                        'value': registration['pekerjaan_ayah'] ?? '-',
                      },
                      {
                        'label': 'No. WhatsApp',
                        'value': registration['phone_ayah'] ?? '-',
                      },
                      {
                        'label': 'Alamat',
                        'value': registration['alamat_ayah'] ?? '-',
                      },
                    ],
                  ),
                  SizedBox(height: 16),

                  // Data Ibu
                  _buildDetailSection(
                    title: '👩‍💼 Data Ibu',
                    items: [
                      {
                        'label': 'Nama',
                        'value': registration['nama_ibu'] ?? '-',
                      },
                      {
                        'label': 'Pekerjaan',
                        'value': registration['pekerjaan_ibu'] ?? '-',
                      },
                      {
                        'label': 'No. WhatsApp',
                        'value': registration['phone_ibu'] ?? '-',
                      },
                      {
                        'label': 'Alamat',
                        'value': registration['alamat_ibu'] ?? '-',
                      },
                    ],
                  ),
                  SizedBox(height: 20),

                  // Action buttons di dialog
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            _approveRegistration(registration);
                          },
                          child: Text('✓ Setuju'),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            _rejectRegistration(registration);
                          },
                          child: Text('✕ Tolak'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailSection({
    required String title,
    required List<Map<String, String>> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        SizedBox(height: 8),
        ...items.map((item) {
          return Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    '${item['label']}:',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
                Expanded(
                  child: Text(
                    item['value'] ?? '-',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  void _approveRegistration(dynamic registration) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Verifikasi'),
          content: Text('Terima pendaftaran ${registration['nama']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                Navigator.pop(context);

                // Call API to approve
                final success = await ApiService.approveRegistration(
                  registration['id'].toString(),
                );

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Pendaftaran ${registration['nama']} telah diverifikasi!',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadPendingRegistrations();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Gagal memverifikasi pendaftaran'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text('Terima'),
            ),
          ],
        );
      },
    );
  }

  void _rejectRegistration(dynamic registration) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Penolakan'),
          content: Text('Tolak pendaftaran ${registration['nama']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);

                // Call API to reject
                final success = await ApiService.rejectRegistration(
                  registration['id'].toString(),
                );

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Pendaftaran ${registration['nama']} telah ditolak',
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  _loadPendingRegistrations();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Gagal menolak pendaftaran'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text('Tolak'),
            ),
          ],
        );
      },
    );
  }
}
