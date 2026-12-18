# Add Exceptional Class To Leave Application
## Entity Relationship Diagram (Business View)

> **Module:** Add Exceptional Class To Leave Application (STC743CL / STC743)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, STCREL (via STCRELL5), STCETL, STCMST, SCHUSR, STCLVT, SGMCLS, SGMCLJ, INVCAL, OPTIONS, MENUCTL (BLFLD commented out)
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

STC743 is a read-only validation stage: it reads the leave application and
its surrounding reference data, displays the entitlement position, and
prevents duplicate/invalid class adds. The actual add is performed by STC744
(not staged), so the write side of the application detail entity is not
evidenced here.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Leave Application | STCAPL | Application Number | Header load (teacher, type, dates, status, remarks, stamps); status gates (read) |
| Leave Application Detail | STCREL via STCRELL5 | Application Number + Class Number | Duplicate-add prevention (read) |
| Leave Entitlement | STCETL | Teacher + Leave Type (+ period) | Entitlement panel figures; balance gate (read) |
| Teacher | STCMST | Teacher Number | Name parts for SST508 assembly (read) |
| School User | SCHUSR | User Number | Creator name resolution (read) |
| Leave Type | STCLVT | Leave Type (2A) | Leave description (read) |
| Class | SGMCLS | Class Number | Class existence (read) |
| Class Schedule | SGMCLJ | Class Number | Teaching teacher, weekday, schedule window (read) |
| School Calendar | INVCAL | Century + Date | Weekday of each leave-period day (read) |
| System Option | OPTIONS | Item 8303 | "DayBckWrd" backdate limit (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| BLFLD | (commented out) | -- | Legacy table file, removed by 07098 |

---

## 2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

### Figure 4 -- Application Review Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
        string Remarks
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number ClassNumber PK
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM
        number PeriodToYM
        number Balance
        number Adjustment
        number Pending
        number UsedUp
    }
    TEACHER {
        number TeacherNumber PK
        string NameParts
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER ||--o{ LEAVE_APPLICATION : "created by"
```

### Figure 4b -- Class Validation Relationships

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_schedule.jpg`

```mermaid
erDiagram
    CLASS {
        number ClassNumber PK
    }
    CLASS_SCHEDULE {
        number ClassNumber FK
        number TeacherNumber FK
        string TeachingDayOfWeek
        number ScheduleStart
        number ScheduleEnd
    }
    SCHOOL_CALENDAR {
        number CalendarDate PK
        string DayOfWeek
    }
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    SCHOOL_CALENDAR ||--o{ CLASS_SCHEDULE : "weekday source"
```

CHKCLS intersects the class schedule with the leave period: a schedule row
counts when its window overlaps the leave and a leave-period day falls on its
teaching weekday (weekday from the school calendar).

---

## 3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

### 3.1 Leave Application (STCAPL)

Chained by Application Number. Fields used: SAPTC# (teacher), SAPLVT (leave
type), SAPLDH (day/hour flag), SAPSDT/SAPEDT (period), SAPSTS (status: 'V'
voided rejected, 'C' completed rejected on the first pass), SAPRMK (remarks),
SAPCDT/SAPCTI/SAPCSM (creation date/time/user). Definition not staged -- full
layout "Unable to determine from source code".

### 3.2 Leave Application Detail (STCREL, via STCRELL5)

Chained by KEYCLS = Application Number + Class Number. Existence test only
(duplicate prevention); no fields read. Definition not staged.

### 3.3 Leave Entitlement (STCETL)

SETLL/READE on CHKLVL = Teacher Number + Leave Type; period coverage tested on
STESYM <= derived year-month <= STEEYM. Fields used: STECFD (course-fee
deduction), STEADJ (adjustment), STEENT (entitled), STEUTL (utilised), STEPST
(pending), STEBAL (balance), STESYM/STEEYM (period). Definition not staged.

### 3.4 Teacher (STCMST)

Chained by Teacher Number; fields STFNAM/STLNAM/STONAM feed the SST508 name
assembly. A definition is staged under the SST930 folder.

### 3.5 School User (SCHUSR)

Chained by the application's creation user number (SAPCSM); field SCHNAM
displayed as creator name. Definition staged: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

### 3.6 Leave Type (STCLVT)

Chained by leave type; field SLVDSC (description), shown since the 07098
amendment replaced the BLFLD/TBLF03-TBLF04 'TCLEVE' lookup. Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### 3.7 Class (SGMCLS) and Class Schedule (SGMCLJ)

SGMCLS chained by class number (existence). SGMCLJ read by SETLL/READE on
class number; fields used: SCJTCH (scheduled teacher), SCJDAY (teaching day of
week), SCJSDT/SCJEDT (schedule window). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf`, `SGMCLJ.pf` (+ logicals).

### 3.8 School Calendar (INVCAL)

Chained by century (1) + date via RTRDAY; field DATDAY (weekday). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\INVCAL.pf`.

### 3.9 System Option (OPTIONS) and System Control (MENUCTL)

OPTIONS item 8303 -> CTLQNV = WBDAY ("DayBckWrd", days-back limit for the
backdate check). MENUCTL key read for the screen header. Definitions staged:
`_SUBPROGRAMS\OPTIONS.pf`, `_SUBPROGRAMS\MENUCTL.pf`.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | Duplicate-add prevention chains the detail logical on app# + class#; writes happen in STC744 (not staged). |
| R-002 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | The application's teacher drives the name display and the class-teaching check. |
| R-003 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | CHKLVL chain on teacher + type; period must cover the derived year-month. |
| R-004 | Leave Type | Leave Application / Entitlement | STCLVT -> STCAPL, STCETL | Reference | Confirmed | Description display; type key part. |
| R-005 | School User | Leave Application | SCHUSR -> STCAPL | Reference | Confirmed | Creator name from SAPCSM. |
| R-006 | Class | Class Schedule | SGMCLS -> SGMCLJ | One-to-many | Confirmed | Teacher-match and affected-day checks read the schedule rows. |
| R-007 | School Calendar | Class Schedule check | INVCAL -> SGMCLJ | Reference | Confirmed | Weekday of each leave-period day vs the schedule's teaching day. |
| R-008 | System Option | (backdate check) | OPTIONS -> validation | Support | Confirmed | DayBckWrd defines the earliest allowed application end date. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only stage | All files are input-open; the only write activity in the family happens in STC744 (not staged). |
| No working files | The controller creates no session members; state travels in *PARMS buffers. |
| Duplicate validation | The application header is loaded and validated twice per refresh (display pass + backdate pass); the 'C' status check exists only in the first. |
| Entitlement year-month derivation | July-June entitlement year derived from the application end date (current year-month if end year = current; else end year-month if month >= 07; else end year + '07'). |
| Balance gate exemption | 'LV' (no-pay) applications skip the entitlement existence and 0.5-hour balance checks. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Write side not staged | STC744 (the add) and the commented *TC745 ("update total hours in STCAPL") are not in the staged source. | Detail-row writes and entitlement/pending updates cannot be documented. |
| Core file definitions missing from staging | STCAPL, STCREL/STCRELL5, STCETL definitions are absent. | Full field-level migration requires retrieving them; layouts above are inferred from program usage only. |
| Popups not staged | STC720 (application search) and STC742 (detail view) are not staged. | Their screens/behaviour are Unable to determine from source code. |
| Status value set inferred | 'V' (voided) and 'C' (completed) are observed in code, not in a table definition. | A complete lifecycle cannot be proven from staged source. |
| Asymmetric 'C' check | Present on the first validation pass only. | Review during re-implementation. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 (Section 2) | Application review relationships (to be rendered separately) |
| `diagrams\fig4b_erd_schedule.jpg` | Figure 4b (Section 2) | Class validation relationships (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD (Business View v2; business-term entity names per batch mandate) |

---

*End of STC743 ERD -- Business View v2.0*
*Field usage confirmed from local reads of STC743.RPG (all 573 lines), STC743CL.CLP, STC743FM.DSPF*
*STC744 (add stage) not staged -- write-side entities Unable to determine from source code*