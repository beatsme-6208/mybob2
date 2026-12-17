# Class Enquiry By End Month
## Entity Relationship Diagram

**Module:** Class Enquiry By End Month
**Primary Program:** SGM688CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    CLASS_MASTER {
        string ClassNumber PK
        string CourseCode
        string TeacherNumber
        string SchoolNumber
        date EndDate
        string EndMonth
        string Status
    }
    CLASS_SCHEDULE {
        string ClassNumber PK
        string DayOfWeek
        string StartTime
        string EndTime
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
        string SchoolNumber
    }
    COURSE_UNIT {
        string CourseCode PK
        string CourseShortName
        string CourseDescription
    }
    STORE_REFERENCE {
        string StoreNumber PK
        string StoreName
    }
    SCREEN_CONTROL {
        string RecordKey PK
        string SystemName
        string CompanyName
    }

    CLASS_MASTER ||--o| CLASS_SCHEDULE : "has schedule"
    CLASS_MASTER }o--|| TEACHER_MASTER : "taught by"
    CLASS_MASTER }o--|| COURSE_UNIT : "is of course"
    CLASS_MASTER }o--|| STORE_REFERENCE : "belongs to school"
    SCREEN_CONTROL ||--o{ CLASS_MASTER : "provides header"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Class Master | SGMCLS / SGMCLSL3 | Read | Core class record. SGMCLSL3 is a logical view keyed by end month for efficient end-month-range queries |
| Class Schedule | SGMCLJ | Read | Day-of-week and time slot details for each class session |
| Teacher Master | STCMST | Read | Teacher name and school assignment resolved for display |
| Course Unit | SGMCCU / SGMCCUL2 / SGMCCTL1 | Read | Course details resolved by course code and short name |
| Store Reference | TBLSTR | Read | Maps school/store number to store name for display |
| Screen Control | MENUCTL | Read | Provides system name and company name for the screen header |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Class Master to Class Schedule | Each class may have one schedule record defining its days and times |
| Class Master to Teacher Master | Each class is assigned one teacher |
| Class Master to Course Unit | Each class is mapped to one course unit |
| Class Master to Store Reference | Each class belongs to one school/store |
| Screen Control provides context | System name and company name displayed in screen header |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Index keyed by end month | SGMCLSL3 is the logical file variant that enables efficient lookup by class end month |
| MTDFLG declared but not passed | The CLP declares MTDFLG='Y' but does NOT pass it to SGM688 (only INNBR and STRNUM are passed) |
| Read-only enquiry | No create, update, or delete operations on any entity |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
