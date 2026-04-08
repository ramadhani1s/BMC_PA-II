import 'package:flutter/material.dart';
import '../services/session_service.dart';
import 'welcome_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    checkSession();
  }

  Future<void> checkSession() async {
    // Tampilkan splash selama 3 detik
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final session = await SessionService.getSession();

    if (session["isLoggedIn"] == true) {
      String role = session["role"] ?? "";

      if (role == "admin") {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (role == "mentor") {
        Navigator.pushReplacementNamed(context, '/mentor');
      } else if (role == "siswa") {
        Navigator.pushReplacementNamed(context, '/siswa');
      } else {
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo BMC
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: AssetImage('assets/images/bmc_logo.jpeg'),
                  fit: BoxFit.contain,
                ),
              ),
              child: Image.asset(
                'assets/images/bmc_logo.jpeg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.school,
                    size: 150,
                    color: Color(0xFF1E7BD8),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            // Versi text
            const Text(
              "versi 1.0.0",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
