# Leave Application Enquiry By LeaveType
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Leave Application Enquiry By LeaveType (STC867; no controller staged)
> **Menu:** Music School Administration -- Teacher Leave Administration
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** STC867FM, MENUCTL, MENUPRF, STCAPLL3, STCLVT, STCMST
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

> **Note on physical file definitions:** No PF source definitions were staged for
> STCAPLL3, STCMST, or STCLVT (MENUPRF is staged in _SUBPROGRAMS). Field lists and types
> below are derived from the staged RPG usage (field lengths/decimals from PARM specs)
> and the staged display file labels.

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

Five database files (plus the display file) are accessed by the STC867 module. The
central entity is the **Leave Application** record, accessed through the keyed view
STCAPLL3. All access is read-only.

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| Leave Application (STCAPLL3) | STCAPLL3 | SCSRC | Central -- SETLL + relative READ for the list |
| Teacher Master (STCMST) | STCMST | SCSRC | Teacher name parts for list rows |
| Leave Type (STCLVT) | STCLVT | SCSRC | Leave type validation and description |
| Menu User Preference (MENUPRF) | MENUPRF | SCSRC | School user number per system user |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file names appear in the Entity
> Overview table and the Entity Definitions headings, not in the diagram.

---

### Figure 4 -- Core Structure: Leave Application Enquiry

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        string LeaveType FK
        numeric TeacherNumber FK
        string ApplicationStatus
        numeric StartDate
        numeric EndDate
        numeric StartTime
        numeric Hours
        string DayHourFlag
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string LastName
        string OtherNames
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string LeaveDescription
    }
    MENU_USER_PREFERENCE {
        string SystemUserID PK
        numeric SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "raises applications"
    LEAVE_APPLICATION }o--|| LEAVE_TYPE : "classified by leave type"
    MENU_USER_PREFERENCE ||--o{ LEAVE_APPLICATION : "viewed by user"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

> **Rendering note:** The "viewed by user" relationship is logical only: the preference
> record supplies the school user number passed to the detail program; no physical link
> exists. System Control is a start-up/header lookup and is not meaningfully related to
> the transactional entities.

---

## 3. Entity Definitions

Each table shows the business field name, the physical file field name, data type, key
designation, and a note. Types are derived from the staged RPG usage; PF definitions
were not staged where noted.

### 3.1 Leave Application (STCAPLL3)

**Purpose:** One record per teacher leave application. The central data store for this
module; accessed via keyed view 3; read-only here.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | PK (inferred) | Passed to detail program STC731 |
| Leave Type | SAPLVT | Character 2 | Key part 1 (inferred) | SETLL first key field |
| Application Start Date | SAPSDT | Numeric 8,0 | Key (inferred) | SETLL second key element is the To date; date range filter |
| Application Status | SAPSTS | Character 1 | -- | Status filter |
| Teacher Number | SAPTC# | Numeric 5,0 | FK | Chain key to STCMST |
| Application End Date | SAPEDT | Numeric 8,0 | -- | YYYYMMDD; displayed DMY |
| Start Time | SAPSTM | Numeric 4,0 | -- | HHMM |
| Hours | SAPTHR | Numeric 3,0 | -- | Display on list |
| Day/Hour Flag | SAPLDH | Character 1 | -- | Display on list |

**Key design facts:**
- SETLL is performed with key list KAPL3 = (WAPLVT leave type, WTODTE To date)
- The exact key definition of STCAPLL3 is Unable to determine from source code (PF
  source not staged); the fields above are those referenced in the staged RPG
- The read stops early when a record's start date is before the From date, which relies
  on start-date order within the leave type in the key

### 3.2 Teacher Master (STCMST)

**Purpose:** Teacher reference data. Provides the name parts assembled into the display
name by SST508. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SAPTC# chain on STCMST | Numeric 5,0 | PK | Chain key per row |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |

### 3.3 Leave Type (STCLVT)

**Purpose:** Leave type register with descriptions. Chained at start-up and after each
search to validate the leave type and display its description.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type Code | (key) | Character 2 | PK | Chain key (inferred) |
| Leave Description | SLVDSC | Character 35 | -- | Displayed on SCRN1 row 3 |

### 3.4 Menu User Preference (MENUPRF)

**Purpose:** Stores the school user number per system user. Chained at start-up on the
system user ID (SDS USERID); the resulting school user number is passed to the detail
program.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (key) | Character (SDS USERID) | PK | Chain key |
| School User Number | MENUSR | Numeric 5,0 | -- | Zero when no record (chain miss 97) |

### 3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Chained on 1 at start-up. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header of SCRN1 |
| Screen Title | CTLSCR | Character 78 | Footer of SCRN3 |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints visible from staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Teacher Master | STCAPLL3 -> STCMST | Many-to-one | Confirmed | SAPTC# references the teacher master; STC867 chains the teacher master per row and assembles the name via SST508. |
| R-002 | Leave Application | Leave Type | STCAPLL3 -> STCLVT | Many-to-one | Confirmed | SAPLVT references the leave type code; STC867 chains STCLVT to validate the entered leave type and display SLVDSC. |
| R-003 | Menu User Preference | (viewing user context) | MENUPRF -> (STC731 call parameter) | One-to-one (logical) | Confirmed | MENUSR resolved from the system user ID and passed to STC731 for each 'I' selection; no physical link to STCAPLL3. |
| R-004 | Leave Application | System Control | STCAPLL3 -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1/SCRN3 display CTLCTR and CTLSCR from MENUCTL. Read at program start; no writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Keyed-view access pattern | STC867 uses STCAPLL3 (keyed view 3 of the leave application file) with SETLL on (leave type, To date) followed by relative reads; the base file is not opened directly in this program. |
| Key structure inferred | PF source for STCAPLL3 not staged; KAPL3 = (WAPLVT, WTODTE) and the stop-early read on From date are the only evidence of key composition. |
| Read-only module | No write, update, or delete operations exist in STC867; all relationships are consumed for display only. |
| Dates as plain numeric | Application dates are YYYYMMDD (8-digit) numerics; search dates are entered DMY and converted to YMD before use. Display conversion via DAT507. |
| Utility-heavy date defaults | The From/To defaults chain five utility calls (DAT508, DAT507, DAT512, DATE06, DAT507); DAT512's staged source is a placeholder. |
| Detail delegation | The module holds no detail screen; 'I' selections delegate to STC731 with the school user number and application number. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No staged PF definitions | STCAPLL3, STCMST, STCLVT have no staged source; field names/types are derived from RPG and DSPF usage only. Exact key definitions and additional fields are Unknown. | Migration planning needs the real file definitions |
| Detail program not staged | STC731 was not staged; the detail screens and their rules are undocumented in this set. | Functional gap in the documentation set |
| DAT512 placeholder | The staged DAT512 member is a placeholder; the To-date default cannot be precisely traced. | Default behaviour needs live-system verification |
| No FK constraints at database level | All referential integrity is application-enforced and, in this module, only consumed read-only. | Integration risk in full system context |
| Controller not staged | The CL controller (if any) is absent; menu path and access control are undocumented. | Security/migration planning gap |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Entity relationship diagram (business-term entity names) -- to be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD in Business View v2 |
| 2.1 | December 2026 | S435 copy+adapt: mermaid entity names converted to UPPER_SNAKE business terms; two split figures consolidated into a single fig4 block |

---

*End of STC867 ERD -- Business View v2.0*
*Physical field names and types derived from local reads of:*
*01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\STC867.RPG*
*01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\STC867FM.DSPF*
*PF definitions not staged -- marked (inferred) where derived from usage*
