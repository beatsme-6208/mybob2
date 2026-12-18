# Teacher Deployment Hrs Mtd (EDU)
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Deployment Hrs Mtd (EDU) (STC838CL / STC838)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCTDH, STCMST, STCLAP, TBLSTR, SFCSTR, SCHUSR, MENUPRF, MENUCTL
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
| Teacher Deployment Hours Record | STCTDH | Type + Teacher + Month + Day + Franchise + School + Start Time | Central -- found, viewed, created, amended, deleted by STC838 |
| Teacher Master | STCMST | Teacher Number | Read -- validation, name, joined/quit dates |
| Teacher Letter of Appointment | STCLAP | Teacher Number + effective span | Read -- LA peak/non-peak/total hours display |
| School Master | TBLSTR | School Number | Read -- YMS school existence and name |
| Licensee/Satellite Site | SFCSTR | Franchise + Location | Read -- licensee site existence and description |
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
        num FranchiseNumber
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
    }
    TEACHER_APPOINTMENT {
        num TeacherNumber FK
        num EffectiveStartMonth
        num EffectiveEndMonth
        num PeakHours
        num NonPeakHours
    }
    SCHOOL_MASTER {
        num SchoolNumber PK
        char SchoolName
        char SchoolShortName
    }
    LICENSEE_SATELLITE_SITE {
        num FranchiseNumber PK
        num LocationNumber PK
        char LocationDescription
    }
    TEACHER_DEPLOYMENT_RECORD }o--|| TEACHER_MASTER : "assigned to"
    TEACHER_APPOINTMENT }o--|| TEACHER_MASTER : "envelope for"
    TEACHER_DEPLOYMENT_RECORD }o--o| SCHOOL_MASTER : "at YMS school"
    TEACHER_DEPLOYMENT_RECORD }o--o| LICENSEE_SATELLITE_SITE : "at licensee site"
```

### Figure 2 -- Reference and Audit Relationships

> **Figure 2 -- Reference and Audit Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_DEPLOYMENT_RECORD {
        num CreatedByUserNo FK
        num UpdatedByUserNo FK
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
    TEACHER_DEPLOYMENT_RECORD }o--o| SCHOOL_USER : "created by and updated by"
    USER_PROFILE_MAPPING }o--|| SCHOOL_USER : "maps profile to"
    TEACHER_DEPLOYMENT_RECORD }o--o| SYSTEM_CONTROL : "screen header"
```

---

## 3. Entity Definitions

### 3.1 Teacher Deployment Hours Record (STCTDH)

**Purpose:** The central data store, shared with the commission-teacher module STC883.
This module maintains record type "1" for fixed-pay teachers. Opened as an update file with
auto-lock. Full key: type + teacher + month + day + franchise + school + start time.

| Business Field | Type | Business meaning |
|---|---|---|
| Hour Type | Char 1 | Record type; this module always uses '1' |
| Teacher Number | Numeric 5,0 | Fixed-pay teacher deployed (FK to Teacher Master) |
| Teaching Year-Month | Numeric 6,0 | Month of deployment |
| Teaching Day | Char 1 | Day-of-week code (reference partition SZDAYC) |
| Franchise Number | Numeric 3,0 | Licensee franchise; zero for YMS school records |
| School/Location Number | Numeric 3,0 | YMS school number, or licensee location number |
| Start Time / End Time | Numeric 4,0 | Time band HHMM |
| Total Hours | Numeric 5,2 | Deployment hours (auto-fill = end hour minus start hour) |
| Peak Type | Char 1 | P / N / S code (reference partition SOPTYP); keyed by the user, not derived |
| Created / Updated Date, Time, By | Mixed | Audit trail stamped at write |

### 3.2 Teacher Master (STCMST)

**Purpose:** Teacher register. Provides existence check, name parts (assembled via the
shared name utility), joined date, and quit date.

### 3.3 Teacher Letter of Appointment (STCLAP)

**Purpose:** Per-teacher appointment envelope with effective start/end months (zero end
month = open-ended) and LA peak / non-peak hours. The record covering the deployment
month supplies the LA hours shown on the detail screen (total = peak + non-peak).

### 3.4 School Master (TBLSTR)

**Purpose:** YMS school directory: existence check and name display for records with a
zero franchise number.

### 3.5 Licensee/Satellite Site (SFCSTR)

**Purpose:** Licensee site directory, keyed franchise + location; supplies the location
description for records with a non-zero franchise number.

### 3.6 School User (SCHUSR), User Profile Mapping (MENUPRF), System Control (MENUCTL)

**Purpose:** SCHUSR resolves audit user numbers to names; MENUPRF maps the IBM i profile to
the school user number used in audit stamps (zero if unmapped); MENUCTL supplies screen
header text.

---

## 4. Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys are visible
from the staged sources.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Teacher Deployment Hours Record | Teacher Master | Many-to-one | Teacher must exist; name/dates displayed |
| R-002 | Teacher Letter of Appointment | Teacher Master | Many-to-one | Appointment covering the month supplies LA hours |
| R-003 | Teacher Deployment Hours Record | School Master | Many-to-one, optional | Used when franchise number is zero |
| R-004 | Teacher Deployment Hours Record | Licensee/Satellite Site | Many-to-one, optional | Used when franchise number is non-zero |
| R-005 | Teacher Deployment Hours Record | School User | Many-to-one, optional | Created/Updated By resolve to names |
| R-006 | User Profile Mapping | School User | Many-to-one | IBM i profile maps to school user number at startup |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Shared file with STC883 | Both modules maintain type "1" records in STCTDH; no field distinguishes fixed-pay from commission deployments. |
| Location polymorphism | One record points either at a YMS school (franchise = 0) or at a licensee site (franchise + location); the program branches on the franchise number everywhere. |
| Peak type is keyed, not derived | Unlike STC883, the user enters the P/N/S code directly (validated against SOPTYP). |
| Auto-lock update file | STCTDH is opened with 'A' (auto-lock); the locked-record prompt uses the shared dialog utility DEV500. |
| No clash check | Only exact-duplicate full-key rejection; overlapping bands can coexist. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Physical files not staged | STCTDH, STCMST, STCLAP, TBLSTR, SFCSTR field definitions were not present in local staging; field meanings derived from program usage. | Migration must confirm exact field types against live DDS |
| No pay-type segregation | Nothing prevents the commission module from changing a fixed-pay record and vice versa. | Data governance risk |
| No FK constraints visible | All relationships are application-enforced. | Migration and integration risk |
| Working-storage section absent | The staged RPG copy has no W-spec section; intermediate variable formats cannot be confirmed. | Unable to determine from source code for those internals |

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

*End of STC838 ERD -- Business View v2.0*
*Field meanings derived from local read of 01_SOURCE_FILE\STC838_Teacher_Deployment_Hours_Maintenance_EDU\STC838.RPG and STC838FM.DSPF*