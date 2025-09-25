📘 README — Clinic Booking System


## Project Overview
This project is a **Clinic Booking System** implemented as a relational database in **MySQL**.  
It was inspired by my profession as a **Dental Therapist**, which motivated me to design a practical system that reflects real-world clinical operations.  
It manages patients, clinicians (doctors, dental therapists, dental technologists, dental nurses), services (dental procedures), appointments, payments, and medical records.


## Database Name

The SQL script creates a database named: `clinic_booking`.


## Confirmation About Prices

* The `services` table includes a `price` column (`DECIMAL(10,2)`), so service prices are stored in the database.
* This column is created in **Block 5** of the SQL script.
* The sample `INSERT` statements with real prices are included in **Block 11**.

To confirm prices after running the script:

```sql
USE clinic_booking;
SELECT service_id, name, price FROM services;
```


## Services (Sample Data from Block 11)

* **Scaling and Polishing** — 8000.00
* **Filling** — 12000.00
* **Extraction** — 10000.00
* **Denture** — 50000.00
* **Root Canal Treatment** — 60000.00
* **Teeth Whitening** — 40000.00
* **Check-Up Consultation** — 5000.00


## Tables in the Database

* `patients` — patient details.
* `clinicians` — staff (doctor, dental therapist, dental technologist, dental nurse).
* `services` — clinic procedures with duration and price.
* `clinician_services` — many-to-many link between clinicians and services.
* `appointments` — connects patients, clinicians, and services.
* `payments` — one payment per appointment.
* `medical_records` — patient medical history.
* `users` — system users (receptionists, clinicians, admins).
* `vw_appointments_readable` — a view for easy appointment reports.


## Relationships

* A **patient** can have many **appointments**.
* A **clinician** can attend many **appointments**.
* A **service** can be booked in many **appointments**.
* A **clinician** can provide many services, and a **service** can be offered by many clinicians (many-to-many).


## How to Run the SQL Script

1. Save the SQL script (Blocks 1–13) as `clinic_booking.sql`.
2. Open MySQL Workbench (or your SQL client).
3. Run the script step by step, or execute the whole file.
4. Verify by checking inserted data:

```sql
USE clinic_booking;
SELECT * FROM services;
SELECT * FROM clinicians;
SELECT * FROM vw_appointments_readable;
```


## Example Queries

* List services with prices:

```sql
SELECT name, price FROM services;
```

* Find clinicians who provide a service (e.g., Filling):

```sql
SELECT c.first_name, c.last_name, c.role
FROM clinicians c
JOIN clinician_services cs ON c.clinician_id = cs.clinician_id
JOIN services s ON cs.service_id = s.service_id
WHERE s.name = 'Filling';
```

* View readable appointment details:

```sql
SELECT * FROM vw_appointments_readable;
```


## Testing the Database

After creating and populating the database:

* Run `SELECT * FROM services;` → You should see 7 services with names, durations, and prices.
* Run `SELECT * FROM clinicians;` → You should see 5 clinicians with African names and clinic emails.
* Run `SELECT * FROM clinician_services;` → You should see which clinician can perform which services.
* Run `SELECT * FROM vw_appointments_readable;` → You should see human-readable appointment records.

These queries confirm the schema and data are working as expected.


## Deliverables

* `clinic_booking.sql` — the full SQL script (Blocks 1–13).
* `README.md` — this documentation file.

---

## Notes

* Prices are enforced with `CHECK (price >= 0)`.
* Users’ `password_hash` should store **hashed** values in real deployment (not plain text).
* Future extensions can include billing, prescriptions, or staff scheduling.


