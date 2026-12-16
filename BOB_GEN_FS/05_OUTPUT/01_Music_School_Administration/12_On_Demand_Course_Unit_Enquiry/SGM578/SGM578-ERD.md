# SGM578 -- On Demand Course Unit Enquiry
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM578 -- On Demand Course Unit Enquiry

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- SGMCCU (Course Unit Master)
6. Field Reference -- SGMCUE (On Demand Course Unit Table)
7. Database Design Findings
8. Mermaid Diagram Source

---

## 1. Overview

SGM578 is a read-only enquiry. It joins two files:
- **SGMCCU** (Course Unit Master) -- provides course unit short name, description, and unit number.
- **SGMCUE** (On Demand Course Unit Table) -- provides the On Demand-specific attributes: valid period, number of lessons, and lesson duration.

Access to SGMCCU is via the logical file **SGMCCUL1**, which is keyed by SGUSNM (short name) to allow alphabetical browsing. The join between SGMCCU and SGMCUE is an application-level SETLL+READE on SGUNUM (Course Unit Number).

A third file, **MENUCTL**, provides the screen header (school name and screen ID) and has no relational link to the other files.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    SGMCCU {
        int CourseUnitNumber PK
        int CourseNumber FK
        int LevelNumber
        string ClassType
        string Description
        string ShortName UK
        int NextCourseUnit
        string CertificateType
        int MaximumSize
        int MinimumSize
    }
    SGMCUE {
        int CourseUnitNumber PK
        int ValidPeriodMonths
        int NumberOfLessons
        decimal LessonDurationHours
        int CreatedDate
        int CreatedTime
        int CreatedBy
        int UpdatedDate
        int UpdatedTime
        int UpdatedBy
    }
    SGMCCUL1 {
        string ShortName PK
    }
    MENUCTL {
        int Key PK
        string SchoolName
        string ScreenId
    }
    SGMCCU ||--o| SGMCUE : "has On Demand config"
    SGMCCUL1 ||--|| SGMCCU : "logical view of"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Description | Access in SGM578 |
|---|---|---|---|
| SGMCCU | SGMCCU.pf | Course Unit Master -- holds all course units (On Demand and standard) with short name, description, and unit number | Read via logical SGMCCUL1 |
| SGMCCUL1 | SGMCCUL1.lf | Logical file on SGMCCU keyed by ShortName (UNIQUE) | SETLL + READE for sequential alphabetical browse |
| SGMCUE | SGMCUE.pf | On Demand Course Unit Table -- holds valid period, lesson count, and lesson duration per course unit | SETLL + READE by CourseUnitNumber |
| MENUCTL | MENUCTL.pf | System control file -- school name and screen identifier | CHAIN key=1 at startup |

---

## 4. Relationship Descriptions

### R-001: SGMCCU to SGMCUE (Confirmed -- Application-Level Join)

**Type:** One-to-zero-or-one
**Joining Key:** CourseUnitNumber (SGUNUM in SGMCCU = SGENUM in SGMCUE)
**Direction:** SGMCCU is the parent; SGMCUE provides the On Demand extension record.
**Enforcement:** Application-level only. The RPG program reads SGMCCU records sequentially, then attempts a SETLL+READE on SGMCUE for each. If no SGMCUE row is found, the course unit is silently skipped (not shown in the enquiry).
**Database Constraint:** No foreign key constraint defined in DDS. The relationship is implicit.

### R-002: SGMCCUL1 to SGMCCU (Confirmed -- DDS Logical)

**Type:** One-to-one (logical view of physical file)
**Relationship:** SGMCCUL1 is a DDS logical file based on SGMCCU. It provides the same records but in short-name key order (UNIQUE). No data is stored in SGMCCUL1 itself.
**Used for:** Alphabetical browse by ShortName. Supports the positional entry feature (SETLL to entered short name).

### R-003: MENUCTL (Standalone -- No Join)

**Type:** Reference only
**Relationship:** MENUCTL is opened, chained once (key=1), then closed at startup. It has no relationship to SGMCCU or SGMCUE data.

---

