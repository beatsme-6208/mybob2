# Satellite Exam Fee Collection Rpt
## Entity Relationship Diagram (Business View)

> **Module:** Satellite Exam Fee Collection Rpt (SXM678; batch companion chain SXM654CL / SXM654JQ / SXM654)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, TBLSTR, SFCSTR (batch report); printers SXM654RP, SXM654R2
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

The panel program (SXM678) reads three files: the exam period detail listing, the exam
master, and the system control file. The batch report program (SXM654), submitted per
selected exam with fee id 999 (satellite family), reads the fee-rate, royalty-rate,
application, payment, student, grade and school reference files and writes two printer
files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows are read positioned at the period; fee id and status filter the rows |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Exam Period Rate Detail | SXMEPRL2 | SCSRC | Report YM + exam code + grade (inferred) | Fee rate lookup for the report (batch) |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate reference (batch) |
| Exam Application | SXMEAP | SCSRC | Application number (inferred) | Candidate/application detail (batch) |
| Student Master | SSTMST | SCSRC | Student number (inferred) | Student identity for detail lines (batch) |
| Payment Header | SPMPAY | SCSRC | Payment number (inferred) | Payment amounts (batch) |
| Payment History Header | SPMPYHL3 | SCSRC | -- | Payment history (batch) |
| Payment Detail | SPMPYD | SCSRC | School + payment number (inferred) | Payment detail lines (batch) |
| Exam Schedule Detail | SXMSDDL2 | SCSRC | Batch + group (inferred) | Schedule detail (batch) |
| Grade Master | SGMGRD | SCSRC | Grade (inferred) | Grade names (batch) |
| Grade Detail | SGMGRDL2 | SCSRC | Grade + name (inferred) | PFT fee-rate grade lookup for exams 59/85 (batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (batch) |
| Exam Fee Report (main) | SXM654RP (printer) | -- | -- | Written by batch report; overridden by SXM654JQ |
| Exam Fee Report (second) | SXM654R2 (printer) | -- | -- | Written by batch report |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exam Period Detail Listing, Exam Master, and Report Reference Files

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
    EXAM_PERIOD_RATE_DETAIL {
        numeric ReportYearMonth
        string ExamCode
        string Grade
        numeric FeeRate
        numeric FeeId
    }
    EXAM_ROYALTY_RATE {
        numeric ExamNumber
        numeric Level
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber
    }
    PAYMENT_HEADER {
        numeric PaymentNumber
    }
    PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric PaymentNumber
    }
    GRADE_DETAIL {
        string GradeName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    EXAM_FEE_REPORT_MAIN {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_PERIOD_RATE_DETAIL }o--|| EXAM_MASTER : "rates per exam code"
    PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "has details"
    PAYMENT_DETAIL }o--|| SCHOOL_MASTER : "paid at school"
    EXAM_APPLICATION }o--|| EXAM_MASTER : "applies to exam"
    GRADE_DETAIL }o--|| EXAM_MASTER : "PFT grade rate for exams 59 and 85"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ EXAM_FEE_REPORT_MAIN : "selection drives report"
