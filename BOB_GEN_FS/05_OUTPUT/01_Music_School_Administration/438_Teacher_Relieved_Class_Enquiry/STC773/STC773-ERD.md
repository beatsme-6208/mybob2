# Teacher Relieved Class Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Relieved Class Enquiry (STC773CL / STC773)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF, MENUCTL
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

Six database files are accessed by the STC773 module. The central entity is the
**Teacher Relieved Class** record (STCRELL9); all other files play lookup, filter, or
display roles. The module is read-only: no file is written.

| Business Entity | Physical File | Library | Role in this module |
|---|---|---|---|
| Teacher Relieved Class (STCRELL9) | STCRELL9 | SCSRC | Central -- keyed read (SETLL/READ/READE) by teacher number + relieved date; source of every list row |
| Teacher Master (STCMST) | STCMST | SCSRC | Validation of the entered teacher number; name parts for the display name |
| Course Unit (SGMCCUL1) | SGMCCUL1 | SCSRC | Lookup/validate of the course unit short name filter; unit number and description display |
| Leave Application (STCAPL) | STCAPL | SCSRC | Lookup of the leave type per relief row (chain by appointment number) |
| User Preference (MENUPRF) | MENUPRF | SCSRC | Maps IBM i user profile to school user number used in the per-row access check |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header and footer text |

The day-code filter is validated against the shared Reference Table (TBLFLD, partition
SZDAYC) through the shared table utilities TBLF03/TBLF04 (BIBASSRC/MMSRC); TBLFLD is not
opened directly by STC773.

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Physical file names appear only in the metadata block, the Entity Overview table, and
> the Entity Definitions headings.

---

### Figure 4 -- Core Relationships: Relieved Class, Teacher, Course Unit, Leave Application

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_RELIEVED_CLASS {
        num ReliefTeacherNumber PK
        num RelievedDate PK
        num SchoolNumber
        num ClassNumber
        string CourseUnitShortName FK
        string TeachingDay
        string ClassStatus
        num AppointmentNumber FK
        num ApplicationSequence
        num RelieverTeacherNumber
        string ReliefClassDay
        num ClassStartTime
        num ClassEndTime
        num NumberOfStudents
        num LastAppointmentDate
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        string NameParts
    }
    COURSE_UNIT {
        string CourseUnitShortName PK
        num CourseUnitNumber
        string CourseUnitDescription
    }
    LEAVE_APPLICATION {
        num AppointmentNumber PK
        string LeaveType
    }
    TEACHER_RELIEVED_CLASS }o--|| TEACHER_MASTER : "relieved from classes of teacher"
    TEACHER_RELIEVED_CLASS }o--o| COURSE_UNIT : "class course unit"
    TEACHER_RELIEVED_CLASS }o--o| LEAVE_APPLICATION : "relief caused by leave application"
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
    USER_PREFERENCE }o--o| TEACHER_RELIEVED_CLASS : "access check per row via school number"
    SYSTEM_CONTROL ||--|| SCREEN_HEADER : "header and footer text"
