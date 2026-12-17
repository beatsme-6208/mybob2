# Teacher Master File Maintenance -- ERD

**Program:** STC500  
**Module:** School Administration (SCH)  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherID PK
        string TeacherName
        string ContactDetails
        string EmploymentType
        decimal InstitutionNumber FK
    }

    INSTITUTION {
        decimal InstitutionNumber PK
        string InstitutionName
    }

    TEACHER_QUALIFICATION {
        decimal TeacherID FK
        string QualificationCode
        string QualificationDescription
    }

    TEACHER_COMMISSION_RATE {
        decimal TeacherID FK
        string RateCode
        decimal CommissionRate
    }

    TEACHER_COURSE {
        decimal TeacherID FK
        string CourseCode
        string CourseDescription
    }

    TEACHER_SCHOOL_COURSE {
        decimal TeacherID FK
        decimal InstitutionNumber FK
        string CourseCode
    }

    TEACHER_FEE_CODE {
        decimal TeacherID FK
        string FeeCode
        string FeeCodeStatus
    }

    INSTITUTION ||--o{ TEACHER_MASTER : "employs"
    TEACHER_MASTER ||--o{ TEACHER_QUALIFICATION : "holds"
    TEACHER_MASTER ||--o{ TEACHER_COMMISSION_RATE : "has"
    TEACHER_MASTER ||--o{ TEACHER_COURSE : "teaches"
    TEACHER_MASTER ||--o{ TEACHER_SCHOOL_COURSE : "assigned to"
    TEACHER_MASTER ||--o{ TEACHER_FEE_CODE : "requests"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central record for each teacher -- maintained by this function (STC500) |
| INSTITUTION | School record -- provides the context for all teacher records |
| TEACHER_QUALIFICATION | Qualification records linked to a teacher -- maintained by STC508 |
| TEACHER_COMMISSION_RATE | Commission rate table entries for a teacher -- maintained by STC505 |
| TEACHER_COURSE | Courses a teacher is authorised to teach -- maintained by STC516 |
| TEACHER_SCHOOL_COURSE | School-specific course assignments for a teacher -- maintained by STC503 |
| TEACHER_FEE_CODE | Fee code records requested or confirmed for a teacher -- maintained by STC756/STC760/STC535 |

---

*Generated from source: BIBASSRC/SCSRC/STC500CL*
