import 'package:flutter/material.dart';
import 'package:bmc_app/services/api_service.dart';

class AdminVerifikasiPembayaranMobilePage extends StatefulWidget {
  @override
  State<AdminVerifikasiPembayaranMobilePage> createState() =>
      _AdminVerifikasiPembayaranMobilePageState();
}

class _AdminVerifikasiPembayaranMobilePageState
    extends State<AdminVerifikasiPembayaranMobilePage> {
  List<dynamic> _pendingPayments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingPayments();
  }

  Future<void> _loadPendingPayments() async {
    try {
      setState(() => _isLoading = true);
      final data = await ApiService.getPendingPayments();
      setState(() => _pendingPayments = data);
      print("✅ Loaded ${data.length} pending payments");
    } catch (e) {
      print('❌ Error loading payments: $e');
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
        title: Text('Verifikasi Pembayaran Paket'),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _pendingPayments.isEmpty
          ? _buildEmptyState()
          : _buildPaymentList(),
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
            '✅ Semua pembayaran sudah diverifikasi!',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Tidak ada pembayaran yang menunggu verifikasi',
            style: TextStyle(color: Colors.grey, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentList() {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: _pendingPayments.length,
      itemBuilder: (context, index) {
        final payment = _pendingPayments[index];
        return _buildPaymentCard(payment);
      },
    );
  }

  Widget _buildPaymentCard(dynamic payment) {
    return GestureDetector(
      onTap: () {
        _showDetailDialog(payment);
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
                          payment['nama'] ?? 'Nama Tidak Tersedia',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          payment['email'] ?? '',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '⏳ Pending',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              // Info: Package + Amount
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
                      'Paket: ${payment['package_name'] ?? 'Paket'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'VA: ${payment['va_number'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[700],
                        fontFamily: 'monospace',
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Rp ${_formatAmount(payment['amount'] ?? 0)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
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
                      label: Text('Berhasil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        _approvePayment(payment);
                      },
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.close, size: 16),
                      label: Text('Gagal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        _rejectPayment(payment);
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

  void _showDetailDialog(dynamic payment) {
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
                    'Detail Verifikasi Pembayaran',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),

                  // Data Siswa & Pembayaran
                  _buildDetailSection(
                    title: '👤 Data Siswa',
                    items: [
                      {'label': 'Nama', 'value': payment['nama'] ?? '-'},
                      {'label': 'Email', 'value': payment['email'] ?? '-'},
                      {
                        'label': 'No. WhatsApp',
                        'value': payment['phone_number'] ?? '-',
                      },
                    ],
                  ),
                  SizedBox(height: 16),

                  // Data Pembayaran
                  _buildDetailSection(
                    title: '💳 Data Pembayaran',
                    items: [
                      {
                        'label': 'Paket',
                        'value': payment['package_name'] ?? '-',
                      },
                      {
                        'label': 'Jumlah',
                        'value': 'Rp ${_formatAmount(payment['amount'] ?? 0)}',
                      },
                      {
                        'label': 'Metode',
                        'value': payment['payment_method'] ?? 'BNI VA',
                      },
                      {
                        'label': 'VA Number',
                        'value': payment['va_number'] ?? '-',
                      },
                      {
                        'label': 'Status',
                        'value': payment['payment_status'] ?? 'pending',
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
                            _approvePayment(payment);
                          },
                          child: Text('✓ Berhasil'),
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
                            _rejectPayment(payment);
                          },
                          child: Text('✕ Gagal'),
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
                  width: 100,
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

  void _approvePayment(dynamic payment) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Verifikasi'),
          content: Text(
            'Pembayaran ${payment['nama']} sebesar Rp ${_formatAmount(payment['amount'] ?? 0)} diterima?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                Navigator.pop(context);

                // Call API to complete payment
                final success = await ApiService.completePayment(
                  payment['user_id'].toString(),
                );

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Pembayaran ${payment['nama']} berhasil diverifikasi! WhatsApp sudah terkirim.',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadPendingPayments();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Gagal memverifikasi pembayaran'),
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

  void _rejectPayment(dynamic payment) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Penolakan'),
          content: Text('Tolak pembayaran ${payment['nama']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pembayaran telah ditolak'),
                    backgroundColor: Colors.orange,
                  ),
                );
                _loadPendingPayments();
              },
              child: Text('Tolak'),
            ),
          ],
        );
      },
    );
  }

  String _formatAmount(dynamic value) {
    if (value == null) return '0';
    final amount = int.tryParse(value.toString()) ?? 0;
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match.group(1)}.',
    );
  }
}
