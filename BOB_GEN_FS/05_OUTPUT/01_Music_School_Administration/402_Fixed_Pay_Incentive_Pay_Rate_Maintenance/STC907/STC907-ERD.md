# Fixed Pay Incentive Pay Rate Mtd
## Entity Relationship Diagram (Business View)

> **Module:** Fixed Pay Incentive Pay Rate Mtd (STC907, no CL controller staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFIA (via logical STCFIAL1), MENUCTL, MENUPRF, SCHUSR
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

Four database files are accessed by the STC907 module. The central entity is the
**Fixed Pay Teacher Incentive Allowance** record (STCFIA, accessed through the update-
enabled logical STCFIAL1) -- the rate table this module maintains. The remaining files are
read-only support data: screen text, user-profile resolution, and updater-name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Rate Record | STCFIA (logical STCFIAL1) | SCSRC | Effective Month + LA Hours From (STFFYM, STFFRH) | Central -- read, written (create/amend) and deleted directly by this module |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Menu/User Profile | MENUPRF | SCSRC | User Profile (MENPRF) | Maps the IBM i user profile to the internal user number for audit stamps |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the last-updated user number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Incentive Rate Table and Support Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric LAHoursFrom PK
        numeric EndMonth
        numeric LAHoursTo
        numeric AllowancePercent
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
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    MENU_USER_PROFILE ||--o| SCHOOL_USER_MASTER : "resolves to"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name, data type, key
designation, and a note.

**IMPORTANT:** the STCFIA physical file definition is NOT staged anywhere in
01_SOURCE_FILE. The field list below is INFERRED from RPG field names and usage in
STC907.RPG (and corroborated by the sibling enquiry programs STC906/STC902 usage where
applicable). Migration must recover the authoritative layout from the live system.

---

### 3.1 Incentive Rate Record (STCFIA, via STCFIAL1)

**Purpose:** One record per incentive rate band: the allowance percentage that applies to
a band of LA teaching hours, effective from a start month to an end month. Read, created,
amended and deleted directly by this module (file opened UPDATE, keyed).
Source: layout inferred from STC907.RPG usage (lines 26-28 key list, lines 102-103,
197-229, 449-484).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Effective Month | STFFYM | Numeric 6,0 (YYYYMM) | Key 1 | The rate's start month |
| LA Hours From | STFFRH | Numeric (5,2 area) | Key 2 | Lower bound of the hours band |
| End Month | STFTYM | Numeric 6,0 (YYYYMM) | -- | 0 = open-ended; clash scan treats 0 as 999999 |
| LA Hours To | STFTOH | Numeric (5,2 area) | -- | Upper bound of the hours band; must be >= From |
| Allowance Percent | STFRAT | Numeric (5,2 area) | -- | The incentive rate %; NOT validated on save |
| Description | STFDSC | Character 40 | -- | Required on save |
| Created By | STFACI | Numeric 5,0 | -- | Internal user number at create time |
| Created Time | STFACT | Numeric 6,0 | -- | HHMMSS at create time |
| Created Date | STFACD | Numeric 8,0 | -- | YYYYMMDD at create time |
| Updated By | STFAUI | Numeric 5,0 | -- | Internal user number at last update |
| Updated Time | STFAUT | Numeric 6,0 | -- | HHMMSS at last update |
| Updated Date | STFAUD | Numeric 8,0 | -- | YYYYMMDD at last update; displayed via DAT507 as DD/MM/YYYY |

**Key design facts:**
- Logical STCFIAL1 provides the keyed view (Effective Month + LA Hours From); the module
  opens it UPDATE with add capability.
- The record-in-use check (DEV500) names file 'STCFIA' and program 'STC904' (a sibling
  module's name -- see Known Gaps).

---

### 3.2 System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read once at startup.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in the SCRN1/SCRN2 header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

### 3.3 Menu/User Profile (MENUPRF)

**Purpose:** Maps the IBM i user profile name to the internal user number used for audit
stamps. Chained on the job's user profile (QUSER from the program's SDS).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The IBM i signed-on profile name |
| User Number | MENUSR | Numeric 5,0 | -- | Copied to the internal user number for audit stamps |
| Default Menu | MENDEF | Character 6 | -- | Not used by STC907 |
| Default Job Desc / Override Outq / Users Override Jobq / Default G/L Company | MENJBD, MENPRQ, MENUJQ, MENCMP | mixed | -- | Not used by STC907 |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Internal user register. Chained on the last-updated user number to show the
updater's name on the maintenance screen.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the Updated By field |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC907 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Rate Record | School User Master | STCFIA -> SCHUSR | Many-to-one, read-only | Confirmed | The Updated By number resolves to the displayed updater name; a missing user leaves the name blank. |
| R-002 | Menu/User Profile | School User Master | MENUPRF -> SCHUSR | Implicit (number equality) | Confirmed | The internal user number taken from MENUPRF is the same numbering as SCHUSR; used for create/update audit stamps. |
| R-003 | Incentive Rate Record | Incentive Rate Record | STCFIA -> STCFIA | Self-exclusion (clash scan) | Confirmed | Create/amend scans all records for overlapping month window AND hours band; the record being amended is exempt only when it matches exactly on Effective Month + Hours From + Hours To and is not past-effective. |
| R-004 | Incentive Rate Record | System Control | STCFIA -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; read at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-table module | STC907 reads and writes exactly one business table (STCFIA); everything else is reference/support data. |
| Month-window semantics | End Month = 0 means open-ended. The clash scan substitutes 999999 for 0 before comparing windows. |
| Hours-band semantics | A band is [Hours From, Hours To]. Overlap is tested in both directions plus equality, so touching bands (To = next From) clash. |
| Month-driven protection | Indicator 61 (Effective Month <= system month) protects key fields; indicator 62 (End Month <= system month, not 0) protects the End Month and withdraws Accept. |
| Audit model | Create stamps both created-trio and updated-trio; amend stamps only the updated-trio. No delete audit is kept (the record is simply gone). |
| No authentication | The module performs no school-user check; MENUPRF/SCHUSR are used for identity/audit only. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCFIA/STCFIAL1 layouts not staged | No .pf/.lf source for the rate table exists in 01_SOURCE_FILE. All field names, types and the key are inferred from RPG usage. | High migration risk -- recover the authoritative DDL from the live system before any data conversion. |
| Print program STC902 not found | The listing program submitted via SBMPGM is not staged. | Report documentation gap. |
| DEV500 program-name quirk | The lock check passes 'STC904' (token-rate sibling) instead of 'STC907'. | Wrong attribution in lock warnings; fix during migration. |
| No delete audit | Deleted rate records leave no trace in STCFIA; any audit history lives only in system journaling (not documented in source). | Compliance consideration. |
| No database referential integrity | R-001..R-003 are application-enforced. | Data integrity risk on direct database operations. |
| Shared utilities | DAT506, DAT507, DAT508, SGM525, DEV500, SBMPGM are shared programs required at runtime. | Deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: incentive rate table and support files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC907 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC907 ERD -- Business View v2.0*
*Physical field names for STCFIA are INFERRED from STC907.RPG usage (no .pf staged); MENUCTL, MENUPRF, SCHUSR confirmed from local reads of staged sources*
*Document standard: Business View v2 | December 2026*