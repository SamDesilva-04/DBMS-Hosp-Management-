-- =============================================================
--  MEDICORE HOSPITAL MANAGEMENT SYSTEM
--  Oracle SQL Plus Script
--  
--  HOW TO RUN:
--    1. Open SQL Plus
--    2. Connect: sqlplus username/password@database
--    3. Run this file: @medicore.sql  (or @C:\path\to\medicore.sql)
--
--  WHAT THIS SCRIPT DOES:
--    - Creates all tables if they do NOT already exist
--    - If tables already exist, skips creation (safe to re-run)
--    - Inserts sample data only on first run
--    - Contains all SELECT queries to fetch/view your data
-- =============================================================

SET SERVEROUTPUT ON;
SET FEEDBACK ON;
SET LINESIZE 200;
SET PAGESIZE 50;


-- =============================================================
--  SECTION 1: CREATE SEQUENCES (Auto-increment IDs)
-- =============================================================

-- Sequence for Patient IDs
BEGIN
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_patients START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE';
    DBMS_OUTPUT.PUT_LINE('[OK] Sequence SEQ_PATIENTS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Sequence SEQ_PATIENTS already exists.');
        ELSE RAISE;
        END IF;
END;
/

-- Sequence for Appointment IDs
BEGIN
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_appointments START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE';
    DBMS_OUTPUT.PUT_LINE('[OK] Sequence SEQ_APPOINTMENTS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Sequence SEQ_APPOINTMENTS already exists.');
        ELSE RAISE;
        END IF;
END;
/

-- Sequence for Bill IDs
BEGIN
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_bills START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE';
    DBMS_OUTPUT.PUT_LINE('[OK] Sequence SEQ_BILLS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Sequence SEQ_BILLS already exists.');
        ELSE RAISE;
        END IF;
END;
/


-- =============================================================
--  SECTION 2: CREATE TABLES (Skips if already exist)
-- =============================================================

-- ----- PATIENTS TABLE ----------------------------------------
BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE PATIENTS (
            PATIENT_ID    VARCHAR2(10)  PRIMARY KEY,
            FIRST_NAME    VARCHAR2(50)  NOT NULL,
            LAST_NAME     VARCHAR2(50)  NOT NULL,
            DATE_OF_BIRTH DATE,
            GENDER        VARCHAR2(10),
            BLOOD_TYPE    VARCHAR2(5),
            PHONE         VARCHAR2(20),
            ADDRESS       VARCHAR2(255),
            REGISTERED_ON DATE          DEFAULT SYSDATE
        )
    ';
    DBMS_OUTPUT.PUT_LINE('[OK] Table PATIENTS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Table PATIENTS already exists.');
        ELSE RAISE;
        END IF;
END;
/

-- ----- APPOINTMENTS TABLE ------------------------------------
BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE APPOINTMENTS (
            APPT_ID       VARCHAR2(10)  PRIMARY KEY,
            PATIENT_ID    VARCHAR2(10)  NOT NULL,
            DOCTOR_NAME   VARCHAR2(100) NOT NULL,
            APPT_DATE     DATE          NOT NULL,
            APPT_TIME     VARCHAR2(10),
            REASON        VARCHAR2(500),
            STATUS        VARCHAR2(20)  DEFAULT ''Scheduled''
                          CHECK (STATUS IN (''Scheduled'', ''Completed'', ''Cancelled'')),
            CREATED_ON    DATE          DEFAULT SYSDATE,
            CONSTRAINT fk_appt_patient FOREIGN KEY (PATIENT_ID) REFERENCES PATIENTS(PATIENT_ID)
        )
    ';
    DBMS_OUTPUT.PUT_LINE('[OK] Table APPOINTMENTS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Table APPOINTMENTS already exists.');
        ELSE RAISE;
        END IF;
END;
/

