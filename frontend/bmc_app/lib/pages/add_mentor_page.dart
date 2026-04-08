import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddMentorPage extends StatefulWidget {
  const AddMentorPage({Key? key}) : super(key: key);

  @override
  _AddMentorPageState createState() => _AddMentorPageState();
}

class _AddMentorPageState extends State<AddMentorPage> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final subjectController = TextEditingController();

  bool isLoading = false;

  Future<void> handleAddMentor() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);

    bool success = await ApiService.addMentor(
      namaController.text.trim(),
      emailController.text.trim(),
      passwordController.text.trim(),
      subjectController.text.trim(),
    );

    setState(() => isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Mentor berhasil ditambahkan dan langsung aktif"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Kembali ke halaman Admin
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Gagal menambahkan mentor. Coba lagi."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Mentor Baru"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Isi data mentor baru",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: "Nama Lengkap Mentor",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return "Email tidak boleh kosong";
                  if (!value.contains("@")) return "Masukkan email yang valid";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty || value.length < 6
                        ? "Password minimal 6 karakter"
                        : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: "Mata Pelajaran / Subject",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                  hintText: "Contoh: Matematika, Fisika, Bahasa Inggris",
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Subject tidak boleh kosong" : null,
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : handleAddMentor,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Tambahkan Mentor",
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    subjectController.dispose();
    super.dispose();
  }
}