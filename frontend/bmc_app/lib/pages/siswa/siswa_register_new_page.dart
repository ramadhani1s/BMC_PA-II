import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SiswaRegisterNewPage extends StatefulWidget {
  const SiswaRegisterNewPage({Key? key}) : super(key: key);

  @override
  State<SiswaRegisterNewPage> createState() => _SiswaRegisterNewPageState();
}

class _SiswaRegisterNewPageState extends State<SiswaRegisterNewPage> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Step 1: Data Siswa
  final _namaController = TextEditingController();
  final _kelasController = TextEditingController();
  final _sekolahController = TextEditingController();
  final _noWaController = TextEditingController();
  final _alamatController = TextEditingController();
  String? _fotoFileName;

  // Step 2: Data Ayah
  final _namaAyahController = TextEditingController();
  final _pekerjaanAyahController = TextEditingController();
  final _noWaAyahController = TextEditingController();
  final _alamatAyahController = TextEditingController();

  // Step 3: Data Ibu
  final _namaIbuController = TextEditingController();
  final _pekerjaanIbuController = TextEditingController();
  final _noWaIbuController = TextEditingController();
  final _alamatIbuController = TextEditingController();

  // Step 4: Persetujuan & Login
  String? _tandaTanganFileName;
  bool _isParentAgreed = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _namaController.dispose();
    _kelasController.dispose();
    _sekolahController.dispose();
    _noWaController.dispose();
    _alamatController.dispose();
    _namaAyahController.dispose();
    _pekerjaanAyahController.dispose();
    _noWaAyahController.dispose();
    _alamatAyahController.dispose();
    _namaIbuController.dispose();
    _pekerjaanIbuController.dispose();
    _noWaIbuController.dispose();
    _alamatIbuController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() {
        if (_currentStep < 3) {
          _currentStep++;
        } else {
          _submitRegistration();
        }
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_namaController.text.isEmpty) {
          _showSnackBar('Nama lengkap harus diisi');
          return false;
        }
        if (_kelasController.text.isEmpty) {
          _showSnackBar('Kelas harus diisi');
          return false;
        }
        if (_sekolahController.text.isEmpty) {
          _showSnackBar('Asal sekolah harus diisi');
          return false;
        }
        if (_noWaController.text.isEmpty) {
          _showSnackBar('No. WhatsApp harus diisi');
          return false;
        }
        if (_alamatController.text.isEmpty) {
          _showSnackBar('Alamat harus diisi');
          return false;
        }
        return true;
      case 1:
        if (_namaAyahController.text.isEmpty) {
          _showSnackBar('Nama ayah harus diisi');
          return false;
        }
        if (_pekerjaanAyahController.text.isEmpty) {
          _showSnackBar('Pekerjaan ayah harus diisi');
          return false;
        }
        if (_noWaAyahController.text.isEmpty) {
          _showSnackBar('No. WhatsApp ayah harus diisi');
          return false;
        }
        if (_alamatAyahController.text.isEmpty) {
          _showSnackBar('Alamat ayah harus diisi');
          return false;
        }
        return true;
      case 2:
        if (_namaIbuController.text.isEmpty) {
          _showSnackBar('Nama ibu harus diisi');
          return false;
        }
        if (_pekerjaanIbuController.text.isEmpty) {
          _showSnackBar('Pekerjaan ibu harus diisi');
          return false;
        }
        if (_noWaIbuController.text.isEmpty) {
          _showSnackBar('No. WhatsApp ibu harus diisi');
          return false;
        }
        if (_alamatIbuController.text.isEmpty) {
          _showSnackBar('Alamat ibu harus diisi');
          return false;
        }
        return true;
      case 3:
        if (!_isParentAgreed) {
          _showSnackBar('Anda harus menyetujui persetujuan orang tua');
          return false;
        }
        if (_emailController.text.isEmpty) {
          _showSnackBar('Email harus diisi');
          return false;
        }
        if (_passwordController.text.isEmpty) {
          _showSnackBar('Password harus diisi');
          return false;
        }
        if (_passwordController.text.length < 8) {
          _showSnackBar('Password minimal 8 karakter');
          return false;
        }
        if (_passwordController.text != _confirmPasswordController.text) {
          _showSnackBar('Password tidak sama');
          return false;
        }
        return true;
      default:
        return false;
    }
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);

    try {
      print("📋 Submitting FULL registration:");
      print("   Siswa: ${_namaController.text}");
      print("   Kelas: ${_kelasController.text}");
      print("   Ayah: ${_namaAyahController.text}");
      print("   Ibu: ${_namaIbuController.text}");

      final result = await ApiService.registerSiswa(
        nama: _namaController.text,
        email: _emailController.text,
        password: _passwordController.text,
        phoneNumber: _noWaController.text,
        kelas: _kelasController.text,
        asalSekolah: _sekolahController.text,
        alamatSiswa: _alamatController.text,
        namaAyah: _namaAyahController.text,
        pekerjaanAyah: _pekerjaanAyahController.text,
        phoneAyah: _noWaAyahController.text,
        alamatAyah: _alamatAyahController.text,
        namaIbu: _namaIbuController.text,
        pekerjaanIbu: _pekerjaanIbuController.text,
        phoneIbu: _noWaIbuController.text,
        alamatIbu: _alamatIbuController.text,
        fotoTandaTangan: _fotoFileName,
        tandaTanganOtp: _tandaTanganFileName,
        persetujuanLogin: _isParentAgreed,
      );

      if (result) {
        if (!mounted) return;
        print("✅ Registration successful");
        // Redirect langsung ke halaman pilih paket
        Navigator.pushReplacementNamed(context, '/packages');
      } else {
        _showSnackBar('❌ Registrasi gagal. Silakan coba lagi');
      }
    } catch (e) {
      _showSnackBar('❌ Error: $e');
      print("❌ Registration error: $e");
    }

    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 30,
              ),
              decoration: const BoxDecoration(color: Color(0xFFFF7070)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Registrasi Siswa Baru',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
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
                  _buildProgressIndicator(),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildStepContent(),
                ),
              ),
            ),
            // Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFF1B5E99)),
                        ),
                        child: const Text(
                          'Kembali',
                          style: TextStyle(color: Color(0xFF1B5E99)),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7070),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _currentStep == 3 ? 'Lanjut' : 'Lanjut',
                              style: const TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final steps = [
      'Data Siswa',
      'Data Ayah',
      'Data Ibu',
      'Persetujuan & Login',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          steps[_currentStep],
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(4, (index) {
            return Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: index <= _currentStep ? Colors.white : Colors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
                margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildDataSiswa();
      case 1:
        return _buildDataAyah();
      case 2:
        return _buildDataIbu();
      case 3:
        return _buildPersetujuanDanLogin();
      default:
        return const SizedBox();
    }
  }

  Widget _buildDataSiswa() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nama Lengkap Siswa *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _namaController,
          decoration: InputDecoration(
            hintText: 'Masukkan nama lengkap',
            prefixIcon: const Icon(Icons.person, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Kelas *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _kelasController,
          decoration: InputDecoration(
            hintText: 'Contoh: 12 IPA 1',
            prefixIcon: const Icon(Icons.school, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Asal Sekolah *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _sekolahController,
          decoration: InputDecoration(
            hintText: 'Nama sekolah',
            prefixIcon: const Icon(Icons.location_city, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'No. WhatsApp Siswa *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noWaController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '08xxxxxxxxxx',
            prefixIcon: const Icon(Icons.phone, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Alamat Lengkap Siswa *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _alamatController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Alamat lengkap',
            prefixIcon: const Icon(Icons.location_on, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Upload Foto Tanda Tangan Siswa *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            setState(() => _fotoFileName = 'foto_siswa.jpg');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.upload_file, size: 32, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    _fotoFileName ?? 'Pilih file',
                    style: TextStyle(
                      color: _fotoFileName != null
                          ? Colors.black87
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataAyah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text(
                'Data Ayah',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Nama Lengkap Ayah *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _namaAyahController,
          decoration: InputDecoration(
            hintText: 'Nama lengkap ayah',
            prefixIcon: const Icon(Icons.person, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Pekerjaan Ayah *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _pekerjaanAyahController,
          decoration: InputDecoration(
            hintText: 'Pekerjaan',
            prefixIcon: const Icon(Icons.business, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'No. WhatsApp Ayah *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noWaAyahController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '08xxxxxxxxxx',
            prefixIcon: const Icon(Icons.phone, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Alamat Lengkap Ayah *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _alamatAyahController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Alamat lengkap',
            prefixIcon: const Icon(Icons.location_on, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataIbu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text(
                'Data Ibu',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Nama Lengkap Ibu *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _namaIbuController,
          decoration: InputDecoration(
            hintText: 'Nama lengkap ibu',
            prefixIcon: const Icon(Icons.person, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Pekerjaan Ibu *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _pekerjaanIbuController,
          decoration: InputDecoration(
            hintText: 'Pekerjaan',
            prefixIcon: const Icon(Icons.business, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'No. WhatsApp Ibu *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noWaIbuController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '08xxxxxxxxxx',
            prefixIcon: const Icon(Icons.phone, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Alamat Lengkap Ibu *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _alamatIbuController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Alamat lengkap',
            prefixIcon: const Icon(Icons.location_on, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersetujuanDanLogin() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF9800), width: 1.5),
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
        const SizedBox(height: 20),
        const Text(
          'Tanda Tangan Orang Tua/Wali *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            setState(() => _tandaTanganFileName = 'tanda_tangan.jpg');
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.upload_file, size: 32, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    _tandaTanganFileName ?? 'Pilih file',
                    style: TextStyle(
                      color: _tandaTanganFileName != null
                          ? Colors.black87
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          value: _isParentAgreed,
          onChanged: (value) {
            setState(() => _isParentAgreed = value ?? false);
          },
          title: const Text(
            'Saya setuju dengan persetujuan orang tua di atas',
            style: TextStyle(fontSize: 13),
          ),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: const Row(
            children: [
              Icon(Icons.lock_outline, size: 20, color: Colors.grey),
              SizedBox(width: 12),
              Text(
                'Data Akun Login',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Email *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'email@example.com',
            prefixIcon: const Icon(Icons.email, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Password *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Minimal 8 karakter',
            prefixIcon: const Icon(Icons.lock, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                size: 20,
              ),
              onPressed: () {
                setState(() => _isPasswordVisible = !_isPasswordVisible);
              },
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Konfirmasi Password *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmPasswordController,
          obscureText: !_isConfirmPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Ketik ulang password',
            prefixIcon: const Icon(Icons.lock, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
                size: 20,
              ),
              onPressed: () {
                setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                );
              },
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
