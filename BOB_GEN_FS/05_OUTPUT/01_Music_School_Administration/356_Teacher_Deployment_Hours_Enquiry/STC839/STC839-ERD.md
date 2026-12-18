# STC839 ERD -- Teacher Deployable Hours Enquiry

> **Module:** STC839 | **S No:** 356 | **December 2026**

---

## Mermaid ERD

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
    }
    TEACHER_DEPLOYMENT_HOURS {
        decimal TeacherNumber FK
        decimal YearMonth
        varchar TeacherType
        varchar DayCode
        decimal FranchiseId FK
        decimal SchoolNumber FK
        decimal StartTime
        decimal EndTime
        decimal TeachingHours
        varchar PeakFlag
    }
    SCHOOL_STORE {
        decimal SchoolNumber PK
        varchar SchoolShortName
    }
    FRANCHISE_SCHOOL {
        decimal FranchiseId PK
        decimal SchoolNumber PK
        varchar SchoolShortName
    }
    COURSE_BASE_MASTER {
        decimal CourseBaseNumber PK
        varchar CourseBaseShortName
    }
    TEACHER_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "has deployable class records"
    SCHOOL_STORE ||--o{ TEACHER_DEPLOYMENT_HOURS : "identified by school"
    FRANCHISE_SCHOOL ||--o{ TEACHER_DEPLOYMENT_HOURS : "or franchise school"
    COURSE_BASE_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "course base"
```

---

## Table Inventory

| Entity | File Name | Access |
|---|---|---|
| Teacher Deployment Hours LF | STCTDHL4 | Read -- by month+type+teacher |
| Teacher Master | STCMST | Read |
| Course Base Master | SGMBSE | Read |
| School Store Table | TBLSTR | Read |
| Franchise School | SFCSTR | Read |
| Menu Control | MENUCTL | Read |
| Menu User Profile | MENUPRF | Read |

---

*End of STC839-ERD.md*
