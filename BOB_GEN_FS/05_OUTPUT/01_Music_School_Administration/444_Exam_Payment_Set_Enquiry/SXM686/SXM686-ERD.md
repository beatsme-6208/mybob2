# Exam Payment Set Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Payment Set Enquiry (SXM686CL / SXM686)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMSET, SGMGRDL1, SGMGRD, MENUCTL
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

Four database files are accessed by the SXM686 module. The central entities are the
**Examination Payment Set** records (SGMSET -- the listed rows, read for exam type 32)
and the **Examination Grade Master** (SGMGRDL1 logical / SGMGRD physical -- the row
source and the bundle-grade name resolver). System Control provides screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Payment Set | SGMSET | SCSRC | Exam type + grade number (key field names not staged; this module reads type 32) | Central -- one subfile row per payment set record |
| Examination Grade Master (logical) | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed logical | Row source: positioned at the starting grade, read forward |
| Examination Grade Master | SGMGRD | SCSRC | Grade number (keyed) | Resolves the linked bundle grade's description/name (best effort) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Payment Sets, Grade Master, and System Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric ExamTypeKey
        numeric GradeNumberKey
        string PaymentType
        string PaymentStatus
        string PaymentOption
        numeric BundleGradeNumber FK
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "configured for grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "links bundle grade"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
```

> **Rendering note:** the two EXAM_PAYMENT_SET relationships to EXAM_GRADE_MASTER
> represent the same physical master reached twice: once as the listing's row source
> (via the grade-code logical) and once as the bundle-grade resolver (via the grade
> number). The key field names of the payment set file are not staged; the key shown is
> the program-side key list (exam type fixed to 32 + grade number).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Payment Set (SGMSET)

**Purpose:** The central data store: payment set records linking an exam grade to a
bundle ("other") grade. Read-only in this module, read through a two-field program key
(exam type fixed to 32 + grade number) with SETLL/READE per grade.

> **Gap:** the SGMSET file source is not staged. The fields below are those provable
> from SXM686.RPG usage only; the physical key field names and the meanings of the
> type/option/status codes are Unable to determine from source code. Full record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type (key) | (program field XGPTXN, fixed 32) | Numeric 2,0 | Key part 1 (inferred) | Only type-32 records are read |
| Grade Number (key) | (program field XGPNUM, from the grade row) | Numeric 6,0 | Key part 2 (inferred) | The exam grade whose payment sets are read |
| Payment Type | SGPTYP | Character 1 | -- | Displayed in the Type column |
| Payment Status | SGPSTS | Character 1 | -- | Displayed in the Sts column |
| Payment Option | SGPOPT | Character 1 | -- | Displayed in the O/M column |
| Bundle Grade Number | SGPONM | Numeric 6,0 | -- | The linked "other" grade; returned on selection and resolved through the grade master |

---

### 3.2 Examination Grade Master (SGMGRDL1 logical over SGMGRD)

**Purpose:** Register of examination grades. Read-only. SGMGRDL1 (keyed by grade code,
record format renamed XGMGRDL1 in this program) is the listing's row source: positioned
at the starting grade code and read forward. SGMGRD (keyed by grade number) is chained
for each payment set's bundle grade number to resolve the bundle description/name.

> **Gap:** neither file source is staged. Fields below are provable from SXM686.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK of SGMGRDL1 (inferred) | The starting point (SETLL/chain key) and the listing's Grade column |
| Grade Description | SXMGDS | Character (inferred) | -- | Listing's Description column; also the start-field description display and the bundle description |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | PK of SGMGRD (inferred) | Chain key into the payment sets and the bundle resolver |

---

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the screen.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 20) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Payment Set | Examination Grade Master | SGMSET -> SGMGRDL1 | Many-to-one (by grade number) | Confirmed | Each payment set record is read for one grade row; the grade master drives the listing (positioned at the starting code, read forward). |
| R-002 | Examination Payment Set | Examination Grade Master | SGMSET -> SGMGRD | Many-to-one, read-only, best effort | Confirmed | Each payment set's bundle grade number (SGPONM) chains the grade master for the bundle description/name; a missing reference leaves the fields blank -- no error. |
| R-003 | Examination Payment Set | System Control | SGMSET -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read once at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-field program key | The payment sets are read with a program-side key list: exam type fixed to 32 + the grade number. Only type-32 records are ever listed. |
| Two-level read | Grade master positioned (SETLL) and read forward; for each grade, payment sets read by key (SETLL/READE) until none remain; then the next grade. |
| No page cap | LDSFLE has no page-size loop; it reads to end of file in one pass. The display shows 14 rows per page (SFLPAG 14). |
| Mode flag | 'I' = enquiry (Sel protected, nothing returned); 'M' = selection (first 'X' row's grade number + bundle number returned). |
| Best-effort bundle resolution | The SGMGRD chain for the bundle grade has no error branching; missing references leave the description/name blank. |
| INTDAT reset | A small reset subroutine clears the per-row working fields before each payment set read so stale values cannot leak between rows. |
| Dates | DATE10 + DAT507 produce the screen date (DDMMYYYY display); no business dates are read from the files by this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Payment set file definition not staged | SGMSET source is absent from staging. Key field names, record length, and the meanings of SGPTYP/SGPOPT/SGPSTS cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade master definitions not staged | SGMGRDL1/SGMGRD sources are absent; key definitions and full layouts are inferred from usage only. | Migration risk |
| Exam type 32 hard-coded | The key's first field is fixed to 32 in the program (Z-ADD 32). | Any other payment type needs a source change |
| No authentication | The module performs no user check; migration must preserve or replace the menu-level protection. | Security review needed |
| Flag-value coupling | The enquiry/selection mode switch relies on 'I' vs 'M' in the flag parameter. | Interface contract must be carried over exactly for calling programs |
| No database-level referential integrity | R-001/R-002 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10 and DAT507 are external shared programs required for the screen date. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Payment Sets, Grade Master, and System Control (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM686 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM686 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source: MENUCTL.pf*
*SGMSET / SGMGRDL1 / SGMGRD layouts partially inferred from SXM686.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*