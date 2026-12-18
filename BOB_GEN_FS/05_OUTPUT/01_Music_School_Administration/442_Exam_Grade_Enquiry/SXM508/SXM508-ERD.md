# Exam Grade Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Enquiry (SXM508CL / SXM508)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMGRDL1, SGMEXM, MENUCTL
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

Three database files are accessed by the SXM508 module. The central entity is the
**Examination Grade Master** record set (SGMGRDL1). The other files are read-only
references used for exam-name resolution and screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Master | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed logical | Central -- listed sequentially from the positioning point; source of the returned grade code on selection |
| Exam Master | SGMEXM | SCSRC | Exam number | Best-effort exam name resolution for each grade row |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Grade Master and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        string GradeType
        numeric GradeNumber
        numeric ExamNumber FK
        numeric UpdatedBy
        numeric UpdatedDate
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE }o--|| EXAM_MASTER : "graded for exam"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Grade Master (SGMGRDL1)

**Purpose:** One record per examination grade. Read-only in this module; listed
sequentially (SETLL at the starting code, then forward READ) and written to the subfile.
The module returns the selected row's grade code to the caller.

> **Gap:** the SGMGRDL1 file source is not staged. The fields below are those provable
> from SXM508.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | The starting point (SETLL key); returned to the caller when a row is selected |
| Grade Description | SXMGDS | Character 26 | -- | Displayed in the Description column |
| Grade Type | SXMTYP | Character 1 | -- | Displayed in the Typ column |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Displayed in the Number column |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Links the grade to the Exam Master |
| Updated By | SXGUID | Numeric 5,0 (inferred) | -- | User id shown in the "Updated By" column |
| Update Date | SXGUDT | Numeric 8,0 | -- | YYYYMMDD; converted to DD/MM/YYYY for display via DAT507 |

---

### 3.2 Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only. Chained by exam number (best effort -- the
result indicator is not branched on) to resolve the exam name shown on each grade row.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from usage.
> Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain key |
| Exam Name | SXMSNM | Character 8 | -- | Displayed in the Name column; blank when the exam record is missing |

---

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the screen.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name (not used directly) |
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Grade Master | Exam Master | SGMGRDL1 -> SGMEXM | Many-to-one, read-only, best effort | Confirmed | Each grade row carries an exam number; the module chains the Exam Master to show the exam name. A missing exam record leaves the name blank -- no error. |
| R-002 | Examination Grade Master | System Control | SGMGRDL1 -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read once at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Dual-direction parameter | The single 8-character parameter is the starting code on input and the selected grade code on output; the sentinel '88888888' means "no starting code, no selection". |
| Positioned sequential read | SETLL at the starting grade code, then forward READ -- efficient lookup, but the module can list every record from the start point to end of file. |
| Page load | The LDSFLE load loop runs a DO of the 14-row page constant (SCRNSZ) and stops at end of file via the end-of-file indicator -- one page (14 rows) per load. |
| Forward paging only | Only the Roll-Up key is declared; there is no roll-down handler. |
| Best-effort name resolution | The exam-name chain has no error branching; missing references leave the field blank. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SGMGRDL1 file definition not staged | The physical/logical file source for the central entity is absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| SGMEXM file definition not staged | The exam master layout is absent; only the exam number and name fields are provable. | Migration risk |
| No authentication | The module performs no user check; migration must preserve or replace the menu-level protection. | Security review needed |
| Sentinel value coupling | The '88888888' magic value encodes both "no starting code" and "no selection". | Interface contract must be carried over exactly for calling programs |
| No database-level referential integrity | R-001 is application-enforced. | Data integrity risk |
| Shared date utilities | DATE10 and DAT507 are external shared programs required for date display and conversion. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Grade Master and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM508 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM508 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: MENUCTL.pf; SGMGRDL1/SGMEXM layouts partially inferred from SXM508.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*