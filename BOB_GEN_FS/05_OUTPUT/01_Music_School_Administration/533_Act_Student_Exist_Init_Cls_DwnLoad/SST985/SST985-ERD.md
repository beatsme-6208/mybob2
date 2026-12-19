# Act Student Cls & Initial Cls Download
## Entity Relationship Diagram (Business View)

> **Module:** Act Student Cls & Initial Cls Download (SST985CL / SST985 / SST986JQ / SST986)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCCT, WRKDLC, WRKDPT, MENUPRF, MENUCTL, WRKSSN, SSTMSX, SSTMTML1, SGMCLS, SGMCCU, SGMCUF, OPTIONS, WORKFILE, SGPOST1
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

The interactive SST985 program opens the school master (TBLSTR), the course unit
reference (SGMCCUL1), the course code reference (SGMCCT), the two multi-select
work files (WRKDLC = selected schools, WRKDPT = selected course units), and the
user/system control files (MENUPRF, MENUCTL). It validates the single selections
and the As-At date, then hands the scope to the CL wrapper.

The background job first calls SST987 (source not found) to build the
student-active list (WRKSSN) for the scope and As-At date. The report program
SST986 then reads each student row and joins it against the student master
(SSTMSX), the school master (TBLSTR), the student initial class record
(SSTMTML1), the class master (SGMCLS), the course unit reference (SGMCCU) and
the course unit fee table (SGMCUF), taking the GST rate from OPTIONS (key 7503)
via GETGST, and writes one detail row per student to the output file (WORKFILE)
and the message file (SGPOST1).

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; supply school short name |
| Course Unit Reference | SGMCCUL1 | SGUNUM | Validate selected course unit; supply unit description |
| Course Code Reference | SGMCCT | SGCNUM | Existence check under the selected course unit (ERR,17 path) |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Course Units (work) | WRKDPT | ASNUM | Multi-selected / single course-unit list |
| Student-Active List (work) | WRKSSN | (member) | Students active as at the date, built by SST987 (source not found) |
| Student Master | SSTMSX | SSNSNM | Student name per student row |
| Student Initial Class | SSTMTML1 | SSNSNM | Initial class number / dates per student |
| Class Master | SGMCLS | SSMCCL | Initial class school and course unit |
| Course Unit | SGMCCU | SGUNUM | Unit name and description for As-At and initial classes |
| Course Unit Fee | SGMCUF | (unit, school, day) | As-At fee lookup by effective window |
| Options Table | OPTIONS | key 7503 | GST code source for the rate lookup |
| Report Output (work) | WORKFILE | (member) | Final CSV detail rows (512 columns) |
| Message File (work) | SGPOST1 | (member) | Message file exported for the email |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The
> student-active list is built by SST987, which is not staged, so its selection
> rules are shown as an unresolved dependency.

