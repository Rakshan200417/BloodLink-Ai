-- seed_demo_data.sql
-- Enrich BloodLink database with realistic Sri Lanka demo data for presentation and report verification

DO $$
DECLARE
  v_admin_id uuid := 'b0871aa5-66e0-46ae-bff7-605013b0289b';
  v_rakshan_id uuid := '2e8c0d9d-e62c-4431-9af4-03dc670af0ce';
  v_rejishanth_id uuid := 'acb4e0c3-47f7-4532-b9b2-2fcf148e04ca';
  v_sinushan_id uuid := '9b86bba7-8f9a-458a-ada8-718b1c7dcb1d';
  v_kukarakshan_id uuid := '48dd1df9-afbe-449d-b746-5152770c7808';

  v_nbc_bank_id uuid := 'b0000001-0000-0000-0000-000000000001';
  v_nhsl_bank_id uuid := 'b0000001-0000-0000-0000-000000000002';
  v_kandy_bank_id uuid := 'b0000001-0000-0000-0000-000000000007';
  v_karapitiya_bank_id uuid := 'b0000001-0000-0000-0000-000000000008';
  v_ragama_bank_id uuid := 'b0000001-0000-0000-0000-000000000004';

  v_donor_hash text := '$2a$10$BvkH6sEX5MzA.BWGblnjw.srUH7F9RmDFj8yYOMtBhECXl0e0R8gO'; -- AdminSecurePassword123!
