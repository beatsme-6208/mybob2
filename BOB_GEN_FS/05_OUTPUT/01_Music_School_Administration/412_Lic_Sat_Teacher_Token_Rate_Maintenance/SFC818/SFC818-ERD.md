# Lic/SAT Teacher Token Rate Mtd
## Entity Relationship Diagram (Business View)

> **Module:** Lic/SAT Teacher Token Rate Mtd (no CLP / SFC818)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, SFCTPXL1UF (logical), MENUCTL, MENUPRF, SCHUSR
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

Four database files (plus one keyed logical) are accessed by the SFC818 module. The
central entity is the **Licensee Teacher Token Pay Rate band** (SFCTPX) -- the
Licensee/SAT equivalent of the YMS token rate table (STCTPX, module S411). The other
files are read-only reference files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Licensee Teacher Token Pay Rate band | SFCTPX | SCSRC | Effective Date + Working Hours From (this module's KLIST); physical key layout not staged | Central -- browsed, written (new bands), updated (future-dated bands) |
| Licensee Rate Key View | SFCTPXL1UF (logical over SFCTPX) | SCSRC | Effective Date + Working Hours From | Keyed read path for browse, existence check, clash scan |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| User Profile Access | MENUPRF | CTLSRC | User Profile (MENPRF) | User profile -> school user number for audit stamping |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves last-updated user number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Licensee Token Rate Bands and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_TOKEN_PAY_RATE {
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
    LICENSEE_TOKEN_PAY_RATE }o--|| USER_PROFILE_ACCESS : "audit stamped by user"
    LICENSEE_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ LICENSEE_TOKEN_PAY_RATE : "screen header for"
    LICENSEE_TOKEN_PAY_RATE ||--|| LICENSEE_TOKEN_PAY_RATE : "keyed view SFCTPXL1UF"
```

> **Rendering note:** the self-relationship line represents the SFCTPXL1UF keyed logical
> over the rate table; it is not a physical second table. The audit relationship is
> application-level only (no constraints).

---

## 3. Entity Definitions

The SFCTPX definition is NOT staged; fields are inferred from RPG usage only (the module
is a structural clone of STC904, whose usage patterns are identical).

---

### 3.1 Licensee Teacher Token Pay Rate band (SFCTPX)

**Purpose:** Central data store: one record per Licensee/SAT teacher incentive rate
band (date range + hours range + percentage + description). Read via SFCTPXL1UF;
written/updated on physical SFCTPX.

> **Gap:** neither SFCTPX nor SFCTPXL1UF definitions are staged. Full record layout and
> physical key: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | Key part 1 (this module's KLIST) | YYYYMMDD; SCRN1 label reads "Start Month" but the field is a date |
| Working Hours From | SFPFRH | Numeric 5,2 | Key part 2 | Hours band lower bound |
| End Date | SFPEDT | Numeric 8,0 | -- | Zero = open band |
| Working Hours To | SFPTOH | Numeric 5,2 | -- | >= hours from |
| Token Rate % | SFPRAT | Numeric 5,2 | -- | Not zero |
| Description | SFPDSC | Character 40 | -- | Mandatory |
| Created By | SFPDCI | Numeric 5,0 | -- | User number from MENUPRF |
| Created Time | SFPDCT | Numeric 6,0 | -- | HHMMSS |
| Created Date | SFPDCD | Numeric 8,0 | -- | YYYYMMDD |
| Updated By | SFPDUI | Numeric 5,0 | -- | Resolved via SCHUSR |
| Updated Time | SFPDUT | Numeric 6,0 | -- | HHMMSS |
| Updated Date | SFPDUD | Numeric 8,0 | -- | YYYYMMDD |

---

### 3.2 System Control (MENUCTL)

Screen header/footer text, chained on key 1. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

---

### 3.3 User Profile Access (MENUPRF)

User profile -> user number mapping for audit stamping. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained with the job's user profile |
| Default Menu | MENDEF | Character 6 | -- | Not used |
| Default Job Desc | MENJBD | Character 10 | -- | Not used |
| Override Outq | MENPRQ | Character 10 | -- | Not used |
| Users Override Jobq | MENUJQ | Character 10 | -- | Not used |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped on saves; zero if no record |

---

### 3.4 School User Master (SCHUSR)

School user register; name resolution only. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with the updated-by value |
| User Name | SCHNAM | Character 30 | -- | "Last Updated By" name |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only** (no database constraints).

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Licensee Token Rate band | Licensee Rate Key View | SFCTPX -> SFCTPXL1UF | One-to-one (view) | Confirmed name, layout unconfirmed | Keyed reads via logical on effective date + hours from |
| R-002 | Licensee Token Rate band | User Profile Access | SFCTPX -> MENUPRF | Many-to-one, audit | Confirmed | User number stamped from the saver's profile record |
| R-003 | Licensee Token Rate band | School User Master | SFCTPX -> SCHUSR | Many-to-one, read | Confirmed | Updater name resolution |
| R-004 | Licensee Token Rate band | System Control | SFCTPX -> MENUCTL | n/a | Confirmed | Screen header/footer |
| R-005 | Licensee Token Rate band | Licensee Token Rate band | SFCTPX self | Overlap check | Confirmed (behaviour) | New bands must not overlap existing bands in date AND hours range |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Clone of STC904 | SFC818 is a line-for-line structural clone of STC904 with renamed programs/files/variables; the two tables (SFCTPX and STCTPX) are independent rate tables for different teacher categories. |
| 2-part lookup key (this module) | Bands addressed by Effective Date + Working Hours From; overlap check forbids date/hours overlap between bands. |
| Zero end date = open band | Clash scan treats a zero End Date as 999999999. |
| Key immutability | Updates never change effective date or hours from. |
| Audit stamping | Create trio + update trio on insert; update trio on change. |
| Display dates converted at runtime | Stored YYYYMMDD; DAT507 converts for display. |
| Label mismatch | SCRN1 label "Start Month.....:" is attached to the 8-digit effective date field -- cosmetic inconsistency from the clone. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPX / SFCTPXL1UF not staged | Definitions absent; key layout inferred only. | Recover or rebuild from live system |
| Cmd24 dead key | Offered for in-effect bands; unhandled. | Intended delete/void behaviour undeterminable |
| No referential integrity | Audit references application-enforced. | Data integrity risk |
| Inherited lock warning | ERR,4 text belongs to another module. | UX defect |
| Shared date utilities | DAT508, DAT507, SGM525, DAT506 required. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: licensee token rate bands and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SFC818 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SFC818 ERD -- Business View v2.0*
*Physical field names for MENUCTL, MENUPRF, SCHUSR confirmed from local reads of staged
sources. SFCTPX layout inferred from SFC818.RPG usage only (file source not staged).*
*Document standard: Business View v2 | December 2026*