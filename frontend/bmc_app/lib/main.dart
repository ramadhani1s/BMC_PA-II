import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/login_register_choice_page.dart';
import 'pages/admin_login_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/register_page.dart';
import 'pages/add_mentor_page.dart';
import 'pages/siswa/siswa_register_page.dart';
import 'pages/siswa/siswa_register_new_page.dart';
import 'pages/siswa/register_success_page.dart';
import 'pages/siswa/package_selection_page.dart';
import 'pages/siswa/payment_confirmation_page.dart';
import 'pages/siswa/virtual_account_page.dart';
import 'pages/siswa/waiting_payment_page.dart';
import 'pages/siswa/materi_page.dart';
import 'pages/siswa/try_out_page.dart';
import 'pages/siswa/siswa_profile_page.dart';
import 'services/session_service.dart';
import 'pages/siswa/siswa_home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BMC App',
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/welcome': (context) => const WelcomePage(),
        '/login-register-choice': (context) => const LoginRegisterChoicePage(),

        // Authentication Routes
        '/login': (context) => LoginPage(),
        '/admin-login': (context) => const AdminLoginPage(),
        '/admin-dashboard': (context) => const AdminDashboardPage(),

        '/register': (context) => const RegisterPage(),
        '/siswa-register': (context) => const SiswaRegisterNewPage(),
        '/register-success': (context) {
          final email = ModalRoute.of(context)?.settings.arguments as String?;
          return RegisSuccessPage(email: email ?? '');
        },

        // Siswa Packages & Payment Flow
        '/packages': (context) => const PackageSelectionPage(),
        '/payment-confirmation': (context) {
          final package =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return PaymentConfirmationPage(package: package ?? {});
        },
        '/virtual-account': (context) {
          final data =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return VirtualAccountPage(data: data ?? {});
        },
        '/waiting-payment': (context) => const WaitingPaymentPage(),

        '/admin': (context) =>
            const AdminDashboardPage(), // Main admin dashboard (verifikasi pembayaran)
        '/add-mentor': (context) => const AddMentorPage(),

        '/mentor': (context) => const MentorPage(),
        '/siswa': (context) => const SiswaHomePage(),
        '/materi': (context) => const MateriPage(),
        '/try-out': (context) => const TryOutPage(),
        '/profile': (context) => const SiswaProfilePage(),
      },
    );
  }
}

// ================= HALAMAN MENTOR =================
class MentorPage extends StatelessWidget {
  const MentorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mentor Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await SessionService.clearSession();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: const Center(
        child: Text("Selamat datang, Mentor!", style: TextStyle(fontSize: 20)),
      ),
    );
  }
}

// ================= HALAMAN SISWA =================
class SiswaPage extends StatelessWidget {
  const SiswaPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Siswa"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await SessionService.clearSession();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: const Center(
        child: Text("Selamat datang, Siswa!", style: TextStyle(fontSize: 20)),
      ),
    );
  }
}