```

> **Rendering note:** the second diagram references the logical SCREEN_HEADER element
> (the screen display itself, not a table) to keep the relationship description
> meaningful; no physical file is involved.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name (where known from RPG
and DDS usage), data type, key designation, and a note.

> **Caveat:** STCRELL9 and STCAPL physical file definitions were not staged. Field
> names, types, and keys below are inferred from STC773 RPG usage and the STC773FM
> subfile field definitions (subfile output fields share names with the file fields).

---

### 3.1 Teacher Relieved Class (STCRELL9)

**Purpose:** One record per class relief event: a teacher was relieved from a specific
class on a specific date. Read in this module with SETLL/READ/READE keyed on teacher
number and relieved date.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Relief Teacher Number | (inferred) | Numeric 5,0 | PK1 | Search anchor; SETLL/READ/READE key part 1 |
| Relieved Date | SCRDTE | Numeric 8,0 | PK2 (inferred) | YYYYMMDD; SETLL key part 2; range filter and LEAVE condition |
| School Number | SCCSTR | Numeric 3,0 | -- | Passed to SGM527 for the per-row access check |
| Class Number | SCCLS# | Numeric 8,0 | -- | Shown on the row |
| Course Unit Short Name | SCCRSC | Character 8 | -- | Compared with the course unit filter |
| Teaching Day | SCRDAY | Character 1 | -- | Compared with the day filter |
| Class Status | SCRSTS | Character 1 | -- | Rows with 'V' are skipped (meaning Unknown) |
| Appointment Number | SCAPP# | Numeric 8,0 | -- | Chain key into Leave Application; stored on the row as MAPP# |
| Application Sequence | SCASEQ | Numeric 3,0 | -- | Passed to STC732 with the appointment number |
| Reliever Teacher Number | SCMTC# | Numeric 5,0 | -- | Substitute teacher; shown on the row |
| Relief Class Day | SCCDAY | Character 1 | -- | Shown on the row |
| Class Start Time | SCRSTI | Numeric 4,0 | -- | HHMM; shown on the row |
| Class End Time | SCRETI | Numeric 4,0 | -- | HHMM; shown on the row |
| Number of Students | SCRST# | Numeric 3,0 | -- | Shown on the row |
| Last Appointment Date | SCLADT | Numeric 8,0 | -- | YYYYMMDD; converted to DDMMYYYY for display (VCLADT) |

**Key design facts:**
- The key is inferred as (relief teacher number + relieved date) from the SETLL key list
  (ZTCNUM + WFRDTE) and the READE behaviour; the DDS was not staged.
- No writes: the file is opened read-only with a keyed access.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers. Chained to validate the entered teacher number and to
read the name parts that the SST508 utility joins into the 40-character display name.
Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (5,0 field) | Numeric 5,0 | PK | Chained with ZTCNUM |
| First Name | STFNAM | Character 12 | -- | Consumed by SST508 |
| Last Name | STLNAM | Character 16 | -- | Consumed by SST508 |
| Other Name | STONAM | Character 16 | -- | Consumed by SST508 |

**Key design facts:**
- Only the key and the three name fields are relevant to this module.

---

### 3.3 Course Unit (SGMCCUL1)

**Purpose:** Course unit lookup view. Chained on the course unit short name (returned by
the SGM551 search popup or typed by the user) to resolve the unit number and description
and to validate the filter.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Short Name | (8A field) | Character 8 | PK | Chain key (ZGUSNM) |
| Course Unit Number | SGUNUM | Numeric 6,0 | -- | Resolved and stored in ZGUNUM |
| Course Unit Description | SGUDSC | Character 40 | -- | Displayed beside the short name |

---

### 3.4 Leave Application (STCAPL)

**Purpose:** Teacher leave applications. Chained on the appointment number carried by the
relief record to resolve the leave type shown on each list row. The DDS was not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Appointment Number | SCAPP# (file-side) | Numeric 8,0 | PK (inferred) | Chain key from the relief record |
| Leave Type | SAPLVT | Character 1 (inferred) | -- | Moved into the row's 2-character leave type field |

---

### 3.5 User Preference (MENUPRF)

**Purpose:** Maps the IBM i user profile to the school user number. Chained on the
current user profile at program start; the resolved number drives the per-row school
access check (SGM527).
Source: `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUPRF.pf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | IBM i user profile (SDS USERID) |
| School User Number | MENUSR | Numeric 5,0 | -- | Used as INUSR# in SGM527; 0 when the profile is not found |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Screen header/footer text (centred system name, screen title line).
Chained on key 1 at program start. Source library: BIBASSRC/CTLSRC. No writes.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 header row 1 |
| Screen Title | CTLSCR | Character 78 | SCRN3 footer row 22 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints visible in the staged sources, and this module
performs no writes at all.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Relieved Class | Teacher Master | STCRELL9 -> STCMST | Many-to-one, read-only | Confirmed | Each relief record belongs to one teacher (relief teacher number). STC773 chains Teacher Master on every search to validate the number and to read the name parts. |
| R-002 | Teacher Relieved Class | Course Unit | STCRELL9 -> SGMCCUL1 | Many-to-one, optional, read-only | Confirmed | Each relief record carries a course unit short name. STC773 chains the course unit view to validate the optional filter and to show the description. |
| R-003 | Teacher Relieved Class | Leave Application | STCRELL9 -> STCAPL | Many-to-one, optional, read-only | Confirmed | Each relief record carries an appointment number. STC773 chains Leave Application per row to resolve the leave type; when no application matches, the leave type is blank. |
| R-004 | User Preference | (per-row access check) | MENUPRF -> SGM527 (program) | One-to-one lookup | Confirmed | The school user number from User Preference is passed with each row's school number to the SGM527 access check. This is a program interface, not a table link. |
| R-005 | System Control | Screen Header | MENUCTL -> STC773FM | Many-to-one, read-only | Confirmed | Header/footer text for SCRN1 and SCRN3. No writes. |
| R-006 | Day Reference Table | Teaching Day filter | TBLFLD (partition SZDAYC) -> STCRELL9.SCRDAY | Validation via TBLF03/TBLF04 | Inferred | The day filter value is validated against the shared reference table partition SZDAYC; the table is accessed through TBLF03 (first value) and TBLF04 (value + description + valid flag), not opened by STC773. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC773 opens STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF, MENUCTL all read-only. The display file is the only write target. |
| Inferred key on STCRELL9 | The key (teacher number + relieved date) is inferred from the SETLL key list and READE usage; the physical file DDS was not staged. |
| Subfile fields share names with file fields | The SCRN2 subfile output fields (SCCSTR, SCCLS#, SCCRSC, SCRDAY, SCRST#, SCRSTI, SCRETI, SCMTC#, SCCDAY) carry the same names as STCRELL9 fields, so values read from the file appear on the row without explicit copying. This OPM field-sharing is the only way the un-copied fields can display; it cannot be fully verified because STCRELL9's DDS is not staged. |
| Forward-only positioning | The list is positioned on (teacher + Date From) and reads forward to Date To. There is no Roll-Down key, so backward paging is impossible. |
| Per-row access check | SGM527 (user number + school number -> flag) runs once per row during list load; unauthorised rows are flagged (IN62='1', indicator 62) but not removed. |
| Day code validation via shared table utilities | TBLF03 returns the first value of partition SZDAYC (used for the '?' entry); TBLF04 returns the description and a Y/N valid flag for an entered code. |
| User number resolved in RPG, not CLP | The controller computes &INNBR but passes 0; the RPG chains MENUPRF on the IBM i user profile to obtain the school user number. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCRELL9 DDS not staged | The relief file's exact field list, key, and status code meanings are inferred from RPG/DSPF usage. Status 'V' meaning Unknown. | Data model risk on migration; status filter is a hidden rule |
| STCAPL DDS not staged | Leave application structure inferred from usage (appointment number + leave type). | Data model risk on migration |
| STC732 not staged | The detail program behind the I selection is not available; its screens, rules, and any internal access check are unknown. | Functional gap in the call tree |
| No database-level referential integrity | All relationships are application-enforced; direct data loads could leave relief records pointing at unknown teachers, course units, or appointments. | Migration and integration risk |
| Inferred key must be confirmed | Before migration, confirm the STCRELL9 key against the live DDS (inferred as teacher number + relieved date). | Key assumption in the model |

---

## Diagram File Index

The following diagram files are referenced in Section 2. They will be saved in the
`diagrams\` folder alongside this document (rendered separately; no images are embedded
in this batch).

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Core relationships: Relieved Class, Teacher, Course Unit, Leave Application |
| `diagrams\fig4b_erd.jpg` | Figure 4b | Reference relationships: User Preference access check and screen header |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this batch; entity names are UPPER_SNAKE business terms per Business View v2 mandate |

---

*End of STC773 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of: STC773.RPG, STC773FM.DSPF, STCMST.pf, SGMCCUL1.lf, MENUPRF.pf (staged)*
*STCRELL9 and STCAPL field definitions inferred from usage -- DDS not staged*
*Document standard: Business View v2 | December 2026*