## 5. Field Reference -- SGMCCU (Course Unit Master)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Course Unit Number | SGUNUM | 6,0 | Primary key |
| Course Number | SGCNUM | 6,0 | Reference to parent course |
| Level Number | SGULVL | 2,0 | Course level |
| Class Type | SGUTYP | 1A | Type code |
| Description | SGUDSC | 40A | Full description |
| Short Name | SGUSNM | 8A | Unique short name (key of SGMCCUL1) |
| Next Course Unit | SGUNCU | 6,0 | Next unit in progression |
| Certificate Type | SGUCTY | 1A | Certificate type code |
| Maximum Size | SGUMAX | 3,0 | Maximum class size |
| Minimum Size | SGUMIN | 3,0 | Minimum class size |
| Created Date | SGUCDT | 8,0 | Audit: creation date |
| Created Time | SGUCTI | 6,0 | Audit: creation time |
| Created By | SGUCID | 5,0 | Audit: created by |
| Updated Date | SGUUDT | 8,0 | Audit: last update date |
| Updated Time | SGUUTI | 6,0 | Audit: last update time |
| Updated By | SGUUID | 5,0 | Audit: last updated by |

---

## 6. Field Reference -- SGMCUE (On Demand Course Unit Table)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Course Unit Number | SGENUM | 6,0 | Primary key (matches SGUNUM in SGMCCU) |
| Valid Period (months) | SGEVPR | 3,0 | Number of months the course unit is valid |
| Number of Lessons | SGELEN | 3,0 | Number of lessons per course unit enrolment |
| Lesson Duration (hours) | SGEDUR | 5,2 | Duration of each lesson in decimal hours |
| Created Date | SGECDT | 8,0 | Audit: creation date |
| Created Time | SGECTI | 6,0 | Audit: creation time |
| Created By | SGECID | 5,0 | Audit: created by |
| Updated Date | SGEUDT | 8,0 | Audit: last update date |
| Updated Time | SGEUTI | 6,0 | Audit: last update time |
| Updated By | SGEUID | 5,0 | Audit: last updated by |

---

## 7. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | The relationship between SGMCCU and SGMCUE is enforced only at application level. No DDS REFFILE or SQL foreign key constraint links them. A SGMCUE record could exist for a SGUNUM that no longer exists in SGMCCU (orphan), or vice versa. | Medium | Add a referential constraint (or SQL FK) in a future migration: SGMCUE.SGENUM references SGMCCU.SGUNUM. |
| F-002 | SGMCUE has no field indicating whether the On Demand configuration is active or inactive. Any record in SGMCUE will appear in the enquiry, even if the corresponding course unit has been deactivated in SGMCCU. | Medium | Add an active/inactive status field to SGMCUE, or filter on SGMCCU status before loading the subfile. |
| F-003 | The 'short name' (SGUSNM) uniqueness is enforced by the UNIQUE keyword on SGMCCUL1 (DDS logical). It is not enforced on the physical file SGMCCU itself. If SGMCCUL1 is bypassed, duplicate short names could be inserted. | Low | Add a UNIQUE constraint directly on SGMCCU.SGUSNM to enforce uniqueness at the physical level. |
| F-004 | SGMCUE does not store the currency or effective date of the On Demand configuration. There is no way to track when the valid period or lesson count was last changed, except via the generic audit fields. | Low | Consider adding effective-from and effective-to date fields to support time-based enquiries. |
| F-005 | SCFSDT (a 'start date' field) is defined in the display file as a hidden subfile field but is never populated by the RPG program. Its intended purpose is unknown. | Low | Investigate in business context whether SCFSDT was intended to show the enrolment start date from a related file. Remove if no longer needed. |

---

## 8. Mermaid Diagram Source

The ERD diagram (fig4_erd.jpg) was generated from the following Mermaid source:

```mermaid
erDiagram
    SGMCCU {
        int CourseUnitNumber PK
        int CourseNumber FK
        string Description
        string ShortName UK
    }
    SGMCUE {
        int CourseUnitNumber PK
        int ValidPeriodMonths
        int NumberOfLessons
        decimal LessonDurationHours
    }
    SGMCCUL1 {
        string ShortName PK
    }
    SGMCCU ||--o| SGMCUE : "has On Demand config"
    SGMCCUL1 ||--|| SGMCCU : "logical view of"
```

---

*End of SGM578 ERD Document*
*Generated: December 2026*
