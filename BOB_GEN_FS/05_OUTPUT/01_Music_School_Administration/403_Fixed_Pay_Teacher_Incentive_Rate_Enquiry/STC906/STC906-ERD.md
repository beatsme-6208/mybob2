# Fixed Pay Tchr Incentive Rate Enq
## Entity Relationship Diagram (Business View)

> **Module:** Fixed Pay Tchr Incentive Rate Enq (STC906CL / STC906)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFIA, MENUCTL, SCHUSR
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

Three database files are accessed by the STC906 module, all READ-ONLY. The central entity
is the **Fixed Pay Teacher Incentive Allowance** record (STCFIA) -- the same rate table
the maintenance module STC907 writes. The other two files are reference data: screen text
and updater-name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Rate Record | STCFIA | SCSRC | Effective Month + End Month + LA Hours From (inferred) | Central -- read by chain (detail view) and sequentially (subfile load); never written here |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the Last Updated By number to a name |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Rate Table (Read-Only) and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric EndMonth PK
        numeric LAHoursFrom PK
        numeric LAHoursTo
        numeric AllowancePercent
        string Description
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 3. Entity Definitions

**IMPORTANT:** the STCFIA physical file definition is NOT staged anywhere in
01_SOURCE_FILE. The field list below is INFERRED from RPG field names and usage in
STC906.RPG (corroborated by the maintenance module STC907's usage). Migration must
recover the authoritative layout from the live system.

---

### 3.1 Incentive Rate Record (STCFIA)

**Purpose:** One record per incentive rate band. Read-only in this module: sequential
READ for the subfile load (from the start month position to end of file) and keyed CHAIN
for the detail overlay (key: Effective Month + End Month + LA Hours From).
Source: layout inferred from STC906.RPG usage (lines 13, 52-64, 170-206, 217-244).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Effective Month | STFFYM | Numeric 6,0 (YYYYMM) | Key 1 (inferred) | Start month; also the SETLL/leading position for the listing |
| End Month | STFTYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | 0 = open-ended; the "active record" test uses this field |
| LA Hours From | STFFRH | Numeric (5,2 area) | Key 3 (inferred) | Band lower bound; returned to the caller on an 'X' pick |
| LA Hours To | STFTOH | Numeric (5,2 area) | -- | Band upper bound |
| Allowance Percent | STFRAT | Numeric (5,2 area) | -- | The incentive rate % |
| Description | STFDSC | Character 40 (39 displayed) | -- | Rate description |
| Updated By | STFAUI | Numeric 5,0 | -- | Chained against SCHUSR for the name |
| Updated Time | STFAUT | Numeric 6,0 | -- | Displayed as HH:MM:SS |
| Updated Date | STFAUD | Numeric 8,0 | -- | Displayed as DD/MM/YYYY via DAT507 |

**Key design facts:**
- The listing positions the file with SETLL on the Effective Month and then reads
  sequentially to end of file -- the leading key part must be the Effective Month.
- The detail chain uses (Effective Month, End Month, LA Hours From) as a full key.

---

### 3.2 System Control (MENUCTL)

**Purpose:** Screen header and footer text. Opened, chained (key 1), closed at startup.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 23 |

---

### 3.3 School User Master (SCHUSR)

**Purpose:** Internal user register. Chained on the Last Updated By number to show the
updater's name in the detail overlay.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the Updated By field |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name; missing user leaves it blank |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC906 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Rate Record | School User Master | STCFIA -> SCHUSR | Many-to-one, read-only | Confirmed | The Last Updated By number resolves to the displayed updater name; a missing user leaves the name blank. |
| R-002 | Incentive Rate Record | Incentive Rate Record | STCFIA -> STCFIA | Sequence window | Confirmed | The subfile lists every record from the start-month position to end of file; the "first active record" search scans End Month values. |
| R-003 | Incentive Rate Record | System Control | STCFIA -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; read at startup. |
| R-004 | Incentive Rate Record | Calling Program (STC907) | STCFIA row -> return parameters | n/a (selection) | Confirmed | In selection mode an 'X' pick returns the row's Effective Month and LA Hours From to the caller by reference. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STCFIA is opened IF (input only); this module never writes the rate table. |
| Dual access path | Sequential READ (subfile load) plus keyed CHAIN (detail overlay). |
| Active-record test | A record is "active" when End Month = 0 (open-ended) or End Month >= the current system month; the default start position is the first active record, else the last record. |
| Mode-driven selection | Indicator 61 (from mode 'M') enables the 'X' pick and changes the command-line hint; enquiry mode honours only 'I'. |
| One-shot subfile load | No paging: every record from the start position to EOF is written into a 15-row subfile (overflow risk -- see Known Gaps). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCFIA layout not staged | No .pf source for the rate table exists in 01_SOURCE_FILE. All field names, types and the key are inferred from RPG usage (shared inference with STC907). | High migration risk -- recover the authoritative DDL from the live system. |
| Subfile capacity | SFLSIZ 16 / SFLPAG 15 with an uncapped load loop; more than 15 records from the start position overflows the display file. | Runtime error risk; fix before migration. |
| Staged source truncated | STC906.RPG ends at line 253 (after error-table entry 1); later table entries are not visible. | Documentation gap. |
| DSPF label quirks | 'Token %' label on the Allowance % field (copy-paste residue); duplicated 'Working Hrs From:' label. | Cosmetic. |
| No database referential integrity | R-001/R-002 are application-enforced. | Data integrity risk on direct database operations. |
| Shared utilities | DAT506, DAT507, DAT508, SGM525 are shared programs required at runtime. | Deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: rate table (read-only) and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC906 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC906 ERD -- Business View v2.0*
*Physical field names for STCFIA are INFERRED from STC906.RPG usage (no .pf staged); MENUCTL and SCHUSR confirmed from local reads of staged sources*
*Document standard: Business View v2 | December 2026*