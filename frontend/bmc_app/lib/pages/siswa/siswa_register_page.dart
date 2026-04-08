import 'package:flutter/material.dart';

class SiswaRegisterPage extends StatefulWidget {
  const SiswaRegisterPage({Key? key}) : super(key: key);

  @override
  _SiswaRegisterPageState createState() => _SiswaRegisterPageState();
}

class _SiswaRegisterPageState extends State<SiswaRegisterPage> {
  int currentStep = 0;
  double progressValue = 0.25;

  // Data Siswa
  final namaController = TextEditingController();
  final kelasController = TextEditingController();
  final sekolahController = TextEditingController();
  final waController = TextEditingController();
  final alamatController = TextEditingController();

  // Data Ayah
  final namaAyahController = TextEditingController();
  final pekerjaanAyahController = TextEditingController();
  final waAyahController = TextEditingController();
  final alamatAyahController = TextEditingController();

  // Data Ibu
  final namaIbuController = TextEditingController();
  final pekerjaanIbuController = TextEditingController();
  final waIbuController = TextEditingController();
  final alamatIbuController = TextEditingController();

  // Data Login
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final konfirmasiPasswordController = TextEditingController();

  void nextStep() {
    if (currentStep < 3) {
      setState(() {
        currentStep++;
        progressValue = (currentStep + 1) * 0.25;
      });
    } else {
      // Simpan data dan navigasi ke login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
        progressValue = (currentStep + 1) * 0.25;
      });
    }
  }

  String getStepTitle() {
    switch (currentStep) {
      case 0:
        return "Data Siswa & Tanda Tangan";
      case 1:
        return "Data Orang Tua (Ayah)";
      case 2:
        return "Data Orang Tua (Ibu)";
      case 3:
        return "Tanda Tangan Orang Tua & Akun";
      default:
        return "";
    }
  }

  String getStepSubtitle() {
    switch (currentStep) {
      case 0:
        return "Data Siswa & Tanda Tangan";
      case 1:
        return "Data Orang Tua (Ayah)";
      case 2:
        return "Data Orang Tua (Ibu)";
      case 3:
        return "Tanda Tangan Orang Tua & Akun";
      default:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF7070),
        elevation: 0,
        leading: currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: previousStep,
              )
            : null,
        title: const Text("Registrasi Siswa Baru"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getStepSubtitle(),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 6,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFF7070),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(
                      4,
                      (index) => Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          color: index <= currentStep
                              ? const Color(0xFFFF7070)
                              : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: currentStep == 0
                    ? _buildDataSiswa()
                    : currentStep == 1
                    ? _buildDataAyah()
                    : currentStep == 2
                    ? _buildDataIbu()
                    : _buildDataLogin(),
              ),
            ),
            // Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7070),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    currentStep == 3 ? "Selesai" : "Lanjut",
                    style: const TextStyle(
                      fontSize: 16,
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

  Widget _buildDataSiswa() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          "Nama Lengkap Siswa *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: namaController,
          decoration: InputDecoration(
            hintText: "Masukkan nama lengkap",
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text("Kelas *", style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: kelasController,
          decoration: InputDecoration(
            hintText: "Contoh: 12 IPA 1",
            prefixIcon: const Icon(Icons.school),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Asal Sekolah *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: sekolahController,
          decoration: InputDecoration(
            hintText: "Nama sekolah",
            prefixIcon: const Icon(Icons.apartment),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "No. WhatsApp Siswa *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: waController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: "08xxxxxxxxxx",
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Alamat Lengkap Siswa *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: alamatController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Alamat lengkap",
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Upload Foto Tanda Tangan Siswa *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text("Choose file"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Implement file picker
            },
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildDataAyah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFD9DA)),
          ),
          child: const Text(
            "📋 Data Ayah",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Nama Lengkap Ayah *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: namaAyahController,
          decoration: InputDecoration(
            hintText: "Nama lengkap ayah",
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Pekerjaan Ayah *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: pekerjaanAyahController,
          decoration: InputDecoration(
            hintText: "Pekerjaan",
            prefixIcon: const Icon(Icons.work),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "No. WhatsApp Ayah *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: waAyahController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: "08xxxxxxxxxx",
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Alamat Lengkap Ayah *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: alamatAyahController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Alamat lengkap",
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildDataIbu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFD9DA)),
          ),
          child: const Text(
            "📋 Data Ibu",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Nama Lengkap Ibu *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: namaIbuController,
          decoration: InputDecoration(
            hintText: "Nama lengkap ibu",
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Pekerjaan Ibu *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: pekerjaanIbuController,
          decoration: InputDecoration(
            hintText: "Pekerjaan",
            prefixIcon: const Icon(Icons.work),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "No. WhatsApp Ibu *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: waIbuController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: "08xxxxxxxxxx",
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Alamat Lengkap Ibu *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: alamatIbuController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "Alamat lengkap",
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildDataLogin() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF90CAF9)),
          ),
          child: const Text(
            "⚠️ Persetujuan Orang Tua",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF90CAF9)),
          ),
          child: const Text(
            "Dengan menandatangani formulir ini, saya sebagai orang tua/wali menyatakan bahwa data yang diberikan adalah benar dan saya menyetujui anak saya untuk mengikuti program bimbingan belajar di Bimbel Bintang Muda Center.",
            style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Tanda Tangan Orang Tua/Wali *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text("Choose file"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Implement file picker
            },
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFD9DA)),
          ),
          child: const Text(
            "📱 Data Akun Login",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        const SizedBox(height: 16),
        const Text("Email *", style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: "email@example.com",
            prefixIcon: const Icon(Icons.email),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text("Password *", style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: "Minimal 8 karakter",
            prefixIcon: const Icon(Icons.lock),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Konfirmasi Password *",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: konfirmasiPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: "Ketik ulang password",
            prefixIcon: const Icon(Icons.lock),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}
