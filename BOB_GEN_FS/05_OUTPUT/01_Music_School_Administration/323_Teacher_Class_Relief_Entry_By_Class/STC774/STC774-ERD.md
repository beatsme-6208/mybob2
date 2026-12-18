# Teacher Class Relief Entry By Class
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class Relief Entry By Class (STC774CL / STC774)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCRELL5, STCAPL, STCMST, STCLVT, MENUPRF, MENUCTL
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

Six database files are accessed by the STC774 module. All access is read-only; the
module writes nothing. The central entity is the **Class Relief Record** (STCRELL5) --
it is both the list source (records waiting for relief update, status A) and the target
of the Cmd07 per-class relief update performed by the called program STC724.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Class Relief Record | STCRELL5 | Application Number (first key, from SETLL); secondary/extended key Application Number + Class Number (from CHAIN) -- full structure Unable to determine from source code | List source (status A rows); per-class update target via STC724 |
| Teacher Leave Application | STCAPL | Application Number (chained as used) | Existence / void (status V) check; source of leaving teacher and leave type |
| Teacher Master | STCMST | Teacher Number (unique) | Relief teacher validation (exists, quit date); name resolution |
| Leave Type Master | STCLVT | Leave Type (+ Status, second key) | Opened by the module, but the description lookup is commented out (070918) -- not used at runtime |
| User Preference | MENUPRF | User Profile (unique) | Resolves the IBM i profile to the user number at start-up |
| System Control | MENUCTL | Positional (chain on 1; no key field defined) | Screen header (centred system name) and footer title text |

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
    LEAVE_APPLICATION ||--o{ CLASS_RELIEF_RECORD : "each application batch generates one relief record per affected class"
    LEAVE_APPLICATION }o--|| TEACHER_MASTER : "the leaving teacher"
    CLASS_RELIEF_RECORD }o--o| TEACHER_MASTER : "the proposed relief teacher (entered per batch by the user)"
    LEAVE_APPLICATION }o--o| LEAVE_TYPE_MASTER : "the leave type code"
    CLASS_RELIEF_RECORD {
        numeric ApplicationNumber FK
        numeric ClassNumber
        string RecordStatus
        numeric SchoolNumber
        string CourseReference
        numeric LeaveApplicationDate
        numeric PayDeductionDate
        numeric StartTime
        numeric EndTime
        numeric Hours
        numeric StandardDeduction
        string DeductPayFlag
        numeric CaseSequence
    }
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber FK
        string LeaveType
        string Status
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
        numeric QuitDate
    }
    LEAVE_TYPE_MASTER {
        string LeaveType PK
        string Status PK
        string Description
        string UnitOfMeasure
        string DeductTeacherPay
        string PaidReliever
        string PayrollAdjustmentCode
    }
