# Comm. Teacher Deployment Hours Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Comm. Teacher Deployment Hours Maintenance (STC883CL / STC883)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCTDH, STCTDHL4, STCTDHL5, STCMST, STCCNT, STCLAP, SGMBSE, TBLSTR, SGMOPN, SGMOPD, SCHUSR, MENUCTL, MENUPRF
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Deployment Hours Record | STCTDH | Type + Teacher + Year-Month + Day + Facility + School + Start Time | Central -- listed, created, voided by STC883 |
| Deployment Hours Monthly View | STCTDHL5 | Logical path over STCTDH | Read -- monthly listing source |
| Deployment Hours Clash View | STCTDHL4 | Logical path over STCTDH | Read -- clash-check source |
| Teacher Master | STCMST | Teacher Number | Read -- validation, name parts, join/quit dates, default school |
| Teacher Contract Periods | STCCNT | Teacher Number + period dates | Read -- fixed-pay exclusion test |
| Teacher Availability | STCLAP | Teacher Number + effective span | Read -- creation precondition and LA hour display |
| Base Master | SGMBSE | Base key | Read -- base name on list rows |
| School Directory | TBLSTR | School Number | Read -- school existence and names |
| School Opening Hours Master | SGMOPN | School + period | Read -- opening period overlap test |
| School Opening Hours Detail | SGMOPD | Opening hour code + day + time slot | Read -- hour type derivation |
| School User | SCHUSR | User Number | Read -- audit name resolution |
| User Profile Mapping | MENUPRF | IBM i user profile | Read -- maps profile to school user number |
| System Control | MENUCTL | Position 1 | Read -- screen header text |

---

## 2. ERD Diagrams

### Figure 1 -- Core Deployment Structure

