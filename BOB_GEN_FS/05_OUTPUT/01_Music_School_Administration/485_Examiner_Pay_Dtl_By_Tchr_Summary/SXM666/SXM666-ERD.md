# Examiner Payment Details By Teacher and Summary
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Payment Details By Teacher / Summary (SXM666 panel; wrapper SXM666CL; batch chain SXM667JQ / SXM667)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** MENUCTL (panel); SXMEPRL3, TCMST, SXMTCH, TBLSTR, SFCSTR (batch report SXM667); printers SXM667RP, SXM667R2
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

The panel program (SXM666) reads the system control file only -- it collects the
period, family option and optional run-at schedule from the user. The batch report
program (SXM667), submitted per request via SXM667JQ, reads the payment detail
listing, teacher, assignment and school reference files and writes two printer files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text (panel and report) |
| Payment Detail Listing 3 | SXMEPRL3 | SCSRC | Period + fee id + teacher (inferred) | Examiner payment detail source for the report |
| Teacher Master | TCMST | SCSRC | Teacher number (inferred) | Examiner identity (report) |
| Exam Teacher Assignment | SXMTCH | SCSRC | Exam + teacher (inferred) | Examiner assignment per exam (report) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (report) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (report) |
| Examiner Payment Detail Report (main) | SXM667RP (printer) | -- | -- | Written by report SXM667 |
| Examiner Payment Detail Report (second) | SXM667R2 (printer) | -- | -- | Written by report SXM667 |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Examiner Payment Detail Listing, Teacher/Assignment References, and Report Output

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYMENT_DETAIL_LISTING {
        numeric ExamPeriod
        numeric FeeId
        numeric TeacherNumber
        numeric PaymentAmount
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    EXAM_TEACHER_ASSIGNMENT {
        numeric ExamNumber
        numeric TeacherNumber
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    EXAMINER_PAYMENT_DETAIL_REPORT {
        string ReportLines
    }
    PAYMENT_DETAIL_LISTING }o--|| TEACHER_MASTER : "detail rows name the examiner"
    EXAM_TEACHER_ASSIGNMENT }o--|| TEACHER_MASTER : "assigns examiner"
    PAYMENT_DETAIL_LISTING ||--o{ EXAMINER_PAYMENT_DETAIL_REPORT : "family-filtered detail drives report"
    SCHOOL_MASTER ||--o{ EXAMINER_PAYMENT_DETAIL_REPORT : "school names on report"
```

> **Rendering note:** relationships among report-side files are application-level reads
> inside batch program SXM667; join keys are inferred from RPG usage because the file
> definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Read at program startup (chain key 1).
Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 3.2 Payment Detail Listing 3 (SXMEPRL3)

**Purpose:** Examiner payment detail rows per exam period, keyed by fee id family
(0 = YMS, values < 100 select differently from values >= 100 in the report's filter).
Distinct from the SXMEPRL1/SXMEPRL2 listings used by the sibling report modules.

> **Gap:** the SXMEPRL3 file source is not staged. Fields below are provable from
> SXM667.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (key field, inferred) | Numeric 6,0 | Key part (inferred) | Position read from the job's period parameter |
| Fee Id | (fee id field, inferred) | Numeric | -- | Report filter: QFID=0 matches rows with fee id = 0; QFID=100 matches rows with fee id < 100 |
| Teacher Number | (teacher field, inferred) | Numeric | -- | Examiner identity for the "By Teacher" grouping |
| Payment Amount | (amount field, inferred) | Numeric | -- | Unable to determine from source code |

### 3.3 Teacher Master (TCMST) and Exam Teacher Assignment (SXMTCH)

**Purpose:** Examiner identity and assignment reference for the report's per-teacher
detail lines. File sources not staged; fields: Unable to determine from source code.
Business names tentative (derived from module purpose "Examiner Payment Details By
Teacher").

### 3.4 School Master (TBLSTR) and Store/Class String Table (SFCSTR)

**Purpose:** School names (JDA Store Table; TBLSTR layout Available as a staged
reference copy in _SUBPROGRAMS) and string/table references for the report. SFCSTR
fields: Unable to determine from source code.

### 3.5 Report Printer Files (SXM667RP, SXM667R2)

**Purpose:** Spooled output of report program SXM667. Field-level report content
beyond the staged .PRTF record formats: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Payment Detail Listing | Teacher Master | SXMEPRL3 -> TCMST | Many-to-one, read-only | Inferred | Detail rows name the examiner; the report resolves the teacher identity. |
| R-002 | Exam Teacher Assignment | Teacher Master | SXMTCH -> TCMST | Many-to-one, read-only | Inferred | Examiner assignments reference teacher identity. |
| R-003 | School Master | Examiner Payment Detail Report | TBLSTR -> SXM667RP/R2 | Reference lookup | Inferred | School names are resolved for report headings/lines. |
| R-004 | Panel request | Examiner Payment Detail Report | (SXM666 -> SXM667JQ -> SXM667) | Control flow | Confirmed | Period + family option (fee id 0/100/999) become the batch job's parameters. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Distinct detail file | This module reads SXMEPRL3 -- not SXMEPRL1 (fee modules) or SXMEPRL2 (other report modules). |
| Family option map | Option 1 -> fee id 0, option 2 -> 100, option 3 -> 999 (SXM667JQ). |
| Fee-id filter semantics | QFID=0 matches record fee id = 0; QFID=100 matches record fee id < 100; fee id 999 ("Both") takes both passes. |
| Double print-data pass | SXM667's main routine runs its print-data routine twice (pad area 'Y' then 'N'). |
| Real authorisation gate | Only module in the batch with a wrapper CLP doing an SGM580 check before the panel opens. |
| Deferred run support | SCDDATE/SCDTIME scheduling when a run-at date and time are both given. |
| Post-report call | SXM667JQ calls SXM688CL after SXM667 -- Not found in staging. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL3, TCMST, SXMTCH, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| SXM688CL Not found | Called by SXM667JQ with the period and option; no source staged. | Cannot document its data relationships or failures |
| Report interior | SXM667.RPG reviewed at header/file-spec/call level only. | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-003 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: payment detail listing, teacher/assignment references, report output (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM666 (module S485) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM666 ERD -- Business View v2.0, module S485.*