# Exam Fee Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Fee Enquiry (SXM517CL / SXM517)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMGRDL1, SGMEXF, OPTIONS, INVDAT, MENUCTL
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

Five database files are accessed by the SXM517 module. The central entities are the
**Examination Grade Master** (SGMGRDL1 -- the listing's positioning and grade source) and
the **Examination Fee Records** (SGMEXF -- the listed rows). The other files are
read-only references used for GST-rate context and screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Master | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed | Positioning (SETLL) and sequential read; resolves the numeric grade number for display |
| Examination Fee Records | SGMEXF | SCSRC | Grade number -- keyed | Central -- fee rows are read per grade (SETLL/READE) and written to the subfile |
| Options | OPTIONS | CTLSRC | Option key (7503) | Company alpha value (CTLQAL) used as GST-rate context |
| Invoice Date Control | INVDAT | SCSRC | RRN 1 (no key defined in this program) | Current date (DATCUR) and century (DATCEN) used as GST-rate context |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Grade Master, Fee Records, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    EXAM_FEE {
        numeric GradeNumber FK
        string FeeStatus
        numeric FeeStartDate
        numeric FeeEndDate
        string GstFlag
        numeric FeeComponentExm
        numeric FeeComponentFac
        numeric FeeComponentMis
        numeric FeeComponentExr
    }
    OPTIONS {
        numeric OptionKey PK
        string CompanyAlphaValue
    }
    INVOICE_DATE_CONTROL {
        numeric Key PK
        numeric CurrentDate
        numeric CurrentCentury
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_FEE }o--|| EXAM_GRADE : "fee configured for grade"
    OPTIONS ||--o{ EXAM_FEE : "gst context for"
    INVOICE_DATE_CONTROL ||--o{ EXAM_FEE : "gst context for"
    SYSTEM_CONTROL ||--o{ EXAM_FEE : "screen header for"
```

> **Rendering note:** the OPTIONS and INVOICE_DATE_CONTROL relationships are
> application-level GST-rate context (via the GETGST program), not database relationships
> on the fee records.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Grade Master (SGMGRDL1)

**Purpose:** Register of examination grades. Read-only. Chained on the grade code to
resolve the numeric grade number for display; positioned (SETLL) and read sequentially to
drive the listing.

> **Gap:** the SGMGRDL1 file source is not staged. The fields below are those provable
> from SXM517.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | Chain/positioning key (the screen's Exam Grade Code) |
| Grade Description | SXMGDS | Character (inferred) | -- | Copied to the subfile's Description column |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved number displayed beside the code; chain key into the fee records |

---

### 3.2 Examination Fee Records (SGMEXF)

**Purpose:** The central data store: examination fee records, positioned by grade number
and read sequentially (READE) per grade. Read-only in this module.

> **Gap:** the SGMEXF file source is not staged. The fields below are those provable
> from SXM517.RPG usage only; the business meaning of the four fee components beyond
> their field names is Unable to determine from source code. Full record layout: Unable
> to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | (chain field WXMGNU = grade's SXMGNU) | Numeric 6,0 | Key (inferred) | SETLL/READE key from the grade row |
| Fee Record Status | SXESTS | Character 1 | -- | 'I' = inactive; drives the status filter |
| Fee Start Date | SXEEDT | Numeric 8,0 | -- | YMD; converted to DMY for display via DAT507 |
| Fee End Date | SXENDT | Numeric 8,0 | -- | YMD; zero means no end date; converted to DMY for display |
| GST Flag | SXEGST | Character 1 | -- | 'Y' = fee includes GST; 'N'/blank = fee excludes GST (GST added to the display total); 'A' = no GST (external-body collection, e.g. ABRSM) |
| Fee Component (Exam) | SXEEXM | Numeric (inferred) | -- | Added into the component sum; business meaning beyond the field name: Unable to determine from source code |
| Fee Component (Facility) | SXEFAC | Numeric (inferred) | -- | Added into the component sum; business meaning: Unable to determine from source code |
| Fee Component (Misc) | SXEMIS | Numeric (inferred) | -- | Added into the component sum; business meaning: Unable to determine from source code |
| Fee Component (Exam Room) | SXEEXR | Numeric (inferred) | -- | Added into the component sum; business meaning: Unable to determine from source code |

---

### 3.3 Options (OPTIONS)

**Purpose:** System options file. Read-only; chained at key 7503 for the company alpha
value used as GST-rate context.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Key | (chain key 7503) | Numeric | PK | Fixed option address used by this module |
| Company Alpha Value | CTLQAL | Character 10 | -- | Passed to GETGST as the company context; blank when the option record is missing |

---

### 3.4 Invoice Date Control (INVDAT)

**Purpose:** Date control file. Read-only; chained by relative record number 1 (the F-spec defines no key) for the current date and
century used as GST-rate context.
Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Record Position | (RRN 1) | -- | -- | Chained by relative record number 1; the file carries the current date/century control record |
| Current Date | DATCUR | Numeric 6,0 | -- | YMD date passed to GETGST |
| Current Century | DATCEN | Numeric 1,0 | -- | Century digit passed to GETGST |

---

### 3.5 System Control (MENUCTL)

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
| R-001 | Examination Fee Records | Examination Grade Master | SGMEXF -> SGMGRDL1 | Many-to-one (by grade number) | Confirmed | Each fee row carries a grade number; the module positions the grade master at the entered code and reads grades forward, reading each grade's fee records with SETLL/READE on the grade number. |
| R-002 | Options | Examination Fee Records | OPTIONS -> (GST context) | Application-level context | Confirmed | The company alpha value (key 7503) is passed to GETGST together with the current date/century to fetch the GST rate applied to the displayed fee totals. No stored relationship. |
| R-003 | Invoice Date Control | Examination Fee Records | INVDAT -> (GST context) | Application-level context | Confirmed | The current date (DATCUR) and century (DATCEN, from RRN 1) are passed to GETGST as the rate lookup date. No stored relationship. |
| R-004 | Examination Fee Records | System Control | SGMEXF -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-level read | Grade master positioned (SETLL) and read forward; for each grade, fee records read by grade number (SETLL/READE) until none remain; then the next grade. |
| No page cap | The 14-row DO loop in the load routine is commented out in the staged source, so the load runs to end of file in one pass; the display still shows 14 rows per page (SFLPAG 14). |
| Status filter | 'A' excludes inactive and expired records; 'I' includes inactive records plus date-expired records; blank applies no filter. |
| GST arithmetic | Display total = component sum for 'Y'/'A' flags; for 'N'/blank the display total = component sum + (component sum x GST rate), the GST portion truncated to 2 decimals. GST rate = GETGST result / 100, fetched once at startup. |
| Best-effort option lookups | Missing OPTIONS key 7503 -> blank company value; missing INVDAT RRN 1 -> zero date/century. No messages. |
| Dates converted at runtime | Stored dates are YMD numerics; DAT507 converts to DMY for display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Fee and grade file definitions not staged | SGMEXF and SGMGRDL1 sources are absent from staging. Full layouts, key definitions, and the meanings of the four fee components cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| GETGST not in the sub-program README's saved list | The README lists GETGST as "SCSRC (not found)"; a staged copy exists at 01_SOURCE_FILE\_SUBPROGRAMS\GETGST.rpg and is used as the availability evidence. Its internal behaviour (rate table, validity flag IVALID) is documented from that copy only if/when it is analysed. | Dependency risk |
| No authentication inside the RPG | Security is entirely the controller's SGM580 gate; the program applies no per-user filtering despite receiving the user number. | Security review needed |
| GST rate context | The rate depends on OPTIONS key 7503 and INVDAT RRN 1 existing on the target system. | Deployment dependency |
| No database-level referential integrity | R-001 is application-enforced. | Data integrity risk |
| Shared utilities | DAT508, DAT507, and GETGST are external shared programs required for date display and GST rate retrieval. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Grade Master, Fee Records, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM517 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM517 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: OPTIONS.pf, INVDAT.pf, MENUCTL.pf*
*SGMEXF / SGMGRDL1 layouts partially inferred from SXM517.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*