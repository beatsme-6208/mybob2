# Corporate Student Batch Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** Corporate Student Batch Enquiry (SPM864CL / SPM864)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable); file layouts inferred from program usage and the sibling S629 (SPM863) set
> **Physical Files:** SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS, SGMCCU, MENUPRF, MENUCTL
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
| Corporate Sponsor Student Record | SPMSPR (customer-keyed logical SPMSPRL1) | Batch number (record unique per batch + customer + student + class) | The list source; read sequentially in batch mode or via the customer-keyed logical in customer mode |
| Customer Master | ARCUST | Customer number | Display name (business name, else personal name parts) |
| Class Master | SGMCLS | Class number | School of the class (feeds the SGM527 authority filter); course unit of the class |
| Student Master | SSTMST | Student number | Student name in the per-student detail enquiry ('I' selection) |
| Course Unit Master | SGMCCU | Course unit code | Course unit name in the per-student detail enquiry ('I' selection) |
| Menu User Profile | MENUPRF | Signed-in user profile | Source of the internal user number used by the authority filter |
| Menu Control | MENUCTL | Control record key '1' | Control centre banner text |
| School Access Authority | consulted via program SGM527 (file not staged) | User + school | Per-row authorised (Y) / not authorised (N) result |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_STUDENT_RECORD : "sponsors"
    SPONSOR_STUDENT_RECORD }o--|| CLASS_MASTER : "sponsored class"
    CLASS_MASTER }o--|| SCHOOL : "held at"
    SPONSOR_STUDENT_RECORD }o--o| STUDENT_MASTER : "sponsored student"
    CLASS_MASTER }o--o| COURSE_UNIT : "course unit of"
    MENU_USER_PROFILE ||--o| INTERNAL_USER : "resolves to"
    INTERNAL_USER }o--o{ SCHOOL : "authorised for via SGM527"
    MENU_CONTROL ||--|| MODULE_SESSION : "supplies banner"

    CUSTOMER {
        number CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    SPONSOR_STUDENT_RECORD {
        number BatchNumber
        number CustomerNumber
        number StudentNumber
        number ClassNumber
    }
    CLASS_MASTER {
        number ClassNumber
        number SchoolNumber
        string CourseUnitCode
    }
    SCHOOL {
        number SchoolNumber
    }
    STUDENT_MASTER {
        number StudentNumber
        string StudentNameParts
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    MENU_USER_PROFILE {
        string UserProfile
        number InternalUserNumber
    }
    INTERNAL_USER {
        number InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCentreText
    }
    MODULE_SESSION {
        string NowSearchingOn
        number SystemDate
        string ModeFlag
    }
```

## 3. Entity Definitions

### 3.1 Corporate Sponsor Student Record (SPMSPR; logical SPMSPRL1)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Corporate sponsor batch number (first key field; the batch-mode search key) |
| SPSSNM | Numeric | Sponsoring customer number (key part; the customer-mode search key via the customer-keyed logical) |
| SPSSTN | Numeric | Sponsored student number (key part) |
| SPSCLN | Numeric | Sponsored class number (key part; chained to the class master for the school) |
| SPSCDT / SPSCTI / SPSCID | Date / Time / Numeric | Creation audit (date, time, created-by internal user number) -- not consumed by this module |

The customer-mode list is read through the customer-keyed logical file SPMSPRL1
(the program renames its keyed access as WPMSPRL1).

### 3.2 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | The sponsoring customer (key) |
| CSBUSN | Char | Business name; used for display when present |
| CSFRST / CSLAST / CSMAID | Char | Personal name parts; combined by ARR004 when the business name is blank |

### 3.3 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The sponsored class (key) |
| STRNUM | Numeric | School of the class (used by the SGM527 authority filter) |
| SGUNUM | Char | Course unit of the class (links to the course unit master) |

### 3.4 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | The sponsored student (key) |
| SSFNAM / SSLNAM / SSONAM | Char | Student name parts; combined by ARR004 into the student name shown in the detail enquiry |

### 3.5 Course Unit Master (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown in the detail enquiry |

### 3.6 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile (key; chained with the signed-in profile) |
| MENUSR | Numeric 5 | Internal user number; copied into the session (zero when no record) |
| Other profile fields | Char / Numeric | Other profile defaults -- not consumed by this module |

### 3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record; the program chains key '1' once at start-up |
| CTLCTR | Char | Control-centre text displayed in the screen banner |

### 3.8 School Access Authority (via SGM527; file not staged)

| Field | Type | Business meaning |
|---|---|---|
| User (internal number) | Numeric | The session internal user number (from the menu user profile) |
| School number | Numeric | The class's school number (from the class master) |
| Result | Char | 'Y' = authorised (row kept); any other value = not authorised (row skipped silently) |

## 4. Relationship Descriptions

- **CUSTOMER -- SPONSOR_STUDENT_RECORD:** a corporate customer sponsors one or more
  student/class combinations; each sponsor record carries the customer number. In
  customer mode the list is read through the customer-keyed logical (SPMSPRL1).
- **SPONSOR_STUDENT_RECORD -- CLASS_MASTER:** each sponsor record references the
  sponsored class; the class master is chained to obtain the class's school for the
  authority filter (and, in the detail enquiry, its course unit).
- **CLASS_MASTER -- SCHOOL:** the class belongs to a school; the school number is
  the authority-check dimension. The school master file itself is not referenced by
  this module.
- **SPONSOR_STUDENT_RECORD -- STUDENT_MASTER:** each sponsor record references the
  sponsored student; the student master is chained in the detail enquiry ('I'
  selection) for the student name, but is not used by the list build.
- **CLASS_MASTER -- COURSE_UNIT:** the class references a course unit; the course
  unit master is chained in the detail enquiry ('I' selection) for the course unit
  name only.
- **MENU_USER_PROFILE -- INTERNAL_USER:** the signed-in user profile resolves to an
  internal user number (zero when the profile is absent); that identity drives the
  per-row authority filter.
- **INTERNAL_USER -- SCHOOL (via SGM527):** the internal user is authorised for zero
  or more schools; only rows whose class school is authorised are kept.
- **MENU_CONTROL -- MODULE_SESSION:** the menu control record (key '1') supplies the
  control-centre banner text for the session.

## 5. Key Design Notes

- The module is read-only against every file; no record is written, updated or
  deleted.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The active list build uses SPMSPR/SPMSPRL1, ARCUST, SGMCLS, MENUPRF and MENUCTL
  (it reads to end of file; the subfile is declared for 11 rows, 10 per display
  page). The active detail enquiry additionally uses SSTMST and SGMCCU.
- The school access authority is not a stored entity in this module; it is an
  external check (SGM527) whose underlying file is not staged.

## 6. Known Gaps and Migration Notes

- Physical/logical file definitions for SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS
  and SGMCCU are not staged in this folder; layouts are documented from program
  usage and the sibling S629 (SPM863) set. MENUPRF and MENUCTL layouts are
  documented from the staged MENUPRF profile and program usage.
- The SGM527 authority file is not staged; only its call signature and Y/N result
  are documented.
- The school master file is not referenced by this module, so the SCHOOL entity has
  no physical file in this diagram.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM864CL.CLP, SPM864.RPG, SPM864FM.DSPF |
