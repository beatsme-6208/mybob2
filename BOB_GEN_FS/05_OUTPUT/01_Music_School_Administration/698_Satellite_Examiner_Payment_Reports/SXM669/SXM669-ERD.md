# Satellite Examiner Payment Reports
## Entity Relationship Diagram (Business View)

> **Module:** Satellite Examiner Payment Reports (SXM669)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged programs), BIBASSRC/CTLSRC (shared utilities, menu control file)
> **Physical Files:** SXM669FM (display), SXMEPRL1 (exam period records), SGMEXM (exam master), MENUCTL (menu control)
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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Period Record | SXMEPRL1 | Exam Period (6-digit YYYYMM; full key not visible -- file definition not staged) | Selection source: one row per distinct exam code, satellite records only, status 'V' excluded |
| Exam Master | SGMEXM | Exam Number (chain key used by this module; full key not visible -- file definition not staged) | Description lookup: exam number to exam name |
| Menu Control | MENUCTL | Control record (keyless chain) | Screen titles (system name centered, screen name) |
| Examiner Payment Report | (derived print output -- no physical file for this module) | Exam code + exam period per job | Downstream batch print produced by SXM651 (print files SXM651RP / SXM651R2 / SXM651R3) |

Display file SXM669FM is a screen definition (SCRN1/SCRN2/SCRN3), not a business entity;
it is documented in Section 3.5 for completeness.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_PERIOD_RECORD : "has exam period records"
    EXAM_PERIOD_RECORD ||--o| EXAMINER_PAYMENT_REPORT : "selected records feed"

    EXAM_MASTER {
        int ExamNumber
        string ExamName
    }

    EXAM_PERIOD_RECORD {
        int ExamPeriod
        int SiteFileIdentifier
        string Status
        string ExamCode
        int ExamNumber
    }

    MENU_CONTROL {
        string SystemName
        string CenteredTitle
        string ScreenName
    }

    EXAMINER_PAYMENT_REPORT {
        string ExamCode
        int ExamNumber
        int ExamPeriod
        int SiteFlag
    }
```

---

## 3. Entity Definitions

### 3.1 Exam Period Record (SXMEPRL1)

Exam period records drive the selection list. One record exists per exam code per exam
period per site. This module reads the file (SETLL at the entered exam period, then read
forward to end of file). The file definition is not staged; fields below are those
observed in program usage.

| Field | Type (observed) | Business meaning |
|---|---|---|
| Exam Period (PERIOD) | 6-digit numeric (YYYYMM) | Exam period; search key for the selection list |
| Site/File Identifier (SXPFID) | numeric | 0 = YMS head office record; non-zero = satellite record. Zero records are excluded from this module's list; the downstream report compares this field against the passed site flag (999 for satellite, 0 for YMS) |
| Status (SXPSTS) | 1-character | Status flag; records with 'V' are excluded from the list (business meaning of 'V': Unable to determine from source code) |
| Exam Code (SXPEXC) | 8-character | Exam code shown on the list; the list shows one row per distinct code |
| Exam Number (SXPEXN) | 6-digit numeric | Exam number shown on the list; used to resolve the description and passed to the report |
| Examiner (SXPEXR) | numeric | Used by the downstream report SXM651 (records without an examiner are skipped there); not used by SXM669 itself |
| Syllabus Flag (SXPSYL) | 1-character | Used by the downstream report SXM651 (values 'A' and 'B' recognised there); not used by SXM669 itself |

### 3.2 Exam Master (SGMEXM)

Master of exams, maintained by other examination modules. This module performs a single
lookup: chain by exam number to obtain the exam name. The file definition is not staged;
fields below are those observed in program usage (SXM669 and downstream SXM651).

| Field | Type (observed) | Business meaning |
|---|---|---|
| Exam Number | 6-digit numeric | Chain key used by this module |
| Exam Name (SXMNAM) | 40-character | Exam description shown on the list; left blank when the chain misses |
| Short Name (SXMSNM) | character | Used by the downstream report SXM651 only; not used by SXM669 |

### 3.3 Menu Control (MENUCTL)

Shared control file used by the menu/screen framework. Chained once at program start
(keyless chain of the control record). Definition is staged (MENUCTL.pf).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | 40-character | System name |
| Centered Title (CTLCTR) | 40-character | Shown centered at the top of the screen (REFFLD on SCRN1) |
| Short Name (CTLSHT) | 10-character | Short system name |
| Screen Name (CTLSCR) | 78-character | Shown in the lower screen area (REFFLD on SCRN3) |

### 3.4 Examiner Payment Report (derived)

Not a stored entity. For every selected exam code, one background job runs SXM651 and
produces the Examiner Fee Report on three printer files (SXM651RP, SXM651R2, SXM651R3).
The job carries the exam number, the exam period, and the site flag (999 from this
module). The report's layout and contents are documented in the YMS Examiner Payment
Reports module (SXM652/SXM651).

| Field (job parameter) | Type | Business meaning |
|---|---|---|
| Exam Number | 6-digit numeric | Selected exam code's exam number |
| Exam Period | 6-digit numeric (YYYYMM) | Exam period entered on the selection screen |
| Site Flag | 3-digit numeric | 999 from this module (satellite); 0 from the YMS twin module |

### 3.5 Selection Screen (SXM669FM)

Display file with three record formats (24 x 80):

- SCRN1 -- subfile control: title "Generate Satellite Examiner Payment Rpt", Date and
  Time, Exam Period input (row 4), list column header (row 6), subfile size 14 rows.
- SCRN2 -- subfile rows: Sel marker (3 chars), Exam Code (8), Exam Number (shown 4
  digits), Exam Description (40, pink).
- SCRN3 -- overlay: Cmd 01 = Return, Cmd 06 = Select All, Cmd 07 = Accept legends,
  "Select with an 'X'", error line (row 21, red, 60 chars), screen name.

---

## 4. Relationship Descriptions

- **EXAM_MASTER ||--o{ EXAM_PERIOD_RECORD ("has exam period records").** One exam (exam
  number) can appear in many exam period records (one per period, per site). This module
  uses the exam number only to resolve the description shown on the list.
- **EXAM_PERIOD_RECORD ||--o| EXAMINER_PAYMENT_REPORT ("selected records feed").** For
  each list row the user marks with 'X', one report job is submitted carrying that row's
  exam number and the entered exam period. A report job can therefore aggregate multiple
  satellite exam period records for the same exam (the downstream program re-queries the
  exam period file itself for the selected exam).
- **MENU_CONTROL** is referenced by the screen (keyless control-record chain at start);
  it is not a business relationship to the other entities and is shown in the diagram as
  a standalone entity.

---

## 5. Key Design Notes

1. **Site/file identifier is the YMS/satellite discriminator.** The same exam period
   file (SXMEPRL1) holds both YMS (identifier 0) and satellite (identifier non-zero)
   records. This module filters to satellite records at list time and passes the flag 999
   downstream so the report applies the same filter.
2. **The selection list is a view, not a stored table.** Rows are built at load time by
   collapsing the exam period file to one row per distinct exam code; the Sel marker
   exists only in the display subfile and is never written back to SXMEPRL1.
3. **Read-only module.** No write, update, or delete is performed on any physical file.
4. **Forward read from the entered period.** SETLL positions at the first record with
   period >= entered period and the load loop reads to end of file; the list is therefore
   period-onward, not period-only.
5. **Subfile capacity 14 rows.** The load loop has no row-count guard; rows beyond the
   capacity cannot be displayed or selected.

---

## 6. Known Gaps and Migration Notes

- **SXMEPRL1 and SGMEXM definitions are not staged.** Full key structures, field lengths
  beyond usage, and edit checks are Unable to determine from source code. The exam period
  key is assumed to include the exam period field (observed SETLL/READE keying); the
  complete key is not proven.
- **Downstream files** used by SXM651 (STCMST, SXMTCH, SXMRYTL1, SXMERF, TBLSTR, SFCSTR,
  SGMGRDL2) are outside this module's scope and documented in the YMS Examiner Payment
  Reports module (SXM652/SXM651).
- **Status 'V'** business meaning is not defined in staged sources.
- For migration, the selection logic (period-onward forward read, distinct-code
  collapsing, satellite filter) should be re-specified explicitly; the current behaviour
  is an implicit consequence of the read loop.

---

## Diagram File Index

| Figure | File | Section |
|---|---|---|
| Figure 4 | `diagrams/fig4_erd.jpg` | Section 2 (ERD Diagrams) |

---

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD generated from staged source (SXM669.RPG, SXM669FM.DSPF) and downstream staged sources (SXM651CL, SXM651JQ, SXM651) |

---

*End of SXM669 Entity Relationship Diagram (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
