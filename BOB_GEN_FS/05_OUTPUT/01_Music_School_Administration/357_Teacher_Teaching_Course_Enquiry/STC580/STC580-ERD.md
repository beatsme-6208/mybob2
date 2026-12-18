# STC580 ERD -- Teacher Teaching Course Enquiry

> **Module:** STC580 | **S No:** 357 | **December 2026**

---

## Mermaid ERD

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
    }
    TEACHER_COURSE_ASSIGNMENT {
        decimal TeacherNumber FK
        decimal CourseUnitId FK
        varchar CourseUnitShortName FK
        decimal TeacherLevel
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
    TEACHER_MASTER ||--o{ TEACHER_COURSE_ASSIGNMENT : "is assigned to"
    COURSE_UNIT_MASTER ||--o{ TEACHER_COURSE_ASSIGNMENT : "included in"
```

---

## Table Inventory

| Entity | File Name | Access |
|---|---|---|
| Teacher Course Assignment | STCTCU | Read -- teacher-course records |
| Teacher Master | STCMST | Read |
| Course Unit Master | SGMCCT | Read |
| Reference Table Values | TBLFLDL1 | Read -- default status |
| Menu Control | MENUCTL | Read |

---

*End of STC580-ERD.md*
