# Satellite Exam Royalty Reports
## Entity Relationship Diagram (Business View)

> **Module:** Satellite Exam Royalty Reports (SXM679; shared report chain SXM656CL / SXM656JQ / SXM656 with fee id 999)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMRYTL1, TBLSTR, SFCSTR (shared report SXM656); printers SXM656RP, SXM656R2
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

The panel program (SXM679) reads three files: the exam period detail listing (non-zero
fee id rows only), the exam master, and the system control file. The shared batch
report chain (SXM656CL -> SXM656JQ -> SXM656, the same engine used by module S482)
reads the royalty-rate listing and string tables and writes two printer files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows read positioned at the period; only NON-ZERO fee id rows are listed |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate source for the payable report (shared batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (shared batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (shared batch) |
| Royalty Payable Report (main) | SXM656RP (printer) | -- | -- | Written by shared report SXM656; overridden by SXM656JQ |
| Royalty Payable Report (second) | SXM656R2 (printer) | -- | -- | Written by shared report SXM656; overridden by SXM656JQ |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Satellite Selection from Exam Period Detail Listing, Exam Master, and Royalty Reference Files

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
    EXAM_ROYALTY_RATE_LISTING {
        numeric ExamNumber
        numeric Level
        numeric RoyaltyRate
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    SATELLITE_ROYALTY_REPORT {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_ROYALTY_RATE_LISTING }o--|| EXAM_MASTER : "royalty rates per exam"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ SATELLITE_ROYALTY_REPORT : "selection with fee id 999 drives report"
```

> **Rendering note:** relationships among report-side files are application-level reads
> inside the shared batch program SXM656; join keys are inferred from RPG usage because
> the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Period Detail Listing (SXMEPRL1)

**Purpose:** Per-period list of exams with fee id and status. The panel positions a read
at the entered period and lists qualifying rows -- in this module ONLY rows whose fee
id is non-zero (the satellite family), the inverse of the YMS panels.

> **Gap:** the SXMEPRL1 file source is not staged. Fields below are provable from
> SXM679.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicates deduplicated |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id <> 0; the panel passes 999 to the submit chain |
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

### 3.4 Exam Royalty Rate Listing (SXMRYTL1)

**Purpose:** Royalty rates per exam and level; the shared report's rate source.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (key field, inferred) | Numeric 6,0 | Key (inferred) | Read positioned by the report's exam parameter |
| Level | (level field, inferred) | Numeric | -- | Level grouping confirmed in sibling report SXM654 usage |
| Royalty Rate | (rate field, inferred) | Numeric | -- | Unable to determine from source code |

### 3.5 School Master (TBLSTR) and Store/Class String Table (SFCSTR)

**Purpose:** School names (JDA Store Table; TBLSTR layout Available as a staged
reference copy in _SUBPROGRAMS) and string/table references for the shared report.
SFCSTR fields: Unable to determine from source code.

### 3.6 Report Printer Files (SXM656RP, SXM656R2)

**Purpose:** Spooled output of the shared report. SXM656JQ overrides both files to page
size *N 240, 15 CPI before calling SXM656. Field-level report content beyond the staged
.PRTF record formats: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Royalty Rate Listing | Exam Master | SXMRYTL1 -> SGMEXM | Many-to-one, read-only | Inferred | Royalty rates are held per exam; the shared report resolves exam identity from the master. |
| R-003 | Exam Period Detail Listing | Satellite Royalty Report | (selection) -> SXM656RP/R2 | Control flow | Confirmed | Each selected row's exam number + period + fee id 999 becomes one batch job's parameters. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Inverted fee-id filter | This panel lists only NON-ZERO fee id rows (satellite family); the YMS panel SXM655 lists only fee id = 0 rows. Both use the same SXMEPRL1 file and the same submit chain. |
| Shared report engine | SXM679 calls SXM656CL with fee id 999; the engine (SXM656) was changed 020216 to print both YMS & Satellite, so the fee-id parameter selects the data family. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line. |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually; no combined job, no completion feedback. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Staging-folder overlap | SXM656.RPG, SXM656CL.CLP, SXM656JQ.CLP, SXM656RP.PRTF, SXM656R2.PRTF are staged in BOTH the SXM679 and SXM655 folders (byte-identical sizes). The canonical staged copy for this chain is the SXM655 folder; the duplicates here are staging overlap, not separate members. | Migration inventory must de-duplicate |
| File definitions not staged | SXMEPRL1, SGMEXM, SXMRYTL1, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| Report interior | SXM656 reviewed at header/file-spec/call level only (shared with S482). | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-002 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: satellite selection, exam master, royalty reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM679 (module S483) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM679 ERD -- Business View v2.0, module S483.*