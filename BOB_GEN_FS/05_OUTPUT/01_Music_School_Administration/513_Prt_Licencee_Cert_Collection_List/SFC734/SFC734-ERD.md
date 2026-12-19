# Prt Licencee Cert Collection List
## Entity Relationship Diagram (Business View)

> **Module:** Prt Licencee Cert Collection List (SFC734CL / SFC734 / SFC735)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST, MENUCTL; printer SFC735RP (SCS 132)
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

All database files are read-only for this module. The panel (SFC734) validates the
selections against the licencee store master, the exam application batch file and the
exam master. The batch job (SFC735) re-reads the exam application batch file for the
store and period and resolves each candidate's grade, name and teacher from the
grade, student, candidate, Yamaha-teacher and centre-teacher masters.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Licencee Store Master | SFCMST | SCSRC | Store number (chain) | Store existence check and description (panel and batch) |
| Exam Application Batch | SXMEAPL2 | SCSRC | Store number + period (position key) | Central -- candidate rows: status, result, grade, candidate number/type, teacher number/type, application number, exam period |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution (panel) |
| Grade Master | SGMGRD | SCSRC | Grade number (chain) | Grade name and the exam number the grade belongs to (batch) |
| Student Master | STMST | SCSRC | Candidate number (chain) | Candidate name when candidate type is '1' (batch) |
| Candidate | SXMCAN | SCSRC | Candidate number (chain) | Candidate name for other candidate types (batch) |
| Yamaha Teacher | SXMTCH | SCSRC | Teacher number (chain) | Teacher name when teacher type is '0' (batch) |
| Centre Teacher Master | TCMST | SCSRC | Teacher number (chain) | Teacher name for other teacher types (batch) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Collection Listing | SFC735RP (printer) | -- | -- | Staged companion; SCS 132-column report |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Store, Candidate Applications, Exam, Grade, Names

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENCEE_STORE_MASTER {
        numeric StoreNumber PK
        string StoreDescription
    }
    EXAM_APPLICATION_BATCH {
        numeric StoreNumber FK
        numeric ExamPeriod FK
        string ApplicationStatus
        string ResultStatus
        numeric GradeNumber FK
        numeric CandidateNumber FK
        char CandidateType
        numeric TeacherNumber FK
        char TeacherType
        string ApplicationNumber
    }
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber FK
        string GradeName
    }
    STUDENT_MASTER {
        numeric CandidateNumber PK
        string FirstName
        string MiddleName
        string LastName
    }
    CANDIDATE {
        numeric CandidateNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    YAMAHA_TEACHER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    CENTRE_TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    SYSTEM_CONTROL {
        string CentreTitle
    }
    COLLECTION_LISTING {
        numeric Sequence
        string CandidateName
        string GradeName
        numeric TeacherNumber
        string TeacherName
        string CertificateNumber
        string SignatureLine
    }
    EXAM_APPLICATION_BATCH }o--|| LICENCEE_STORE_MASTER : "held at store"
    EXAM_APPLICATION_BATCH }o--|| EXAM_MASTER : "applies to exam"
    EXAM_APPLICATION_BATCH }o--|| GRADE_MASTER : "examined in grade"
    GRADE_MASTER }o--|| EXAM_MASTER : "grade belongs to exam"
    EXAM_APPLICATION_BATCH }o--o| STUDENT_MASTER : "type 1 candidate name"
    EXAM_APPLICATION_BATCH }o--o| CANDIDATE : "other candidate name"
    EXAM_APPLICATION_BATCH }o--o| YAMAHA_TEACHER : "type 0 teacher name"
    EXAM_APPLICATION_BATCH }o--o| CENTRE_TEACHER_MASTER : "other teacher name"
    EXAM_APPLICATION_BATCH ||--o| COLLECTION_LISTING : "qualifying row prints one line"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Licencee Store Master (SFCMST)

**Purpose:** Register of licencee (franchise) stores. Chained by the store number
keyed or found via the store search command; the description is shown on the screen
and in the report header.

> **Gap:** the SFCMST file source is not staged. Fields below are provable from
> SFC734.RPG / SFC735.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNO (chain) | Numeric 3,0 (inferred) | PK (inferred) | 3-digit licencee store number keyed on the screen |
| Store Description | SFFRDS | Character 40 (inferred) | -- | Shown on screen and in the report header; blank when the chain misses |

### 3.2 Exam Application Batch (SXMEAPL2)

**Purpose:** Candidate-level exam application rows for licencee stores, keyed by
store number plus exam period. Source of the panel's existence/status checks and of
every printed line in the batch job.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | (record key part 1) | Numeric 3,0 (inferred) | Position key | From the screen store number |
| Exam Period | (record key part 2) | Numeric 6,0 (inferred) | Position key | From the screen period (YYYYMM) |
| Application Status | SXESTS | Character 1 (inferred) | -- | 'C' = confirmed; required for panel pass and for printing |
| Result Status | SXEORS | Character (inferred) | -- | Must be non-blank for a line to print; previously displayed, column removed 28/12/2023 |
| Grade Number | SXGRDN | (inferred) | -- | Chain key into the grade master |
| Candidate Number | SXNUMB | (inferred) | -- | Chain key into student master or candidate file |
| Candidate Type | SXTYPE | Character 1 (inferred) | -- | '1' = student master; other = candidate file |
| Teacher Number | SXETCH | (inferred) | -- | Chain key into Yamaha teacher file or centre teacher master |
| Teacher Type | SXETTY | Character 1 (inferred) | -- | '0' = Yamaha teacher file; other = centre teacher master |
| Exam Period (row) | SXEPER | Character 6 (inferred) | -- | First two digits (year) prefix the certificate number |
| Application Number | SXEAP# | Character 8 (inferred) | -- | Suffix of the 10-character certificate number |

