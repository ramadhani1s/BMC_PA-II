import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../services/api_service.dart';
import '../../services/session_service.dart';

class VirtualAccountPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const VirtualAccountPage({Key? key, required this.data}) : super(key: key);

  @override
  State<VirtualAccountPage> createState() => _VirtualAccountPageState();
}

class _VirtualAccountPageState extends State<VirtualAccountPage> {
  bool _isCopied = false;
  String _vaNumber = '8008267692142738';
  DateTime _deadlineTime = DateTime.now().add(const Duration(hours: 24));
  Timer? _countdownTimer;
  Duration _remainingDuration = const Duration(hours: 24);

  @override
  void initState() {
    super.initState();
    print("🔄 [INIT] Virtual Account Page starting...");
    _generatePaymentVA();
  }

  Future<void> _generatePaymentVA() async {
    try {
      // Get user info dari session
      final userId = await SessionService.getCurrentUserId();
      final phoneNumber = await SessionService.getCurrentPhoneNumber();

      print("═══════════════════════════════════════════");
      print("🔍 DEBUG: Virtual Account Page Init");
      print("   User ID: $userId");
      print("   Phone: $phoneNumber");
      print("═══════════════════════════════════════════");

      if (userId == null) {
        print("❌ ERROR: User ID tidak ditemukan di session");
        _setDefaultVA();
        return;
      }

      if (phoneNumber == null || phoneNumber.isEmpty) {
        print(
          "⚠️ WARNING: Phone number tidak ditemukan, menggunakan empty string",
        );
      }

      // Extract price dari package
      final totalPrice = widget.data['totalPrice'] ?? 0;
      final packageName = widget.data['package']?['class'] ?? 'Paket Inti';
      final paymentMethod = widget.data['paymentMethod'] ?? 'bni_va';

      print("📨 Sending GenerateVA Request:");
      print("   User ID: $userId");
      print("   Amount: $totalPrice");
      print("   Package: $packageName");
      print("   Method: $paymentMethod");
      print("   Phone: ${phoneNumber ?? '(empty)'}");

      // Call backend endpoint
      final result = await ApiService.generateVA(
        userId: userId,
        amount: totalPrice,
        packageName: packageName,
        paymentMethod: paymentMethod,
        phoneNumber: phoneNumber ?? '',
      );

      if (result != null) {
        print("✅ SUCCESS: GenerateVA response received!");
        print("   VA Number: ${result['va_number']}");
        print("   Deadline: ${result['deadline']}");

        // Set VA number dan deadline dari response
        setState(() {
          _vaNumber = result['va_number'] ?? '8008267692142738';
          if (result['deadline'] != null) {
            _deadlineTime = DateTime.parse(result['deadline']);
          } else {
            _deadlineTime = DateTime.now().add(const Duration(hours: 24));
          }
          _remainingDuration = _deadlineTime.difference(DateTime.now());
        });

        // Start countdown timer
        _startCountdownTimer();
      } else {
        print("❌ ERROR: GenerateVA returned null");
        _setDefaultVA();
      }
    } catch (e) {
      print("❌ EXCEPTION saat generateVA: ${e.toString()}");
      print("   Stack trace: $e");
      _setDefaultVA();
    }
  }

  void _setDefaultVA() {
    print("⚠️ [DEFAULT] Using default VA values");
    setState(() {
      _vaNumber = widget.data['vaNumber'] ?? '8008267692142738';
      _deadlineTime =
          widget.data['deadline'] ??
          DateTime.now().add(const Duration(hours: 24));
      if (_deadlineTime is String) {
        _deadlineTime = DateTime.parse(_deadlineTime as String);
      }
      _remainingDuration = _deadlineTime.difference(DateTime.now());
    });
    _startCountdownTimer();
  }

  void _startCountdownTimer() {
    // Cancel existing timer jika ada
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingDuration = _deadlineTime.difference(DateTime.now());
        if (_remainingDuration.isNegative) {
          timer.cancel();
          _remainingDuration = Duration.zero;
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) {
      return '00:00:00';
    }
    int hours = duration.inHours;
    int minutes = duration.inMinutes.remainder(60);
    int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _copyVANumber() {
    Clipboard.setData(ClipboardData(text: _vaNumber));
    setState(() => _isCopied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nomor VA berhasil disalin'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.data['totalPrice'] ?? 0;
    final paymentMethod = widget.data['paymentMethod'] ?? 'bni_va';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ORANGE HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFF57C00),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(0),
                  bottomRight: Radius.circular(0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'BNI Virtual Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          // Kembali ke login dengan menghapus session
                          await SessionService.clearSession();
                          if (mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                              (route) => false,
                            );
                          }
                        },
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Transfer ke nomor VA untuk menyelesaikan pembayaran',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            // BODY
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // COUNTDOWN
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFB74D),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              color: Color(0xFFFFA726),
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Selesaikan pembayaran dalam',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDuration(_remainingDuration),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFFA726),
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // NOMOR VIRTUAL ACCOUNT
                      const Text(
                        '= Nomor Virtual Account',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF57C00),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'BNI Virtual Account',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _vaNumber,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: _copyVANumber,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isCopied ? Icons.check : Icons.copy,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isCopied
                                          ? 'Tersalin!'
                                          : 'Salin Nomor VA',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // TOTAL PEMBAYARAN
                      const Text(
                        '🏦 Total Pembayaran',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Paket: ${widget.data['package']['class']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'Rp ${totalPrice ~/ 1000000}.000.000',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // CARA PEMBAYARAN
                      const Text(
                        '📋 Cara Pembayaran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // BNI Mobile Banking
                      _buildPaymentMethod(
                        title: 'BNI Mobile Banking',
                        steps: [
                          'Buka aplikasi BNI Mobile Banking',
                          'Pilih menu "Transfer"',
                          'Pilih "Virtual Account Billing"',
                          'Masukkan nomor VA: $_vaNumber',
                          'Masukkan nominal pembayaran',
                          'Konfirmasi dan selesaikan transaksi',
                        ],
                      ),
                      const SizedBox(height: 14),
                      // ATM BNI
                      _buildPaymentMethod(
                        title: 'ATM BNI',
                        steps: [
                          'Masukkan kartu ATM dan PIN',
                          'Pilih menu "Menu Lainnya"',
                          'Pilih "Transfer"',
                          'Pilih "Rekening Tabungan BNI"',
                          'Masukkan nomor VA: $_vaNumber',
                          'Masukkan nominal pembayaran',
                          'Konfirmasi dan selesaikan transaksi',
                        ],
                      ),
                      const SizedBox(height: 24),
                      // PENTING
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFB74D),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Color(0xFFF57C00),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Penting!',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFF57C00),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              '• Transfer harus sesuai nominal yang tertera\n'
                              '• Pembayaran akan otomatis terverifikasi\n'
                              '• Nomor VA berlaku untuk 1x transaksi\n'
                              '• Jika melebihi batas waktu, transaksi akan dibatalkan',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF5D4037),
                                height: 1.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            // BUTTON SELESAI TRANSFER
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/waiting-payment');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Saya Sudah Transfer',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod({
    required String title,
    required List<String> steps,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(
            steps.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
