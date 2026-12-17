# Teacher Teaching Course -- ERD

**Program:** STC516  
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

    COURSE {
        string CourseCode PK
        string CourseDescription
        string CourseType
    }

    TEACHER_COURSE {
        decimal TeacherID FK
        string CourseCode FK
        date AssignedFrom
        date AssignedTo
    }

    TEACHER_MASTER ||--o{ TEACHER_COURSE : "authorised to teach"
    COURSE ||--o{ TEACHER_COURSE : "taught by"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. Each course assignment must reference a valid teacher. |
| COURSE | Reference table of courses available in the school curriculum. |
| TEACHER_COURSE | Records of courses a teacher is authorised to teach -- maintained by this function (STC516). |

---

*Generated from source: BIBASSRC/SCSRC/STC516CL*
