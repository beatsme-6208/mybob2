# Medical Reimbursement Generation Date Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Medical Reimbursement Generation Date Maintenance (STC826)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STCMRT, SGMTRD, SCHUSR, MENUPRF, MENUCTL, CHGLOG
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

Six database files are referenced by the STC826 module. The central entity is the
**Medical Reimbursement Generation Table** record (STCMRT); the module performs ADD,
UPDATE, and DELETE on it. The other files play lookup, check, or display roles. CHGLOG
is written indirectly through the CHG001 utility (the file is not opened by STC826).

| Business Entity | Physical File | Library | Role in this module |
|---|---|---|---|
| Medical Reimbursement Generation Table (STCMRT) | STCMRT | SCSRC | Central -- keyed by generation year-month; WRITE/UPDAT/DELET |
| Teacher Payroll Processing Dates (SGMTRD) | SGMTRD | SCSRC | Lookup: payroll process date for the generation month (chain; read-only) |
| School User Master (SCHUSR) | SCHUSR | SCSRC | Lookup: last-updated user name (chain; read-only) |
| User Preference (MENUPRF) | MENUPRF | SCSRC | Lookup: IBM i profile to school user number for audit fields (chain; read-only) |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header/footer text (chain key 1; read-only) |
| Change Log (CHGLOG) | CHGLOG | -- | Audit log written via CHG001 (not opened directly by STC826; DDS not staged) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Physical file names appear only in the metadata block, the Entity Overview table, and
> the Entity Definitions headings.

---

