-- Update user 1 with test phone number
UPDATE users SET phone_number = '6281378080951', nama = 'Test Student' WHERE id = 1;
SELECT id, nama, phone_number, status FROM users WHERE id = 1;
