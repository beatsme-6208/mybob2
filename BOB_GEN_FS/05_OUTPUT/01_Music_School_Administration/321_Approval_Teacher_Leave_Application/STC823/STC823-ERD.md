# Approval Teacher Leave Application
## Entity Relationship Diagram (Business View)

> **Module:** Approval Teacher Leave Application (STC823 -- no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, STCRELL, STCMST, OPTIONS, MENUPRF, MENUCTL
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

Six database files are accessed by the STC823 module. All access is read-only; the
module writes nothing. The central entity for this module is the **Class Relief Record**
read through the status-keyed logical file (STCRELL1) -- it is the source of the pending
approval list.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Teacher Leave Application | STCAPL | Application Number (chained by application number); logical file STCAPLL1 keyed by Teacher Number | Parent of the relief records; existence checked for every listed row; teacher filter check via STCAPLL1 |
| Class Relief Record | STCRELL | Unable to determine from source code (physical file not staged); logical file STCRELL1 is accessed from status 'W' onward, implying its first key field is Status | Pending list source -- only status W (waiting) records are read |
| Teacher Master | STCMST | Teacher Number (unique) | Validates the entered Teacher# and supplies the teacher name parts |
| System Option | OPTIONS | Option Number (unique) | Option 8307 = number of days back for the earliest approval date |
| User Preference | MENUPRF | User Profile (unique) | Resolves the IBM i profile to the registered user number at start-up |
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
    TEACHER_LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber FK
        string LeaveType
        numeric LeaveStartDate
        numeric LeaveEndDate
        numeric StartTime
        numeric TotalHours
    }
    CLASS_RELIEF_RECORD {
        string Status
        numeric LeaveApplicationDate
        numeric ApplicationNumber FK
        numeric ReliefTeacherNumber FK
        numeric SchoolNumber
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
    }
    SYSTEM_OPTION {
        numeric OptionNumber PK
        string Description
        numeric NumericValue
    }
    TEACHER_LEAVE_APPLICATION ||--o{ CLASS_RELIEF_RECORD : "each application generates class relief records"
    TEACHER_LEAVE_APPLICATION }o--|| TEACHER_MASTER : "applied by teacher"
    CLASS_RELIEF_RECORD }o--o| TEACHER_MASTER : "relief proposed for teacher"
    SYSTEM_OPTION ||--o{ TEACHER_LEAVE_APPLICATION : "option 8307 limits the approval date window"
```

**Figure 4:** Shows the class relief records (the pending approval list) referencing their
parent leave applications and teachers, with the system option controlling how far back
applications can still be approved.

> **Rendering note:** User Preference (MENUPRF) and System Control (MENUCTL) are
> start-up/header lookups with no meaningful business relationship to the entities above;
> they are documented in the Entity Overview and Definitions but are not drawn.

---

## 3. Entity Definitions

Field tables below are based on the fields actually referenced by STC823 (RPG and DSPF)
plus staged physical file sources where available. Fields of files whose source was not
staged are marked where the full definition is unknown.

---

### 3.1 Teacher Leave Application (STCAPL)

**Purpose:** One record per teacher leave application. Read-only in this module.
Source: physical file source NOT staged -- fields documented from STC823.RPG / STC823FM.DSPF usage only.

| Business Field Name | Type (as used) | Business meaning |
|---|---|---|
| Application Number | Numeric 8,0 (shown Z-edited) | Unique number of the leave application; key used by this module (chained per listed row) |
| Teacher Number | Numeric 5,0 | The applying teacher; also the key of logical file STCAPLL1 |
| Leave Type | Character 2 | Leave type code; displayed as code only in the list |
| Leave Start Date | Numeric 8,0 | Leave start date, year-month-day |
| Leave End Date | Numeric 8,0 | Leave end date, year-month-day |
| Start Time | Numeric 4,0 | Lesson start time (shown HH:MM) |
| Total Hours | Numeric 5,2 | Total hours of the leave; shown in red |

Full key structure and remaining fields: Unable to determine from source code (physical
file not staged).

---

### 3.2 Class Relief Record (STCRELL)

**Purpose:** Relief records generated for the classes affected by a teacher's leave.
This module reads only records with status W through the logical file STCRELL1.
Source: physical file source NOT staged -- fields documented from STC823.RPG usage only.

| Business Field Name | Type (as used) | Business meaning |
|---|---|---|
| Status | Character 1 (compared to 'W') | Life-cycle status of the relief record; W = waiting for approval (business meaning of other codes Unable to determine from source code) |
| Leave Application Date | Numeric 8,0 | Date the related leave was applied; compared against the earliest approval date |
| Application Number | Numeric 8,0 | Link to the parent leave application (chained to verify existence) |
| Relief Teacher Number | Numeric 5,0 | The proposed relief teacher; the field used by the Teacher# filter |
| School Number | Numeric 3,0 | School of the affected class; passed to the school-authority check |

Full key structure: Unable to determine from source code. The access pattern (position the
logical file at status 'W' and read forward) implies the logical file STCRELL1 has Status
as its first key field.

---

### 3.3 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module: validates the entered teacher
number and provides the name parts for display.
Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`
(fields shown below are the ones relevant to this module).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK (UNIQUE) | Entered as the teacher filter; chained for validation |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for the display name |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 |

The three name parts are combined by the shared name-concatenation utility (SST508) into a
40-character display string.

---

### 3.4 System Option (OPTIONS)

**Purpose:** System-wide options. This module reads option 8307 only.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Number | CTLQS# | Numeric 4,0 | PK (UNIQUE) | 8307 = "max # of days relief after leave applied date" |
| Description | CTLQDS | Character 60 | -- | Option text |
| Question Status | CTLQST | Character 1 | -- | Status flag |
| Numeric Value | CTLQNV | Numeric 10,3 | -- | The value used: days back from today |

---

### 3.5 User Preference (MENUPRF)

**Purpose:** Maps each IBM i user profile to a registered user number.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK (UNIQUE) | The IBM i profile name (chain key at start-up) |
| Default Menu | MENDEF | Character 6 | -- | Not used by this module |
| Default Job Description | MENJBD | Character 10 | -- | Not used by this module |
| Override Output Queue | MENPRQ | Character 10 | -- | Not used by this module |
| User Override Job Queue | MENUJQ | Character 10 | -- | Not used by this module |
| Default GL Company | MENCMP | Numeric 3,0 (Z) | -- | Not used by this module |
| User Number | MENUSR | Numeric 5,0 | -- | Used as the module's user number (0 if the profile is not found) |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text shown on the screen.
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUCTL.pf`.

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screen |
| Screen Title (Footer) | Footer title line shown at row 22 of the screen |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Relief Record | Teacher Leave Application | STCRELL -> STCAPL | Many-to-one | Confirmed from usage | Each class relief record carries the application number of its parent leave application. STC823 chains the application for every candidate row and skips rows whose application no longer exists. |
| R-002 | Teacher Leave Application | Teacher Master | STCAPL -> STCMST | Many-to-one | Confirmed from usage | The applying teacher number of the application references the teacher master. STC823 chains the teacher master for the named application on each listed row to display the teacher's name. |
| R-003 | Class Relief Record | Teacher Master | STCRELL -> STCMST | Many-to-one (optional) | Inferred | The relief teacher number on the class relief record is used by the Teacher# filter, implying it references a teacher. No chain to the teacher master is made against this field in STC823 itself. |
| R-004 | System Option | Teacher Leave Application | OPTIONS -> STCAPL | Filter (no stored reference) | Confirmed from usage | Option 8307 defines how many days back from today applications remain approvable; it filters the list at runtime and is not stored on the application record. |
| R-005 | User Preference | (start-up lookup) | MENUPRF -> (user number) | One-time chain | Confirmed from usage | The IBM i profile is chained to the user preference file once at start-up to obtain the user number used for the school-authority checks and the approval calls. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC823 opens every database file without update capability. All approval data effects happen in the called program STC719 (source not available). |
| Pending list is derived, not stored | The "pending applications" list does not exist as a physical entity; it is derived at runtime from class relief records with status W, joined to their applications and filtered by date window, teacher, application number, and school authority. |
| Status 'W' drives visibility | The single status code that matters to this module is 'W' on the class relief record. When the approval process (STC719) changes a record's status, the record disappears from this module's list -- the linkage between the two is the only coupling that exists in STC823. |
| Logical file access patterns | Two logical files are used: STCRELL1 (class relief, accessed from status 'W') and STCAPLL1 (leave application, keyed by teacher number for the teacher filter). The physical key structures are not documented here because the physical file sources are not staged. |
| Dates are plain numerics | All dates are 8-digit year-month-day numeric values; display requires the shared date conversion utilities (DAT507, DAT505, DAT508, DATE05, GETDAT). |
| No record locking | Because no record is updated by this module, no locking behaviour arises from it. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCAPL physical file not staged | The leave application file definition (full field list, key structure) is not in the staging area; only fields referenced by STC823 are documented. | Migration analysis incomplete for this file |
| STCRELL physical file not staged | Same as above for the class relief file. | Migration analysis incomplete for this file |
| Status code catalogue unknown | Only status 'W' (waiting) is evidenced in this module's source. The full set of relief status codes and their transitions is not documented here. | State model cannot be fully specified without further sources |
| STC719 (approval program) not found | The program that performs the actual approval was not found in the staged BIBASSRC sources. Its reads/writes against these entities are unknown. | Data-flow across the approval boundary is undocumented |
| No database-level integrity | All referential links (relief to application, application to teacher) are application-enforced only. | Direct database operations can create orphaned relief records |
| Logical file keys assumed | The assumption that STCRELL1's first key is Status and STCAPLL1's key is Teacher Number is inferred from the access pattern in the source, not from a staged logical file definition. | Confirm keys during migration |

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

*End of STC823 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC823_Approval_Teacher_Leave_Application\STC823.RPG and STC823FM.DSPF*
*Staged physical files: _SUBPROGRAMS\OPTIONS.pf, _SUBPROGRAMS\MENUPRF.pf, SST930...\STCMST.pf, SGM534...\MENUCTL.pf*
*STCAPL and STCRELL physical file sources: not staged -- fields documented from program usage only*
