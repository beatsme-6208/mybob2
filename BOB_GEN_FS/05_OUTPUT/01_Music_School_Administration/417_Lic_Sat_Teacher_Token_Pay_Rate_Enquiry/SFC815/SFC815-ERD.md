# LIC/SAT Teacher Token Pay Rate Enq
## Entity Relationship Diagram (Business View)

> **Module:** LIC/SAT Teacher Token Pay Rate Enq (SFC815CL / SFC815)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, SCHUSR, MENUCTL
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

Three database files are accessed by the SFC815 module. The central entity is the
**LIC/SAT Token Pay Rate Record** (SFCTPX). The other files are read-only reference
data.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| LIC/SAT Token Pay Rate Record | SFCTPX | SCSRC | 3-part key: Effective Date + End Date + From Hours (KLIST order in DSPDTL); full definition not staged | Central -- listed from the effective date forward; keyed chain for the detail screen |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Last-updated-by name resolution on the detail screen |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Token Pay Rates and Reference Data

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric TokenPercent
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
    TOKEN_PAY_RATE }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_RATE : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data type,
key designation, and a note. Fields marked "Unable to determine from source code" are
not provable from the staged sources.

---

### 3.1 LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** Each record is one effective-dated pay rate for the LIC/SAT teacher token
incentive scheme. SFC815 only reads this file: sequential listing from a positioned
effective date, plus a keyed chain for the detail screen.

> **Gap:** the SFCTPX physical file source is not staged. The fields below are inferred
> from SFC815.RPG field names and the SCRN2/SCRN4 labels only. Full record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | Key 1 (inferred from KLIST KTPX) | Stored YYYYMMDD; displayed DD/MM/YYYY via DAT507 |
| End Date | SFPEDT | Numeric 8,0 | Key 2 (inferred) | Zero = open-ended; compared against the system date for the default listing start |
| From Hours | SFPFRH | Numeric 5,2 | Key 3 (inferred) | Start of the working-hours band the rate applies to |
| To Hours | SFPTOH | Numeric 5,2 | -- | End of the working-hours band |
| Description | SFPDSC | Character 33 (list) / 40 (detail field) | -- | Rate description |
| Token Percent | SFPRAT | Numeric 4,2 | -- | Token incentive percentage |
| Update Date | SFPDUD | Numeric 8,0 | -- | YYYYMMDD; displayed DD/MM/YYYY |
| Update Time | SFPDUT | Numeric 6,0 | -- | HHMMSS |
| Update By (user number) | SFPDUI | Numeric 5,0 | -- | Chained against School User Master |

---

### 3.2 School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only in this module; chained by the
update user number to resolve the display name on the detail screen.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy; keyed on SCHNUM).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chain target of SFPDUI |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name (see BR-008 quirk; detail display field is 30 chars) |
| Updated By | SCHUID | Numeric 5,0 | -- | Not used by SFC815 |

---

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name (SCRN1 row 1, SCRN4 row 1) and the screen
footer text (SCRN3 row 23, SCRN4 row 21). Chain on key 1. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header line |
| Screen Title | CTLSCR | Character 78 | Footer line |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LIC/SAT Token Pay Rate Record | School User Master | SFCTPX -> SCHUSR | Many-to-one, read-only | Confirmed (with logic quirk) | The detail screen chains the School User Master by the record's update user number. As written, the name is moved on chain failure (BR-008). |
| R-002 | LIC/SAT Token Pay Rate Record | System Control | SFCTPX -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text on both screens. No writes. |
| R-003 | LIC/SAT Token Pay Rate Record | itself (validity periods) | SFCTPX | One-to-many over time | Inferred | Effective/end date pairs make the file an effective-dated rate table; several records can share an effective date distinguished by hours band. Exact key uniqueness: Unable to determine from source code. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Effective-dated rate table | Rates are versioned by effective date with an open-ended end date (zero) for the current rate. |
| Default listing start | First record with end date zero or >= system date wins; otherwise the last record scanned. |
| Positioning + sequential read | SETLL at the effective date, then sequential READs to end of file for the list. |
| Keyed chain for detail | The detail screen re-chains SFCTPX on the row's hidden Effective Date + End Date + From Hours values (KLIST KTPX). |
| Read-only module | All files opened IF; no writes, no batch, no delete. |
| Display date conversion | All stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPX file definition not staged | Full layout, key definition, and record length cannot be confirmed. | Migration risk -- recover or rebuild from the live system |
| Field meanings inferred | Hours band, token %, and description semantics inferred from names and labels. | Confirm against live data before migration |
| Last-updated name logic reversed | The SCHUSR chain moves the name on chain failure (N92). | Display correctness risk |
| No referential integrity | R-001 is application-enforced. | Data integrity risk |
| Shared date utilities | DAT506, DAT507, DAT508, SGM525 are external dependencies (all staged in _SUBPROGRAMS or CTLSRC). | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: token pay rates and reference data (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SFC815 from staged source; business-term entity names per Business View v2 mandate |

---

*End of SFC815 ERD -- Business View v2.0*
*Field names confirmed from local reads of staged sources: SFC815.RPG, SFC815FM.DSPF, SCHUSR.pf*
*SFCTPX layout inferred from RPG usage (file source not staged)*
*Document standard: Business View v2 | December 2026*