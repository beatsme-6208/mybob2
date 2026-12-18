# Teacher Class Relief Entry By Class
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class Relief Entry By Class (STC774CL / STC774)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, STCREL (via STCRELL5), STCMST, STCLVT, MENUPRF, MENUCTL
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

The central entity is the **Leave Application Detail** (STCREL, read via the
application/class-keyed logical STCRELL5). The application header (STCAPL) provides the
teacher on leave and leave type; three masters support validation and display. All
access is read-only in this module -- the update is delegated to STC724.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Leave Application | STCAPL | SCSRC | Application Number | Validate existence / not VOIDED; header teacher + leave type |
| Leave Application Detail | STCREL (via STCRELL5) | SCSRC | Application Number + Class (chain); positioned read by application | Subfile rows with relief status 'A'; selection handed to STC724 |
| Teacher Master | STCMST | SCSRC | Teacher Number | Relief teacher validation (exists, active) and name |
| Leave Type | STCLVT | SCSRC | Leave Type code | Leave type description for the header |
| User Profile | MENUPRF | SCSRC | User name | Internal user number for access checks |
| System Control | MENUCTL | CTLSRC | (chained at start-up) | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Relief Selection by Class

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        string Status
    }
    LEAVE_APPLICATION_DETAIL {
        numeric ApplicationNumber PKFK
        numeric Sequence PK
        numeric ClassNumber
        numeric CourseUnitNumber
        numeric SchoolBranchNumber
        numeric LessonDate
        string DayOfWeek
        numeric StartTime
        numeric EndTime
        numeric ClassHours
        numeric StudentCount
        numeric CreationDate
        string ReliefStatus
        string DeductPayFlag
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string NameParts
        numeric QuitDate
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string Description
    }
    USER_PROFILE {
        string UserName PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "teacher on leave"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION_DETAIL : "assigned as relief by"
    USER_PROFILE ||--o{ LEAVE_APPLICATION_DETAIL : "access filtered by school"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from this
module's staged sources. Detail-file field meanings are inferred from field usage in
STC774 and cross-checked against the sibling module STC772's staged source.

---

### 3.1 Leave Application (STCAPL)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | Key; chained for validation |
| Teacher Number | SAPTC# | Numeric 5,0 | Teacher on leave (header) |
| Leave Type | SAPLVT | Character 2 | Chained to the Leave Type master |
| Status | SAPSTS | Character 1 | 'V' = VOIDED blocks the module |

Complete layout: Unable to determine from source code (definition not staged).

---

### 3.2 Leave Application Detail (STCREL, via STCRELL5)

One record per affected class day of an application. Keyed read in this module:
chain on application number + class number; positioned reads within one application.

| Field | Physical Field | Type (inferred) | Business meaning |
|---|---|---|---|
| Application Number | SCAPP# | Numeric 8,0 | Key part 1 (MAPP#) |
| Sequence | SCASEQ | Numeric 3,0 | Key part 2; passed to STC724 |
| Class Number | SCCLS# | Numeric 8,0 | Key part (with application) for the class filter |
| Course Unit Number | SCCC S# | Numeric 6,0 | Course of the class |
| Course Name | SCCRSC | Character 8 | Displayed on the row |
| School / Branch Number | SCCSTR | Numeric 3,0 | School authority check + display |
| Lesson Date | SCLADT | Numeric 8,0 | Affected date (converted YMD -> DMY) |
| Day of Week | SCCDAY | Character 1 | Displayed |
| Start / End Time | SCCSTI / SCCETI | Numeric 4,0 | Class lesson times (displayed with ':' edit) |
| Class Hours | SCCHR# | Numeric 4,2 | Displayed |
| Student Count | SCSTDN | Numeric 2,0 | Displayed |
| Creation Date | SCPCDT | Numeric 8,0 | Converted for display ("Created" column) |
| Relief Status | SCRSTS | Character 1 | 'A' = waiting for relief update; only 'A' rows shown |
| Deduct Pay Flag | SCDEPY | Character 1 | Drives the pay-deduction flag sent to STC724 |
| Relief Pay Flag | SCRPAY | Character 1 | Carried on the row (hidden field) |

Complete layout: Unable to determine from source code (STCREL / STCRELL5 definitions
not staged).

---

### 3.3 Teacher Master (STCMST)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Key; relief teacher validation |
| Name parts | STFNAM / STLNAM / STONAM | Character | Fed to SST508 for the formatted name |
| Quit Date | STQDAT | Numeric 8,0 | Must be zero or in the future for an active teacher |

Complete layout: Unable to determine from source code (definition not staged).

---

### 3.4 Leave Type (STCLVT)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Leave Type code | (key) | Character 2 | Chained from the application's leave type |
| Description | SLVDSC | Character 35 | Shown beside the code |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf.

---

### 3.5 User Profile (MENUPRF)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| User name | (key, from job user) | Character 10 | Chained by the signed-on user |
| User Number | MENUSR | Numeric 5,0 | Internal user number used for access checks |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

---

### 3.6 System Control (MENUCTL)

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

Complete layout: Unable to determine from source code.

---

## 4. Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Leave Application -> Detail | STCAPL -> STCREL | One-to-many | Detail keyed by application number + sequence/class |
| R-002 | Teacher -> Leave Application | STCMST -> STCAPL | One-to-many | Application carries the teacher on leave |
| R-003 | Leave Type -> Leave Application | STCLVT -> STCAPL | Many-to-one | Application's leave type chained to description |
| R-004 | Teacher (relief) -> Detail | STCMST -> STCREL (via STC724) | One-to-many (future state) | Relief teacher number passed to STC724 per selected row |
| R-005 | User Profile -> Detail visibility | MENUPRF -> STCREL | Filter | SGM527 check per row school number |

---

## 5. Key Design Notes

- The detail logical file (STCRELL5) supports both a two-field chain (application +
  class) and positioned reads within one application -- consistent with an
  application-number-leading key that includes the class number.
- Only detail rows with relief status 'A' are visible and selectable; the row's status
  text is rendered as "ToBeR".
- The module is read-only; every write is delegated to STC724 (not staged).
- School-level authority is enforced per row at load time (SGM527), not by file
  authority.

---

## 6. Known Gaps and Migration Notes

- STCREL / STCRELL5, STCAPL, STCMST definitions are not staged; layouts inferred from
  usage and sibling STC772 sources.
- STC720 (search) and STC724 (update) are not staged.
- MENUPRF and STCLVT are staged in _SUBPROGRAMS and can be migrated as-is.

---

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately (mermaid source in BR Wiki section 5) |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately (mermaid source in FS section 20) |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately (mermaid source in FS section 19) |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source above and in FS section 12) |

---

## Version History

| Version | Date | Author | Change |
|---|---|---|---|
| 2.0 | December 2026 | Reverse-engineering batch S401-S450 | Initial Business View v2 ERD from staged sources (STC774.RPG, STC774CL.CLP, STC774FM.DSPF) |