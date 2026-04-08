import 'package:flutter/material.dart';

class MateriPdfPage extends StatelessWidget {
  const MateriPdfPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data =
        ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
    final title = data?['title'] ?? 'Materi PDF';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF7070),
        title: Text('Buka PDF: $title'),
      ),
      body: Container(
        color: const Color(0xFFFFF5F8),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.picture_as_pdf, size: 80, color: Colors.red.shade300),
              const SizedBox(height: 14),
              Text(
                'Tampilan PDF Materi',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Jika ada integrasi plugin PDF, file akan terbuka di sini',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7070),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Kembali',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
