INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
SELECT '48dd1df9-afbe-449d-b746-5152770c7808', 'kukarakshan2004@gmail.com', '0756027337', password_hash, 'Kukarakshan (Donor)', 'DONOR', 'ACTIVE', true, true
FROM users WHERE email = 'admin@bloodlink.lk'
ON CONFLICT (phone) DO NOTHING;

INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
SELECT '2e8c0d9d-e62c-4431-9af4-03dc670af0ce', 'kukarakshankukku@gmail.com', '0703583684', password_hash, 'Kukarakshan Requester', 'REQUESTER', 'ACTIVE', true, true
FROM users WHERE email = 'admin@bloodlink.lk'
ON CONFLICT (phone) DO NOTHING;

INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, total_donations, reliability_score)
VALUES ('48dd1df9-afbe-449d-b746-5152770c7808', 'O+', 'Colombo', 'Homagama', '2004-05-10', 'MALE', 68.0, true, 3, 0.950)
ON CONFLICT (user_id) DO UPDATE SET is_available = true, total_donations = 3;
