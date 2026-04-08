import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // BLUE HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 30),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B5E99),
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
                          'Masuk atau Daftar di BMC',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Platform bimbingan belajar terpercaya untuk meraih prestasi terbaik',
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
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⚠️ Persetujuan Orang Tua',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFF9800),
                          width: 1.5,
                        ),
                      ),
                      child: const Text(
                        'Dengan menandatangani formulir ini, saya sebagai orang tua/wali menyatakan bahwa data yang diberikan adalah benar dan saya menyetujui anak saya untuk mengikuti program bimbingan belajar di Bimbel Bintang Muda Center.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5D4037),
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // OPTION 1: Buat Akun Baru (Siswa)
                    _buildOptionCard(
                      icon: Icons.person_add,
                      title: 'Buat Akun Baru',
                      description: 'Daftar sebagai siswa baru dan tunggu persetujuan dari admin',
                      onTap: () {
                        Navigator.pushNamed(context, '/siswa-register');
                      },
                      backgroundColor: const Color(0xFFFFF8E1),
                      borderColor: const Color(0xFFFFB74D),
                      iconColor: const Color(0xFFFFA726),
                    ),
                    const SizedBox(height: 14),
                    // OPTION 2: Sudah Punya Akun (Admin/Mentor/Siswa)
                    _buildOptionCard(
                      icon: Icons.login,
                      title: 'Sudah Punya Akun',
                      description: 'Login dengan akun yang sudah ada (admin, mentor, siswa)',
                      onTap: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      backgroundColor: const Color(0xFFE3F2FD),
                      borderColor: const Color(0xFF2196F3),
                      iconColor: const Color(0xFF1976D2),
                    ),
                    const SizedBox(height: 14),
                    // OPTION 3: Input Mentor (Admin Only)
                    _buildOptionCard(
                      icon: Icons.school,
                      title: 'Input Mentor Baru',
                      description: 'Admin menambahkan mentor baru ke sistem (akses admin)',
                      onTap: () {
                        _showAdminLoginDialog();
                      },
                      backgroundColor: const Color(0xFFE8F5E9),
                      borderColor: const Color(0xFF4CAF50),
                      iconColor: const Color(0xFF2E7D32),
                    ),
                    const SizedBox(height: 40),
                    // Info
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Color(0xFF757575),
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Informasi',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '• Siswa yang mendaftar akan tunggu persetujuan admin\n'
                            '• Admin & Mentor bisa login langsung\n'
                            '• Setiap mentor akan menerima notifikasi via WhatsApp\n'
                            '• Hubungi admin untuk bantuan',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF616161),
                              height: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
    required Color backgroundColor,
    required Color borderColor,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: borderColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.arrow_forward_ios,
              color: borderColor,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _showAdminLoginDialog() {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    bool isPasswordVisible = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            'Login Admin',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: 'Email admin',
                    prefixIcon: const Icon(Icons.mail_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: GestureDetector(
                      onTap: () {
                        setState(() => isPasswordVisible = !isPasswordVisible);
                      },
                      child: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                // Cek kredensial admin (mock)
                if (emailController.text == 'admin@gmail.com' &&
                    passwordController.text == 'admin123') {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/add-mentor');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Email atau password admin salah'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E99),
              ),
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