```

**Figure 4:** The leave application batch generates one relief record per affected class;
the leaving teacher and the leave type come from the batch, while the relief teacher is
entered by the user per batch and validated against the teacher master. The leave type
master is shown because the module opens it (the description lookup is currently
disabled).

> **Rendering note:** User Preference (MENUPRF) and System Control (MENUCTL) are
> start-up/header lookups with no meaningful business relationship to the entities above;
> they are documented in the Entity Overview and Definitions but are not drawn.

---

## 3. Entity Definitions

Field tables below are based on the fields actually referenced by STC774 (RPG and DSPF)
plus staged physical file sources where available. Fields of files whose source was not
staged are marked where the full definition is unknown.

---

### 3.1 Class Relief Record (STCRELL5)

**Purpose:** One relief record per class affected by a teacher's leave application batch.
This module reads only records with status A (the status the module treats as "waiting
for relief update"; the label is inferred from the module's error wording) and passes the
selected rows to STC724.
Source: physical file source NOT staged -- fields documented from STC774.RPG / STC774FM.DSPF usage only.

| Business Field Name | Type (as used) | Business meaning |
|---|---|---|
| Record Status | Character 1 (compared to 'A') | Life-cycle status of the relief record; only 'A' rows are listed (other codes Unable to determine from source code) |
| Leave Application Number | Numeric 8,0 | Link to the parent batch; first access key |
| Class Number | Numeric 8,0 | The affected class; second access key and the optional filter |
| School Number | Numeric 3,0 | School of the affected class; passed to the school-authority check |
| Course Reference | Character 8 | Course / class reference; displayed in pink |
| Leave Application Date | Numeric 8,0 | Date the leave was applied; displayed in turquoise (day-month-year) |
| Day of Week | Character 1 | Class day; displayed in pink |
| Start Time | Numeric 4,0 | Class start time (shown HH:MM, yellow) |
| End Time | Numeric 4,0 | Class end time (shown HH:MM, yellow) |
| Hours | Numeric 4,2 | Hours figure for the class (J-edit) |
| Standard Deduction | Numeric 2,0 | Hours figure shown in the "Std" column (red) |
| Pay Deduction Date | Numeric 8,0 | Pay-related date on the record; displayed in blue (day-month-year) |
| Deduct-Pay Flag | Character 1 | Per-row flag; 'Y' yields payroll flag 'N' passed to STC724, anything else yields 'Y' |
| Case Sequence | Numeric 3,0 | Per-row sequence number; passed to STC724 |
| Record Status (display) | Character 5 | The list's "Record status" column is filled with the constant 'ToBeR' (hard-coded display value) |

Full key structure and remaining fields: Unable to determine from source code (physical
file not staged). The access pattern (SETLL by application number; CHAIN by application
+ class) implies the application number is the first key and a key extended with the
class number exists.

---

### 3.2 Teacher Leave Application (STCAPL)

**Purpose:** The batch being worked on. Read-only in this module: existence and void
checks; the leaving teacher's number and the leave type code are copied from it to the
relief screen.
Source: physical file source NOT staged -- fields documented from STC774.RPG usage only.

| Business Field Name | Type (as used) | Business meaning |
|---|---|---|
| Application Number | Numeric 8,0 | Unique number of the batch; the entry field and chain key |
| Application Status | Character 1 (compared to 'V') | Life-cycle status; V = voided |
| Teacher Number | Numeric 5,0 | The leaving teacher; shown on the relief screen |
| Leave Type | Character 2 | Leave type code; shown in red on the relief screen |

Full key structure and remaining fields: Unable to determine from source code (physical
file not staged).

---

### 3.3 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module: validates the entered relief
teacher (exists, quit date) and provides the name parts for display.
Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`
(fields shown below are the ones relevant to this module).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK (UNIQUE) | Entered as the relief teacher; chained for validation |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for the display name |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 |
| Quit Date | STQDAT | Numeric 8,0 | -- | If present and on or before today, the teacher is rejected ("no longer ACTIVE") |

The three name parts are combined by the shared name-concatenation utility (SST508) into
a 44-character display string.

---

### 3.4 Leave Type Master (STCLVT)

**Purpose:** Leave type codes with descriptions and payroll-related attributes. The file
is opened by this module (added in modification 070918), but the chain that would copy
the description to the screen is commented out (stamp 07098); at runtime only the blank
description field is displayed.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type | SLVLTY | Character 2 | PK (with Status) | The application's leave type code |
| Status | SLVSTS | Character 1 | PK (2nd) | Record status of the leave type entry |
| Description | SLVDSC | Character 35 | -- | The field the (commented-out) lookup would fill |
| Unit of Measure | SLVUOM | Character 1 | -- | D = Days, H = Hours |
| Pay Class Commission | SLVCPY | Character 1 | -- | Payroll attribute |
| Deduct Teacher Pay | SLVDPY | Character 1 | -- | Payroll attribute |
| Paid Reliever | SLVRPY | Character 1 | -- | Payroll attribute |
| Payroll Adjustment Code | SLVAJC | Character 2 | -- | Payroll attribute |
| Authorised User Group | SLVAUG | Character 1 | -- | Payroll attribute |
| Created / Updated audit | SLVCDT, SLVCTI, SLVCID, SLVUDT, SLVUTI, SLVUID | -- | -- | Audit fields (not used by this module) |

---

### 3.5 User Preference (MENUPRF)

