# HG Grade Exam Result Notice Letter
## Entity Relationship Diagram (Business View)

> **Module:** HG Grade Exam Result Notice Letter (SXM599CL / SXM599)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDHL2, SXMSDD, SXMECA, SGMEXML1, TBLSTR, MENUCTL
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

All files are read-only for this module. The panel builds its batch selection subfile
from the exam schedule header file, counts candidates from the exam schedule detail
file, checks the exam against the exam candidate register and exam master, and
resolves school names from the school master.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Batch Header | SXMSDHL2 | SCSRC | Exam number (position key) | Central -- source of the printable batch subfile; status and schedule period filter the rows |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (position key) | Candidate counting per batch (confirmed rows only) |
| Exam Candidate Application Register | SXMECA | SCSRC | Exam number (chain) | Registration check and exam category ('HG') restriction |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (chain) | School short name on each batch line |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata block,
> the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exam, Schedule Batches, Details, School

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    EXAM_CANDIDATE_APPLICATION {
        numeric ExamNumber FK
        string ExamCategory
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
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string CentreTitle
        string ScreenTitle
    }
    EXAM_CANDIDATE_APPLICATION }o--|| EXAM_MASTER : "belongs to exam"
    EXAM_SCHEDULE_BATCH }o--|| EXAM_MASTER : "batches per exam"
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "has candidate detail rows"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_MASTER : "held at school"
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
> SXM599.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXAMNO | Numeric (inferred) | Position key | SETLL/READE positioned at the exam number resolved from the exam code |
| Batch Number | SXSBCH | Numeric 6,0 (inferred) | Shown on the line | Displayed zero-suppressed; the value passed to the print programs; zero-batch lines are not Select-All-eligible |
| Batch Status | SXSSTS | Character 1 (inferred) | -- | Only 'C' rows are listed |
| Schedule Date | SXSDTE | Date 8 (YYMMDD, inferred) | -- | Year-month part must equal the entered exam period; full date shown as the exam date |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained into the school master for the short name |

### 3.2 Exam Schedule Detail (SXMSDD)

**Purpose:** Candidate-level detail rows under a batch; used only to count confirmed
candidates per batch line.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (record key, position read) | Numeric 6,0 (inferred) | Position key | SETLL/READE at the batch number |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | Only 'C' rows are counted in the candidate count |

### 3.3 Exam Candidate Application Register (SXMECA)

**Purpose:** Register proving that an examination has candidate entries and carrying
the exam category that gates this module.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain key, inferred) | Numeric 6,0 | PK (inferred) | Chained with the exam master's exam number |
| Exam Category | SXECAT | Character 2 (inferred) | -- | Must equal 'HG' (the single active element of the program's category table) |

### 3.4 Exam Master (SGMEXML1)

**Purpose:** Register of examinations. Read-only; resolves the exam number and name
from the exam code keyed or found via the search command.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used as the position key into the batch register and the chain key into the candidate register |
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

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Candidate Application | Exam Master | SXMECA -> SGMEXML1 | Many-to-one, read-only | Confirmed | The panel chains the candidate register by exam number to prove registration and read the category. |
| R-002 | Exam Schedule Batch | Exam Master | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | Batches are read positioned at the exam number resolved from the exam code. |
| R-003 | Exam Schedule Detail | Exam Schedule Batch | SXMSDD -> SXMSDHL2 | One-to-many, read-only | Confirmed (usage) | Candidate count = confirmed detail rows read from the batch position. |
| R-004 | Exam Schedule Batch | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | School short name per batch; blank when the chain misses. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Category gate is hard-coded | Only 'HG' is in the program's category table; the second table element and its AND-condition are commented out. |
| Two-level list/count | The subfile lists batches (SXMSDHL2); the candidate count is a separate positioned count over SXMSDD, so a batch with zero confirmed candidates still appears with count 0. |
| Best-effort school names | Missing school rows leave the school column blank without error. |
| Print output out of scope | This module writes no files; all notice printing is done by the not-staged programs SXM605CL, SXM606, SXM592, SXM593. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMSDHL2, SXMSDD, SXMECA, SGMEXML1 layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |
| Print programs missing from mirror | SXM605CL, SXM606, SXM592, SXM593, SXM505 have no staged source. | Their ERD contribution cannot be documented |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: exam, schedule batches, details, school (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM599 (module S511) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM599 ERD -- Business View v2.0, module S511.*
