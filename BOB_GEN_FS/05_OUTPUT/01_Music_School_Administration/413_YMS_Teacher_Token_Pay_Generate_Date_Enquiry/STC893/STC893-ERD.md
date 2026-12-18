# YMS Tchr Token Pay Generate Dt Enq
## Entity Relationship Diagram (Business View)

> **Module:** YMS Tchr Token Pay Generate Dt Enq (no CLP / STC893)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPT, MENUCTL, SCHUSR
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

Three database files are accessed by the STC893 module, all read-only. The central
entity is the **Teacher Token Incentive Generate Date record** (STCTPT). The other
files are reference files for screen text and name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Incentive Generate Date record | STCTPT | SCSRC | Process Month positioned via SETLL (physical key: Unable to determine from source code) | Central -- positioned and read sequentially, displayed on the subfile |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen title and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves each record's update-user number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Generate Date Records and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_INCENTIVE_GENERATE_DATE {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric ItemStartMonth
        numeric EndMonth
        numeric NumberOfMonths
        numeric UpdatedByUserNumber
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TOKEN_INCENTIVE_GENERATE_DATE }o--|| SCHOOL_USER : "updated-by name resolved from"
    SYSTEM_CONTROL ||--o{ TOKEN_INCENTIVE_GENERATE_DATE : "screen title for"
```

> **Rendering note:** the audit relationship is application-level only: the
> update-user number is chained to the School User Master for name display; no
> constraint exists. MENUPRF is NOT accessed by this module (no audit stamping happens
> here because the module is read-only).

---

## 3. Entity Definitions

The STCTPT definition is NOT staged; fields are inferred from RPG usage and the DDS
column headers only.

---

### 3.1 Token Incentive Generate Date record (STCTPT)

**Purpose:** Central read-only data store: one record per generate-date entry, showing
the processing month details and the incentive item's month span, plus update audit
fields.

> **Gap:** the STCTPT definition is not staged. The fields below are those provable
> from STC893.RPG usage and the SCRN2 column headers. Full record layout and the
> physical key definition: Unable to determine from source code.

| Business Field Name (screen column) | Physical Field | Type | Notes |
|---|---|---|---|
| Process Mth | STTPYM | Numeric 6,0 | YYYYMM; positioning key used by SETLL |
| Proc Item Day | STTPDY | Numeric 2,0 | Zero-suppressed day number |
| Item Str Mth | STTSYM | Numeric 6,0 | YYYYMM incentive item start month |
| End Mth | STTEYM | Numeric 6,0 | YYYYMM incentive item end month |
| No-Of Mths | STTNMN | Numeric 3,0 | Number of months |
| Proc Date (display) | STTUDT | Numeric 8,0 | Update date YYYYMMDD; shown as DD/MM/YYYY via DAT507 |
| Updated Time | STTUTI | Numeric 6,0 | HHMMSS |
| Updated By (user number) | STTUID | Numeric 5,0 | Chained to SCHUSR for the name |

---

### 3.2 System Control (MENUCTL)

**Purpose:** Screen title (CTLCTR, header row) and footer title (CTLSCR, row 23).
Opened, chained on key 1, then closed immediately at startup. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not displayed |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3) |

---

### 3.3 School User Master (SCHUSR)

**Purpose:** Register of school users; read-only name resolution.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with the record's update-user number |
| User Name | SCHNAM | Character 30 | -- | "Updated By" name on the subfile row |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only** (no database constraints).

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Incentive Generate Date record | School User Master | STCTPT -> SCHUSR | Many-to-one, read-only | Confirmed | The update-user number is chained to SCHUSR; the name displays when found, blank otherwise. |
| R-002 | Token Incentive Generate Date record | System Control | STCTPT -> MENUCTL | n/a (screen header/footer) | Confirmed | Title/footer text read at startup. No writes. |
| R-003 | Token Incentive Generate Date record | Token Incentive Generate Date record | STCTPT self | Sequential range read | Confirmed (behaviour) | The listing reads forward from the positioned start month to end-of-file, capped at 15 rows. No cross-record integrity logic exists. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Positioned range read | SETLL at the start month, then sequential READ to EOF -- the key structure of STCTPT must allow positioning by process month; the physical key is unconfirmed (definition not staged). |
| One page only | SFLSIZ 16 / SFLPAG 15 / KEEP; no paging commands exist. |
| Month semantics | STTPYM, STTSYM, STTEYM are 6-digit YYYYMM values; STTPDY and STTNMN are small numerics (day, month count). |
| Name resolution failure is silent | A missing SCHUSR record leaves the Updated By column blank; no message is raised. |
| Read-only | No WRITE/UPDATE/DELETE operations anywhere in the program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCTPT not staged | Physical definition absent from staging. | File must be recovered or rebuilt from the live system; key layout unconfirmed. |
| Dead selection code | The "subfile not empty" branches both return to the screen loop. | Any intended detail view cannot be re-implemented from staging. |
| No referential integrity | R-001 is application-enforced. | Orphan update-user numbers display blank names. |
| Shared date utilities | DAT508 and DAT507 required. | Minor deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: generate date records and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC893 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC893 ERD -- Business View v2.0*
*Physical field names for MENUCTL and SCHUSR confirmed from local reads of staged
sources. STCTPT layout inferred from STC893.RPG usage and DDS column headers only
(file source not staged).*
*Document standard: Business View v2 | December 2026*