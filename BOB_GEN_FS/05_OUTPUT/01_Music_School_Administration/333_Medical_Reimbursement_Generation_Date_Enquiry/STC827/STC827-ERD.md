# Medical Reimbursement Gen Date Enq
## Entity Relationship Diagram (Business View)

> **Module:** Medical Reimbursement Gen Date Enq (STC827CL / STC827)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STCMRT, SCHUSR, MENUCTL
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

The STC827 program is a read-only enquiry over the Teacher Medical Reimbursement Table
(STCMRT), which holds one record per medical reimbursement generation round. To display the
name of the user who last updated a record, the program chains the School User Master
(SCHUSR) by the update user's number. The system control file (MENUCTL) supplies screen
header text. No file is written by this module.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Medical Reimbursement Generation Round | STCMRT | Generation Year/Month | Subject of the enquiry -- list and detail content (read only) |
| School User | SCHUSR | SCHNUM (user number) | Resolve the "Last Updated By" number to a user name on the detail screen |
| System Control | MENUCTL | (chained on key 1) | Screen header (system name, footer) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. This module is a
> read-only enquiry; all relationships are read references.

### Figure 1 -- Generation Round Enquiry References

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MEDICAL_REIMBURSEMENT_GENERATION_ROUND {
        number GenerationYearMonth PK
        number GenerationDay
        date EntitlementFrom
        date EntitlementTo
        number TeachingHrsFromMonth
        number TeachingHrsToMonth
        date QuitDateCutoff
        number LastUpdatedBy
        number LastUpdatedTime
        date LastUpdatedDate
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentred
        string ScreenTitle
    }
    MEDICAL_REIMBURSEMENT_GENERATION_ROUND }o--|| SCHOOL_USER : "last updated by"
```

---

## 3. Entity Definitions

### 3.1 Medical Reimbursement Generation Round (STCMRT)

**Purpose:** One record per teacher medical reimbursement generation round. Read-only for
this module; maintained by the sibling module STC826 (staged as a separate folder).
Field names evidenced from STC827.RPG / STC827FM.DSPF usage and the SCRN4 labels; the
formal STCMRT.pf definition is not staged in this batch, so types below are as evidenced by
the program usage.

| Business Field Name | Physical Field | Type (as evidenced) | Business meaning |
|---|---|---|---|
| Generation Year/Month | SMTPYM | Numeric 6,0 | Key -- year/month of the round (YYYYMM); used to position the list |
| Generation Day | SMTPDY | Numeric 2,0 | Day of the generation run |
| Entitlement From Date | SMTESD | Numeric 8,0 | Start date of the entitlement period (stored YYYYMMDD, displayed DD/MM/YYYY) |
| Entitlement To Date | SMTEED | Numeric 8,0 | End date of the entitlement period (stored YYYYMMDD, displayed DD/MM/YYYY) |
| Teaching Hrs From Month | SMTHSM | Numeric 6,0 | Start month of the teaching-hours period (stored YYYYMM, displayed YYYY/MM) |
| Teaching Hrs To Month | SMTHEM | Numeric 6,0 | End month of the teaching-hours period (stored YYYYMM, displayed YYYY/MM) |
| Quit Date Cutoff | SMTCTD | Numeric 8,0 | Teacher quit-date cutoff for the round (stored YYYYMMDD, displayed DD/MM/YYYY) |
| Last Updated By (User Number) | SMTUID | Numeric 5,0 | Internal user number of the last person to update the record |
| Last Updated Time | SMTUTI | Numeric 6,0 | Time of the last update |
| Last Updated Date | SMTUDT | Numeric 8,0 | Date of the last update (stored YYYYMMDD, displayed DD/MM/YYYY) |

> **Note:** An email address field (SMTEML) is referenced in commented-out code in
> STC827.RPG and in a commented-out line in STC827FM (a "To Email Address" input). Whether
> the live table carries this field is Unable to determine from source code in this batch
> (STCMRT.pf not staged).

### 3.2 School User (SCHUSR)

**Purpose:** Register of internal user numbers and names. Chained by the "Last Updated By"
number to display the user's name on the detail screen; the name is blanked if no match is
found. Read-only.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key -- internal user number |
| User Name | SCHNAM | Character 30 | The user's name (shown on the detail screen) |
| User Password | SCHPAS | Character 12 | (not used by this module) |
| Created Date / Time / By | SCHCDT / SCHCTI / SCHCID | 8,0 / 6,0 / 5,0 | Audit of record creation (not used by this module) |
| Updated Date / Time / By | SCHUDT / SCHUTI / SCHUID | 8,0 / 6,0 / 5,0 | Audit of record update (not used by this module) |

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and footer.
Accessed by chain on key 1. Read-only.
Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf (shared control file).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Centred name shown at the top of SCRN1/SCRN4 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer title line shown at row 22 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints relevant to this module.

| ID | From (Business) | To (Business) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Generation Round | School User | STCMRT -> SCHUSR | Read-only reference | Confirmed | The detail screen chains School User (SCHUSR) on the round's "Last Updated By" number (SMTUID = SCHNUM) to display the update user's name; blank if not found. |
| R-002 | Enquiry Screen | System Control | STC827 -> MENUCTL | Read-only reference | Confirmed | Header and footer text come from System Control (MENUCTL). Read once at program start. |
| R-003 | Generation Round | (Maintained by STC826) | STCMRT | Write (other module) | Confirmed (sibling staged) | Records are created/updated by the Medical Reimbursement Generation Date Maintenance module (STC826). STC827 never writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC827 opens STCMRT in inquiry mode with keyed access (SETLL + READ). The only UPDATE statements act on the in-memory subfile (select markers), never on the table. |
| One row per round | The table is keyed by generation year/month, so the list is naturally ordered by round. Positioning uses SETLL (first record >= start month). |
| Numeric dates | All date values are 8-digit numerics (YYYYMMDD) and month values 6-digit numerics (YYYYMM); display conversion is done with the shared DAT507 utility. |
| Dual-mode selection | When called by another program with a real month (not the 999999 sentinel), an "X" select marker returns the row's generation month to the caller. In menu mode the option is hidden. |
| System Control has no natural key | MENUCTL is accessed by position (chain on key 1). Shared across many modules for screen header display. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMRT.pf not staged | The formal file definition (field order, exact lengths, key definition) was not confirmed from a staged .pf; fields are evidenced from the RPG/DSPF usage. | Data migration for this table needs the .pf before it is final. |
| Possible email field | Commented-out references (SMTEML / "To Email Address") suggest the table may carry an email field; not confirmed. | Minor documentation gap. |
| Reference files are shared | MENUCTL and SCHUSR are shared files and must exist in the target environment. | Low-risk dependency but must be present. |
| Subfile sizing | The subfile is 15 lines / 14 per page while the load loop reads to end-of-file; the table is expected to be small (one row per month). | Behaviour is fine for a small table; revisit if the table can grow past one subfile. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Generation round enquiry references (Medical Reimbursement Generation Round, School User) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2, business-term entity names). |

---

*End of STC827 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of STC827.RPG, STC827FM.DSPF and SCHUSR.pf (_SUBPROGRAMS).*
*STCMRT.pf was NOT staged -- table field evidence is from program usage; Unable to determine from source code where noted.*
