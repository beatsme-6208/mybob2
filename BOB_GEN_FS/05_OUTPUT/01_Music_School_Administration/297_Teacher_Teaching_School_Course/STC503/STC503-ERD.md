# Teacher Teaching School Course -- ERD

**Program:** STC503  
**Module:** School Administration (SCH)  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherID PK
        string TeacherName
        decimal InstitutionNumber FK
    }

    INSTITUTION {
        decimal InstitutionNumber PK
        string InstitutionName
    }

    COURSE {
        string CourseCode PK
        string CourseDescription
    }

    TEACHER_SCHOOL_COURSE {
        decimal TeacherID FK
        decimal InstitutionNumber FK
        string CourseCode FK
        date AssignedFrom
        date AssignedTo
    }

    TEACHER_MASTER ||--o{ TEACHER_SCHOOL_COURSE : "assigned at"
    INSTITUTION ||--o{ TEACHER_SCHOOL_COURSE : "hosts"
    COURSE ||--o{ TEACHER_SCHOOL_COURSE : "delivered at"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. |
| INSTITUTION | School record providing the location context. |
| COURSE | Reference table of courses. |
| TEACHER_SCHOOL_COURSE | School-specific teacher-course assignments -- maintained by this function (STC503). Links a teacher, school, and course in a three-way relationship. |

---

*Generated from source: BIBASSRC/SCSRC/STC503CL*
