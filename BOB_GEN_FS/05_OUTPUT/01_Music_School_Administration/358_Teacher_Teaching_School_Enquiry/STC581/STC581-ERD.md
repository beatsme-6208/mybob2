# STC581 ERD -- Teacher Teaching School Enquiry

> **Module:** STC581 | **S No:** 358 | **December 2026**

---

## Mermaid ERD

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
    }
    TEACHER_SCHOOL_ASSIGNMENT {
        decimal TeacherNumber FK
        decimal CourseUnitId FK
        decimal SchoolNumber FK
        date EffectiveDate
        date EndDate
        date LastUpdateDate
        decimal LastUpdateUserId
    }
    COURSE_UNIT_MASTER {
        decimal CourseUnitId PK
        varchar CourseUnitShortName
        varchar CourseDescription
    }
    SCHOOL_STORE {
        decimal SchoolNumber PK
        varchar SchoolShortCode
    }
    TEACHER_MASTER ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "is assigned to"
    COURSE_UNIT_MASTER ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "for course"
    SCHOOL_STORE ||--o{ TEACHER_SCHOOL_ASSIGNMENT : "at school"
```

---

## Table Inventory

| Entity | File Name | Access |
|---|---|---|
| Teacher School Assignment | STCTSC | Read |
| Teacher Master | STCMST | Read |
| Course Unit Master | SGMCCT | Read |
| School Store Table | TBLSTR | Read -- school short codes |
| Reference Table Values | TBLFLDL1 | Read |
| Menu Control | MENUCTL | Read |

---

*End of STC581-ERD.md*
