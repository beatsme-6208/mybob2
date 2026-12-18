# Teacher Token Rate Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Token Rate Maintenance (no CLP / STC904)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, STCTPXL1UF (logical), MENUCTL, MENUPRF, SCHUSR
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

Four database files (plus one keyed logical) are accessed by the STC904 module. The
central entity is the **Teacher Token Pay Rate band** (STCTPX). The other files are
read-only reference files used for audit stamping and name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Effective Date + Working Hours From (key list used by this module); physical key layout not staged | Central -- browsed, written (new bands), updated (future-dated bands) |
| Token Rate Key View | STCTPXL1UF (logical over STCTPX) | SCSRC | Effective Date + Working Hours From (KLIST in program) | Keyed read path used for browse, existence check, and clash scan |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| User Profile Access | MENUPRF | CTLSRC | User Profile (MENPRF) | Maps IBM i user profile to school user number for audit stamping |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves last-updated user number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Token Rate Bands and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric WorkingHoursFromKey
        numeric EndDate
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
        numeric CreatedBy
        numeric CreatedTime
        numeric CreatedDate
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PROFILE_ACCESS {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TEACHER_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
    TEACHER_TOKEN_PAY_RATE ||--|| TEACHER_TOKEN_PAY_RATE : "keyed view STCTPXL1UF"
```

> **Rendering note:** the self-relationship line represents the STCTPXL1UF keyed logical
> over the rate table (keyed on Effective Date + Working Hours From as used by this
> module); it is not a physical second table. The audit relationship is application-level
> only: the user number is stamped on save, no constraint exists.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data type,
and a note. The STCTPX definition is NOT staged; fields are inferred from RPG usage only.

---

### 3.1 Teacher Token Pay Rate band (STCTPX)

**Purpose:** The central data store. One record per incentive rate band: a date range
(effective date + optional end date), a working-hours range, and a token percentage.
STC904 reads via the keyed logical STCTPXL1UF and writes/updates physical STCTPX.

> **Gap:** neither STCTPX nor STCTPXL1UF definitions are staged. The fields below are
> those provable from STC904.RPG / STC894.RPG usage only. Full record layout and the
> physical key definition: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | Key part 1 (this module's KLIST) | YYYYMMDD; displayed as DD/MM/YYYY via DAT507 |
| Working Hours From | STPFRH | Numeric 5,2 | Key part 2 (this module's KLIST) | Teaching-hours band lower bound |
| End Date | STPEDT | Numeric 8,0 | -- | YYYYMMDD; zero = band still open; STC894's detail chain treats it as part of the physical key |
| Working Hours To | STPTOH | Numeric 5,2 | -- | Must be >= Working Hours From |
| Token Rate % | STPRAT | Numeric 5,2 | -- | Incentive percentage; must not be zero |
| Description | STPDSC | Character 40 | -- | Mandatory free text |
| Created By | STPDCI | Numeric 5,0 | -- | User number from MENUPRF |
| Created Time | STPDCT | Numeric 6,0 | -- | HHMMSS |
| Created Date | STPDCD | Numeric 8,0 | -- | YYYYMMDD system date |
| Updated By | STPDUI | Numeric 5,0 | -- | User number; resolved to name via SCHUSR |
| Updated Time | STPDUT | Numeric 6,0 | -- | HHMMSS |
| Updated Date | STPDUD | Numeric 8,0 | -- | YYYYMMDD system date |

**Key design facts:**
- STC904's KLIST (start date + hours from) drives all chains through STCTPXL1UF.
- STC894 (shared enquiry) chains the physical STCTPX on start date + end date + hours
  from, which suggests the physical key includes the end date; the definition is not
  staged, so this is unconfirmed.
- No delete is performed in this module (Cmd24 unhandled).

---

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1/
SCRN2. Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in screen header row 1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at bottom row |

---

### 3.3 User Profile Access (MENUPRF)

**Purpose:** Maps the IBM i user profile to the school user number stamped on saved
records. Read-only in this module (audit tracking, not authorisation).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained with the job's user profile (QUSER) |
| Default Menu | MENDEF | Character 6 | -- | Not used by STC904 |
| Default Job Desc | MENJBD | Character 10 | -- | Not used by STC904 |
| Override Outq | MENPRQ | Character 10 | -- | Not used by STC904 |
| Users Override Jobq | MENUJQ | Character 10 | -- | Not used by STC904 |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used by STC904 |
| User Number | MENUSR | Numeric 5,0 | -- | Copied to the audit "by" fields on save; zero if no profile record |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only; resolves the stored last-updated user
number to a display name. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with the record's updated-by value |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name |
| User Password | SCHPAS | Character 12 | -- | Not used |
| Created / Updated audit fields | SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Token Pay Rate band | Token Rate Key View | STCTPX -> STCTPXL1UF | One-to-one (view) | Confirmed (logical name), layout unconfirmed | All keyed reads (browse, existence check, clash scan) go through the logical keyed on effective date + hours from. |
| R-002 | Teacher Token Pay Rate band | User Profile Access | STCTPX -> MENUPRF | Many-to-one, audit only | Confirmed | The saving user's profile must have a MENUPRF record for the user number to be non-zero on the stamped audit fields. |
| R-003 | Teacher Token Pay Rate band | School User Master | STCTPX -> SCHUSR | Many-to-one, read-only | Confirmed | The updated-by user number is chained to SCHUSR to show the updater's name on SCRN2. Failure to resolve leaves the number only. |
| R-004 | Teacher Token Pay Rate band | System Control | STCTPX -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program start. No writes. |
| R-005 | Teacher Token Pay Rate band | Teacher Token Pay Rate band | STCTPX self | Overlap check | Confirmed (behaviour) | New bands are rejected if any existing band overlaps in BOTH date range and hours range (application-enforced integrity). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 2-part lookup key (this module) | Bands are addressed by Effective Date + Working Hours From. The same hours-from can therefore carry several bands distinguished only by date -- but the clash check forbids date/hours overlap between bands. |
| Physical key likely 3-part | STC894 chains STCTPX on start date + end date + hours from; suggests the physical key includes End Date. Unconfirmed (definitions not staged). |
| Zero end date = open band | The clash scan replaces a zero STPEDT with 999999999 for comparison; an open band overlaps everything from its start date onward. |
| Key immutability | Updates never change effective date or hours from; corrections to those require creating a new band (Unable to determine from source code whether any other tool exists). |
| Audit stamping | Create: all six audit fields. Update: updated trio only. User number comes from MENUPRF, not from the login profile directly. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to/from DD/MM/YYYY for the screen. |
| Sequential clash scan | The overlap check reads the whole file from the lowest key (O(n) per save). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCTPX / STCTPXL1UF not staged | Physical and logical definitions absent from staging. | File must be recovered or rebuilt from the live system; key layout unconfirmed. |
| Cmd24 dead key | DDS offers Cmd24 for in-effect bands; RPG has no handler. | Any intended delete/void behaviour cannot be re-implemented from staging. |
| No referential integrity | R-002 / R-003 are application-enforced. | Direct database operations can stamp unknown user numbers. |
| Inherited lock warning | ERR,4 text belongs to another module (LMS course id). | Cosmetic/UX defect to fix during modernisation. |
| Shared date utilities | DAT508, DAT507, SGM525, DAT506 required for date display, conversion, and validation. | Deployment dependency on utility programs. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: token rate bands and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC904 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC904 ERD -- Business View v2.0*
*Physical field names for MENUCTL, MENUPRF, SCHUSR confirmed from local reads of staged
sources. STCTPX layout inferred from STC904.RPG / STC894.RPG usage only (file source not
staged).*
*Document standard: Business View v2 | December 2026*