### Figure 4 -- Core Relationships: Generation Table, Payroll Dates, School User, Change Log

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MEDICAL_REIMBURSEMENT_GEN_TABLE {
        num GenerationYearMonth PK
        num GenerationDay
        num EntitlementStartDate
        num EntitlementEndDate
        num TeachingHoursStartMonth
        num TeachingHoursEndMonth
        num QuitDateCutoffDate
        num EmailAddress "deactivated, commented out"
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
        num CreatedDate
        num CreatedTime
        num CreatedBy FK
    }
    TEACHER_PAYROLL_PROCESS_DATES {
        num ProcessingYearMonth PK
        num PayrollProcessingDay
        num RoyaltyProcessingDay
    }
    SCHOOL_USER {
        num UserNumber PK
        string UserName
    }
    CHANGE_LOG {
        string FileName
        string LogKey
        string ProgramName
        string OperationCode
        string BeforeImage
        string AfterImage
    }
    MEDICAL_REIMBURSEMENT_GEN_TABLE }o--o| TEACHER_PAYROLL_PROCESS_DATES : "generation date must fall after payroll process date"
    MEDICAL_REIMBURSEMENT_GEN_TABLE }o--|| SCHOOL_USER : "created by / last updated by"
    MEDICAL_REIMBURSEMENT_GEN_TABLE ||--o{ CHANGE_LOG : "changes logged by program STC826"
```

### Figure 4b -- Reference Relationships: User Preference and Screen Header

> **Figure 4b -- ERD (reference relationships)**
> Rendered image (to be created separately): `diagrams/fig4b_erd.jpg`

```mermaid
erDiagram
    USER_PREFERENCE {
        string UserProfile PK
        num SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PREFERENCE }o--o| MEDICAL_REIMBURSEMENT_GEN_TABLE : "school user number written to audit fields"
    SYSTEM_CONTROL ||--|| SCREEN_HEADER : "header and footer text"
```

> **Rendering note:** the second diagram references the logical SCREEN_HEADER element
> (the screen display itself, not a table) to keep the relationship description
> meaningful; no physical file is involved.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name (where known from RPG
and DDS usage), data type, key designation, and a note.

> **Caveat:** the STCMRT and CHGLOG physical file definitions were not staged. Field
> names and types for STCMRT are taken from the RPG field usage and the SCRN2 display
> fields (which share names with the file record); the CHGLOG structure is inferred from
> the CHG001 call parameters.

---

### 3.1 Medical Reimbursement Generation Table (STCMRT)

**Purpose:** One record per generation month; the parameter source for the teacher
medical reimbursement batch. Written by this module (WRITE on add, UPDAT on change,
DELET on delete).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Generation Year-Month | SMTPYM | Numeric 6,0 | PK | YYYYMM; lookup, add, browse, lock, and delete decisions all key off this field |
| Generation Day | SMTPDY | Numeric 2,0 | -- | Day of month; with SMTPYM forms the generation run date |
| Entitlement Start Date | SMTESD | Numeric 8,0 | -- | YYYYMMDD; month must be after the generation month |
| Entitlement End Date | SMTEED | Numeric 8,0 | -- | YYYYMMDD; must be on or after the start date |
| Teaching Hours Start Month | SMTHSM | Numeric 6,0 | -- | YYYYMM |
| Teaching Hours End Month | SMTHEM | Numeric 6,0 | -- | YYYYMM; after start and on or before the generation month |
| Quit Date Cutoff Date | SMTCTD | Numeric 8,0 | -- | YYYYMMDD; month on or before the teaching-hours start month |
| Email Address (deactivated) | SMTEML | (not confirmed) | -- | Commented out in RPG (18/04/17 stamp) and DDS; not read or saved by this program |
| Last Updated Date | SMTUDT | Numeric 8,0 | -- | YYYYMMDD; refreshed on every add/change |
| Last Updated Time | SMTUTI | Numeric 6,0 | -- | HHMMSS; refreshed on every add/change |
| Last Updated By | SMTUID | Numeric 5,0 | -- | School user number; refreshed on every add/change |
| Created Date | SMTCDT | Numeric 8,0 | -- | YYYYMMDD; set at add |
| Created Time | SMTCTI | Numeric 6,0 | -- | HHMMSS; set at add |
| Created By | SMTCID | Numeric 5,0 | -- | School user number; set at add |

**Key design facts:**
- The key (generation year-month) is confirmed by the keyed open, the CHAIN/SETLL/SETGT
  usage on SMTPYM, and the delete chain; the physical DDS was not staged.
- The record is updated unconditionally on Enter in change mode (no change detection).

---

### 3.2 Teacher Payroll Processing Dates (SGMTRD)

**Purpose:** Processing calendar for teacher payroll and royalty runs, one record per
processing year-month. Chained (read-only) on the generation year-month to obtain the
payroll process day.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Processing Year-Month | SGMYMN | Numeric 6,0 | PK | YYYYMM; chain key from the generation month |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | -- | Combined with the month (month*100 + day) to form the payroll process date used in the generation date check |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | -- | Not used by this module |
| Description / audit fields | SGMDSC, SGMCDT, SGMCTI, SGMCID, SGMUDT, SGMUTI, SGMUID | -- | -- | Not used by this module |

**Key design facts:**
- If no record exists for the generation month, the payroll process date is treated as
  zero and the generation date check against it always passes.

---

### 3.3 School User Master (SCHUSR)

**Purpose:** Register of school users. Chained (read-only) on the last-updated user
number to display the updater's name on the detail screen.
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SCHUSR.pf` (staged; the file
is UNIQUE keyed on user number).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chain key (the record's last-updated by number) |
| User Name | SCHNAM | Character 30 | -- | Displayed beside the user number (WMTUIT) |
| Password / audit fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used by this module |

---

### 3.4 User Preference (MENUPRF)

**Purpose:** Maps the IBM i user profile to the school user number used in the audit
fields. Chained once at program start.
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUPRF.pf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | (10A field) | Character 10 | PK | IBM i user profile (SDS USERID) |
| School User Number | MENUSR | Numeric 5,0 | -- | Stored as the acting user; 0 when the profile is not found |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text (centred system name on rows 1 of both screens,
screen title line on rows 21/22). Chained on key 1 at program start. Source library:
BIBASSRC/CTLSRC. No writes.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Row 1 of SCRN1 and SCRN2 |
| Screen Title | CTLSCR | Character 78 | SCRN1 row 21, SCRN2 row 22 |

---

### 3.6 Change Log (CHGLOG)

**Purpose:** Shared audit trail of data changes. This module writes one log record per
successful add/change/delete through the CHG001 utility. The physical file definition
was not staged; the structure below is inferred from the CHG001 call parameters.

| Business Field Name | Physical Field (as passed) | Type | Key | Notes |
|---|---|---|---|---|
| File Name | LOGFIL | Character 10 | -- | 'STCMRT  ' (space-padded) |
| Log Key | LOGKEY | Character 15 | PK (inferred) | The generation year-month |
| Program Name | LOGPGM | Character 10 | -- | 'STC826' |
| Operation Code | LOGFLD | Character 6 | -- | '*ADD  ' / '*CHG  ' / '*DEL  ' |
| Before Image | LOGBEF | Character 40 | -- | Concatenated: generation day (2), entitlement From (8), entitlement To (8), teaching hours From (6), teaching hours To (6), quit cutoff (8) = 38 characters |
| After Image | LOGAFT | Character 40 | -- | Same layout; blank for ADD and DELETE entries |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints visible in the staged sources.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Medical Reimbursement Generation Table | Teacher Payroll Processing Dates | STCMRT -> SGMTRD | Many-to-one, optional, read-only | Confirmed | Each generation month is checked against the payroll process date of the same month. STC826 chains SGMTRD on the generation year-month; when no payroll record exists, the check is skipped (treated as zero). |
| R-002 | Medical Reimbursement Generation Table | School User | STCMRT -> SCHUSR | Many-to-one, read-only | Confirmed | The last-updated by (and created by) numbers are school user numbers. STC826 chains SCHUSR on the last-updated number to display the name. |
| R-003 | Medical Reimbursement Generation Table | Change Log | STCMRT -> CHGLOG (via CHG001) | One-to-many, write-only | Confirmed | Each add/change/delete of a generation record produces one log row keyed by the generation month with before/after images. |
| R-004 | User Preference | Medical Reimbursement Generation Table | MENUPRF -> STCMRT audit fields | One-to-one lookup | Confirmed | The acting user's school user number (resolved from the IBM i profile) is written into the created-by / last-updated-by fields. |
| R-005 | System Control | Screen Header | MENUCTL -> STC826FM | Many-to-one, read-only | Confirmed | Header/footer text for SCRN1 and SCRN2. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-record-at-a-time maintenance | The module maintains one generation-month record per screen session; there is no list screen (the companion STC827 provides the enquiry). |
| Key confirmed by usage, DDS not staged | The generation year-month key is confirmed by chained/SETLL/SETGT usage on SMTPYM; the physical DDS was not staged. |
| Conditional write capability | STCMRT is the only file opened for update; all other files are read-only. CHGLOG is written indirectly through CHG001. |
| Audit built into the save path | The before-image is captured before the update, the after-image after; deletes capture the record before removal; adds capture the new values as the "before" image with a blank "after" image. |
| Lock and delete tests share the system month | Past-month lock (record month < system month) and delete permission (record month > system month) leave the current month in an intermediate state: editable but not deletable. |
| Deactivated email field | The email address field is commented out in both the RPG (18/04/17 stamp) and the DDS; if the physical column still exists on STCMRT it is untouched by this program. |
| External description reference | The display file carries REF(*LIBL/TBLBYR); TBLBYR is not staged and no field in the staged DDS explicitly references it. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMRT DDS not staged | Field list, key, and the existence of the physical email field are inferred from RPG/DSPF usage. | Data model risk on migration |
| CHGLOG DDS not staged | The change log layout is inferred from the CHG001 call parameters only. | Audit-replay risk on migration |
| No database-level referential integrity | The audit user numbers and the payroll-month link are application-enforced; direct data loads could leave orphaned references. | Migration and integration risk |
| TBLBYR not staged | Purpose of the external description reference is Unable to determine from source code. | Minor |
| Menu entry unknown | The menu option that launches STC826 is Unable to determine from source code. | Minor |

---

## Diagram File Index

The following diagram files are referenced in Section 2. They will be saved in the
`diagrams\` folder alongside this document (rendered separately; no images are embedded
in this batch).

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Core relationships: Generation Table, Payroll Dates, School User, Change Log |
| `diagrams\fig4b_erd.jpg` | Figure 4b | Reference relationships: User Preference audit and screen header |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this batch; entity names are UPPER_SNAKE business terms per Business View v2 mandate |

---

*End of STC826 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of: STC826.RPG, STC826FM.DSPF, SGMTRD.pf, SCHUSR.pf, MENUPRF.pf (staged)*
*STCMRT and CHGLOG field definitions inferred from usage -- DDS not staged*
*Document standard: Business View v2 | December 2026*
