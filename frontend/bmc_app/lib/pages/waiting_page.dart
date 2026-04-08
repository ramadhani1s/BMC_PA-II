import 'package:flutter/material.dart';
import '../services/api_service.dart';

class WaitingPage extends StatefulWidget {
  final String email;

  const WaitingPage({Key? key, required this.email}) : super(key: key);

  @override
  _WaitingPageState createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    startChecking();
  }

  void startChecking() async {
    while (!_isDisposed) {
      await Future.delayed(const Duration(seconds: 5));

      if (_isDisposed) break;

      String? status = await ApiService.checkStatus(widget.email);

      print("STATUS SEKARANG: $status");

      if (status == "active") {
        if (!_isDisposed && mounted) {
          Navigator.pushReplacementNamed(context, '/siswa');
        }
        break;
      }

      if (status == "rejected") {
        if (!_isDisposed && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Akun ditolak oleh admin")),
          );
          Navigator.pop(context); // kembali ke login
        }
        break;
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              "Menunggu verifikasi admin...",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              "Mohon tunggu sebentar",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}