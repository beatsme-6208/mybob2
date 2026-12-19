# Examination Fee Table Listing
## Entity Relationship Diagram (Business View)

> **Module:** Examination Fee Table Listing (SXM568CL / SXM568 / SXM512JQ / SXM512)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT, MENUCTL; printer SXM512RP (SCS 132)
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

The panel (SXM568) reads the exam master for validation and (when "all exams" is
selected) to build the selection list, and writes that selection to the temporary
work file WRKDPT. The batch job (SXM512) reads the exam master sequentially and
keeps the exams present in WRKDPT, then walks the per-exam grade register
(SGMGRDL2) and the per-grade fee table (SGMEXF). Supporting lookups are the options
table (GST code), the system date table (GST effective date) and the system control
file (title). The only output is the SXM512RP spooled report.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain); exam number (usage key) | Central -- exams to validate, select and list |
| Selection Work File | WRKDPT | SCSRC (work file) | Exam number (chain, usage) | Temporary per-run selection staging (one record per selected exam) |
| Grade Register | SGMGRDL2 | SCSRC | Exam number (position); grade number (usage key) | Grades of each kept exam |
| Fee Table | SGMEXF | SCSRC | Grade number (position) | Fee records: amounts, GST flag, dates, status, exam period |
| Options | OPTIONS | CTLSRC | Option number 7503 (chain) | GST code |
| System Date Table | INVDAT | SCSRC | Chain key 1 | GST effective date and century |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Fee Listing | SXM512RP (printer) | -- | -- | Staged companion; SCS 132-column report |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exams, Grades, Fee Records, Selection

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    SELECTION_WORKFILE {
        numeric ExamNumber FK
        string SelectedFlag
        numeric DeptRangeFrom
        numeric DeptRangeTo
        numeric ClassRangeFrom
        numeric ClassRangeTo
    }
    GRADE_REGISTER {
        numeric ExamNumber FK
        numeric GradeNumber
        string GradeName
        string GradeDescription
    }
    FEE_RECORD {
        numeric GradeNumber FK
        date CreationDate
        date ExamDate
        date EndDate
        date UpdatedDate
        numeric ExamFee
        numeric FacilityFee
        numeric MiscFee
        numeric ExaminerFee
        numeric ExamPaperFee
        char GSTFlag
        char RecordStatus
        numeric ExamPeriod
    }
    OPTIONS {
        numeric OptionNumber PK
        string GSTCode
    }
    SYSTEM_DATE_TABLE {
        numeric RowKey PK
        date GSTEffectiveDate
        numeric Century
    }
    SYSTEM_CONTROL {
        string CentreTitle
    }
    FEE_LISTING {
        string ExamCode
        string ExamName
        numeric GradeNumber
        string GradeDescription
        numeric TotalAmount
        numeric GSTRate
        date StartDate
        date EndDate
    }
    EXAM_MASTER ||--o{ GRADE_REGISTER : "has grades"
    GRADE_REGISTER ||--o{ FEE_RECORD : "has fee records"
    EXAM_MASTER }o--o| SELECTION_WORKFILE : "selected for this run"
    FEE_RECORD ||--o| FEE_LISTING : "qualifying record prints one line"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Master (SGMEXML1)

**Purpose:** Register of examinations. The panel chains it by exam code for
validation and, when the exam code is blank, sequentially reads it to write an
"all exams" selection. The batch job sequentially reads it as the outer loop of
the report.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | WXMSNM / EXAM (usage) | Character 8 | PK (inferred) | Keyed on the screen or returned by the multi selection |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Chain key into WRKDPT, SGMGRDL2 and the work-file record |
| Exam Name | SXMNAM | Character 40 (inferred) | -- | Displayed on the screen and in the report break line |

### 3.2 Selection Work File (WRKDPT)

**Purpose:** Temporary per-run staging of the selected exams. The CLP creates a
member and overrides the file to it; the panel writes one record per selected exam
(exam number, zeroed department and class ranges, flag 'Y'); the batch job chains it
by exam number to decide which exams to list. The member is deleted after the run.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | ASNUM | Numeric 6,0 (inferred) | Chain key (inferred) | From the exam master |
| Dept Range From / To | IDEPT / ISDEPT | Numeric (inferred) | -- | Zeroed by the panel = "all" |
| Class Range From / To | ICLAS / ISCLAS | Numeric (inferred) | -- | Zeroed by the panel = "all" |
| Selected Flag | MEXCDE | Character 1 (inferred) | -- | 'Y' for every written record |

### 3.3 Grade Register (SGMGRDL2)

**Purpose:** Grades per exam. Positioned at the exam number in the batch job; each
grade row drives the fee-table read.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | Position key | From the exam master row |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Position key into the fee table; printed |
| Grade Name | SXMGNM | Character 8 (inferred) | -- | Printed in the grade column |
| Grade Description | SXMGDS | Character 30 (inferred) | -- | Printed in the description column |

### 3.4 Fee Table (SGMEXF)

**Purpose:** Fee records per grade -- the heart of the listing. Positioned at the
grade number; each row is filtered by creation date and status, then printed with
computed GST.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | Position key | From the grade register |
| Creation Date | SXECDT | Date 8 (YYYYMMDD, inferred) | -- | Must equal the selected creation date when one is given |
| Exam Date (start) | SXEEDT | Date 8 (inferred) | -- | Printed as "Start Date" (converted to DDMMYYYY) |
| End Date | SXENDT | Date 8 (inferred) | -- | Zero = open-ended (treated as 99999999); drives the 'A'/'I' status filter |
| Updated Date | SXEUDT | Date 8 (inferred) | -- | Printed as "Updated Date" |
| Exam Fee | SXEEXM | Numeric (inferred) | -- | Printed |
| Facility Fee | SXEFAC | Numeric (inferred) | -- | Printed; added to the total |
| Miscellaneous Fee | SXEMIS | Numeric (inferred) | -- | Printed; added to the total |
| Examiner Fee | SXEEXR | Numeric (inferred) | -- | Added to the total only (display removed 25/02/2016) |
| Exam Paper Fee | SXEEPR | Numeric 6,0 (inferred) | -- | Printed as "Exam Period" column (4-digit numeric display) |
| GST Flag | SXEGST | Character 1 (inferred) | -- | 'N'/' ' exclusive, 'Y' inclusive, 'A' no GST |
| Record Status | SXESTS | Character 1 (inferred) | -- | Printed at the end of the line |

### 3.5 Options (OPTIONS)

**Purpose:** System options table. Chained at option number 7503 in the batch job
for the GST code (blank when the option row is missing). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Option Number | 7503 (chain) | Numeric | Fixed in the program |
| GST Code | CTLQAL (usage) | Character | Passed to GETGST |

### 3.6 System Date Table (INVDAT)

**Purpose:** System date/century table. Chained at key 1 in the batch job for the
GST effective date (WQDATE) and century (WICENT) used when the fee record is still
active.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Row Key | 1 (chain) | Numeric | Fixed in the program |
| GST Effective Date | DATCUR (usage) | Date 6 (YYMMDD) | Query date for active fee records |
| Century | DATCEN (usage) | Character 10 | Century for the above date |

### 3.7 System Control (MENUCTL)

**Purpose:** Centre title for the report header. Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Centre Title | CTLCTR | Character 40 | Report header (position 47) |

### 3.8 Fee Listing (SXM512RP)

**Purpose:** Staged companion printer file (SCS, 132 columns). HEADER: program name,
centre title, date, user ID, "Examination Fee Table", time, fee status, page, and
the creation date (only when selected, under indicator 71); two-row column labels
(Grade Code, Grade Description, Exam/Facility/Misc Amount, GST Flag, Total Amount,
GST Rate, Exam Period, Start/End/Updated Date, Sts). BRK01: "Exam :" code and name.
DETAIL: grade number, grade name, grade description, exam fee, facility fee, misc
fee, GST flag, total, GST rate (percentage), exam period, start/end/updated dates,
record status. FOOTER: "**** END OF REPORT ****".

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Master | Grade Register | SGMEXML1 -> SGMGRDL2 | One-to-many, read-only | Confirmed (usage) | Grades are read positioned at each kept exam number. |
| R-002 | Grade Register | Fee Table | SGMGRDL2 -> SGMEXF | One-to-many, read-only | Confirmed (usage) | Fee records are read positioned at each grade number. |
| R-003 | Exam Master | Selection Work File | SGMEXML1 -> WRKDPT | One-to-one per exam, read/write | Confirmed (usage) | The panel writes one selection record per selected exam; the batch job chains it to keep or skip the exam. |
| R-004 | Fee Record | Fee Listing | (selection) -> SXM512RP | Control flow | Confirmed | Qualifying fee records (creation-date and status filters) print one line each with computed GST. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Per-run staging via member override | The selection travels from the interactive job to the batch job through a named member of the work file WRKDPT plus OVRDBF; created by ADDMBR, deleted by ZAPMBR on both the cancel and post-run paths. |
| "All exams" materialised explicitly | A blank exam code expands to one WRKDPT record per exam at accept time, not at report time. |
| GST computed at report time | Amounts are stored GST-net or GST-inclusive per the record's flag; the printed total and rate are computed in the batch job using the GST code and effective-date rules. |
| End date drives both the status filter and the GST date | A zero end date is treated as 99999999 (still active); the 'A'/'I' status selection and the GST query date both key off this comparison with the system date. |
| No permanent data changes | The only writes are to the temporary WRKDPT member, which is removed after the run. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-003 are application-enforced. | Data integrity risk |
| Multi selection path not staged | SXM566 (Cmd02) is absent; how multi selections reach WRKDPT cannot be confirmed. | Business-rule risk in reimplementation |
| Fee status table not staged | The SZSTSF value set and the "?" default are not in the mirror. | Validation rules only partially provable |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: exams, grades, fee records, per-run selection (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM568/SXM512 (module S514) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM568 ERD -- Business View v2.0, module S514.*
