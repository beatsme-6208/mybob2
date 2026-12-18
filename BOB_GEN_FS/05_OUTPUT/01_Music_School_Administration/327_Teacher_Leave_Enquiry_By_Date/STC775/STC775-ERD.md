# Teacher Leave Enquiry By Date
## Entity Relationship Diagram (Business View) -- Version 2

> **Module:** Teacher Leave Enquiry By Date (STC775; controller STC775CL staged)
> **Menu:** Music School Administration -- Teacher Leave Administration
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** STC775FM, MENUCTL, MENUPRF, STCRELLA, STCMST, STCAPL
> **Document Standard:** Business View v2 -- entity names show both business term and table name
> **Version:** 2.0 | December 2026

> **Note on physical file definitions:** No PF source definitions were staged for
> STCRELLA, STCMST, or STCAPL (MENUPRF is staged in _SUBPROGRAMS). Field lists and
> types below are derived from the staged RPG usage (field lengths/decimals from the
> record field references) and the staged display file labels.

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

Five database files (plus the display file) are accessed by the STC775 module. The
central entity is the **Relieved Class** record in STCRELLA. All access is read-only.

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| Relieved Class (STCRELLA) | STCRELLA | SCSRC | Central -- SETLL + relative READ for the list |
| Teacher Master (STCMST) | STCMST | SCSRC | Name parts for the searched teacher and each row's reliever |
| Leave Application (STCAPL) | STCAPL | SCSRC | Per-row join for leave type, application number, applied start date |
| Menu User Preference (MENUPRF) | MENUPRF | SCSRC | School user number per system user |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. Each entity
> is named in the format `BusinessName_TABLE` so that both the business meaning and
> the physical file name are visible in the rendered diagram.

### Figure 1 -- Core Structure: Relieved Class, Teacher, Leave Application

```mermaid
erDiagram
    RelievedClass_STCRELLA {
        char TeacherNumber FK
        num AppliedDate
        num ClassLastAppliedDate
        char ClassStatus
        num SchoolNumber
        num ClassNumber
        char CourseUnit
        num ApplicationNumber FK
        char AppliedDay
        num StartTime
        num EndTime
        num RelievedDate
        num ClassSequence
        num RelieverTeacherNumber FK
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
        char FirstName
        char LastName
        char OtherNames
    }
    LeaveApplication_STCAPL {
        num ApplicationNumber PK
        char LeaveType
        num AppliedStartDate
    }
    TeacherMaster_STCMST ||--o{ RelievedClass_STCRELLA : "relieved by"
    LeaveApplication_STCAPL ||--o{ RelievedClass_STCRELLA : "relief applied under"
```

### Figure 2 -- User Preference Context

```mermaid
erDiagram
    MenuUserPreference_MENUPRF {
        char SystemUserID PK
        num SchoolUserNumber
    }
    RelievedClass_STCRELLA {
        num SchoolNumber
    }
    MenuUserPreference_MENUPRF ||--o{ RelievedClass_STCRELLA : "viewed with row access check"
```

> **Rendering note:** The diagram is split into two blocks to stay within the size
> limit for separately renderable Mermaid blocks. The user-preference relationship is
> logical only: the preference record supplies the school user number used for the
> per-row SGM527 access check and passed to the detail program; no physical link
> exists.

---

## 3. Entity Definitions

Each table shows the business field name, the physical file field name, data type, key
designation, and a note. Types are derived from the staged RPG usage; PF definitions
were not staged where noted.

### 3.1 Relieved Class (STCRELLA)

**Purpose:** One record per class relief applied for a teacher on leave. The central
data store for this module; SETLL on (teacher number, From date); read-only here.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key field, not referenced as a record field) | Numeric 5,0 (inferred) | Key part 1 (inferred) | Search scope; SETLL first key element |
| Applied Date | (key field, not referenced as a record field) | Numeric 8,0 (inferred) | Key part 2 (inferred) | SETLL second key element is WFRDTE (From) |
| Class Last Applied Date | SCLADT | Numeric 8,0 | -- | Read stop boundary (compared with To) |
| Class Status | SCRSTS | Character 1 | -- | Records with 'V' are skipped |
| School Number | SCCSTR | Numeric 3,0 | -- | SGM527 row access check |
| Class Number | SCCLS# | Numeric 8,0 | -- | Filter; shown on list |
| Course Unit | SCRSRC / YCCRSC | Character 8 | -- | Shown on list |
| Application Number | SCAPP# | Numeric 8,0 | FK | Chain key to STCAPL |
| Applied Day | SCCDAY | Character 1 | -- | Filter; shown on list |
| Start Time | SCCSTI | Numeric 4,0 | -- | HHMM; shown on list |
| End Time | SCCETI | Numeric 4,0 | -- | HHMM; shown on list |
| Relieved Date | SCRDTE | Numeric 8,0 | -- | YYYYMMDD; displayed DMY |
| Class Sequence | SCASEQ | Numeric 3,0 | -- | Passed to STC732 |
| Reliever Teacher Number | SCRTC# | Numeric 5,0 | FK | Chain key to STCMST |

