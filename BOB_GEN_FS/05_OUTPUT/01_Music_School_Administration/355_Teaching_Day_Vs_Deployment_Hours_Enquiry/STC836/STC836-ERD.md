# STC836 ERD -- Teaching Day Vs Deployment Hours Enquiry

> **Module:** STC836 | **S No:** 355 | **December 2026**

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
        decimal DeployableHours
        decimal PeakHours
        decimal FranchiseId FK
        decimal SchoolNumber FK
    }
    TEACHER_TEACHING_DAYS {
        decimal TeacherNumber FK
        decimal YearMonth
        varchar DayCode
        decimal TeachingHours
    }
    SCHOOL_BASE {
        decimal SchoolBaseNumber PK
        varchar SchoolBaseDescription
    }
    COURSE_BASE_MASTER {
        decimal CourseBaseNumber PK
        varchar CourseBaseName
        varchar CourseBaseShortName
    }
    COURSE_UNIT_MASTER {
        varchar CourseCode PK
        varchar CourseDescription
    }
    TEACHER_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "has deployment records"
    TEACHER_MASTER ||--o{ TEACHER_TEACHING_DAYS : "has teaching day records"
    SCHOOL_BASE ||--o{ TEACHER_DEPLOYMENT_HOURS : "referenced by"
    COURSE_BASE_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "filters"
    COURSE_UNIT_MASTER ||--o{ TEACHER_DEPLOYMENT_HOURS : "associated with"
```

---

## Table Inventory

| Entity | File Name | Access |
|---|---|---|
| Teacher Deployment Hours LF | STCTDHL4 | Read -- deployment records by month+type+teacher |
| Teacher Teaching Days LF | STCTDYL4 | Read -- teaching day records |
| Teacher Master | STCMST | Read -- teacher profile |
| Course Unit Master | SGMCCT L1 | Read -- course descriptions |
| Course Base Master | SGMBSE | Read -- course base definitions |
| School Store Table | TBLSTR | Read -- school short names |
| Reference Table Extended | TBLSTX | Read -- extended table values |
| Menu User Profile | MENUPRF | Read -- user default school number |
| Leave Application | STCLAP | Read -- licensee hours |
| Menu Control | MENUCTL | Read -- system control |

---

*End of STC836-ERD.md*