**Purpose:** Maps each IBM i user profile to a registered user number. Chained once at
start-up to resolve who is running the module (the controller does not pass the user
number down).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK (UNIQUE) | The IBM i profile name (chain key at start-up) |
| User Number | MENUSR | Numeric 5,0 | -- | Used for the school-authority checks and the STC724 calls (0 if the profile is not found) |

(Other fields of this file are not used by this module.)

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text shown on the screen.
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUCTL.pf`.

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screen |
| Screen Title (Footer) | Footer title line shown at row 21/22 of the screen |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Relief Record | Teacher Leave Application | STCRELL5 -> STCAPL | Many-to-one | Confirmed from usage | Each relief record carries the application number of its parent batch. STC774 chains the application on entry (exists, not voided) and copies the leaving teacher and leave type from it. |
| R-002 | Teacher Leave Application | Teacher Master | STCAPL -> STCMST | Many-to-one | Confirmed from usage | The leaving teacher of the batch references the teacher master; STC774 chains it to build the display name. |
| R-003 | Class Relief Record (relief teacher) | Teacher Master | (user entry) -> STCMST | Many-to-one (optional) | Confirmed from usage | The relief teacher entered on the relief screen is validated against the teacher master (exists, quit date) before any row is processed. The chosen teacher is passed to STC724; whether it is stored on the relief record is decided by STC724 (source not staged). |
| R-004 | Teacher Leave Application | Leave Type Master | STCAPL -> STCLVT | Many-to-one | Inferred | The application's 2-character leave type code matches the leave type master; the description lookup against it is currently commented out, so the link is only opened, not exercised, at runtime. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC774 opens every database file without update capability. All relief update data effects happen in the called program STC724 (source not available). |
| Two access paths on the relief file | The batch is positioned by SETLL on the application number; the optional class is validated by CHAIN on application + class. |
| Status 'A' drives visibility | The single status code that matters to this module is 'A' on the relief record (the "waiting for relief update" state, label inferred from error wording). When STC724 changes a record's status, the record disappears from the list. |
| Payroll attribute carried on the row | Each row carries its own deduct-pay flag; the payroll flag passed to STC724 is derived per row (inverted: row flag 'Y' yields 'N'). |
| Dates are plain numerics | All dates are 8-digit year-month-day numeric values; display requires the shared date conversion utility (DAT507). |
| No record locking | Because no record is updated by this module, no locking behaviour arises from it. |
| Constant display value | The relief list's "Record status" column is filled with the hard-coded value 'ToBeR' for every row -- it is a display label, not data from the file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCRELL5 physical file not staged | The relief file definition (full field list, key structure) is not in the staging area; only fields referenced by STC774 are documented. | Migration analysis incomplete for this file |
| STCAPL physical file not staged | Same as above for the leave application file. | Migration analysis incomplete for this file |
| Record status catalogue unknown | Only status 'A' (waiting for relief update) is evidenced in this module's source; the application status 'V' (voided) as well. The full set of codes and transitions is not documented here. | State model cannot be fully specified without further sources |
| STC724 (relief update program) not found | The program that performs the actual per-class relief update was not found in the staged BIBASSRC sources. Its reads/writes against these entities (and the meaning of the payroll flag and selection-key parameters) are unknown. | Data-flow across the update boundary is undocumented |
| STC720 (search program) not found | The Cmd02 search popup was not found in the staged sources. | Search behaviour undocumented |
| No database-level integrity | All referential links (relief to application, application to teacher, application to leave type) are application-enforced only. | Direct database operations can create orphaned relief records |
| Leave type lookup disabled | STCLVT is opened but its lookup is commented out (070918/07098); the relationship to the leave type master is latent at runtime. | Confirm intent during migration |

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

*End of STC774 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\STC774.RPG and STC774FM.DSPF*
*Staged physical files: _SUBPROGRAMS\STCLVT.pf, _SUBPROGRAMS\MENUPRF.pf, SST930...\\STCMST.pf, SGM534...\\MENUCTL.pf*
*STCRELL5 and STCAPL physical file sources: not staged -- fields documented from program usage only*
