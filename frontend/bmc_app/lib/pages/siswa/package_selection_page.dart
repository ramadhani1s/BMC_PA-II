import 'package:flutter/material.dart';

class PackageSelectionPage extends StatefulWidget {
  const PackageSelectionPage({Key? key}) : super(key: key);

  @override
  State<PackageSelectionPage> createState() => _PackageSelectionPageState();
}

class _PackageSelectionPageState extends State<PackageSelectionPage> {
  int? _selectedPackageId;

  final packages = [
    {
      'id': 1,
      'class': 'Kelas 10 SMA - 1 Semester',
      'date': 'Jan 2026 - Jul 2026',
      'sessions': '10 siswa per kelas',
      'duration': '1 semester',
      'price': 'Rp 4.250.000',
      'priceNormal': 'Rp 4.476.000',
      'promo': '5%',
      'features': [
        '10 siswa per kelas',
        'Materi lengkap 1 semester',
        'Try Out bulanan',
        'Konsultasi mentor',
      ],
      'promoDate': 'Promo Spesial 01 Jan - 31 Mar 2026',
    },
    {
      'id': 2,
      'class': 'Kelas 10 SMA - 3 Semester',
      'date': 'Jan 2026 - Jul 2027',
      'sessions': '10 siswa per kelas',
      'duration': '3 semester',
      'price': 'Rp 12.750.000',
      'priceNormal': 'Rp 13.500.000',
      'promo': null,
      'features': [
        '10 siswa per kelas',
        'Materi lengkap 3 semester',
        'Try Out bulanan',
        'Konsultasi mentor',
      ],
      'promoDate': 'Promo Spesial 01 Jan - 31 Mar 2026',
    },
    {
      'id': 3,
      'class': 'Kelas 11 SMA - 1 Semester',
      'date': 'Jan 2026 - Jul 2026',
      'sessions': '10 siswa per kelas',
      'duration': '1 semester',
      'price': 'Rp 5.000.000',
      'features': [
        '10 siswa per kelas',
        'Materi lengkap 1 semester',
        'Try Out bulanan',
        'Konsultasi mentor',
      ],
    },
    {
      'id': 4,
      'class': 'Kelas 11 SMA - 3 Semester',
      'date': 'Jan 2026 - Jul 2027',
      'sessions': '10 siswa per kelas',
      'duration': '3 semester',
      'price': 'Rp 15.000.000',
      'priceNormal': 'Rp 15.375.000',
      'promo': '2.5%',
      'features': [
        '10 siswa per kelas',
        'Materi lengkap 3 semester',
        'Try Out bulanan',
        'Konsultasi mentor',
      ],
      'promoDate': 'Promo Spesial 01 Jan - 31 Mar 2026',
    },
    {
      'id': 5,
      'class': 'Kelas 12 SMA - 1 Semester',
      'date': 'Jan 2026 - Jul 2026',
      'sessions': '10 siswa per kelas',
      'duration': '1 semester',
      'price': 'Rp 5.500.000',
      'features': [
        '10 siswa per kelas',
        'Materi lengkap 1 semester',
        'Try Out bulanan',
        'Konsultasi dengan Mentor',
      ],
    },
    {
      'id': 6,
      'class': 'Kelas 12 SMA + Super Intensive 2026',
      'date': 'Jan 2026 - September 2026',
      'sessions': '10 siswa per kelas',
      'duration': '3 semester',
      'price': 'Rp 6.000.000',
      'priceNormal': 'Rp 6.120.000',
      'promo': '2%',
      'features': [
        '10 siswa per kelas',
        'Materi persiapan SNBT lengkap untuk kelas 12',
        'Try Out SNBT mingguan',
        'Drilling soal intensif',
      ],
      'promoDate': 'Promo Spesial 01 Jan - 31 Mar 2026',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // BLUE HEADER (Purple Blue #2541B2)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF2541B2),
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
                        'Pilih Paket Bimbel',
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
                  const SizedBox(height: 6),
                  const Text(
                    'Pilih paket yang sesuai dengan kebutuhan Anda',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            // BODY - Packages List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: packages.length,
                itemBuilder: (context, index) {
                  final package = packages[index];
                  final isSelected = _selectedPackageId == package['id'];

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedPackageId = package['id'] as int);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1B5E99)
                              : const Color(0xFFE0E0E0),
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF1B5E99,
                                  ).withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      package['class'] as String,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      package['date'] as String,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Promo Badge
                              if (package['promo'] != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEE5A52),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'PROMO ${package['promo']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Info Row
                          Row(
                            children: [
                              const Icon(
                                Icons.people,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${package['sessions']} ',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                package['duration'] as String,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Features
                          ...List.generate(
                            (package['features'] as List<String>).length,
                            (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: Color(0xFF4CAF50),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      (package['features'] as List<String>)[i],
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Price Section
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Normal Price (strikethrough if promo)
                                if (package['priceNormal'] != null)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Harga Normal',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        package['priceNormal'] as String,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationThickness: 2,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ),
                                // Promo Price
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      package['priceNormal'] != null
                                          ? 'Harga Promo'
                                          : 'Harga Normal',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: package['priceNormal'] != null
                                            ? const Color(0xFFE74C3C)
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      package['price'] as String,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFE74C3C),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (package['promoDate'] != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              package['promoDate'] as String,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFE74C3C),
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bottom Button
            if (_selectedPackageId != null)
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
                      final selected = packages.firstWhere(
                        (p) => p['id'] == _selectedPackageId,
                      );
                      Navigator.pushNamed(
                        context,
                        '/payment-confirmation',
                        arguments: selected,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E99),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Lanjut ke Konfirmasi Pembayaran',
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
}