```

> **Rendering note:** relationships among the report-side files are application-level
> reads inside batch program SXM654; their join keys are inferred from RPG chain/read
> usage because the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Period Detail Listing (SXMEPRL1)

**Purpose:** Per-period list of exams with their fee id and status. The panel positions
a read at the entered period and lists qualifying rows into the selection subfile.

> **Gap:** the SXMEPRL1 file source is not staged. Fields below are provable from
> SXM678.RPG / SXM654.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicate codes deduplicated by the panel |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master for the description; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id = 0; the report family is selected downstream by the fee id parameter (999 from this panel) |
| Entry Status | SXPSTS | Character 1 | -- | 'V' (void) rows are skipped by the panel |

### 3.2 Exam Master (SGMEXM)

**Purpose:** Register of examinations. Read-only; resolves exam short code and name.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (chain field, inferred) | Numeric 6,0 | PK (inferred) | From SXPEXN on the detail listing |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Read by the batch report for the report exam code |
| Exam Name | SXMNAM | Character (inferred) | -- | Panel description column; blank when the master row is missing (no error) |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Read at program startup (chain key 1).
Source: shared control file, Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

### 3.4 Exam Period Rate Detail (SXMEPRL2)

**Purpose:** Fee rates per exam period, exam code and grade; the batch report's rate
source. Read with SETLL/READE on a report-YM + exam-code + grade key with fee-id
matching logic.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Report Year-Month | (key field, inferred) | Numeric 6,0 | Key part 1 | From the report parameter |
| Exam Code | (key field, inferred) | Character 8 | Key part 2 | Matched against the requested exam code family |
| Grade | SXPGRC | Character (inferred) | Key part 3 | Matched against the summary grade accumulator |
| Fee Rate | SXPEFR | Numeric (inferred) | -- | Loaded into the rate accumulator; also used for the PFT rate of exams 59/85 |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Matched against the requested fee id (999 from this panel) |

### 3.5 Batch Report Reference Files (summarised)

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Exam Royalty Rate Listing | SXMRYTL1 | Read positioned/forward by exam number and level (SXYLVL) in SXM654 |
| Exam Application | SXMEAP | Chained by application number (SXDAP#) in SXM654 |
| Student Master | SSTMST | Referenced by SXM654 (fields: Unable to determine from source code) |
| Payment Header | SPMPAY | Chained by payment number (SXNUMB) in SXM654 |
| Payment History Header | SPMPYHL3 | Referenced by SXM654 (fields: Unable to determine from source code) |
| Payment Detail | SPMPYD | Read by school + payment number key (SPHTRM, SPHNUM) in SXM654 |
| Exam Schedule Detail | SXMSDDL2 | Read by batch + group key (SXPEBH, SXPGRN) in SXM654 |
| Grade Master | SGMGRD | Referenced by SXM654 (chain usage commented out in the 020216 amendment; Unable to determine from source code whether still active) |
| Grade Detail | SGMGRDL2 | Chained by grade for the PFT rate (grade '88') for exams 59/85 |
| School Master | TBLSTR | School name resolution (JDA Store Table; layout Available in staging reference copy) |
| Store/Class String Table | SFCSTR | Referenced by SXM654 (fields: Unable to determine from source code) |

### 3.6 Report Printer Files (SXM654RP, SXM654R2)

**Purpose:** Spooled output of the batch report. SXM654JQ overrides SXM654RP to
page size *N 240, 15 CPI before calling SXM654. SXM654 writes summary, grade, detail
and break line output records. A third printer file spec (SXM654R3) is commented out in
SXM654.RPG. Layouts: the staged PRTF sources define the record formats; field-level
report content: Unable to determine from source code beyond the record formats in the
.PRTF members.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Period Rate Detail | Exam Master | SXMEPRL2 -> SGMEXM | Many-to-one, read-only | Confirmed | Report rates are keyed by report YM + exam code + grade; the PFT lookup for exams 59/85 chains grade detail for grade '88'. |
| R-003 | Payment Header | Payment Detail | SPMPAY -> SPMPYD | One-to-many | Confirmed (usage) | Report reads payment details by school + payment number. |
| R-004 | Exam Application | Exam Master | SXMEAP -> SGMEXM | Many-to-one, read-only | Inferred | Application detail is chained per application number; exam context comes from the report parameter. |
| R-005 | Exam Period Detail Listing | Exam Fee Report | (selection) -> SXM654RP/R2 | Control flow | Confirmed | Each selected detail row's exam number + period + fee id 999 becomes one batch job's parameters. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Fee id parameter selects the family | This panel lists fee id = 0 rows of the detail listing (same filter as the YMS panel) but submits fee id 999; the YMS panel (SXM653) submits 0. Inside the report program, fee id 0 restricts processing to YMS-only rows, while the non-zero fee id (999) removes the fee-id restriction for the satellite run. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line (first occurrence wins). |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually (one per Accept); there is no combined job and no completion feedback. |
| Print settings in the job CLP | Page size and CPI are set by OVRPRTF inside SXM654JQ, not by the report program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL1, SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, SFCSTR layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| SGMEXM layout not staged | Exam master fields inferred from usage. | Same as above |
| Entry CLP not staged | No CLP member in the SXM678 folder; the calling menu is not staged. | Menu-level control: Unable to determine from source code |
| Report interior | SXM654.RPG line-level formatting reviewed at logic level only (shared with module S481, documented there). | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Exam Period Detail Listing, Exam Master, report reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM678 (module S697) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM678 ERD -- Business View v2.0, module S697.*
