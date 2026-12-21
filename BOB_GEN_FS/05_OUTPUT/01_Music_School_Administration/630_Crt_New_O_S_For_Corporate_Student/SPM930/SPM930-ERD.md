# Crt New O/S For Corporate Student
## Entity Relationship Diagram (Business View)
> **Module:** Crt New O/S For Corporate Student (SPM930CL / SPM930)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPM930FM (display), SPMSPR, ARcust, SSTMST, SSTMTM, SGMCLS, SGMCCU, SPMIVHL2, SPMIVD, MENUPRF, MENUCTL, ERR
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Sponsor Batch | SPMSPR | Batch number | Corporate sponsor batch header + student rows; source of the billable list |
| Customer | ARcust | Customer number | Sponsor customer name (business name or built person name) |
| Student Master | SSTMST | Student number | Student name shown on each list row |
| Student Enrolment | SSTMTM | Student number + class number | Enrolment start/end dates and last paid month; eligibility filter |
| Class Master | SGMCLS | Class number | Class school and course unit; authority-check school |
| Course Unit | SGMCCU | Course unit code | Course unit name on the list rows |
| Invoice Header | SPMIVHL2 | Invoice number | Invoice status scan (completed-invoice exclusion; open-invoice month carry) |
| Invoice Detail | SPMIVD | Invoice number (detail sequence) | Invoice line status and billing year/month |
| Menu User Profile | MENUPRF | User profile | Internal user number of the signed-in user (zero when absent) |
| Menu Control | MENUCTL | Control key | Screen control titles |
| Error Messages | ERR | (sequential) | 17 numbered error message texts |

## 2. ERD Diagrams

### Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_BATCH : "sponsors"
    CLASS_MASTER ||--o{ SPONSOR_BATCH : "batch for"
    CLASS_MASTER ||--|| COURSE_UNIT : "belongs to"
    SPONSOR_BATCH ||--o{ STUDENT_ENROLLMENT : "lists students via"
    STUDENT_MASTER ||--o{ STUDENT_ENROLLMENT : "enrolled"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "hosts"
    STUDENT_ENROLLMENT ||--o{ INVOICE_HEADER : "invoiced through"
    INVOICE_HEADER ||--o{ INVOICE_DETAIL : "contains"

    CUSTOMER {
        numeric CustomerNumber
        string BusinessName
        string FirstName
        string MiddleName
        string LastName
    }
    SPONSOR_BATCH {
        numeric BatchNumber
        numeric CustomerNumber
        numeric ClassNumber
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnit
        string Status
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    STUDENT_ENROLLMENT {
        numeric StudentNumber
        numeric ClassNumber
        date StartDate
        date EndDate
        numeric LastPaidMonth
    }
    STUDENT_MASTER {
        numeric StudentNumber
        string Surname
        string GivenName
        string MiddleName
    }
    INVOICE_HEADER {
        numeric InvoiceNumber
        string Status
        numeric StudentNumber
        string StudentType
        numeric ClassNumber
        date StartDate
    }
    INVOICE_DETAIL {
        numeric InvoiceNumber
        string Status
        numeric BillingMonth
    }
    MENU_USER_PROFILE {
        string UserProfile
        numeric InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCentre
        string ControlScreen
    }
```

## 3. Entity Definitions

### 3.1 Sponsor Batch (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Sponsor batch number (key); entered, searched or paged on the entry screen |
| SPSSNM | Numeric | Customer number of the sponsor (links to the customer master) |
| SPSCLN | Numeric | Class number the batch is for |
| SPSSTN | Numeric | Student number (per-student rows of the batch, read sequentially after the batch record) |
| SPSCDT / SPSCTI / SPSCID | -- | Initialised by the program but not displayed; business meaning is "Unable to determine from source code." |

### 3.2 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Sponsor customer (key) |
| CSBUSN | Char | Business name; used as the customer name when present |
| CSFRST | Char | First name (used when business name is blank) |
| CSLAST | Char | Last name (used when business name is blank) |
| CSMAID | Char | Maiden name (used when business name is blank) |

### 3.3 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB (student number) | Numeric | Student (key) |
| SSFNAM | Char | Surname/name part 1 (name built via ARR004) |
| SSLNAM | Char | Name part 2 |
| SSONAM | Char | Name part 3 |

The student name displayed on a list row is built from these three components by the
name-builder utility (ARR004).

### 3.4 Student Enrolment (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number + class number | Numeric | Enrolment (key, looked up per batch student) |
| SSMCSD | Date | Enrolment start date; feeds the bill-from month (year/month) and the invoice scope |
| SSMCED | Date | Enrolment end date; zero means active (open-ended) -- the only billable kind |
| SSMLPM | Numeric | Last paid month (YYYYMM); if greater than the bill-until month the student is excluded |

### 3.5 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class (key) |
| STRNUM | Numeric | School number of the class (used in the per-row authority check) |
| SGUNUM | Char | Course unit the class belongs to |

### 3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown on the list rows |

### 3.7 Invoice Header (SPMIVHL2)

| Field | Type | Business meaning |
|---|---|---|
| SIHNUM | Numeric | Invoice number (key of the detail scan) |
| SIHSTS | Char | Header status; only A, W, C, F, R or X headers are scanned |
| Student number / student type / class / start date | -- | Logical (L2) key scope of the header scan; student type is fixed to '1' in this module |

### 3.8 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| SIHNUM | Numeric | Invoice number (key, one scan per qualifying header) |
| SIDSTS | Char | Detail status; F/R/X means a completed invoice line (student excluded); A/C/W means an open line (its month becomes the bill-from month) |
| SIDYMN | Numeric | Billing year/month (YYYYMM) of the invoice line |

### 3.9 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User profile (QUSER) | Char | Signed-in user profile (key) |
| ADDMENUSR | Numeric | Internal user number; zero when no record exists (used in the SGM527 authority checks) |

### 3.10 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLCTR | Char | Control-centre title shown on screen |
| CTLSCR | Char | Control-screen title shown on screen |

### 3.11 Error Messages (ERR)

| Field | Type | Business meaning |
|---|---|---|
| (sequential messages) | Char | 17 numbered 60-character error texts; the program copies the selected text to the error line. Physical file definition is "Unable to determine from source code." (not staged); texts are visible in the RPG source table. |

## 4. Relationship Descriptions

- **CUSTOMER -- SPONSOR_BATCH:** a corporate customer sponsors one or more batches; each
  batch record carries the customer number, used to display the sponsor name.
- **CLASS_MASTER -- SPONSOR_BATCH:** a batch is created for a class; the batch record
  carries the class number (and the class master supplies the school and course unit).
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up for
  the list-row unit name.
- **SPONSOR_BATCH -- STUDENT_ENROLLMENT:** each batch student row is matched against the
  student's enrolment in the batch class; only an active (no end date) enrolment produces
  a billable row.
- **STUDENT_MASTER -- STUDENT_ENROLLMENT:** each enrolment belongs to one student; the
  student name is looked up for the row display.
- **CLASS_MASTER -- STUDENT_ENROLLMENT:** each enrolment is in one class.
- **STUDENT_ENROLLMENT -- INVOICE_HEADER:** an enrolment (student + type '1' + class +
  start date) is the scope of the invoice header scan; headers with status A/W/C/F/R/X
  are examined.
- **INVOICE_HEADER -- INVOICE_DETAIL:** each scanned header's detail lines are read; a
  completed line (F/R/X) excludes the student, an open line (A/C/W) supplies the
  bill-from month.

## 5. Key Design Notes

- Entity names in the diagram are business terms; physical file names appear only in the
  metadata block, the overview table and the definitions, per the Business View v2
  standard.
- The module is **read-only** against every master file; it creates no records itself.
  The actual invoice creation is performed by the not-staged generator program
  (SPM931CL).
- SPMIVHL2 is a logical view (keyed by student, student type, class and start date) over
  the invoice header file; the 06/06/2008 source note records a recompile of the header
  file after a field was added.
- The sponsor batch file holds both the batch record and the per-student rows, read
  sequentially by relative position -- a single-file header/lines pattern.
- MENUPRF and MENUCTL are system-control entities, not part of the billing data model;
  they are included because the module depends on them for the user number and screen
  titles.

## 6. Known Gaps and Migration Notes

- Physical file definitions (DDS) for SPMSPR, ARcust, SSTMST, SSTMTM, SGMCLS, SGMCCU,
  SPMIVHL2, SPMIVD, MENUPRF, MENUCTL and ERR are not staged in this folder; field
  meanings are documented only where referenced in the staged RPG.
- The meanings of SPMSPR fields SPSCDT, SPSCTI and SPSCID are "Unable to determine from
  source code."
- The ERR physical file (name, library, record layout) is "Unable to determine from
  source code."; only the 17 message texts are visible in the RPG source.
- In a modern schema the single-file batch header/lines pattern (SPMSPR) would split
  into a batch table and a batch-student table; the invoice header scan scope
  (student + type + class + start date) would become an explicit index.

## Diagram File Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 4 | ERD | section 2 (this document; FS section 9A.2) | diagrams/fig4_erd.jpg |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |
