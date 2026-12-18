# Teacher Leave Entitlement Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Leave Entitlement Enquiry (STC770CL / STC770)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCETL (+ logicals STCETLL1, STCETLL3), STCMST, STCLVT, STCMLH, SCHUSR, MENUCTL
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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

Six database files are accessed by the STC770 module, all read-only. The central
entity is the **Teacher Leave Entitlement** (STCETL, via the logicals STCETLL1 and
STCETLL3) -- one record per teacher leave entitlement per leave type and start
year/month.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Teacher Leave Entitlement | STCETL / STCETLL1 / STCETLL3 | Not staged; used as (Teacher, Start YM) and (Start YM, Teacher, Leave Type) access paths | List source; detail source (chained on Start YM + Teacher + Leave Type) |
| Teacher Master | STCMST | Teacher Number (unique) | Row name; joined/quit dates on the detail screen |
| Leave Type Master | STCLVT | Leave Type + Status | Opened; description lookup commented out (31088) |
| Entitlement History | STCMLH | Teacher Number + Leave Type (as used) | Read at runtime in the detail-screen period match (the 31088 change removed the "ML" restriction; the scan is active) |
| School User Master | SCHUSR | User Number (unique) | Created/updated user names on the detail screen |
| System Control | MENUCTL | Positional (chain on 1; no key field defined) | Screen header (centred system name) and footer title text |

> **Scope note:** The leave applications that drive the "Pending" column of the
> entitlement records are worked on by other modules (teacher leave application
> family) and are not accessed by STC770 itself.

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names only. The
> physical file names appear in the Entity Overview table and the Entity Definitions
> headings, not in the diagram.

---

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ TEACHER_LEAVE_ENTITLEMENT : "each teacher holds entitlement records per leave type and start period"
    LEAVE_TYPE_MASTER ||--o{ TEACHER_LEAVE_ENTITLEMENT : "each entitlement record carries a leave type code"
    SCHOOL_USER ||--o{ TEACHER_LEAVE_ENTITLEMENT : "created by and updated by user numbers"
    ENTITLEMENT_HISTORY }o--o| TEACHER_LEAVE_ENTITLEMENT : "one history record per entitlement period - matched for the selected record"
    TEACHER_LEAVE_ENTITLEMENT {
        numeric TeacherNumber FK
        numeric EntitlementStartYrMth
        string LeaveType FK
        string UnitOfMeasure
        numeric CarriedForward
        numeric Adjustment
        numeric PreAllocated
        numeric Entitlement
        numeric Utilised
        numeric Pending
        numeric Balance
        numeric EntitlementEndYrMth
        numeric CreatedBy
        numeric UpdatedBy
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
        numeric JoinedDate
        numeric QuitDate
    }
    LEAVE_TYPE_MASTER {
        string LeaveType PK
        string Status PK
        string Description
        string UnitOfMeasure
    }
    ENTITLEMENT_HISTORY {
        numeric TeacherNumber FK
        string LeaveType FK
        numeric StartDate
        numeric EndDate
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
```

**Figure 4:** STC770 -- Entity Relationship Diagram (business-term entity names).

> **Rendering note:** System Control (MENUCTL) is a start-up/header lookup with no
> meaningful business relationship to the entities above; it is documented in the
> Entity Overview and Definitions but is not drawn.

---

## 3. Entity Definitions

Field tables below are based on the fields referenced by STC770 (RPG and DSPF) and the
staged physical file sources where available.

---

### 3.1 Teacher Leave Entitlement (STCETL, logicals STCETLL1 / STCETLL3)

**Purpose:** One record per teacher leave entitlement per leave type and start
year/month. List and detail source; read-only in this module.
Source: NOT staged (physical and logical file sources not found); fields documented
from usage in STC770.RPG (STENUM, STESYM, STELTY, STEUOM, STECFD, STEADJ, STEADD,
STEENT, STEUTL, STEPST, STEBAL, STEEYM, STECBY/STECTI/STECBY, STELUB/STELUT/STELUD)
and STC770FM.DSPF SCRN2/SCRN4.

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STENUM | Numeric 5,0 | Access path 1 (SETLL in teacher mode) | Row key; detail chain (with YM + type) |
| Entitlement Start Yr/Mth | STESYM | Numeric 6,0 | Access path 2 (SETLL/READ in YM mode) | "From Entitlement Start Yr/Mth" filter |
| Leave Type | STELTY | Character 2 | Access path 3 (detail chain) | Exact-match filter |
| Unit of Measure | STEUOM | Character (code) | -- | Day/Hour; described via the code table ('STEUOM') |
| Carried Forward | STECFD | Numeric 5,2 | -- | Part of the list "Adjust" sum |
| Adjustment | STEADJ | Numeric 5,2 | -- | Part of the list "Adjust" sum |
| Pre-allocated | STEADD | Numeric 5,2 | -- | Part of the list "Adjust" sum; part of "Bal Allow to Apply" |
| Entitlement | STEENT | Numeric 5,2 | -- | The entitlement amount |
| Utilised | STEUTL | Numeric 5,2 | -- | Amount already used |
| Pending | STEPST | Numeric 5,2 | -- | Leave applications in progress; the list "Bal" column shows its negative |
| Balance | STEBAL | Numeric 5,2 | -- | Stored balance; part of "Bal Allow to Apply" |
| Entitlement End Yr/Mth | STEEYM | Numeric 6,0 | -- | Detail screen "To" year/month |
| Created Date/Time/By | STECDT/STECTI/STECBY | 8,0 / 6,0 / 5,0 | -- | Creation audit; by = user number (name via school user master) |
| Updated Date/Time/By | STELUD/STELUT/STELUB | 8,0 / 6,0 / 5,0 | -- | Update audit; by = user number (name via school user master) |

---

### 3.2 Teacher Master (STCMST)

**Purpose:** The teacher register. Chained per list row (name) and on the detail
screen (name, joined/quit dates).
Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK (UNIQUE) | Chain key |
| First Name | STFNAM | Character 12 | -- | Name part 1 (ARR004) |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 (ARR004) |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 (ARR004) |
| Joined Date | STJDAT | Numeric 8,0 | -- | Detail screen (converted YMD to DMY for display) |
| Quit Date | STQDAT | Numeric 8,0 | -- | Detail screen (converted YMD to DMY for display) |

---

### 3.3 Leave Type Master (STCLVT)

**Purpose:** Leave types with descriptions and payroll attributes. Opened by the
module; the description chain (by leave type) is commented out (31088), so no data is
read at runtime.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf` (record text
"Teacher Leave Type Master", key SLVLTY + SLVSTS).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type | SLVLTY | Character 2 | PK (1st) | The record's leave type code |
| Status | SLVSTS | Character 1 | PK (2nd) | Entry status |
| Description | SLVDSC | Character 35 | -- | The (commented-out) lookup target for the detail screen |
| Unit of Measure | SLVUOM | Character 1 | -- | D = Days, H = Hours |
| Pay attributes | SLVCPY / SLVDPY / SLVRPY / SLVAJC / SLVAUG | -- | -- | Payroll attributes; not used by this module |
| Audit | SLVCDT...SLVUID | -- | -- | Not used by this module |

---

### 3.4 Entitlement History (STCMLH)

**Purpose:** History of entitlement periods per teacher and leave type. Scanned at
runtime on the detail screen: SETLL/READ by the selected teacher + leave type; a
history record whose start year/month (SMLSDT / 100) equals the entitlement's start
year/month and whose end year/month (SMLEDT / 100) equals the entitlement's end
year/month triggers the display of the two period dates. The 31088 change commented
out only the leave-type = "ML" test (and its ENDIF); the scan body is active and runs
for all leave types.
Source: NOT staged; fields documented from the active usage (SMLSDT, SMLEDT; key
fields YTCNUM + YTELTY as used, STC770.RPG lines 432-458).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (YTCNUM in code) | Numeric 5,0 | Access path 1 (as used) | SETLL/READ key part 1 |
| Leave Type | (YTELTY in code) | Character 2 | Access path 2 (as used) | SETLL/READ key part 2 |
| Start Date | SMLSDT | Numeric 8,0 | -- | Year/month = value / 100; would display under indicator 62 |
| End Date | SMLEDT | Numeric 8,0 | -- | Year/month = value / 100; would display under indicator 62 |

---

### 3.5 School User Master (SCHUSR)

**Purpose:** Resolves the created-by / updated-by user numbers on the detail screen to
user names.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (record text
"School User Master", key SCHNUM, UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK (UNIQUE) | Chain key (created-by, updated-by) |
| User Name | SCHNAM | Character 30 | -- | Displayed next to the audit user numbers |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text shown on the
screens. Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file (CTLSRC).

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screens |
| Screen Title (Footer) | Footer title line shown at row 21 (detail) / row 22 (list) |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Leave Entitlement | Teacher Master | STCETL -> STCMST | Many-to-one | Confirmed from usage | Each entitlement record belongs to one teacher; the teacher number is chained per row for the name and on the detail screen for joined/quit dates. A teacher may hold many entitlement records (per leave type and start period). |
| R-002 | Teacher Leave Entitlement | Leave Type Master | STCETL -> STCLVT | Many-to-one | Confirmed from usage (lookup disabled) | Each record carries a leave type code; the description lookup against the leave type master is commented out (31088), but the code is displayed. |
| R-003 | School User Master | Teacher Leave Entitlement | SCHUSR -> STCETL | One-to-many | Confirmed from usage | The record's created-by and updated-by user numbers are chained to the school user master for display names on the detail screen. |
| R-004 | Entitlement History | Teacher Leave Entitlement | STCMLH -> STCETL | One-to-one (as used) | Confirmed from usage (active since the 31088 removal of the "ML" test) | For the selected entitlement record, the program matches a history record (by teacher + leave type) whose start/end year/months equal the entitlement's start/end year/months, to show the entitlement period window. |
| R-005 | System Control | (screen) | MENUCTL -> (screen) | Many-to-one, read-only | Confirmed from usage | The screens display the centred system name and footer title. No writes are performed. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC770 opens every file it touches without update capability. The only writes are to the subfile (selection flags). |
| Two access paths into the list | Teacher mode (SETLL the base file by teacher number) and year/month mode (SETLL the logical by start YM + teacher); the record filters (YM upper bound, leave type match) apply in both. |
| Detail chain key | The detail screen chains the logical on entitlement start YM + teacher number + leave type -- the three-part key of the selected row. |
| Names resolved at display time | Teacher names (via the three name parts) and audit user names (via the school user master) are resolved at read time; no denormalised name is stored in the entitlement file. |
| Dates are plain numerics | 8-digit YYYYMMDD values; converted to display form (day-month-year) by the shared date utility. |
| No record locking | Because no record is updated, no locking behaviour arises from this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCETL / STCETLL1 / STCETLL3 sources not staged | The physical file and the two logical file definitions were not found in the staged BIBASSRC sources; key structures and the full field catalogue are documented from program/screen usage only. | Key layout and any additional fields are undocumented |
| STCMLH source not staged | The entitlement history file was not found in the staged sources; only the fields used by the (commented-out) block are known. | History structure undocumented |
| Partially disabled relationship | The leave type description chain (STCLVT) is commented out (31088) and not exercised at runtime; the entitlement history match (STCMLH) remains active for all leave types since 31088. | Migration must decide whether to restore the description lookup |
| Staged source unbalanced | The staged STC770.RPG has an active IF (line 109) whose ENDIF (line 151) is commented out; the member as staged does not compile, so the last-compiled behaviour is documented from evident intent. | Confirm the live program against repaired source during migration |
| No database-level integrity | All links (teacher, leave type, users) are application-enforced only. | Direct database operations can bypass the links |
| MENUCTL structure minimal | The staged MENUCTL definition carries no key field; access is positional (chain on 1). | Confirm structure during migration |

---

## Diagram File Index

The following diagram file is referenced in Section 2. It is to be rendered separately and
saved in the `diagrams\` folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Entity relationship diagram (business-term entity names) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD in Business View v2 -- Mermaid entity names are UPPER_SNAKE business terms only; physical file names appear in metadata, Entity Overview, and Entity Definitions headings only |

---

*End of STC770 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\STC770.RPG and STC770FM.DSPF*
*Staged physical files: _SUBPROGRAMS\STCLVT.pf, _SUBPROGRAMS\SCHUSR.pf, SST930_Print_Student_IU_Transaction\STCMST.pf, SGM534...\MENUCTL.pf*
