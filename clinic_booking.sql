-- Block 1: create the database and select it
DROP DATABASE IF EXISTS clinic_booking;
CREATE DATABASE clinic_booking
  CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;
USE clinic_booking;

-- Block 2: users table (admins, receptionists, clinicians)
CREATE TABLE users (
  user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  role ENUM('admin','receptionist','clinician') NOT NULL DEFAULT 'receptionist',
  full_name VARCHAR(150),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_users_username (username),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 3: patients table
CREATE TABLE patients (
  patient_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  dob DATE NOT NULL,
  gender ENUM('Male','Female','Other') DEFAULT 'Other',
  phone VARCHAR(30),
  email VARCHAR(255),
  address TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_patients_email (email)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 4: clinicians table (covers doctors, dental therapists, technologists, nurses)
CREATE TABLE clinicians (
  clinician_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  role ENUM('doctor','dental_therapist','dental_technologist','dental_nurse') NOT NULL,
  specialty VARCHAR(100),
  phone VARCHAR(30),
  email VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_clinicians_email (email)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 5: services table
CREATE TABLE services (
  service_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  duration_minutes INT UNSIGNED NOT NULL DEFAULT 30,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_services_name (name),
  CHECK (price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 6: clinician_services (many-to-many)
CREATE TABLE clinician_services (
  clinician_id INT UNSIGNED NOT NULL,
  service_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (clinician_id, service_id),
  FOREIGN KEY (clinician_id) REFERENCES clinicians(clinician_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(service_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 7: appointments table
CREATE TABLE appointments (
  appointment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  clinician_id INT UNSIGNED NOT NULL,
  service_id INT UNSIGNED NOT NULL,
  appointment_start DATETIME NOT NULL,
  appointment_end DATETIME NOT NULL,
  status ENUM('scheduled','confirmed','completed','cancelled','no_show') NOT NULL DEFAULT 'scheduled',
  room VARCHAR(50),
  notes TEXT,
  created_by_user INT UNSIGNED,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (clinician_id) REFERENCES clinicians(clinician_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(service_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (created_by_user) REFERENCES users(user_id)
    ON DELETE SET NULL ON UPDATE CASCADE,

  -- Prevent exact-start double-booking of same clinician at same start time
  UNIQUE KEY uq_clinician_start (clinician_id, appointment_start),
  INDEX idx_patient_start (patient_id, appointment_start),
  INDEX idx_clinician_start (clinician_id, appointment_start)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 8: payments table (one payment per appointment)
CREATE TABLE payments (
  payment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT UNSIGNED NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method ENUM('cash','card','insurance','online') NOT NULL DEFAULT 'cash',
  payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('pending','paid','refunded') NOT NULL DEFAULT 'paid',

  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY uq_payment_appointment (appointment_id)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 9: medical_records table
CREATE TABLE medical_records (
  record_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  patient_id INT UNSIGNED NOT NULL,
  appointment_id INT UNSIGNED,
  title VARCHAR(200),
  notes TEXT,
  recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_patient_record (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET = utf8mb4;

-- Block 10: optional indexes and a simple view for quick appointment lookup
CREATE INDEX idx_appointments_status ON appointments (status);
CREATE INDEX idx_appointments_start ON appointments (appointment_start);

-- A view to make a quick readable appointment list (optional)
CREATE OR REPLACE VIEW vw_appointments_readable AS
SELECT
  a.appointment_id,
  a.appointment_start,
  a.appointment_end,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  CONCAT(c.first_name, ' ', c.last_name) AS clinician_name,
  c.role AS clinician_role,
  s.name AS service_name,
  a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN clinicians c ON a.clinician_id = c.clinician_id
JOIN services s ON a.service_id = s.service_id;

-- Block 11: Insert dental services (African clinic setup)
INSERT INTO services (name, description, duration_minutes, price)
VALUES
  ('Scaling and Polishing','Routine dental cleaning to remove plaque and tartar',45,8000.00),
  ('Filling','Restorative dental procedure to repair cavities',60,12000.00),
  ('Extraction','Tooth removal when necessary',40,10000.00),
  ('Denture','Removable replacement for missing teeth',90,50000.00),
  ('Root Canal Treatment','Treatment of infected tooth pulp',120,60000.00),
  ('Teeth Whitening','Cosmetic procedure for brighter teeth',75,40000.00),
  ('Check-Up Consultation','General oral health consultation',30,5000.00);

-- Block 12: Insert clinicians (African names & clinic emails)
INSERT INTO clinicians (first_name, last_name, role, specialty, phone, email)
VALUES
  ('Maryjane','Okolo','dental_therapist','Dental Therapy','+2348011111111','maryjane.o@clinic.local'),
  ('Chinedu','Obi','doctor','Dentistry','+2348022222222','chinedu.obi@clinic.local'),
  ('Amara','Nwosu','dental_technologist','Dental Technology','+2348033333333','amara.nwosu@clinic.local'),
  ('Kwame','Mensah','doctor','Dentistry','+233244444444','kwame.mensah@clinic.local'),
  ('Zainab','Bello','dental_nurse','Nursing','+2348055555555','zainab.bello@clinic.local');

-- Block 13: Link clinicians to services they provide

-- Chinedu Obi (Dentist): Consultation, Extraction, Filling, Root Canal
INSERT INTO clinician_services (clinician_id, service_id)
SELECT c.clinician_id, s.service_id
FROM clinicians c, services s
WHERE c.email = 'chinedu.obi@clinic.local'
  AND s.name IN ('Check-Up Consultation','Extraction','Filling','Root Canal Treatment');

-- Maryjane Okolo (Dental Therapist): Scaling, Filling, Check-Up
INSERT INTO clinician_services (clinician_id, service_id)
SELECT c.clinician_id, s.service_id
FROM clinicians c, services s
WHERE c.email = 'maryjane.o@clinic.local'
  AND s.name IN ('Scaling and Polishing','Filling','Check-Up Consultation');

-- Amara Nwosu (Dental Technologist): Denture, Whitening
INSERT INTO clinician_services (clinician_id, service_id)
SELECT c.clinician_id, s.service_id
FROM clinicians c, services s
WHERE c.email = 'amara.nwosu@clinic.local'
  AND s.name IN ('Denture','Teeth Whitening');

-- Kwame Mensah (Dentist): Consultation, Extraction, Whitening
INSERT INTO clinician_services (clinician_id, service_id)
SELECT c.clinician_id, s.service_id
FROM clinicians c, services s
WHERE c.email = 'kwame.mensah@clinic.local'
  AND s.name IN ('Check-Up Consultation','Extraction','Teeth Whitening');

-- Zainab Bello (Dental Nurse): Check-Up assistance, Scaling assist
INSERT INTO clinician_services (clinician_id, service_id)
SELECT c.clinician_id, s.service_id
FROM clinicians c, services s
WHERE c.email = 'zainab.bello@clinic.local'
  AND s.name IN ('Check-Up Consultation','Scaling and Polishing');