**Key design facts:**
- SETLL is performed with key list KREL1 = (ZTCNUM teacher number, WFRDTE From date)
- The exact key definition of STCRELLA is Unable to determine from source code (PF
  source not staged); the fields above are those referenced in the staged RPG
- The read stops when SCLADT > To date, which relies on date order within the teacher
  in the key
- The teacher number itself is not read as a record field (it is only a key element)

### 3.2 Teacher Master (STCMST)

**Purpose:** Teacher reference data. Chained for the searched teacher (header name)
and per row for the reliever; name assembled by SST508. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK | Chained on ZTCNUM and SCRTC# |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |

### 3.3 Leave Application (STCAPL)

**Purpose:** Leave application register. Chained per row on the application number to
provide the leave type, application number, and applied start date. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SCAPP# (chain key) | Numeric 8,0 | PK | Chained per row; miss leaves row fields blank |
| Leave Type | SAPLVT | Character 2 | -- | Filter + display |
| Applied Start Date | SAPSDT | Numeric 8,0 | -- | Loaded to the row (YAPSDT, not displayed) |

### 3.4 Menu User Preference (MENUPRF)

**Purpose:** Stores the school user number per system user. Chained at start-up on the
system user ID (SDS USERID); the resulting school user number is used for row access
checks (SGM527) and passed to the detail program.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (key) | Character (SDS USERID) | PK | Chain key |
| School User Number | MENUSR | Numeric 5,0 | -- | Zero when no record (chain miss *IN97) |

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
| R-001 | Relieved Class | Teacher Master | STCRELLA -> STCMST | Many-to-one | Confirmed | SCRTC# (reliever) references the teacher master; STC775 chains the teacher master per row and assembles the name via SST508. The searched teacher number is an input key, not a stored link. |
| R-002 | Relieved Class | Leave Application | STCRELLA -> STCAPL | Many-to-one | Confirmed | SCAPP# references the leave application; STC775 chains STCAPL per row for the leave type filter and row fields; a chain miss leaves those row fields blank. |
| R-003 | Menu User Preference | (viewing user context) | MENUPRF -> (SGM527 / STC732 call parameter) | One-to-one (logical) | Confirmed | MENUSR resolved from the system user ID; used for the per-row SGM527 access check and passed to STC732. No physical link to STCRELLA. |
| R-004 | Relieved Class | System Control | STCRELLA -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1/SCRN3 display CTLCTR and CTLSCR from MENUCTL. Read at program start; no writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Keyed access pattern | STC775 uses STCRELLA with SETLL on (teacher number, From date) followed by relative reads; the per-row chain to STCAPL uses the SCAPP# field directly (not a key list). |
| Key structure inferred | PF source for STCRELLA not staged; KREL1 and the stop-early read on SCLADT are the only evidence of key composition. |
| Read-only module | No write, update, or delete operations exist in STC775; all relationships are consumed for display only. |
| Dates as plain numeric | Relief/applied dates are YYYYMMDD (8-digit) numerics; search dates are entered DMY and converted to YMD before use. Display conversion via DAT507. |
| Utility-heavy date defaults | The From/To defaults chain five utility calls (DATE10, DAT507, DAT512, DATE06, DAT507); DAT512's staged source is a placeholder. |
| Per-row access check | Every row triggers a call to SGM527 with (school user number, row school number); unauthorised rows are displayed locked with a protected selection column. |
| Detail delegation | The module holds no detail screen; 'I' selections delegate to STC732 with the school user number, application number, and class sequence. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No staged PF definitions | STCRELLA, STCMST, STCAPL have no staged source; field names/types are derived from RPG and DSPF usage only. Exact key definitions and additional fields are Unknown. | Migration planning needs the real file definitions |
| Detail program not staged | STC732 was not staged; the detail screens and their rules are undocumented in this set. | Functional gap in the documentation set |
| DAT512 placeholder | The staged DAT512 member is a placeholder; the To-date default cannot be precisely traced (derivation is next month minus one day). | Default behaviour needs live-system verification |
| No FK constraints at database level | All referential integrity is application-enforced and, in this module, only consumed read-only. | Integration risk in full system context |

---

*End of STC775 ERD -- Business View v2.0*
*Physical field names and types derived from local reads of:*
*01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775.RPG*
*01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775FM.DSPF*
*PF definitions not staged -- marked (inferred) where derived from usage*

