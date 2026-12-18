# LIC/SAT Tchr Token Pay Gen Dt Enq
## Entity Relationship Diagram (Business View)

> **Module:** LIC/SAT Tchr Token Pay Gen Dt Enq (SFC814, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPT, SCHUSR, MENUCTL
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

Three database files are accessed by the SFC814 module. The central entity is the
**Token Pay Generation Process Timing** record (SFCTPT). The other files are read-only
reference data.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Pay Generation Process Timing | SFCTPT | SCSRC | Keyed by process month (positioned with SETLL); exact key definition not staged | Central -- listed sequentially from the entered process month to end of file |
| School User Master | SCHUSR | SCSRC | User number (keyed chain) | Update-by name resolution for the By column |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Generation Timing and Reference Data

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_GEN_TIMING {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric StartMonth
        numeric EndMonth
        numeric NumberOfMonths
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateByUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TOKEN_PAY_GEN_TIMING }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_GEN_TIMING : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data type,
and a note. Fields marked "Unable to determine from source code" are not provable from
the staged sources.

---

### 3.1 Token Pay Generation Process Timing (SFCTPT)

**Purpose:** Each record describes one LIC/SAT teacher token pay generation process item
for a process month. SFC814 only reads this file (sequential read from a positioned
start month).

> **Gap:** the SFCTPT physical file source is not staged. The fields below are inferred
> from SFC814.RPG field names, the sub-program record layout hints, and the SCRN2 column
> labels only. Full record layout and key definition: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Process Month | SFTPYM | Numeric 6,0 | Inferred positioning key (SETLL uses the 6-digit month value WFTPYM) | Column "Process Mth" |
| Process Item Day | SFTPDY | Numeric 2,0 | -- | Column "Proc Item Day" |
| Start Month | SFTSYM | Numeric 6,0 | -- | Column "Str Mth" (meaning inferred from name and label) |
| End Month | SFTEYM | Numeric 6,0 | -- | Column "End Mth" |
| Number of Months | SFTNMN | Numeric 3,0 | -- | Column "Mths" ("No - Of Mth" label) |
| Update Date | SFTUDT | Numeric 8,0 | -- | YYYYMMDD stored; displayed DD/MM/YYYY after DAT507 conversion |
| Update Time | SFTUTI | Numeric 6,0 | -- | HHMMSS |
| Update By (user number) | SFTUID | Numeric | -- | Chained against School User Master |

---

### 3.2 School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only in this module; chained by the
update-by user number to resolve the display name for the "By" column. Only the fields
used by SFC814 are listed. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged
copy; keyed on SCHNUM).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SFTUID match field (SCHUSR key) | Numeric | PK | Chain target |
| User Name | SCHNAM | Character 20 (display field length) | -- | Moved to the By column (see BR-005 quirk) |

---

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name (SCRN1 row 1) and the screen footer text
(SCRN3 row 23). Accessed as a single control record (chain on key 1). Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in SCRN1 header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Pay Generation Timing | School User Master | SFCTPT -> SCHUSR | Many-to-one, read-only | Confirmed (with logic quirk) | Each timing record's update-by user number is chained against the School User Master for display. As written, the name is moved on chain failure (BR-005). |
| R-002 | Token Pay Generation Timing | System Control | SFCTPT -> MENUCTL | n/a (screen header) | Confirmed | SCRN1/SCRN3 display the centred system name and footer text from System Control. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Positioning + sequential read | The listing uses SETLL at the entered process month followed by sequential READs to end of file -- records before the entered month are never shown. |
| Read-only module | All files are opened IF (input only). No writes, no batch submission, no delete. |
| Single entry field | The only user input is the 6-digit start process month, defaulted to the current system month (system date / 100). |
| Subfile paging | 15 detail rows per page, subfile size 16; subfile cleared and reloaded on every new search month. |
| Display date conversion | Stored update dates are 8-digit YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPT file definition not staged | The physical file source for the central entity is absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Field meanings inferred | Start/End Month and Number of Months semantics are inferred from field names (SFTSYM/SFTEYM/SFTNMN) and screen column labels. | Confirm against live data before migration |
| Update-by name logic reversed | The SCHUSR chain moves the name on chain failure (N99), contrary to apparent intent. | Display correctness risk; verify on live system |
| No database-level referential integrity | R-001 is application-enforced. Timing records can reference user numbers with no matching School User. | Data integrity risk |
| Shared date utilities | DAT507 and DAT508 are external dependencies for date conversion and retrieval (both staged in _SUBPROGRAMS). | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: generation timing and reference data (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SFC814 from staged source; business-term entity names per Business View v2 mandate |

---

*End of SFC814 ERD -- Business View v2.0*
*Field names confirmed from local read of staged sources: SFC814.RPG, SFC814FM.DSPF*
*SFCTPT layout inferred from RPG usage (file source not staged)*
*Document standard: Business View v2 | December 2026*