# 🏥 MediCore — Hospital Management System

> A full-stack hospital management interface with an Oracle SQL backend, featuring a dark-themed web dashboard for managing patients, appointments, and billing.

---

## 📌 Overview

**MediCore** is a two-part hospital management system built as an academic project:

| Layer | Technology | File |
|---|---|---|
| Frontend | HTML · CSS · Vanilla JS | `hospital-management-v2.html` |
| Backend / Database | Oracle SQL Plus | `medicore.sql` |

The web dashboard provides a fully interactive UI — no build tools, no frameworks, no dependencies — just open the HTML file in a browser. The SQL script sets up the complete database schema, sample data, and all query templates needed to run the system.

---

## ✨ Features

### Dashboard
- Live summary stats: total patients, today's appointments, total revenue
- Each stat card shows the underlying SQL query for transparency

### Patient Management
- Add, view, and delete patient records
- Fields: name, date of birth, gender, blood type, phone, address
- Auto-calculates patient age from date of birth

### Appointments
- Schedule, view, and manage appointments
- Status tracking: `Scheduled` · `Completed` · `Cancelled`
- Filter by doctor or status

### Billing & Invoicing
- Create and manage invoices per patient
- Status tracking: `Paid` · `Pending` · `Partial`
- Revenue summary with breakdown by payment status

### SQL Console
- Built-in syntax-highlighted SQL console in the dashboard
- Pre-loaded with query templates for common operations

---

## 🗂️ Project Structure

```
hospital-management/
├── hospital-management-v2.html   # Complete frontend dashboard (single file)
├── medicore.sql                  # Oracle SQL Plus setup script
├── README.md
└── LICENSE
```

---

## 🚀 Getting Started

### 1. Running the Frontend

No installation needed. Just open the file:

```bash
# Option A: Double-click the file in your file explorer
hospital-management-v2.html

# Option B: Open via terminal
open hospital-management-v2.html        # macOS
start hospital-management-v2.html       # Windows
xdg-open hospital-management-v2.html   # Linux
```

The dashboard runs entirely in-browser with in-memory data. All CRUD operations are local to the session (data resets on page refresh — this is the frontend demo layer).

---

### 2. Setting Up the Oracle Database

**Prerequisites:**
- Oracle Database (11g or later) or Oracle XE
- SQL Plus client

**Steps:**

```sql
-- 1. Open SQL Plus and connect to your database
sqlplus username/password@database

-- 2. Run the setup script
@medicore.sql
-- or with full path:
@C:\path\to\medicore.sql
```

**What the script does (safe to re-run):**
- ✅ Creates sequences for auto-incrementing IDs (`SEQ_PATIENTS`, `SEQ_APPOINTMENTS`, `SEQ_BILLS`)
- ✅ Creates all three tables (`PATIENTS`, `APPOINTMENTS`, `BILLS`)
- ✅ Inserts 5 sample records per table on first run
- ✅ Skips creation/insertion if tables already exist — **idempotent and safe to re-run**

---

## 🧱 Database Schema

### `PATIENTS`
| Column | Type | Notes |
|---|---|---|
| `PATIENT_ID` | `VARCHAR2(10)` | Primary Key (e.g. `P0001`) |
| `FIRST_NAME` | `VARCHAR2(50)` | NOT NULL |
| `LAST_NAME` | `VARCHAR2(50)` | NOT NULL |
| `DATE_OF_BIRTH` | `DATE` | |
| `GENDER` | `VARCHAR2(10)` | |
| `BLOOD_TYPE` | `VARCHAR2(5)` | e.g. `O+`, `AB-` |
| `PHONE` | `VARCHAR2(20)` | |
| `ADDRESS` | `VARCHAR2(255)` | |
| `REGISTERED_ON` | `DATE` | Defaults to `SYSDATE` |

### `APPOINTMENTS`
| Column | Type | Notes |
|---|---|---|
| `APPT_ID` | `VARCHAR2(10)` | Primary Key (e.g. `A0001`) |
| `PATIENT_ID` | `VARCHAR2(10)` | FK → `PATIENTS` |
| `DOCTOR_NAME` | `VARCHAR2(100)` | NOT NULL |
| `APPT_DATE` | `DATE` | NOT NULL |
| `APPT_TIME` | `VARCHAR2(10)` | e.g. `09:00` |
| `REASON` | `VARCHAR2(500)` | |
| `STATUS` | `VARCHAR2(20)` | `Scheduled` / `Completed` / `Cancelled` |

### `BILLS`
| Column | Type | Notes |
|---|---|---|
| `BILL_ID` | `VARCHAR2(15)` | Primary Key (e.g. `INV-0001`) |
| `PATIENT_ID` | `VARCHAR2(10)` | FK → `PATIENTS` |
| `SERVICE` | `VARCHAR2(100)` | e.g. Consultation, Lab Test, X-Ray |
| `AMOUNT` | `NUMBER(12,2)` | NOT NULL |
| `BILL_DATE` | `DATE` | Defaults to `SYSDATE` |
| `STATUS` | `VARCHAR2(15)` | `Paid` / `Pending` / `Partial` |
| `NOTES` | `VARCHAR2(500)` | Optional |

**Normalization:** All tables are in **Third Normal Form (3NF)** — no transitive dependencies, all non-key attributes depend solely on the primary key.

---

## 🧪 Sample SQL Queries

The script includes ready-to-use query templates. A few highlights:

```sql
-- Revenue from paid invoices
SELECT NVL(SUM(AMOUNT), 0) AS "Total Revenue"
FROM BILLS WHERE STATUS = 'Paid';

-- All appointments with patient names (JOIN)
SELECT A.APPT_ID, P.FIRST_NAME || ' ' || P.LAST_NAME AS "Patient",
       A.DOCTOR_NAME, A.APPT_DATE, A.STATUS
FROM APPOINTMENTS A
JOIN PATIENTS P ON A.PATIENT_ID = P.PATIENT_ID
ORDER BY A.APPT_DATE DESC;

-- Unpaid/pending bills
SELECT B.BILL_ID, P.FIRST_NAME || ' ' || P.LAST_NAME,
       B.SERVICE, B.AMOUNT, B.STATUS
FROM BILLS B
JOIN PATIENTS P ON B.PATIENT_ID = P.PATIENT_ID
WHERE B.STATUS IN ('Pending', 'Partial');
```

---

## 🛠️ Tech Stack

- **Frontend:** HTML5, CSS3 (CSS Variables, Grid, Flexbox), Vanilla JavaScript
- **Fonts:** Syne, DM Sans, JetBrains Mono (Google Fonts)
- **Database:** Oracle SQL Plus
- **SQL Features Used:** Sequences, Foreign Keys, CHECK Constraints, JOINs, Subqueries, Aggregate Functions, NVL, TRUNC, MONTHS_BETWEEN, UNION ALL

---

## 📚 Academic Context

Built as part of the **B.Tech Information Technology** curriculum at  
**Christ (Deemed to be University), Bangalore** — demonstrating:
- Relational database design (3NF normalization)
- Multi-table SQL querying with JOINs and aggregates
- Frontend–backend separation of concerns

---

## 👤 Author

**Sam Desilva S B**  
B.Tech Information Technology, Christ (Deemed to be University)  
[github.com/SamDesilva-04](https://github.com/SamDesilva-04) · [LinkedIn](https://linkedin.com/in/sam-desilva-434748319)

---

## 📄 License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.