-- ----- BILLS TABLE -------------------------------------------
BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE BILLS (
            BILL_ID       VARCHAR2(15)  PRIMARY KEY,
            PATIENT_ID    VARCHAR2(10)  NOT NULL,
            SERVICE       VARCHAR2(100) NOT NULL,
            AMOUNT        NUMBER(12,2)  NOT NULL,
            BILL_DATE     DATE          DEFAULT SYSDATE,
            STATUS        VARCHAR2(15)  DEFAULT ''Pending''
                          CHECK (STATUS IN (''Paid'', ''Pending'', ''Partial'')),
            NOTES         VARCHAR2(500),
            CREATED_ON    DATE          DEFAULT SYSDATE,
            CONSTRAINT fk_bill_patient FOREIGN KEY (PATIENT_ID) REFERENCES PATIENTS(PATIENT_ID)
        )
    ';
    DBMS_OUTPUT.PUT_LINE('[OK] Table BILLS created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('[SKIP] Table BILLS already exists.');
        ELSE RAISE;
        END IF;
END;
/


-- =============================================================
--  SECTION 3: INSERT SAMPLE DATA (Only if tables are empty)
-- =============================================================

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM PATIENTS;

    IF v_count = 0 THEN
        -- Sample Patients
        INSERT INTO PATIENTS VALUES ('P0001', 'Emeka',   'Okafor',  DATE '1990-03-15', 'Male',   'O+',  '08034567890', '12 Adeola Street, Lagos',  SYSDATE);
        INSERT INTO PATIENTS VALUES ('P0002', 'Fatima',  'Aliyu',   DATE '1985-07-22', 'Female', 'A+',  '08156789012', '45 Murtala Road, Abuja',   SYSDATE);
        INSERT INTO PATIENTS VALUES ('P0003', 'Chidi',   'Nwosu',   DATE '2001-11-08', 'Male',   'B-',  '09071234567', '8 Enugu Close, Enugu',     SYSDATE);
        INSERT INTO PATIENTS VALUES ('P0004', 'Aisha',   'Bello',   DATE '1978-05-30', 'Female', 'AB+', '08022345678', '3 Kano Avenue, Kano',      SYSDATE);
        INSERT INTO PATIENTS VALUES ('P0005', 'Tunde',   'Adeyemi', DATE '1995-01-18', 'Male',   'O-',  '08199876543', '27 Ibadan Road, Oyo',      SYSDATE);

        DBMS_OUTPUT.PUT_LINE('[OK] Sample PATIENTS inserted (5 records).');

        -- Sample Appointments
        INSERT INTO APPOINTMENTS VALUES ('A0001', 'P0001', 'Dr. Okonkwo',  DATE '2025-02-21', '09:00', 'Routine check-up',        'Scheduled',  SYSDATE);
        INSERT INTO APPOINTMENTS VALUES ('A0002', 'P0002', 'Dr. Adeyemi',  DATE '2025-02-21', '10:30', 'Fever and headache',       'Completed',  SYSDATE);
        INSERT INTO APPOINTMENTS VALUES ('A0003', 'P0003', 'Dr. Ibrahim',  DATE '2025-02-22', '14:00', 'Blood pressure review',    'Scheduled',  SYSDATE);
        INSERT INTO APPOINTMENTS VALUES ('A0004', 'P0004', 'Dr. Okonkwo',  DATE '2025-02-19', '08:00', 'Diabetes management',      'Completed',  SYSDATE);
        INSERT INTO APPOINTMENTS VALUES ('A0005', 'P0005', 'Dr. Adeyemi',  DATE '2025-02-23', '11:00', 'Knee pain consultation',   'Cancelled',  SYSDATE);

        DBMS_OUTPUT.PUT_LINE('[OK] Sample APPOINTMENTS inserted (5 records).');

        -- Sample Bills
        INSERT INTO BILLS VALUES ('INV-0001', 'P0001', 'Consultation',  5000,  DATE '2025-02-21', 'Paid',    NULL,               SYSDATE);
        INSERT INTO BILLS VALUES ('INV-0002', 'P0002', 'Lab Test',      12000, DATE '2025-02-21', 'Paid',    'Full blood count', SYSDATE);
        INSERT INTO BILLS VALUES ('INV-0003', 'P0003', 'X-Ray',         8500,  DATE '2025-02-22', 'Pending', 'Chest X-ray',      SYSDATE);
        INSERT INTO BILLS VALUES ('INV-0004', 'P0004', 'Pharmacy',      3200,  DATE '2025-02-19', 'Partial', 'Insulin supply',   SYSDATE);
        INSERT INTO BILLS VALUES ('INV-0005', 'P0005', 'Consultation',  5000,  DATE '2025-02-23', 'Pending', NULL,               SYSDATE);

        DBMS_OUTPUT.PUT_LINE('[OK] Sample BILLS inserted (5 records).');

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[OK] All sample data committed successfully.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('[SKIP] Tables already contain data. Sample insert skipped.');
    END IF;
END;
/


-- =============================================================
--  SECTION 4: FETCH / SELECT QUERIES
--  (Run these anytime to view your data)
-- =============================================================

PROMPT
PROMPT =====================================================
PROMPT  DASHBOARD SUMMARY
PROMPT =====================================================

-- Total Patients
SELECT COUNT(*) AS "Total Patients" FROM PATIENTS;

-- Total Appointments Today
SELECT COUNT(*) AS "Appointments Today"
FROM APPOINTMENTS
WHERE TRUNC(APPT_DATE) = TRUNC(SYSDATE);

-- Total Revenue (Paid invoices only)
SELECT NVL(SUM(AMOUNT), 0) AS "Total Revenue (Paid)"
FROM BILLS
WHERE STATUS = 'Paid';

-- Breakdown of bills by status
SELECT STATUS AS "Payment Status", COUNT(*) AS "Count", SUM(AMOUNT) AS "Total Amount"
FROM BILLS
GROUP BY STATUS
ORDER BY STATUS;


PROMPT
PROMPT =====================================================
PROMPT  ALL PATIENTS
PROMPT =====================================================

SELECT
    PATIENT_ID       AS "ID",
    FIRST_NAME || ' ' || LAST_NAME AS "Full Name",
    TO_CHAR(DATE_OF_BIRTH, 'DD-MON-YYYY') AS "Date of Birth",
    TRUNC(MONTHS_BETWEEN(SYSDATE, DATE_OF_BIRTH) / 12) AS "Age",
    GENDER           AS "Gender",
    BLOOD_TYPE       AS "Blood Type",
    PHONE            AS "Phone",
    TO_CHAR(REGISTERED_ON, 'DD-MON-YYYY') AS "Registered"
FROM PATIENTS
ORDER BY REGISTERED_ON DESC;


PROMPT
PROMPT =====================================================
PROMPT  ALL APPOINTMENTS (WITH PATIENT NAMES)
PROMPT =====================================================

SELECT
    A.APPT_ID     AS "Appt ID",
    P.FIRST_NAME || ' ' || P.LAST_NAME AS "Patient Name",
    A.DOCTOR_NAME AS "Doctor",
    TO_CHAR(A.APPT_DATE, 'DD-MON-YYYY') AS "Date",
    A.APPT_TIME   AS "Time",
    A.REASON      AS "Reason",
    A.STATUS      AS "Status"
FROM APPOINTMENTS A
JOIN PATIENTS P ON A.PATIENT_ID = P.PATIENT_ID
ORDER BY A.APPT_DATE DESC;


PROMPT
PROMPT =====================================================
PROMPT  TODAY'S APPOINTMENTS
PROMPT =====================================================

SELECT
    A.APPT_ID     AS "Appt ID",
    P.FIRST_NAME || ' ' || P.LAST_NAME AS "Patient Name",
    A.DOCTOR_NAME AS "Doctor",
    A.APPT_TIME   AS "Time",
    A.REASON      AS "Reason",
    A.STATUS      AS "Status"
FROM APPOINTMENTS A
JOIN PATIENTS P ON A.PATIENT_ID = P.PATIENT_ID
WHERE TRUNC(A.APPT_DATE) = TRUNC(SYSDATE)
ORDER BY A.APPT_TIME;


PROMPT
PROMPT =====================================================
PROMPT  ALL INVOICES / BILLING
PROMPT =====================================================

SELECT
    B.BILL_ID     AS "Invoice #",
    P.FIRST_NAME || ' ' || P.LAST_NAME AS "Patient Name",
    B.SERVICE     AS "Service",
    TO_CHAR(B.AMOUNT, '999,999.00') AS "Amount (N)",
    TO_CHAR(B.BILL_DATE, 'DD-MON-YYYY') AS "Date",
    B.STATUS      AS "Status",
    B.NOTES       AS "Notes"
FROM BILLS B
JOIN PATIENTS P ON B.PATIENT_ID = P.PATIENT_ID
ORDER BY B.BILL_DATE DESC;


PROMPT
PROMPT =====================================================
PROMPT  UNPAID / PENDING INVOICES
PROMPT =====================================================

SELECT
    B.BILL_ID     AS "Invoice #",
    P.FIRST_NAME || ' ' || P.LAST_NAME AS "Patient Name",
    B.SERVICE     AS "Service",
    TO_CHAR(B.AMOUNT, '999,999.00') AS "Amount (N)",
    B.STATUS      AS "Status"
FROM BILLS B
JOIN PATIENTS P ON B.PATIENT_ID = P.PATIENT_ID
WHERE B.STATUS IN ('Pending', 'Partial')
ORDER BY B.BILL_DATE;


-- =============================================================
--  SECTION 5: USEFUL INSERT TEMPLATES
--  (Copy, fill in, and run to add new records)
-- =============================================================

PROMPT
PROMPT =====================================================
PROMPT  INSERT TEMPLATES (copy and customize to add data)
PROMPT =====================================================

/*
-- ADD A NEW PATIENT:
INSERT INTO PATIENTS (PATIENT_ID, FIRST_NAME, LAST_NAME, DATE_OF_BIRTH, GENDER, BLOOD_TYPE, PHONE, ADDRESS)
VALUES (
    'P' || LPAD(seq_patients.NEXTVAL, 4, '0'),  -- Auto-generates ID e.g. P0006
    'FirstName',
    'LastName',
    DATE 'YYYY-MM-DD',     -- e.g. DATE '1995-06-20'
    'Male',                -- Male / Female / Other
    'O+',                  -- A+, A-, B+, B-, O+, O-, AB+, AB-
    '0800000000',
    'Home Address Here'
);
COMMIT;


-- ADD A NEW APPOINTMENT:
INSERT INTO APPOINTMENTS (APPT_ID, PATIENT_ID, DOCTOR_NAME, APPT_DATE, APPT_TIME, REASON, STATUS)
VALUES (
    'A' || LPAD(seq_appointments.NEXTVAL, 4, '0'),
    'P0001',               -- Must match an existing PATIENT_ID
    'Dr. DoctorName',
    DATE 'YYYY-MM-DD',
    '09:00',
    'Reason for visit',
    'Scheduled'            -- Scheduled / Completed / Cancelled
);
COMMIT;


-- ADD A NEW INVOICE:
INSERT INTO BILLS (BILL_ID, PATIENT_ID, SERVICE, AMOUNT, BILL_DATE, STATUS, NOTES)
VALUES (
    'INV-' || LPAD(seq_bills.NEXTVAL, 4, '0'),
    'P0001',               -- Must match an existing PATIENT_ID
    'Consultation',        -- Consultation / Lab Test / X-Ray / Surgery / Pharmacy / Emergency
    5000,
    SYSDATE,
    'Pending',             -- Paid / Pending / Partial
    'Optional notes here'
);
COMMIT;


-- MARK AN INVOICE AS PAID:
UPDATE BILLS
SET STATUS = 'Paid'
WHERE BILL_ID = 'INV-0003';
COMMIT;


-- UPDATE APPOINTMENT STATUS:
UPDATE APPOINTMENTS
SET STATUS = 'Completed'
WHERE APPT_ID = 'A0001';
COMMIT;


-- DELETE A PATIENT (also deletes related appointments and bills first):
DELETE FROM BILLS        WHERE PATIENT_ID = 'P0001';
DELETE FROM APPOINTMENTS WHERE PATIENT_ID = 'P0001';
DELETE FROM PATIENTS     WHERE PATIENT_ID = 'P0001';
COMMIT;


-- SEARCH PATIENT BY NAME:
SELECT * FROM PATIENTS
WHERE UPPER(FIRST_NAME || ' ' || LAST_NAME) LIKE UPPER('%search_name%');


-- VIEW A SPECIFIC PATIENT'S FULL HISTORY:
SELECT 'PATIENT'     AS TYPE, PATIENT_ID AS ID, FIRST_NAME || ' ' || LAST_NAME AS DETAIL, TO_CHAR(REGISTERED_ON, 'DD-MON-YYYY') AS DATE_INFO FROM PATIENTS WHERE PATIENT_ID = 'P0001'
UNION ALL
SELECT 'APPOINTMENT' AS TYPE, APPT_ID, REASON, TO_CHAR(APPT_DATE, 'DD-MON-YYYY') FROM APPOINTMENTS WHERE PATIENT_ID = 'P0001'
UNION ALL
SELECT 'BILL'        AS TYPE, BILL_ID, SERVICE || ' - ' || STATUS, TO_CHAR(BILL_DATE, 'DD-MON-YYYY') FROM BILLS WHERE PATIENT_ID = 'P0001';
*/


-- =============================================================
--  SECTION 6: TABLE INFO CHECK
--  (Run to confirm all tables and sequences exist)
-- =============================================================

PROMPT
PROMPT =====================================================
PROMPT  TABLE STATUS CHECK
PROMPT =====================================================

SELECT TABLE_NAME, NUM_ROWS
FROM USER_TABLES
WHERE TABLE_NAME IN ('PATIENTS', 'APPOINTMENTS', 'BILLS')
ORDER BY TABLE_NAME;

SELECT SEQUENCE_NAME, LAST_NUMBER AS "Next Value"
FROM USER_SEQUENCES
WHERE SEQUENCE_NAME IN ('SEQ_PATIENTS', 'SEQ_APPOINTMENTS', 'SEQ_BILLS');

PROMPT
PROMPT [DONE] MediCore HMS database setup complete.
PROMPT Run the SELECT queries above anytime to view your data.
PROMPT
