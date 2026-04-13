-- ==================== SQL SELECT QUERIES UNTUK MONITORING DATABASE ====================
-- Jalankan query ini di PgAdmin untuk check status pendaftaran dan pembayaran siswa

-- 1. CEK SEMUA PENGGUNA (Admin, Mentor, Siswa)
SELECT 
  u.id,
  u.nama, 
  u.email,
  r.name as role,
  u.status,
  u.registration_verified,
  u.created_at
FROM users u
JOIN roles r ON u.id_role = r.id
ORDER BY u.id;

-- 2. CEK SISWA YANG PENDING VERIFIKASI (Menunggu Admin Approve)
SELECT 
  u.id,
  u.nama,
  u.email,
  u.phone_number,
  u.status,
  u.registration_verified,
  u.created_at
FROM users u
WHERE u.id_role = 3 AND u.status = 'pending'
ORDER BY u.created_at DESC;

-- 3. CEK SISWA YANG SUDAH DIVERIFIKASI (Status Active)
SELECT 
  u.id,
  u.nama,
  u.email,
  u.phone_number,
  u.status,
  u.registration_verified,
  u.created_at
FROM users u
WHERE u.id_role = 3 AND u.status = 'active'
ORDER BY u.created_at DESC;

-- 4. CEK DETAIL SISWA (Data Pribadi + Orang Tua)
SELECT 
  u.id,
  u.nama as siswa_nama,
  u.email,
  u.phone_number as siswa_phone,
  u.status,
  s.kelas,
  s.asal_sekolah,
  s.alamat_lengkap as alamat_siswa,
  s.persetujuan_login,
  -- Ayah data
  COALESCE(
    (SELECT nama_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
    '-'
  ) as nama_ayah,
  COALESCE(
    (SELECT phone_number FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
    '-'
  ) as phone_ayah,
  -- Ibu data
  COALESCE(
    (SELECT nama_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
    '-'
  ) as nama_ibu,
  COALESCE(
    (SELECT phone_number FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
    '-'
  ) as phone_ibu
FROM users u
LEFT JOIN siswa s ON u.id = s.user_id
WHERE u.id_role = 3
ORDER BY u.created_at DESC;

-- 5. CEK PEMBAYARAN (Payment Status)
SELECT 
  u.id,
  u.nama,
  u.email,
  u.phone_number,
  u.package_name,
  u.payment_status,
  u.va_number,
  u.total_payment,
  u.payment_method,
  u.va_deadline,
  u.payment_status as payment_verification_status
FROM users u
WHERE u.id_role = 3
ORDER BY u.created_at DESC;

-- 6. CEK PAYMENT TRANSACTIONS TABLE
SELECT 
  pt.id,
  pt.user_id,
  u.nama as siswa_nama,
  pt.va_number,
  pt.amount,
  pt.payment_method,
  pt.package_name,
  pt.payment_status,
  pt.transaction_date,
  pt.verified_at,
  COALESCE(admin.nama, '-') as verified_by_admin
FROM payment_transactions pt
LEFT JOIN users u ON pt.user_id = u.id
LEFT JOIN users admin ON pt.verified_by = admin.id
ORDER BY pt.created_at DESC;

-- 7. CEK NOTIFIKASI WHATSAPP
SELECT 
  n.id,
  u.nama as siswa_nama,
  u.phone_number as siswa_phone,
  n.message,
  n.status,
  n.whatsapp_sent,
  n.whatsapp_sent_at,
  n.created_at
FROM notifications n
LEFT JOIN users u ON n.user_id = u.id
ORDER BY n.created_at DESC;

-- 8. TOTAL COUNT (RINGKASAN)
SELECT 
  'Roles' as item, COUNT(*) as total FROM roles
UNION ALL
SELECT 'Total Users', COUNT(*) FROM users
UNION ALL
SELECT 'Admin', COUNT(*) FROM users WHERE id_role = 1
UNION ALL
SELECT 'Mentor', COUNT(*) FROM users WHERE id_role = 2
UNION ALL
SELECT 'Siswa', COUNT(*) FROM users WHERE id_role = 3
UNION ALL
SELECT 'Siswa Pending (menunggu approve)', COUNT(*) FROM users WHERE id_role = 3 AND status = 'pending'
UNION ALL
SELECT 'Siswa Active (sudah approve)', COUNT(*) FROM users WHERE id_role = 3 AND status = 'active'
UNION ALL
SELECT 'Pembayaran Pending', COUNT(*) FROM payment_transactions WHERE payment_status = 'pending'
UNION ALL
SELECT 'Pembayaran Success', COUNT(*) FROM payment_transactions WHERE payment_status = 'success'
UNION ALL
SELECT 'WhatsApp Sent', COUNT(*) FROM notifications WHERE whatsapp_sent = true;

-- 9. CEK SISWA SPESIFIK (Ganti 'nama@email.com' dengan email siswa)
SELECT 
  u.id,
  u.nama,
  u.email,
  u.phone_number,
  u.status,
  u.registration_verified,
  s.kelas,
  s.asal_sekolah,
  u.package_name,
  u.payment_status,
  u.va_number,
  u.total_payment
FROM users u
LEFT JOIN siswa s ON u.id = s.user_id
WHERE u.email = 'nama@email.com';

-- 10. CEK ORANG TUA (Ayah & Ibu)
SELECT 
  o.id,
  u.nama as siswa_nama,
  o.hubungan,
  o.nama_lengkap as orang_tua_nama,
  o.pekerjaan,
  o.phone_number,
  o.alamat_lengkap
FROM orang_tua o
LEFT JOIN users u ON o.user_id = u.id
ORDER BY o.user_id, o.hubungan;

-- ==================== CONTOH DATA UNTUK TESTING ====================
-- Jika ingin insert data test siswa baru secara manual:
-- (JANGAN JALANKAN, hanya contoh referensi)
/*
-- 1. Insert ke users sebagai siswa (status pending/active)
INSERT INTO users (id_role, nama, email, password, phone_number, status, registration_verified)
VALUES (3, 'Nama Siswa', 'siswa@gmail.com', 'password123', '081234567890', 'pending', FALSE);

-- 2. Get user_id yang baru di-insert
SELECT id FROM users WHERE email = 'siswa@gmail.com';

-- 3. Insert ke siswa table (ganti {user_id} dengan id dari step 2)
INSERT INTO siswa (user_id, kelas, asal_sekolah, alamat_lengkap, persetujuan_login)
VALUES ({user_id}, 'XI IPA 1', 'SMA Negeri 1', 'Jl. Merdeka No. 123', TRUE);

-- 4. Insert data ayah (ganti {user_id})
INSERT INTO orang_tua (user_id, hubungan, nama_lengkap, pekerjaan, phone_number, alamat_lengkap)
VALUES ({user_id}, 'ayah', 'Nama Ayah', 'Profesi Ayah', '081111111111', 'Alamat Ayah');

-- 5. Insert data ibu (ganti {user_id})
INSERT INTO orang_tua (user_id, hubungan, nama_lengkap, pekerjaan, phone_number, alamat_lengkap)
VALUES ({user_id}, 'ibu', 'Nama Ibu', 'Profesi Ibu', '081111111112', 'Alamat Ibu');
*/
