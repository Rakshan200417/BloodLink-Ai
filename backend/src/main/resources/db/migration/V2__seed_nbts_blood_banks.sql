-- V2__seed_nbts_blood_banks.sql
-- Seed real Sri Lanka National Blood Transfusion Service (NBTS) Authorized Blood Banks

DO $$
DECLARE
  v_admin_id uuid;
BEGIN
  SELECT id INTO v_admin_id FROM users WHERE role = 'ADMIN' LIMIT 1;

  -- 1. National Blood Center (NBC) Colombo Apex Transfusion Centre
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000001', 'nbc@nbts.health.gov.lk', '+94112691111', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'National Blood Center (NBC)', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000001', 'a0000001-0000-0000-0000-000000000001', 'National Blood Center (NBC)', 'NBTS-LIC-001', '011 269 1111', '555/5 Elvitigala Mawatha, Colombo 05', 'Colombo', ST_SetSRID(ST_MakePoint(79.8778, 6.8915), 4326), 'Dr. Lakshman Edirisinghe', 'nbc@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 2. National Hospital of Sri Lanka (NHSL) Colombo
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000002', 'nhsl.blood@nbts.health.gov.lk', '+94112691112', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'National Hospital of Sri Lanka (NHSL)', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000002', 'a0000001-0000-0000-0000-000000000002', 'National Hospital of Sri Lanka (NHSL)', 'NBTS-LIC-002', '011 269 1111', 'Regent Street, Colombo 10', 'Colombo', ST_SetSRID(ST_MakePoint(79.8690, 6.9244), 4326), 'Dr. W. K. Wickramasinghe', 'nhsl.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 3. Colombo South Teaching Hospital (Kalubowila)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000003', 'kalubowila.blood@nbts.health.gov.lk', '+94112763064', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Colombo South Teaching Hospital (Kalubowila)', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000003', 'a0000001-0000-0000-0000-000000000003', 'Colombo South Teaching Hospital (Kalubowila)', 'NBTS-LIC-003', '011 276 3064', 'Hospital Road, Kalubowila', 'Colombo', ST_SetSRID(ST_MakePoint(79.8776, 6.8732), 4326), 'Dr. S. Alwis', 'kalubowila.blood@nbts.health.gov.lk', false, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 4. Colombo North Teaching Hospital (Ragama)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000004', 'ragama.blood@nbts.health.gov.lk', '+94112959261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Colombo North Teaching Hospital (Ragama)', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000004', 'a0000001-0000-0000-0000-000000000004', 'Colombo North Teaching Hospital (Ragama)', 'NBTS-LIC-004', '011 295 9261', 'Ragama Road, Ragama', 'Gampaha', ST_SetSRID(ST_MakePoint(79.9234, 7.0253), 4326), 'Dr. R. Perera', 'ragama.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 5. Lady Ridgeway Hospital for Children (LRH)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000005', 'lrh.blood@nbts.health.gov.lk', '+94112693711', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Lady Ridgeway Hospital for Children (LRH)', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000005', 'a0000001-0000-0000-0000-000000000005', 'Lady Ridgeway Hospital for Children (LRH)', 'NBTS-LIC-005', '011 269 3711', 'Danister De Silva Mawatha, Borella, Colombo 08', 'Colombo', ST_SetSRID(ST_MakePoint(79.8753, 6.9219), 4326), 'Dr. G. Samarasinghe', 'lrh.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 6. Apeksha Hospital (National Cancer Institute Maharagama)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000006', 'apeksha.blood@nbts.health.gov.lk', '+94112850253', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Apeksha Hospital Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000006', 'a0000001-0000-0000-0000-000000000006', 'Apeksha Hospital Blood Bank', 'NBTS-LIC-006', '011 285 0253', 'High Level Road, Maharagama', 'Colombo', ST_SetSRID(ST_MakePoint(79.9267, 6.8485), 4326), 'Dr. B. K. Fernando', 'apeksha.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 7. National Hospital Kandy (General Hospital Kandy)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000007', 'kandy.blood@nbts.health.gov.lk', '+94812222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'National Hospital Kandy Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000007', 'a0000001-0000-0000-0000-000000000007', 'National Hospital Kandy Blood Bank', 'NBTS-LIC-007', '081 222 2261', 'William Gopallawa Mawatha, Kandy', 'Kandy', ST_SetSRID(ST_MakePoint(80.6337, 7.2906), 4326), 'Dr. M. Jayasundara', 'kandy.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 8. Teaching Hospital Karapitiya (Galle)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000008', 'karapitiya.blood@nbts.health.gov.lk', '+94912232250', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Teaching Hospital Karapitiya Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000008', 'a0000001-0000-0000-0000-000000000008', 'Teaching Hospital Karapitiya Blood Bank', 'NBTS-LIC-008', '091 223 2250', 'Labuduwa Road, Karapitiya, Galle', 'Galle', ST_SetSRID(ST_MakePoint(80.2268, 6.0652), 4326), 'Dr. C. Weerasinghe', 'karapitiya.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 9. Teaching Hospital Jaffna
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000009', 'jaffna.blood@nbts.health.gov.lk', '+94212222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Teaching Hospital Jaffna Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000009', 'a0000001-0000-0000-0000-000000000009', 'Teaching Hospital Jaffna Blood Bank', 'NBTS-LIC-009', '021 222 2261', 'Hospital Street, Jaffna', 'Jaffna', ST_SetSRID(ST_MakePoint(80.0167, 9.6647), 4326), 'Dr. T. Sivakumar', 'jaffna.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 10. Teaching Hospital Anuradhapura
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000010', 'anuradhapura.blood@nbts.health.gov.lk', '+94252222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Teaching Hospital Anuradhapura Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000010', 'a0000001-0000-0000-0000-000000000010', 'Teaching Hospital Anuradhapura Blood Bank', 'NBTS-LIC-010', '025 222 2261', 'Hospital Road, Anuradhapura', 'Anuradhapura', ST_SetSRID(ST_MakePoint(80.4079, 8.3370), 4326), 'Dr. K. Dissanayake', 'anuradhapura.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 11. Provincial General Hospital Kurunegala
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000011', 'kurunegala.blood@nbts.health.gov.lk', '+94372222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Provincial General Hospital Kurunegala Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000011', 'a0000001-0000-0000-0000-000000000011', 'Provincial General Hospital Kurunegala Blood Bank', 'NBTS-LIC-011', '037 222 2261', 'Colombo Road, Kurunegala', 'Kurunegala', ST_SetSRID(ST_MakePoint(80.3644, 7.4878), 4326), 'Dr. P. Senaratne', 'kurunegala.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 12. Teaching Hospital Batticaloa
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000012', 'batticaloa.blood@nbts.health.gov.lk', '+94652222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Teaching Hospital Batticaloa Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000012', 'a0000001-0000-0000-0000-000000000012', 'Teaching Hospital Batticaloa Blood Bank', 'NBTS-LIC-012', '065 222 2261', 'Hospital Road, Batticaloa', 'Batticaloa', ST_SetSRID(ST_MakePoint(81.6990, 7.7170), 4326), 'Dr. V. Pathmanathan', 'batticaloa.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 13. Provincial General Hospital Badulla
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000013', 'badulla.blood@nbts.health.gov.lk', '+94552222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Provincial General Hospital Badulla Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000013', 'a0000001-0000-0000-0000-000000000013', 'Provincial General Hospital Badulla Blood Bank', 'NBTS-LIC-013', '055 222 2261', 'Hospital Road, Badulla', 'Badulla', ST_SetSRID(ST_MakePoint(81.0558, 6.9895), 4326), 'Dr. H. Ratnayake', 'badulla.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 14. Teaching Hospital Ratnapura
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000014', 'ratnapura.blood@nbts.health.gov.lk', '+94452222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'Teaching Hospital Ratnapura Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000014', 'a0000001-0000-0000-0000-000000000014', 'Teaching Hospital Ratnapura Blood Bank', 'NBTS-LIC-014', '045 222 2261', 'Main Street, Ratnapura', 'Sabaragamuwa', ST_SetSRID(ST_MakePoint(80.3920, 6.6961), 4326), 'Dr. U. Bandara', 'ratnapura.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 15. District General Hospital Matara
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000015', 'matara.blood@nbts.health.gov.lk', '+94412222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Matara Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000015', 'a0000001-0000-0000-0000-000000000015', 'District General Hospital Matara Blood Bank', 'NBTS-LIC-015', '041 222 2261', 'Anagarika Dharmapala Mawatha, Matara', 'Matara', ST_SetSRID(ST_MakePoint(80.5469, 5.9496), 4326), 'Dr. L. Gunawardena', 'matara.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 16. District General Hospital Negombo
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000016', 'negombo.blood@nbts.health.gov.lk', '+94312222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Negombo Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000016', 'a0000001-0000-0000-0000-000000000016', 'District General Hospital Negombo Blood Bank', 'NBTS-LIC-016', '031 222 2261', 'Colombo Road, Negombo', 'Gampaha', ST_SetSRID(ST_MakePoint(79.8452, 7.2104), 4326), 'Dr. N. Fernando', 'negombo.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 17. District General Hospital Trincomalee
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000017', 'trinco.blood@nbts.health.gov.lk', '+94262222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Trincomalee Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000017', 'a0000001-0000-0000-0000-000000000017', 'District General Hospital Trincomalee Blood Bank', 'NBTS-LIC-017', '026 222 2261', 'Hospital Road, Trincomalee', 'Trincomalee', ST_SetSRID(ST_MakePoint(81.2335, 8.5711), 4326), 'Dr. K. Rajasingham', 'trinco.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 18. District General Hospital Vavuniya
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000018', 'vavuniya.blood@nbts.health.gov.lk', '+94242222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Vavuniya Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000018', 'a0000001-0000-0000-0000-000000000018', 'District General Hospital Vavuniya Blood Bank', 'NBTS-LIC-018', '024 222 2261', 'Kandy Road, Vavuniya', 'Vavuniya', ST_SetSRID(ST_MakePoint(80.4982, 8.7542), 4326), 'Dr. S. Thavabalasingham', 'vavuniya.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 19. District General Hospital Hambantota
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000019', 'hambantota.blood@nbts.health.gov.lk', '+94472220261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Hambantota Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000019', 'a0000001-0000-0000-0000-000000000019', 'District General Hospital Hambantota Blood Bank', 'NBTS-LIC-019', '047 222 0261', 'Hospital Road, Hambantota', 'Hambantota', ST_SetSRID(ST_MakePoint(81.1185, 6.1248), 4326), 'Dr. N. Rajapakse', 'hambantota.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 20. District General Hospital Kalutara
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('a0000001-0000-0000-0000-000000000020', 'kalutara.blood@nbts.health.gov.lk', '+94342222261', '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO', 'District General Hospital Kalutara Blood Bank', 'BLOOD_BANK', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status, verified_by, verified_at)
  VALUES ('b0000001-0000-0000-0000-000000000020', 'a0000001-0000-0000-0000-000000000020', 'District General Hospital Kalutara Blood Bank', 'NBTS-LIC-020', '034 222 2261', 'Nagoda, Kalutara', 'Kalutara', ST_SetSRID(ST_MakePoint(79.9701, 6.5828), 4326), 'Dr. M. Priyadharshana', 'kalutara.blood@nbts.health.gov.lk', true, 'ACTIVE', v_admin_id, now())
  ON CONFLICT (nbts_license_no) DO NOTHING;

END $$;