### 3.3 Exam Master (SGMEXML1)

**Purpose:** Register of examinations. Read-only; resolves the exam number and name
from the exam code.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Shown on the screen; passed to the batch job; compared with the grade row's exam number in the batch job |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed beside the code |

### 3.4 Grade Master (SGMGRD)

**Purpose:** Grade register. Chained by the candidate row's grade number in the
batch job; supplies the grade name and the exam number the grade belongs to.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | (chain key) | (inferred) | PK (inferred) | From the candidate row |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the selected exam number or the candidate row is skipped |
| Grade Name | SXMGNM | Character 8 (inferred) | -- | Printed in the grade column |

### 3.5 Student Master (STMST)

**Purpose:** Student register. Chained by the candidate number when the candidate
type is '1'; name parts assembled by SST508.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Candidate Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Last Name | SSFNAM / SSLNAM / SSONAM | Character | Assembled by SST508 into the printed candidate name; blank when the chain misses |

### 3.6 Candidate (SXMCAN)

**Purpose:** Candidate register for non-'1' candidate types. Chained by the candidate
number; name parts assembled by SST508.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Candidate Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Other Name | SXCFNA / SXCLNA / SXCONA | Character 40 | Assembled by SST508 into the printed candidate name; blank when the chain misses |

### 3.7 Yamaha Teacher (SXMTCH)

**Purpose:** Yamaha (head-office) teacher register. Chained by the teacher number when
the teacher type is '0'; name parts assembled by SST508.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain field) | Numeric 5,0 (inferred) | From the candidate row; printed zero-suppressed |
| First / Middle / Other Name | SXFNAM / SXLNAM / SXONAM | Character 40 | Assembled by SST508 into the printed teacher name |

### 3.8 Centre Teacher Master (TCMST)

**Purpose:** Centre (local) teacher register. Chained by the teacher number for other
teacher types; name parts assembled by SST508.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Other Name | STFNAM / STLNAM / STONAM | Character 40 | Assembled by SST508 into the printed teacher name |

### 3.9 System Control (MENUCTL)

**Purpose:** Screen/report title text. Read in the batch job for the centre title.
Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Centre Title | CTLCTR | Character 40 | Report header (position 47) |

### 3.10 Collection Listing (SFC735RP)

**Purpose:** Staged companion printer file (SCS, 132 columns). Header carries the
program name, centre title, date, user ID, time, period, page and school/store number
plus description; detail lines carry sequence number, candidate name (28 chars), grade
(8 chars), teacher number (5 digits), teacher type, teacher name (28 chars) and a
36-character signature line; footer carries "**** END OF REPORT ****".

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Application Batch | Licencee Store Master | SXMEAPL2 -> SFCMST | Many-to-one, read-only | Confirmed (usage) | Store existence check and description; chain miss clears the description. |
| R-002 | Exam Application Batch | Exam Master | SXMEAPL2 -> SGMEXML1 | Many-to-one, read-only | Inferred | Selection is made on the exam master side in the panel; no direct chain in the batch job. |
| R-003 | Exam Application Batch | Grade Master | SXMEAPL2 -> SGMGRD | Many-to-one, read-only | Confirmed (usage) | Grade name per candidate row; rows without a grade row are skipped. |
| R-004 | Grade Master | Exam Master | SGMGRD -> SGMEXML1 | Many-to-one, read-only | Inferred (comparison) | The grade row's exam number must equal the selected exam or the candidate is skipped. |
| R-005 | Exam Application Batch | Student Master / Candidate | SXMEAPL2 -> STMST / SXMCAN | One-to-one per row, read-only | Confirmed (usage) | Candidate name by candidate type; chain miss leaves the name blank. |
| R-006 | Exam Application Batch | Yamaha Teacher / Centre Teacher | SXMEAPL2 -> SXMTCH / TCMST | One-to-one per row, read-only | Confirmed (usage) | Teacher name by teacher type; chain miss zeroes the number and blanks the name. |
| R-007 | Exam Application Batch | Collection Listing | (selection) -> SFC735RP | Control flow | Confirmed | Qualifying rows (grade match, status 'C', result non-blank) print one line each. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-stage production | Panel validates and returns; the CLP submits the actual print as a separate batch job (SFC735) on the MENU16-selected queue. |
| Name assembly is shared | All personal names (candidate and teacher) are assembled by SST508 from first/middle/last parts; there are no stored full-name fields in the printed flow. |
| Type-driven master selection | Candidate type '1' selects the student master, other types the candidate file; teacher type '0' selects the Yamaha teacher file, other types the centre teacher master. |
| Result column history | The result was displayed, then translated (15/11/2021), then removed from the layout (28/12/2023); the non-blank result requirement remains as a filter only. |
| No writes | No database file is written by any program in this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-006 are application-enforced. | Data integrity risk |
| Job queue selection not documented | MENU16 / option 8228 not staged. | Deployment/migration unknown |
| Type codes undocumented | Meaning of candidate type and teacher type values beyond '0'/'1' is not in the staged source. | Business-rule risk in reimplementation |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: store, candidate applications, exam, grade, name masters (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SFC734/SFC735 (module S513) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SFC734 ERD -- Business View v2.0, module S513.*
