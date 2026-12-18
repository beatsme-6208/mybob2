# Exam Board Code Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Board Code Maintenance (SXM500CL / SXM500)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXB, APSUPP, SCHUSR, MENUCTL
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

Four database files are accessed by the SXM500 module. The central entity is the
**Examination Board Code Table** (SGMEXB), the only write-capable file in this module
(add, update, delete). The remaining files are read-only references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Board Code Table | SGMEXB | SCSRC | Board code (8-char) | Central -- browse (READ), add (WRITE), edit (UPDATE), delete (DELETE) |
| AP Supplier Master | APSUPP | -- (staged in _SUBPROGRAMS) | Supplier code | Organizer and commission-vendor name resolution |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Audit-trail name display |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Board Codes and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BOARD_CODE {
        string BoardCode PK
        string Description
        numeric OrganizerCode FK
        string GstRegNumber
        numeric CommissionVendor FK
        numeric CreateUserId
        numeric CreateDate
        numeric CreateTime
        numeric UpdateUserId
        numeric UpdateDate
        numeric UpdateTime
    }
    AP_SUPPLIER {
        numeric SupplierCode PK
        string SupplierName
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    AP_SUPPLIER ||--o{ BOARD_CODE : "organizer name"
    AP_SUPPLIER ||--o{ BOARD_CODE : "vendor name"
    STAFF_USER ||--o{ BOARD_CODE : "audit names"
    SYSTEM_CONTROL ||--o{ BOARD_CODE : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Board Code Table (SGMEXB)

**Purpose:** One record per examination board. Opened UPDATE-enabled (UF): the module
reads (chain/sequential), writes (add), updates (edit), and deletes records.

> **Gap:** the SGMEXB file source is not staged. The fields below are those provable
> from SXM500.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Board Code | SXMBRD | Character 8 | PK (inferred) | Chain/SETLL/SETGT key; the browse and save key |
| Description | SXMDSC | Character 40 | -- | Displayed on both screens |
| Organizer Code | SXORGC | Numeric 6 | FK (inferred) | -> AP Supplier Master; validated at save when non-zero |
| GST Registration Number | SXMGST | Character 20 | -- | Free text on the detail screen |
| Commission Vendor | SXMVDR | Numeric 6 | FK (inferred) | -> AP Supplier Master; validated at save when non-zero |
| Create User Id | SXBCID | Numeric 5 | -- | = incoming user-number parameter (0 from menu) |
| Create Date | SXBCDT | Numeric 8 | -- | YMD; displayed DMY via DAT507 |
| Create Time | SXBCTI | Numeric 6 | -- | HHMMSS |
| Update User Id | SXBUID | Numeric 5 | -- | = incoming user-number parameter (0 from menu) |
| Update Date | SXBUDT | Numeric 8 | -- | YMD; displayed DMY via DAT507 |
| Update Time | SXBUTI | Numeric 6 | -- | HHMMSS |

---

### 3.2 AP Supplier Master (APSUPP)

**Purpose:** Accounts-payable supplier register; resolves organizer and vendor codes to
names (ASNAME). Read-only (chained at load and at save). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\APSUPP.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Supplier Code | (chain key) | Numeric 6 | PK (inferred) | = organizer code / vendor code |
| Supplier Name | ASNAME | Character 40 | -- | Organizer/vendor name display; blank when the record is missing |

---

### 3.3 Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names for the audit-trail display. Read-only
(chained twice: creator, updater). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXBCID / SXBUID |
| User Name | SCHNAM | Character 40 | -- | Creator/updater name display; blank when missing |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only
(chained). Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Board Code Table | AP Supplier Master | SGMEXB -> APSUPP | Many-to-one (x2), read-only | Confirmed | Organizer code and commission vendor each resolve a supplier name; save-time validation rejects non-zero codes with no supplier record (ERR 05/06). |
| R-002 | Examination Board Code Table | Staff/User File | SGMEXB -> SCHUSR | Many-to-one (x2), read-only, best effort | Confirmed | Creator/updater ids resolve display names; blanks on miss. (Stored audit ids are always 0 from the menu path.) |
| R-003 | Examination Board Code Table | System Control | SGMEXB -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read once at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Update-enabled file | SGMEXB is the only UF file in this batch: WRITE (add), UPDATE (edit), DELETE (Cmd24). |
| Chain indicator convention | OPM RPG III convention used throughout: the CHAIN result indicator turns ON when the record is NOT found (N99/N10 branches are the FOUND branches). |
| Add-mode indicator | Indicator 28 = add mode: set on Cmd09, cleared after a successful write; it makes the board-code field editable and triggers the duplicate-code guard (ERR 07). |
| Wrap-around browse | Roll-Up (88) reads forward with wrap to first at end-of-file; Roll-Down (89) reads backward with wrap to last before start-of-file. |
| Save-time validity | Organizer/vendor validated against APSUPP only when non-zero; zero organizer/vendor saves without check. |
| Audit stamps | Create stamp written on add; update stamp written on both add and update; user id comes from the parameter (0 from the menu controller). |
| Two key maps on Cmd03 | Cmd03 = board-code search on the header screen; = vendor search on the detail screen (same indicator, different screen context). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SGMEXB file definition not staged | The central entity is absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- the file must be recovered or rebuilt from the live system |
| APSUPP name field | ASNAME is the only provable field; other supplier fields are unused here. | Low risk (reference only) |
| Launched programs not staged | SXM501 (code search), SXM503 (print listing), AP0002 (vendor search) are called but absent from staging. | Interfaces documented from call parameters only |
| Audit user id always 0 | The controller passes &INNBR = 0; stored audit ids cannot identify real users. | Audit/migration data-quality issue |
| Delete without confirmation | No prompt before DELETE; no delete audit trail is written. | Data-safety risk |
| Dead error texts | ERR 02/03 checks are commented out; ERR 08/09 are never referenced; MISNUM is displayed but never populated. | Clean up or reinstate during migration |
| No database-level referential integrity | R-001/R-002 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10 and DAT507 are external shared programs required for dates. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Board Codes and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM500 (module S454) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM500 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: APSUPP.pf, SCHUSR.pf, MENUCTL.pf; SGMEXB layout partially inferred from SXM500.RPG (file source not staged)*
*Document standard: Business View v2 | December 2026*