BEGIN

  -- 1. Additional Realistic Donors across Sri Lanka
  -- Donor 1: Kasun Perera (A+) in Colombo
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('d0000001-0000-0000-0000-000000000001', 'kasun.perera@gmail.com', '+94711122331', v_donor_hash, 'Kasun Perera', 'DONOR', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, location, total_donations, reliability_score)
  VALUES ('d0000001-0000-0000-0000-000000000001', 'A+', 'Colombo', 'Nugegoda', '1998-04-12', 'MALE', 72.5, true, ST_SetSRID(ST_MakePoint(79.8997, 6.8649), 4326), 4, 0.950)
  ON CONFLICT (user_id) DO UPDATE SET is_available = true;

  -- Donor 2: Sanduni Jayawardena (B+) in Gampaha
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('d0000001-0000-0000-0000-000000000002', 'sanduni.j@gmail.com', '+94711122332', v_donor_hash, 'Sanduni Jayawardena', 'DONOR', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, location, total_donations, reliability_score)
  VALUES ('d0000001-0000-0000-0000-000000000002', 'B+', 'Gampaha', 'Kelaniya', '1999-08-20', 'FEMALE', 58.0, true, ST_SetSRID(ST_MakePoint(79.9167, 6.9553), 4326), 2, 0.900)
  ON CONFLICT (user_id) DO UPDATE SET is_available = true;

  -- Donor 3: Dinesh Fernando (O-) in Colombo (Universal Emergency Donor)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('d0000001-0000-0000-0000-000000000003', 'dinesh.fernando@gmail.com', '+94711122333', v_donor_hash, 'Dinesh Fernando', 'DONOR', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, location, total_donations, reliability_score)
  VALUES ('d0000001-0000-0000-0000-000000000003', 'O-', 'Colombo', 'Dehiwala', '1995-11-05', 'MALE', 78.0, true, ST_SetSRID(ST_MakePoint(79.8636, 6.8511), 4326), 7, 0.980)
  ON CONFLICT (user_id) DO UPDATE SET is_available = true;

  -- Donor 4: Tharindu Bandara (AB+) in Kandy
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('d0000001-0000-0000-0000-000000000004', 'tharindu.bandara@gmail.com', '+94711122334', v_donor_hash, 'Tharindu Bandara', 'DONOR', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, location, total_donations, reliability_score)
  VALUES ('d0000001-0000-0000-0000-000000000004', 'AB+', 'Kandy', 'Peradeniya', '1997-02-18', 'MALE', 69.0, true, ST_SetSRID(ST_MakePoint(80.5975, 7.2604), 4326), 3, 0.920)
  ON CONFLICT (user_id) DO UPDATE SET is_available = true;

  -- Donor 5: Kavindi Silva (O+) in Colombo (Homagama near Kukarakshan)
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('d0000001-0000-0000-0000-000000000005', 'kavindi.silva@gmail.com', '+94711122335', v_donor_hash, 'Kavindi Silva', 'DONOR', 'ACTIVE', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO donors (user_id, blood_type, district, city, date_of_birth, gender, weight_kg, is_available, location, total_donations, reliability_score)
  VALUES ('d0000001-0000-0000-0000-000000000005', 'O+', 'Colombo', 'Maharagama', '2001-06-30', 'FEMALE', 56.5, true, ST_SetSRID(ST_MakePoint(79.9272, 6.8480), 4326), 1, 0.880)
  ON CONFLICT (user_id) DO UPDATE SET is_available = true;

  -- 2. Pending Facilities for MOH Admin Queue
  -- Facility A: Asiri Central Hospital Blood Bank
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('f1000001-0000-0000-0000-000000000001', 'bloodbank@asiricentral.com', '+94114524400', v_donor_hash, 'Asiri Central Hospital Blood Bank', 'BLOOD_BANK', 'PENDING', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status)
  VALUES ('f2000001-0000-0000-0000-000000000001', 'f1000001-0000-0000-0000-000000000001', 'Asiri Central Hospital Blood Center', 'PVT-HOSP-2026-081', '011 452 4400', '114 Norris Canal Rd, Colombo 10', 'Colombo', ST_SetSRID(ST_MakePoint(79.8703, 6.9248), 4326), 'Dr. Manjula Karunaratne', 'bloodbank@asiricentral.com', true, 'PENDING')
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- Facility B: Lanka Hospitals Blood Transfusion Unit
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('f1000001-0000-0000-0000-000000000002', 'transfusion@lankahospitals.com', '+94115430000', v_donor_hash, 'Lanka Hospitals Blood Center', 'BLOOD_BANK', 'PENDING', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status)
  VALUES ('f2000001-0000-0000-0000-000000000002', 'f1000001-0000-0000-0000-000000000002', 'Lanka Hospitals Blood Transfusion Unit', 'PVT-HOSP-2026-094', '011 543 0000', '578 Elvitigala Mawatha, Colombo 05', 'Colombo', ST_SetSRID(ST_MakePoint(79.8785, 6.8920), 4326), 'Dr. Deepthi Perera', 'transfusion@lankahospitals.com', true, 'PENDING')
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- Facility C: Nawaloka Hospital Blood Bank
  INSERT INTO users (id, email, phone, password_hash, full_name, role, status, phone_verified, email_verified)
  VALUES ('f1000001-0000-0000-0000-000000000003', 'lab@nawaloka.com', '+94112544444', v_donor_hash, 'Nawaloka Hospital Blood Bank', 'BLOOD_BANK', 'PENDING', true, true)
  ON CONFLICT (phone) DO NOTHING;

  INSERT INTO blood_banks (id, user_id, institution_name, nbts_license_no, hotline, address, district, location, director_name, official_email, is_24h, verification_status)
  VALUES ('f2000001-0000-0000-0000-000000000003', 'f1000001-0000-0000-0000-000000000003', 'Nawaloka Hospital Blood Bank', 'PVT-HOSP-2026-112', '011 254 4444', '23 Deshamanya H K Dharmadasa Mw, Colombo 02', 'Colombo', ST_SetSRID(ST_MakePoint(79.8569, 6.9201), 4326), 'Dr. Jayantha Dharmadasa', 'lab@nawaloka.com', true, 'PENDING')
  ON CONFLICT (nbts_license_no) DO NOTHING;

  -- 3. Realistic Blood Requests (Appeals) across hospitals
  -- Request 1: Critical O+ Emergency at National Hospital Colombo (NHSL)
  INSERT INTO blood_requests (id, requester_id, patient_name, relationship, hospital_name, ward, hospital_location, blood_type, component, units_required, units_fulfilled, urgency, status, needed_by, contact_phone, notes, assigned_bank_id)
  VALUES (
    'c1000001-0000-0000-0000-000000000001',
    v_rakshan_id,
    'Saman Kumara',
    'Self',
    'National Hospital of Sri Lanka (NHSL)',
    'ICU Ward 3B',
    ST_SetSRID(ST_MakePoint(79.8690, 6.9244), 4326),
    'O+',
    'WHOLE_BLOOD',
    2,
    0,
    'CRITICAL',
    'MATCHING',
    now() + interval '6 hours',
    '0703583684',
    'Emergency cardiac bypass surgery requires urgent O+ transfusion.',
    v_nhsl_bank_id
  ) ON CONFLICT (id) DO NOTHING;

  -- Request 2: Urgent A+ Appeal at Lady Ridgeway Hospital (Children)
  INSERT INTO blood_requests (id, requester_id, patient_name, relationship, hospital_name, ward, hospital_location, blood_type, component, units_required, units_fulfilled, urgency, status, needed_by, contact_phone, notes, assigned_bank_id)
  VALUES (
    'c1000001-0000-0000-0000-000000000002',
    v_rejishanth_id,
    'Baby Dineth',
    'Child',
    'Lady Ridgeway Hospital for Children (LRH)',
    'Pediatric Oncology Ward 5',
    ST_SetSRID(ST_MakePoint(79.8753, 6.9219), 4326),
    'A+',
    'PLATELETS',
    3,
    1,
    'URGENT',
    'MATCHING',
    now() + interval '12 hours',
    '0771234567',
    'Platelet transfusion for leukemia chemotherapy recovery.',
    v_nbc_bank_id
  ) ON CONFLICT (id) DO NOTHING;

  -- Request 3: O- Rare Universal Appeal at Colombo South (Kalubowila)
  INSERT INTO blood_requests (id, requester_id, patient_name, relationship, hospital_name, ward, hospital_location, blood_type, component, units_required, units_fulfilled, urgency, status, needed_by, contact_phone, notes, assigned_bank_id)
  VALUES (
    'c1000001-0000-0000-0000-000000000003',
    v_sinushan_id,
    'Kumari Menike',
    'Mother',
    'Colombo South Teaching Hospital (Kalubowila)',
    'Maternity Surgical Ward 4',
    ST_SetSRID(ST_MakePoint(79.8776, 6.8732), 4326),
    'O-',
    'WHOLE_BLOOD',
    2,
    0,
    'CRITICAL',
    'MATCHING',
    now() + interval '4 hours',
    '0757487812',
    'Post-delivery acute hemorrhage. Rare O- donor required urgently.',
    v_nbc_bank_id
  ) ON CONFLICT (id) DO NOTHING;

  -- Request 4: Fulfilled B+ Appeal at Kandy Teaching Hospital
  INSERT INTO blood_requests (id, requester_id, patient_name, relationship, hospital_name, ward, hospital_location, blood_type, component, units_required, units_fulfilled, urgency, status, needed_by, contact_phone, notes, assigned_bank_id, fulfilled_at)
  VALUES (
    'c1000001-0000-0000-0000-000000000004',
    v_rejishanth_id,
    'Sunil Shantha',
    'Father',
    'National Hospital Kandy',
    'Orthopedic Ward 12',
    ST_SetSRID(ST_MakePoint(80.6337, 7.2906), 4326),
    'B+',
    'WHOLE_BLOOD',
    1,
    1,
    'PLANNED',
    'FULFILLED',
    now() - interval '1 day',
    '0771234567',
    'Road traffic accident femur fracture repair.',
    v_kandy_bank_id,
    now() - interval '18 hours'
  ) ON CONFLICT (id) DO NOTHING;

  -- 4. Inventory Stocks across NBTS Blood Banks
  -- National Blood Center (Colombo)
  INSERT INTO inventory (bank_id, blood_type, component, units_available, reorder_threshold)
  VALUES
    (v_nbc_bank_id, 'O+', 'WHOLE_BLOOD', 38, 15),
    (v_nbc_bank_id, 'O-', 'WHOLE_BLOOD', 6, 10),
    (v_nbc_bank_id, 'A+', 'WHOLE_BLOOD', 24, 12),
    (v_nbc_bank_id, 'A-', 'WHOLE_BLOOD', 5, 8),
    (v_nbc_bank_id, 'B+', 'WHOLE_BLOOD', 31, 12),
    (v_nbc_bank_id, 'B-', 'WHOLE_BLOOD', 4, 8),
    (v_nbc_bank_id, 'AB+', 'WHOLE_BLOOD', 14, 8),
    (v_nbc_bank_id, 'AB-', 'WHOLE_BLOOD', 2, 5),
    (v_nbc_bank_id, 'O+', 'PLATELETS', 18, 10),
    (v_nbc_bank_id, 'A+', 'PLATELETS', 12, 10),
    (v_nbc_bank_id, 'O+', 'PLASMA', 25, 15)
  ON CONFLICT (bank_id, blood_type, component) DO UPDATE SET units_available = EXCLUDED.units_available;

  -- NHSL Colombo
  INSERT INTO inventory (bank_id, blood_type, component, units_available, reorder_threshold)
  VALUES
    (v_nhsl_bank_id, 'O+', 'WHOLE_BLOOD', 22, 15),
    (v_nhsl_bank_id, 'O-', 'WHOLE_BLOOD', 3, 10),
    (v_nhsl_bank_id, 'A+', 'WHOLE_BLOOD', 19, 12),
    (v_nhsl_bank_id, 'B+', 'WHOLE_BLOOD', 27, 12),
    (v_nhsl_bank_id, 'AB+', 'WHOLE_BLOOD', 8, 8)
  ON CONFLICT (bank_id, blood_type, component) DO UPDATE SET units_available = EXCLUDED.units_available;

  -- Kandy National Hospital
  INSERT INTO inventory (bank_id, blood_type, component, units_available, reorder_threshold)
  VALUES
    (v_kandy_bank_id, 'O+', 'WHOLE_BLOOD', 18, 12),
    (v_kandy_bank_id, 'O-', 'WHOLE_BLOOD', 4, 8),
    (v_kandy_bank_id, 'A+', 'WHOLE_BLOOD', 15, 10),
    (v_kandy_bank_id, 'B+', 'WHOLE_BLOOD', 16, 10),
    (v_kandy_bank_id, 'AB+', 'WHOLE_BLOOD', 6, 6)
  ON CONFLICT (bank_id, blood_type, component) DO UPDATE SET units_available = EXCLUDED.units_available;

  -- 5. National Awareness Alerts
  INSERT INTO awareness_alerts (id, admin_id, title, body, district, blood_type, created_at)
  VALUES
    (
      'c3000001-0000-0000-0000-000000000001',
      v_admin_id,
      'URGENT: Western Province O- Blood Reserve Deficit',
      'National Blood Transfusion Service requests all eligible O-Negative donors in Colombo and Gampaha districts to visit their nearest blood bank or mobile drive today. Emergency surgical reserves currently at critical 48-hour threshold.',
      'Colombo',
      'O-',
      now() - interval '2 hours'
    ),
    (
      'c3000001-0000-0000-0000-000000000002',
      v_admin_id,
      'National Platelet Drive: Seasonal Dengue Surge',
      'Due to increasing dengue admissions across Western and Southern provinces, platelet donors of all blood groups are urgently requested at NHSL, LRH, and Karapitiya teaching hospitals.',
      NULL,
      'A+',
      now() - interval '1 day'
    )
  ON CONFLICT (id) DO NOTHING;

  -- 6. Recorded Donations & Matches
  INSERT INTO donations (id, donor_id, request_id, bank_id, component, volume_ml, status, donated_at, verified_by, notes)
  VALUES
    (
      'c0000001-0000-0000-0000-000000000001',
      v_kukarakshan_id,
      NULL,
      v_nbc_bank_id,
      'WHOLE_BLOOD',
      450,
      'COMPLETED',
      now() - interval '110 days',
      v_admin_id,
      'Regular voluntary donation at National Blood Center Narahenpita.'
    ),
    (
      'c0000001-0000-0000-0000-000000000002',
      'd0000001-0000-0000-0000-000000000001',
      'c1000001-0000-0000-0000-000000000004',
      v_kandy_bank_id,
      'WHOLE_BLOOD',
      450,
      'COMPLETED',
      now() - interval '18 hours',
      v_admin_id,
      'Fulfilled emergency appeal for Sunil Shantha.'
    )
  ON CONFLICT (id) DO NOTHING;

  -- 7. Request Match for Urgent Appeal 1
  INSERT INTO request_matches (id, request_id, donor_id, score, compat_score, distance_km, reliability_score, status, eta_minutes, notified_at)
  VALUES
    (
      'c2000001-0000-0000-0000-000000000001',
      'c1000001-0000-0000-0000-000000000001',
      v_kukarakshan_id,
      0.9450,
      1.0000,
      14.20,
      0.920,
      'NOTIFIED',
      35,
      now() - interval '15 minutes'
    ),
    (
      'c2000001-0000-0000-0000-000000000002',
      'c1000001-0000-0000-0000-000000000001',
      'd0000001-0000-0000-0000-000000000005',
      0.9120,
      1.0000,
      11.80,
      0.880,
      'NOTIFIED',
      28,
      now() - interval '15 minutes'
    )
  ON CONFLICT (request_id, donor_id) DO NOTHING;

END $$;
