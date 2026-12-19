# Exam Certificates Printing
## Entity Relationship Diagram (Business View)

> **Module:** Exam Certificates Printing (SXM590CL / SXM590)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1, TBLSTR, MENUCTL; printers SXM590IP (overlay), SXM590RP (AFPDS line)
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

All database files are read-only for this module. The panel builds its batch selection
subfile from the exam schedule header file, counts passed candidates from the exam
schedule detail file joined to the exam application file, and resolves exam and school
names from the exam master and school master.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Batch Header | SXMSDHL2 | SCSRC | Exam number (position key) | Central -- source of the printable batch subfile; status and schedule period filter the rows |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (position key) | Candidate-level rows; confirmed rows are counted |
| Exam Application | SXMEAP | SCSRC | Application number (chain) | Result-status filter for the passed-candidate count |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (chain) | School short name on each batch line |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Certificate Image Overlay | SXM590IP (printer) | -- | -- | Staged companion; positioned certificate fields (name, grade, result, date) |
| Certificate Line Printer | SXM590RP (printer) | -- | -- | Staged companion; AFPDS line printer 66 x 80 with front overlay |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exam, Schedule Batches, Candidate Applications, School

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    EXAM_SCHEDULE_BATCH {
        numeric ExamNumber FK
        numeric BatchNumber
        string BatchStatus
        date ScheduleDate
        numeric SchoolNumber FK
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber FK
        string DetailStatus
        string ApplicationNumber FK
    }
    EXAM_APPLICATION {
        string ApplicationNumber PK
        string ResultStatus
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string CentreTitle
        string ScreenTitle
    }
    CERTIFICATE_PAGE {
        string CandidateName
        string GradeDescription
        string ResultText
        date ResultDate
    }
    EXAM_SCHEDULE_BATCH }o--|| EXAM_MASTER : "batches per exam"
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "has candidate detail rows"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "detail row references application"
    EXAM_APPLICATION }o--|| EXAM_MASTER : "applies to exam"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_MASTER : "held at school"
    EXAM_SCHEDULE_DETAIL ||--o| CERTIFICATE_PAGE : "passed candidate earns certificate"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Schedule Batch Header (SXMSDHL2)

**Purpose:** Register of exam batches per examination. The panel positions a read at
the exam number and lists qualifying batches into the subfile.

> **Gap:** the SXMSDHL2 file source is not staged. Fields below are provable from
> SXM590.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXAMNO | Numeric (inferred) | Position key | SETLL/READE positioned at the exam number resolved from the exam code |
| Batch Number | SXSBCH | Numeric 6,0 (inferred) | Shown on the line | Zero-suppressed display; the value passed to SXM591/SXM616CL; zero-batch lines are not Select-All-eligible |
| Batch Status | SXSSTS | Character 1 (inferred) | -- | Only 'C' rows are listed |
| Schedule Date | SXSDTE | Date 8 (YYMMDD, inferred) | -- | Year-month part must equal the entered exam period; full date shown as the exam date |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained into the school master for the short name |

### 3.2 Exam Schedule Detail (SXMSDD)

**Purpose:** Candidate-level detail rows under a batch; each confirmed row represents
one candidate application.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (record key, position read) | Numeric 6,0 (inferred) | Position key | SETLL/READE at the batch number |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | Only 'C' rows enter the count loop |
| Application Number | SXDAP# | (inferred) | -- | Chain key into the exam application file |

### 3.3 Exam Application (SXMEAP)

**Purpose:** Application register carrying each candidate's result status; drives the
passed-candidate count.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | (chain key, inferred) | (inferred) | PK (inferred) | From the schedule detail row |
| Result Status | SXEORS | Character (inferred) | -- | Rows with blank, 'F' or 'Q' are not counted as passed; meanings of 'F'/'Q': Unable to determine from source code |

### 3.4 Exam Master (SGMEXML1)

**Purpose:** Register of examinations. Read-only; resolves the exam number and name
from the exam code keyed or found via the search command.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used as the position key into the batch register |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed beside the code; blank when the master row is missing (error shown instead) |

### 3.5 School Master (TBLSTR)

**Purpose:** School/store names. Chained by the batch row's school number; the short
name is shown on each subfile line. Layout Available (staged reference copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Store Number | (chain field) | Numeric | From the batch row's school number |
| Store Short Name | STSHRT | Character | Shown in the school column; blank when the chain misses |

### 3.6 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Read at program startup (chain key 1).
Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

### 3.7 Certificate Printer Definitions (SXM590IP, SXM590RP)

**Purpose:** Staged companion printer definitions for the certificate. SXM590IP is the
image overlay: positioned fields for the candidate name (SNAME, 16-point bold), grade
description (SXMGDS, 12-point), result text (RESULT, 12-point) and the result date
(assembled from day XDD/XD1, month SMTH/SMTH1 and year SYER/SYER1 with a comma), plus
header/overlay/endpage control formats. SXM590RP is the AFPDS line printer whose
creation command (staged as comments in the PRTF) sets page size 66 x 80, text
"Examination Certificate Printing", and page/form/front-overlay definitions from
*LIBL/SXM590. The panel program opens no printer; writes are performed by the
not-staged print programs (SXM591, SXM616 chain). Actual spooled content: Unable to
determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Batch | Exam Master | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | Batches are read positioned at the exam number resolved from the exam code. |
| R-002 | Exam Schedule Detail | Exam Schedule Batch | SXMSDD -> SXMSDHL2 | One-to-many, read-only | Confirmed (usage) | Detail rows are read from the batch position for the candidate count. |
| R-003 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | One-to-one per row, read-only | Confirmed (usage) | Each confirmed detail row is chained to its application to read the result status. |
| R-004 | Exam Schedule Batch | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | School short name per batch; blank when the chain misses. |
| R-005 | Exam Application | Exam Master | SXMEAP -> SGMEXML1 | Many-to-one, read-only | Inferred | Application context comes from the batch's exam; no direct chain is coded in this program. |
| R-006 | Passed candidate | Certificate Page | (selection) -> SXM590IP/SXM590RP | Control flow | Confirmed | The staged printer definitions carry the candidate name, grade, result and date for each certificate. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Passed-candidate count is a 2-level filter | Confirmed detail rows only, and only when the linked application result status is not blank/'F'/'Q'. |
| Best-effort school names | Missing school rows leave the school column blank without error. |
| No category gate | Unlike the result-notice module, any exam category is processed here. |
| Print output out of scope of the panel | SXM590 writes no files; the certificate is produced by the not-staged print programs using the staged SXM590IP/SXM590RP definitions. |
| Legacy file specs commented out | Grade master, student master, candidate, block-field file specs and the panel's own printer spec are commented out in SXM590.RPG. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1 layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-005 are application-enforced. | Data integrity risk |
| Print programs missing from mirror | SXM591, SXM616CL, SXM592, SXM593, SXM505 have no staged source. | Their ERD contribution cannot be documented |
| Source form definition missing | SXM590RP references *LIBL/SXM590 page/form definitions; the form definition member is not staged. | Certificate image cannot be fully reconstructed |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: exam, schedule batches, candidate applications, school (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM590 (module S512) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM590 ERD -- Business View v2.0, module S512.*