> **Figure 1 -- Core Deployment Structure**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD {
        char HourType
        num TeacherNumber FK
        num TeachingYearMonth
        char TeachingDay
        num FacilityNumber
        num SchoolNumber FK
        num StartTime
        num EndTime
        num TotalHours
        char PeakType
    }
    TEACHER_MASTER {
        num TeacherNumber PK
        char FirstName
        char LastName
        char OtherName
        num JoinedDate
        num QuitDate
        num DefaultSchool
    }
    TEACHER_CONTRACT_PERIOD {
        num TeacherNumber FK
        num StartDate
        num EndDate
    }
    TEACHER_AVAILABILITY {
        num TeacherNumber FK
        num EffectiveStartMonth
        num EffectiveEndMonth
        num PeakHours
        num NonPeakHours
    }
    SCHOOL_DIRECTORY {
        num SchoolNumber PK
        char SchoolShortName
        char SchoolLongName
    }
    SCHOOL_OPENING_HOURS_MASTER {
        num SchoolNumber PK
        num PeriodStartDate
        num PeriodEndDate
        char OpeningHourCode
    }
    SCHOOL_OPENING_HOURS_DETAIL {
        char OpeningHourCode PK
        char DayCode PK
        num SlotStartTime PK
        num SlotEndTime
        char HourType
    }
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "assigned to"
    TEACHER_CONTRACT_PERIOD }o--|| TEACHER_MASTER : "covers"
    TEACHER_AVAILABILITY }o--|| TEACHER_MASTER : "envelope for"
    TEACHER_DEPLOYMENT_RECORD }o--|| SCHOOL_DIRECTORY : "at school"
    SCHOOL_OPENING_HOURS_MASTER ||--o{ SCHOOL_OPENING_HOURS_DETAIL : "contains slots"
```

### Figure 2 -- Reference and Audit Relationships

> **Figure 2 -- Reference and Audit Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD {
        num CreatedByUserNo FK
        num UpdatedByUserNo FK
        num FacilityNumber
    }
    BASE_MASTER {
        num BaseKey PK
        char BaseName
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
    }
    USER_PROFILE_MAPPING {
        char IbmProfile PK
        num SchoolUserNumber FK
    }
    SYSTEM_CONTROL {
        char SystemNameCentred
        char ScreenTitle
    }
    TEACHER_DEPLOYMENT_RECORD }o--o| BASE_MASTER : "base name lookup"
    TEACHER_DEPLOYMENT_RECORD }o--o| SCHOOL_USER : "created by and updated by"
    USER_PROFILE_MAPPING }o--|| SCHOOL_USER : "maps profile to"
    TEACHER_DEPLOYMENT_RECORD }o--o| SYSTEM_CONTROL : "screen header"
```

---

## 3. Entity Definitions

### 3.1 Teacher Deployment Hours Record (STCTDH)

**Purpose:** The central data store. One record per community-teacher teaching time band per
month/day/school. Update file opened with auto-lock; accessed through the LFs STCTDHL4 and
STCTDHL5 and directly by full key.

| Business Field | Type | Business meaning |
|---|---|---|
| Hour Type | Char 1 | Deployment type; this module always uses '1' |
| Teacher Number | Numeric 5,0 | Teacher being deployed (FK to Teacher Master) |
| Teaching Year-Month | Numeric 6,0 | Month the deployment applies to (YYMM as YYYYMM low bytes) |
| Teaching Day | Char 1 | Day-of-week code (reference partition SZDAYC) |
| Facility Number | Numeric 3,0 | Facility within the school |
| YMS School Number | Numeric 3,0 | School of deployment (FK to School Directory) |
| Start Time / End Time | Numeric 4,0 | Time band in HHMM |
| Total Hours | Numeric 4,2 | Computed duration of the band |
| Peak Type | Char 1 | Peak / Non-Peak / Sat / Sun hour type derived from opening hours |
| Created Date/Time/By, Updated Date/Time/By | Mixed | Audit trail set automatically |

### 3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers; validated on every search and create. Provides name parts
(first/last/other), joined date, quit date, and default school used for authority checks.

### 3.3 Teacher Contract Periods (STCCNT)

**Purpose:** Fixed-pay contract engagement periods per teacher. A period whose span covers
the searched/created month marks the teacher as fixed-pay: the record is excluded from the
listing and no new deployment record may be created. Zero end date means open-ended.

### 3.4 Teacher Availability (STCLAP)

**Purpose:** Per-teacher availability envelope with effective start/end months and peak /
non-peak hour figures. A record covering the month is required before creation; its hours
are shown on the detail screen. Scanned backward from the teacher's key position, then
forward if not found.

### 3.5 School Opening Hours Master/Detail (SGMOPN / SGMOPD)

**Purpose:** School opening periods (master) and their hour slots with day and type
(detail). Used to derive the Peak Type of a new band and to reject times outside opening
hours. Overlap test uses the current year's first-day/last-day window.

### 3.6 School Directory (TBLSTR)

**Purpose:** School existence check and short/long name display.

### 3.7 Base Master (SGMBSE)

**Purpose:** Base name lookup for list rows. The chain key used in the program (a field not
assigned within the reviewed logic) could not be fully traced -- see Known Gaps.

### 3.8 School User (SCHUSR), User Profile Mapping (MENUPRF), System Control (MENUCTL)

**Purpose:** SCHUSR resolves audit user numbers to display names. MENUPRF maps the IBM i
user profile to the school user number used for authority checks and audit fields; if the
profile is unmapped the number is zero and authority checks fail. MENUCTL supplies the
centred system name and screen title shown in screen headers.

---

## 4. Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys are visible
from the staged sources.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Teacher Deployment Hours Record | Teacher Master | Many-to-one | Teacher Number must exist; name parts assembled at display time |
| R-002 | Teacher Contract Periods | Teacher Master | Many-to-one | Contract covering the month excludes the teacher from community handling |
| R-003 | Teacher Availability | Teacher Master | Many-to-one | Availability record covering the month is a creation precondition |
| R-004 | Teacher Deployment Hours Record | School Directory | Many-to-one | School must exist and user must be authorised for it |
| R-005 | School Opening Hours Master | School Opening Hours Detail | One-to-many | Slots belong to the school's opening periods; used for hour-type derivation |
| R-006 | Teacher Deployment Hours Record | School User | Many-to-one, optional | Created By / Updated By resolve to display names |
| R-007 | User Profile Mapping | School User | Many-to-one | IBM i profile maps to school user number at startup |
| R-008 | Teacher Deployment Hours Record | Base Master | Many-to-one, optional | Base name shown on list rows; chain key origin not fully traceable |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Composite key | The deployment record is keyed on seven parts (type, teacher, month, day, facility, school, start time); two LFs (STCTDHL4, STCTDHL5) provide month-ordered and clash-oriented views. |
| Auto-lock update file | STCTDH is opened as an update file with auto-lock ('A' in the file description). |
| Community test is contract-based | "Community teacher" is defined negatively: a teacher WITHOUT a contract covering the month. |
| Peak type is derived, never keyed | The user never enters the hour type; it is computed from the school's opening hours detail slots. |
| Audit user from profile mapping | The school user number comes from MENUPRF, not from the authentication call, so an unmapped profile silently loses authority. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Physical files not staged | STCTDH, STCTDHL4, STCTDHL5, STCMST, STCCNT, STCLAP, SGMBSE, TBLSTR field definitions were not present in local staging; field meanings are derived from usage in the program logic. | Migration must confirm exact field types/lengths against live DDS |
| Base name chain key untraceable | The SGMBSE chain uses a field whose assignment was not visible in the reviewed logic. | Unable to determine from source code. |
| Peak-type month window | Overlap test uses the current year window (first day to last day) regardless of the searched month. | Data derived for other months may be inaccurate |
| No FK constraints visible | All relationships are application-enforced. | Migration and integration risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 1, Figure 2 | ERD -- core deployment structure and reference/audit relationships |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD, Business View v2 (business-term entity names) |

---

*End of STC883 ERD -- Business View v2.0*
*Field meanings derived from local read of 01_SOURCE_FILE\STC883_Comm_Teacher_Deployment_Hours_Maintenance\STC883.RPG and STC883FM.DSPF*