### Figure 1 -- Selection, Student-Active List and Report Enrichment

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
        string short_name
    }
    COURSE_UNIT {
        int unit_number PK
        string unit_description
    }
    COURSE_CODE {
        int course_code PK
        int unit_number FK
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSE_UNITS {
        int unit_number
    }
    STUDENT_ACTIVE_LIST {
        int student_number
        string student_name
        int school_number FK
        int class_number
        int course_unit FK
        int class_start_date
        int class_end_date
    }
    STUDENT_MASTER {
        int student_number PK
        string student_name
    }
    STUDENT_INITIAL_CLASS {
        int student_number PK
        int initial_class_number FK
        int initial_start_date
        int initial_end_date
    }
    CLASS_MASTER {
        int class_number PK
        int school_number FK
        int course_unit FK
    }
    COURSE_UNIT_FEE {
        int unit_number FK
        int school_number
        int class_day
        int effective_from
        int effective_to
        int tuition_fee
        int faculty_fee
        int miscellaneous_fee
        int assistant_fee
    }
    OPTIONS_FILE {
        int option_key PK
        string gst_code
    }
    REPORT_OUTPUT {
        int student_number
        int class_number
        int initial_class_number
        int as_at_fee
        int as_at_gst
    }

    SCHOOL_MASTER ||--o{ STUDENT_ACTIVE_LIST : "has active students as at date"
    COURSE_UNIT ||--o{ STUDENT_ACTIVE_LIST : "assigned to"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_UNIT ||--o{ SELECTED_COURSE_UNITS : "user selects"
    COURSE_UNIT ||--o{ COURSE_CODE : "has course codes"
    STUDENT_MASTER ||--o| STUDENT_INITIAL_CLASS : "has initial class record"
    STUDENT_MASTER ||--o{ STUDENT_ACTIVE_LIST : "listed by batch (SST987 not staged)"
    CLASS_MASTER ||--o| STUDENT_INITIAL_CLASS : "referenced as initial class"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee by school and day"
    STUDENT_ACTIVE_LIST ||--o{ REPORT_OUTPUT : "writes detail row"
    COURSE_UNIT_FEE ||--o| REPORT_OUTPUT : "supplies as-at fee"
    OPTIONS_FILE ||--o| REPORT_OUTPUT : "supplies GST rate"
```

---

## 3. Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed (existence check only); read to supply the school short name
  on each detail row.
- **COURSE_UNIT** (SGMCCUL1): One row per course unit. Validated when a single
  unit is typed; also read in SST986 to supply unit name/description.
- **COURSE_CODE** (SGMCCT): One row per course code under a unit. Chained in
  CHKCRU; the found/not-found outcome drives the ERR,17 path (see Observation
  O-05 in the Business Rules Wiki).
- **SELECTED_SCHOOLS / SELECTED_COURSE_UNITS** (WRKDLC / WRKDPT): Multi-member
  work files holding the user's current selection (or "blank = all").
- **STUDENT_ACTIVE_LIST** (WRKSSN): The per-run list of students active as at
  the chosen date within the scope. Built by SST987 (source not found); fields
  observed in use: student number, student name, school, class number, course
  unit, class day, class start/end dates, sort fields SSNTX1/SSNTX2.
- **STUDENT_MASTER** (SSTMSX): One row per student; supplies the student name.
- **STUDENT_INITIAL_CLASS** (SSTMTML1): One row per student carrying the
  initial (first) class number and the initial class start/end dates.
- **CLASS_MASTER** (SGMCLS): One row per class; supplies the initial class's
  school and course unit.
- **COURSE_UNIT_FEE** (SGMCUF): Fee rows per course unit, school and class day
  with an effective-from/effective-to window and the four fee components
  (tuition, faculty, miscellaneous, assistant). Looked up with the As-At date.
- **OPTIONS_FILE** (OPTIONS): Option key 7503 holds the GST code; GETGST
  resolves the rate effective as at the chosen date.
- **REPORT_OUTPUT** (WORKFILE): 512-column fixed detail rows written by SST986
  (title row, header row, one row per student).
- **MESSAGE_FILE** (SGPOST1): The message file exported for the email.
- **USER_PREFERENCE** (MENUPRF): Resolves the logged-in user ID to the internal
  user number (currently used only by the commented-out authority check).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

---

## 4. Relationship Descriptions

- A school **has** active students as at a date (STUDENT_ACTIVE_LIST.school
  number references SCHOOL_MASTER).
- A course unit is **assigned to** a student's As-At class row.
- A course unit **has** course codes (COURSE_CODE); the check under a selected
  unit drives the ERR,17 error path.
- The user **selects** schools and course units into the two multi-member work
  files; blank means the default (all) scope.
- A student **has** an initial class record (STUDENT_INITIAL_CLASS) that
  **references** a class (CLASS_MASTER) for its school and course unit.
- The student-active list **writes** one REPORT_OUTPUT row per student.
- A course unit fee row **supplies** the As-At fee when its effective window
  covers the As-At date (school-specific row first, then all-store row).
- The options file **supplies** the GST rate used on the fee.

---

## 5. Key Design Notes

- The module is a selection-and-schedule front end for a date-based batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- The scope is date-based (As-At DD/MM/YYYY) rather than month-based, which
  distinguishes this module from the S531/S532 extract family.
- "Blank = all" is the default scope for both school and course unit.
- Fee and GST are computed as at the chosen date, not the system date: the fee
  effective window is tested against the As-At date and the GST rate is looked
  up effective on the As-At date.
- The student-active list (WRKSSN) is the single coupling point between the
  unstaged selection program (SST987) and the staged report program (SST986).

---

## 6. Known Gaps and Migration Notes

- SST987 (student-active list build) is not staged. Its selection rules and any
  additional physical files it uses are Unable to determine from source code.
- DEV567/DEV568/DEV584 (email/file path setup) and SMLFTPC1 (FTP delivery) are
  shared utilities not staged here; their internals are out of scope.
- The full field list of WRKSSN is not documented here because only the fields
  read by SST986 and the OPNQRYF key list are observable from staged source.
- MBRGET/ADDMBR/ZAPMBR (work-file member management) are referenced by the CL
  controllers but their source was not found in the searched libraries.
