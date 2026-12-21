# Corporate Sponsor Student Class
## Entity Relationship Diagram (Business View)
> **Module:** Corporate Sponsor Student Class (SPM863CL / SPM863)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMSPR, ARCUST, SSTMST, SSTMTM, SGMCLS, SGMCCU, SCHUSR, SPMDNHL1, SPMDND, MENUPRF, MENUCTL, SPM863FM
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
| Sponsor Student Record | SPMSPR | Batch number (record unique per batch + customer + student + class) | The sponsor master; the only file updated (write, delete) |
| Customer | ARCUST | Customer number | The sponsoring corporate customer; existence and name lookup |
| Student | SSTMST | Student number | Sponsored student; existence and name lookup |
| Student Class | SSTMTM | Student + class | Enrolment records; the active-enrolment test for new sponsor records |
| Class | SGMCLS | Class number | Sponsored class; school and course unit resolution |
| Course Unit | SGMCCU | Course unit code | Course unit name shown on the list and record screens |
| School User | SCHUSR | Internal user number | Created-by user name displayed on existing records |
| Debit Note Header | SPMDNHL1 | Customer number | Customer's debit notes; scanned by the delete guard |
| Debit Note Detail | SPMDND | Debit note number | Debit note lines (student, class); the delete guard compares these |
| Menu User Profile | MENUPRF | User profile | Source of the internal user number used for authority checks and the created-by stamp |
| Menu Control | MENUCTL | Control key ('1') | Control-center and control-screen display strings |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_STUDENT_RECORD : "sponsors"
    STUDENT ||--o{ SPONSOR_STUDENT_RECORD : "is sponsored in"
    CLASS ||--o{ SPONSOR_STUDENT_RECORD : "class of"
    STUDENT_CLASS ||--o{ SPONSOR_STUDENT_RECORD : "authorises when active"
    CLASS }o--|| COURSE_UNIT : "belongs to"
    STUDENT ||--o{ STUDENT_CLASS : "enrolled in"
    CLASS ||--o{ STUDENT_CLASS : "holds"
    CUSTOMER ||--o{ DEBIT_NOTE_HEADER : "billed by"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "lines"
    DEBIT_NOTE_DETAIL }o--|| STUDENT : "debited to"
    DEBIT_NOTE_DETAIL }o--|| CLASS : "debited for"
    MENU_USER_PROFILE ||--o| SCHOOL_USER : "resolves to"
    SCHOOL_USER ||--o{ SPONSOR_STUDENT_RECORD : "created"

    SPONSOR_STUDENT_RECORD {
        string BatchNumber
        string CustomerNumber
        string StudentNumber
        string ClassNumber
        date CreatedDate
        time CreatedTime
        string CreatedBy
    }
    CUSTOMER {
        string CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    STUDENT {
        string StudentNumber
        string FirstName
        string LastName
        string OtherName
    }
    STUDENT_CLASS {
        string StudentNumber
        string ClassNumber
        date StartDate
        date EndDate
    }
    CLASS {
        string ClassNumber
        string SchoolNumber
        string CourseUnitCode
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    SCHOOL_USER {
        string InternalUserNumber
        string UserName
    }
    DEBIT_NOTE_HEADER {
        string CustomerNumber
        string DebitNoteNumber
    }
    DEBIT_NOTE_DETAIL {
        string DebitNoteNumber
        string StudentNumber
        string ClassNumber
    }
    MENU_USER_PROFILE {
        string UserProfile
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCenterText
        string ControlScreenText
    }
```

## 3. Entity Definitions

Field names are as referenced in the staged RPG (file definitions are not staged in
this folder except MENUPRF; names for other files are inferred from the program).

### 3.1 Sponsor Student Record (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Sponsor batch number (first key field) |
| SPSSNM | Numeric | Sponsoring customer number (key part) |
| SPSSTN | Numeric | Sponsored student number (key part) |
| SPSCLN | Numeric | Sponsored class number (key part) |
| SPSCDT | Date (packed) | Creation date, stamped with the system date |
| SPSCTI | Time (packed) | Creation time, stamped with the current time |
| SPSCID | Numeric | Created-by internal user number (from the menu user profile) |

### 3.2 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | The sponsoring customer (key) |
| CSBUSN | Char | Business name; used for display when present |
| CSFRST / CSLAST / CSMAID | Char | Personal name parts; combined by ARR004 when the business name is blank |

### 3.3 Student (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | The sponsored student (key) |
| SSFNAM / SSLNAM / SSONAM | Char | Student name parts; combined by ARR004 for display |

### 3.4 Student Class (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number + class number | Numeric | Enrolment key (the program scans by student then class) |
| SSMCSD | Date (packed) | Enrolment start date |
| SSMCED | Date (packed) | Enrolment end date; zero = open-ended, and the basis of the "active" test |

### 3.5 Class (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The sponsored class (key) |
| STRNUM | Numeric | School of the class (used by the SGM527 authority checks and shown on list rows) |
| SGUNUM | Char | Course unit of the class (links to the course unit master) |

### 3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown on the list rows and the record screen |

### 3.7 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| Internal user number | Numeric | 5-digit internal user number (key) |
| SCHNAM | Char | User name displayed as "created by" on existing sponsor records |

### 3.8 Debit Note Header (SPMDNHL1)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Owning customer (key); the delete guard scans all notes of the record's customer |
| SPDNUM | Numeric | Debit note number (links to the detail lines) |

### 3.9 Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| SPDNUM | Numeric | Debit note number (key) |
| SPDSTN | Numeric | Student on the debit note line (compared with the sponsor record's student) |
| SPDCLN | Numeric | Class on the debit note line (compared with the sponsor record's class) |

### 3.10 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile (key; chained with the signed-in profile) |
| MENUSR | Numeric 5 | Internal user number; copied into the session (zero when no record) |
| MENDEF / MENJBD / MENPRQ / MENUJQ / MENCMP | Char / Numeric | Other profile defaults (default menu, job description, override output queue, job queue, default company) -- not consumed by this module |

### 3.11 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record; the program chains key '1' |
| CTLCTR | Char | Control-center text displayed in the screen banner |
| CTLSCR | Char | Control-screen text displayed in the screen banner |

## 4. Relationship Descriptions

- **CUSTOMER -- SPONSOR_STUDENT_RECORD:** a customer can sponsor many
  student-class combinations across batches; every sponsor record carries the
  customer number.
- **STUDENT -- SPONSOR_STUDENT_RECORD:** a student can appear in many sponsor records
  (different batches, classes, customers).
- **CLASS -- SPONSOR_STUDENT_RECORD:** a class can be sponsored by many records; the
  class provides the school (for authority checks) and the course unit (for display).
- **STUDENT_CLASS -- SPONSOR_STUDENT_RECORD:** a sponsor record may only be created
  while an active student class record exists for the same student and class (end date
  open-ended, or end date on/after the system date and different from the start date).
- **CLASS -- COURSE_UNIT:** each class belongs to one course unit, looked up for the
  course unit name on the list and record screens.
- **CUSTOMER -- DEBIT_NOTE_HEADER -- DEBIT_NOTE_DETAIL:** a customer's debit notes are
  headers with detail lines; the delete guard walks the customer's headers and their
  lines, and blocks deletion when any line matches the sponsor record's student and
  class.
- **DEBIT_NOTE_DETAIL -- STUDENT / CLASS:** debit note lines reference the debited
  student and class, which is what makes the guard possible.
- **MENU_USER_PROFILE -- SCHOOL_USER:** the menu user profile resolves the signed-in
  user profile to an internal user number; the school user file resolves that number to
  the displayed user name.
- **SCHOOL_USER -- SPONSOR_STUDENT_RECORD:** each sponsor record stamps the creating
  user's internal user number, giving creation auditability.
- **MENU_CONTROL:** a control record providing the banner display strings; it has no
  record-level relationship to the other entities.

## 5. Key Design Notes

- SPMSPR is the only file this module updates (write on create, delete on Cmd 24, and
  record locks while an existing record is displayed); all other entities are read-only
  references.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The sponsor student list on screen is a derived, in-session subfile (display file
  SCRN3/SCRN4), not a stored entity.
- The delete guard intentionally matches on student + class only (no period or batch),
  so any historical debit note line for that student and class under the customer blocks
  deletion.
- The batch key is the leading key field of SPMSPR; the full record key is batch +
  customer + student + class (used by the duplicate check and by the record
  selection/delete paths).

## 6. Known Gaps and Migration Notes

- Physical file definitions for SPMSPR, ARCUST, SSTMST, SSTMTM, SGMCLS, SGMCCU, SCHUSR,
  SPMDNHL1, SPMDND and MENUCTL are not staged in this folder; field names are inferred
  from the staged RPG (MENUPRF is staged and fully documented).
- The exact key fields of SPMDNHL1 beyond the customer-driven SETLL/READ scan, and of
  SCHUSR beyond the user-number chain, are "Unable to determine from source code."
- The debit note files (SPMDNHL1/SPMDND) are maintained by the School Debit Note
  Creation module family (module S631, program SPM865); their lifecycle is outside this
  module.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM863CL.CLP, SPM863.RPG, SPM863FM.DSPF |
