-- =====================================================
-- FIX DATABASE STATUS - untuk handle user yang sudah ada
-- =====================================================
-- Jalankan script ini di PgAdmin utnuk fix user yang status-nya NULL

-- Update semua user dengan status NULL menjadi 'pending'
UPDATE users SET status = 'pending' WHERE status IS NULL;

-- Verify hasilnya
SELECT id, nama, email, id_role, status FROM users ORDER BY id;

-- Pastikan default admin adalah active
UPDATE users SET status = 'active' WHERE email = 'admin@gmail.com';

-- Check hasil akhir
SELECT 'User Status Summary:' as info;
SELECT status, COUNT(*) as total FROM users GROUP BY status ORDER BY status;
