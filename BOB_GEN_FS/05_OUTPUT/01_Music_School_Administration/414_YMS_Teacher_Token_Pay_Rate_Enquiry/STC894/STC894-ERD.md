# YMS Teacher Token Pay Rate Enq
## Entity Relationship Diagram (Business View)

> **Module:** YMS Teacher Token Pay Rate Enq (CLP / STC894)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, MENUCTL, SCHUSR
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

Three database files are accessed by the STC894 module, all read-only. The central
entity is the **Teacher Token Pay Rate band** (STCTPX) -- the same physical table that
STC904 (S411) maintains. The other files are reference files for screen text and name
resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Physical key inferred as Effective Date + End Date + Working Hours From (three-part chain in DSPDTL; definition not staged) | Central -- positioned, read sequentially, chained for detail; X-pick returns hidden key fields |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the detail screen's last-updated user number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Rate Bands and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric EndDateKey
        numeric WorkingHoursFromKey
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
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
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
```

> **Rendering note:** the audit relationship is application-level only (no constraints).
> MENUPRF is NOT accessed by this module (read-only, no audit stamping).

---

## 3. Entity Definitions

The STCTPX definition is NOT staged; fields are inferred from RPG usage only (this
module is the shared enquiry used by STC904/S411).

---

### 3.1 Teacher Token Pay Rate band (STCTPX)

**Purpose:** Central read-only data store for this module: one record per incentive
rate band. Displayed on the subfile (with hidden raw-date fields) and on the detail
screen with full audit information.

> **Gap:** the STCTPX definition is not staged. The fields below are those provable
> from STC894.RPG usage. Full record layout and the physical key definition: Unable to
> determine from source code (the three-part chain in DSPDTL suggests the physical key
> includes the End Date).

| Business Field Name (screen column) | Physical Field | Type | Notes |
|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | YYYYMMDD; SETLL positioning key; hidden raw copy ZTPSDT |
| End Date | STPEDT | Numeric 8,0 | YYYYMMDD; zero = open band; hidden raw copy ZTPEDT; part of the detail chain key |
| Working Hours From | STPFRH | Numeric 5,2 | Hours lower bound; part of the detail chain key |
| Working Hours To | STPTOH | Numeric 5,2 | Hours upper bound |
| Token Rate % | STPRAT | Numeric 5,2 | Incentive percentage |
| Description | STPDSC | Character 40 | Band description |
| Updated By (number) | STPDUI | Numeric 5,0 | Chained to SCHUSR for the detail name |
| Updated Time | STPDUT | Numeric 6,0 | Shown on the detail screen |
| Updated Date | STPDUD | Numeric 8,0 | Shown on the detail screen (DD/MM/YYYY) |

---

### 3.2 System Control (MENUCTL)

**Purpose:** Screen title (CTLCTR, header rows) and footer title (CTLSCR). Opened,
chained on key 1, then closed immediately at startup. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not displayed |
| System Name Centred | CTLCTR | Character 40 | Header rows |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3/SCRN4) |

---

### 3.3 School User Master (SCHUSR)

**Purpose:** Register of school users; read-only name resolution for the detail screen.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with the band's update-user number |
| User Name | SCHNAM | Character 30 | -- | "Last Updated By" name on SCRN4 |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only** (no database constraints).

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Token Pay Rate band | School User Master | STCTPX -> SCHUSR | Many-to-one, read-only | Confirmed | The detail screen resolves the update-user number to a name; blank on failure. |
| R-002 | Teacher Token Pay Rate band | System Control | STCTPX -> MENUCTL | n/a (screen header/footer) | Confirmed | Title/footer text read at startup. No writes. |
| R-003 | Teacher Token Pay Rate band | Teacher Token Pay Rate band | STCTPX self | Positioned range read + detail chain | Confirmed (behaviour) | The list reads forward from the start date (up to 15 rows); the 'I' detail chains the three-part key. |
| R-004 | Teacher Token Pay Rate band | Caller parameters (STC904 / menu) | application contract | Value return | Confirmed | In mode 'M', an 'X' pick returns the raw start date and hours from to the caller. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Hidden raw-date fields | Each subfile row carries hidden ZTPSDT/ZTPEDT (raw stored dates) alongside the DMY display fields; they feed the detail chain and the X-pick return. |
| Three-part detail chain | DSPDTL chains STCTPX on start date + end date + hours from, implying the physical key includes the End Date (unconfirmed -- definition not staged). |
| Default start date | First open-or-future band (End Date zero or >= system date) from a full scan; fallback = last record's start date. |
| Dual mode contract | Mode 'M' enables the 'X' return; mode 'I' is enquiry-only. |
| Read-only | No WRITE/UPDATE/DELETE anywhere in the program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCTPX not staged | Physical definition absent from staging. | File must be recovered or rebuilt from the live system; key layout unconfirmed. |
| Silent failures | Invalid Sel input and failed detail chains give no feedback. | UX defect. |
| No referential integrity | R-001 is application-enforced. | Orphan update-user numbers display number-only. |
| Shared date utilities | DAT508, DAT507, SGM525, DAT506 required. | Deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: rate bands and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC894 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC894 ERD -- Business View v2.0*
*Physical field names for MENUCTL and SCHUSR confirmed from local reads of staged
sources. STCTPX layout inferred from STC894.RPG usage only (file source not staged).*
*Document standard: Business View v2 | December 2026*