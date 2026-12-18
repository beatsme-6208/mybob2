# YMS Examiner Payment Reports
## Entity Relationship Diagram (Business View)

> **Module:** YMS Examiner Payment Reports (SXM652; batch companion chain SXM651CL / SXM651JQ / SXM651)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); TCMST, SXMTCH, SXMERF, SGMGRDL2, SXMRYTL1, TBLSTR, SFCSTR (batch report); printers SXM651RP, SXM651R2, SXM651R3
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

The panel program (SXM652) reads three files: the exam period detail listing, the exam
master, and the system control file. The batch report program (SXM651), submitted per
selected exam, reads the teacher, assignment, examiner-fee-rate, grade, royalty and
school reference files and writes up to three printer files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows read positioned at the period; fee id and status filter rows |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Teacher Master | TCMST | SCSRC | Teacher number (inferred) | Examiner identity for payment lines (batch) |
| Exam Teacher Assignment | SXMTCH | SCSRC | Exam + teacher (inferred) | Examiner assignment per exam (batch) |
| Examiner Fee Rate | SXMERF | SCSRC | Rate key (inferred) | Examiner fee rates (batch) |
| Grade Detail | SGMGRDL2 | SCSRC | Grade + name (inferred) | Grade-level rate reference (batch) |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate reference (batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (batch) |
| Examiner Fee Report (main) | SXM651RP (printer) | -- | -- | Written by batch report; overridden by SXM651JQ (*N 240, 15 CPI) |
| Examiner Fee Report (second) | SXM651R2 (printer) | -- | -- | Written by batch report; overridden by SXM651JQ (*N 132, 10 CPI) |
| Examiner Fee Report (third) | SXM651R3 (printer) | -- | -- | Declared by batch report; usage: Unable to determine from source code |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exam Period Detail Listing, Exam Master, and Examiner Payment Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PERIOD_DETAIL_LISTING {
        numeric ExamPeriod
        string ExamCode
        numeric ExamNumber
        numeric FeeId
        string EntryStatus
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    EXAM_TEACHER_ASSIGNMENT {
        numeric ExamNumber
        numeric TeacherNumber
    }
    EXAMINER_FEE_RATE {
        numeric RateKey
        numeric FeeRate
    }
    EXAM_ROYALTY_RATE_LISTING {
        numeric ExamNumber
        numeric Level
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    EXAMINER_FEE_REPORT_MAIN {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_TEACHER_ASSIGNMENT }o--|| TEACHER_MASTER : "assigns examiner"
    EXAM_TEACHER_ASSIGNMENT }o--|| EXAM_MASTER : "for exam"
    EXAMINER_FEE_RATE }o--|| EXAM_MASTER : "rates per exam family"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ EXAMINER_FEE_REPORT_MAIN : "selection drives report"
```

> **Rendering note:** relationships among report-side files are application-level reads
> inside batch program SXM651; join keys are inferred from RPG usage because the file
> definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Period Detail Listing (SXMEPRL1)

**Purpose:** Per-period list of exams with fee id and status. The panel positions a read
at the entered period and lists qualifying rows into the selection subfile.

> **Gap:** the SXMEPRL1 file source is not staged. Fields below are provable from
> SXM652.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicates deduplicated |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id = 0 |
| Entry Status | SXPSTS | Character 1 | -- | 'V' (void) rows are skipped |

### 3.2 Exam Master (SGMEXM)

**Purpose:** Register of examinations. Read-only.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (chain field, inferred) | Numeric 6,0 | PK (inferred) | From SXPEXN on the detail listing |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Report exam code |
| Exam Name | SXMNAM | Character (inferred) | -- | Panel description; blank when the master row is missing |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Read at program startup (chain key 1).
Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

### 3.4 Batch Report Files (summarised)

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Teacher Master | TCMST | Referenced by SXM651 (keyed file); fields: Unable to determine from source code |
| Exam Teacher Assignment | SXMTCH | Referenced by SXM651 (keyed file); fields: Unable to determine from source code |
| Examiner Fee Rate | SXMERF | Referenced by SXM651 (keyed file); fields: Unable to determine from source code |
| Grade Detail | SGMGRDL2 | Referenced by SXM651 (keyed file); fields: Unable to determine from source code |
| Exam Royalty Rate Listing | SXMRYTL1 | Referenced by SXM651 (keyed file); fields: Unable to determine from source code |
| School Master | TBLSTR | School name resolution (JDA Store Table; layout Available as staged reference copy) |
| Store/Class String Table | SFCSTR | Referenced by SXM651; fields: Unable to determine from source code |

Business names for TCMST / SXMTCH / SXMERF are tentative (derived from the module
purpose "Print Examiner Fee Report"); file sources are not staged.

### 3.5 Report Printer Files (SXM651RP, SXM651R2, SXM651R3)

**Purpose:** Spooled output of the batch report. SXM651JQ overrides SXM651RP (page size
*N 240, 15 CPI) and SXM651R2 (page size *N 132, 10 CPI) before calling SXM651. A third
printer file (SXM651R3) is declared in the report's file specs; whether it receives
output: Unable to determine from source code. Field-level report content beyond the
staged .PRTF record formats: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Teacher Assignment | Teacher Master | SXMTCH -> TCMST | Many-to-one, read-only | Inferred | Examiner assignments reference teacher identity for the payment report. |
| R-003 | Examiner Fee Rate | Exam Master | SXMERF -> SGMEXM | Many-to-one, read-only | Inferred | Fee rates are held per exam family; resolved through the report's exam parameter. |
| R-004 | Exam Period Detail Listing | Examiner Fee Report | (selection) -> SXM651RP/R2/R3 | Control flow | Confirmed | Each selected row's exam number + period + fee id 0 becomes one batch job's parameters. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Fee id filter selects the family | This panel lists only fee id = 0 rows (YMS family); the submit call passes fee id 0 to the shared-style chain. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line. |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually; no combined job, no completion feedback. |
| Per-file print settings | SXM651RP and SXM651R2 get different page-size/CPI overrides in SXM651JQ. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL1, SGMEXM, TCMST, SXMTCH, SXMERF, SGMGRDL2, SXMRYTL1, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| Report interior | SXM651.RPG (~50 KB) reviewed at header/file-spec/call level only. | Report layout fidelity requires live spool comparison |
| Third printer file usage | SXM651R3 declared but its write usage not confirmed. | Verify against live spool behaviour |
| No database-level referential integrity | R-001..R-003 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: exam selection, teacher/assignment/fee-rate references (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM652 (module S484) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM652 ERD -- Business View v2.0, module S484.*