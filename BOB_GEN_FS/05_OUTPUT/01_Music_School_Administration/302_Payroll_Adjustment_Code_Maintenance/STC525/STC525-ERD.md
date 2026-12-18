# Payroll Adjustment Code Maint
## Entity Relationship Diagram (Business View)

> **Module:** Payroll Adjustment Code Maint (STC525CL / STC525)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCRSN, MENUCTL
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

Two database files are accessed by the STC525 module. The central entity is the
**Payroll Adjustment Code** record (STCRSN). The other file is a read-only system
control file used for the screen header.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Payroll Adjustment Code | STCRSN | SCSRC | Adjustment Code (STARSC, 2 characters) | Central -- browsed (roll keys), existence-checked on Enter/Cmd07; all saves delegated to STC529 |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Payroll Adjustment Code

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_ADJUSTMENT_CODE {
        string AdjustmentCode PK
        string AdjustmentDescription
        string RecordStatus
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ PAYROLL_ADJUSTMENT_CODE : "screen header for"
```

> **Rendering note:** no foreign-key relationships exist in this module -- the
> adjustment code is a standalone reference table. The only relationship shown is the
> screen-header dependency on System Control. Other modules (payroll programs, not
> staged here) are expected to reference the adjustment code.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, key designation, and a note. Fields marked "Unable to determine from source
code" are not provable from the staged sources.

---

### 3.1 Payroll Adjustment Code (STCRSN)

**Purpose:** The central data store: one record per payroll adjustment code. STC525
only reads this file (browse and existence check); STC529 performs the writes.

> **Gap:** the STCRSN physical file source is not staged. The fields below are those
> provable from STC525.RPG usage and the program header note only. Full record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Adjustment Code | STARSC | Character 2 | PK (opened with K on file; chain key) | The 2-character code entered by the user |
| Adjustment Description | STARDS | Character 40 | -- | Displayed on SCRN1 row 10 |
| Record Status | STCSTS | Unable to determine from source code (length unknown) | -- | Added to the table 24 Sept 2008 per program header note; not referenced by this staged program version |

**Key design facts:**
- The file is opened keyed (K); the chain on the 2-character code is the only lookup.
- The 2008 header note says a status field was added; no staged program in this module
  reads or displays it.
- No delete is performed in this module.

---

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in SCRN1 header row 1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN1 row 21 |
| Fastpath Users 01-05 | CTLUS1..CTLUS5 | Character 10 | Not used by STC525 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Payroll Adjustment Code | (payroll modules -- not staged) | STCRSN -> payroll programs | One-to-many (expected) | Inferred | Payroll functions reference the adjustment code; the referencing programs are not part of this module and not staged. The code is a standalone reference table in this module. |
| R-002 | Payroll Adjustment Code | System Control | STCRSN -> MENUCTL | n/a (screen header) | Confirmed | SCRN1 displays the centred system name and screen title from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-key reference table | The adjustment code is addressed by its 2-character code only. |
| No writes in this module | STC525 never writes STCRSN. All insert/update work is delegated to STC529 (source not staged). The file is opened read-only (IF) in STC525. |
| Status field present but unused | The header note (24 Sept 2008) documents a record-status field added to the table; this staged program version neither shows nor checks it. |
| Sequential browse | Roll keys use SETOF/READ and SETOF/READP (sequential access), not keyed access. |
| Small record | The record is tiny (code + description); the whole table is effectively a lookup list. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCRSN file definition not staged | The physical file source for the central entity is absent from staging. Full layout, all fields (including the 2008 status field), and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Save program STC529 not staged | All writes to the central entity happen in a program whose source is unavailable. | Cannot verify write-side validation, uniqueness handling, or status-field enforcement |
| Search/listing programs STC527/STC528 not staged | Search (Cmd02) and print (Cmd05) targets are unavailable. | Those flows cannot be re-implemented from staging alone |
| No database-level integrity | The table is a plain reference file; nothing at database level stops invalid codes from being created by other paths. | Data integrity risk |
| Status field semantics unknown | The 2008 status addition is documented only in a program header comment. | Business must confirm intended status values and enforcement before migration |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Payroll Adjustment Code and System Control (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder
> once the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC525 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC525 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: STC525.RPG (STARSC, STARDS usage), MENUCTL.pf*
*STCRSN layout partially inferred from STC525.RPG (file source not staged)*
*Document standard: Business View v2 | December 2026*
