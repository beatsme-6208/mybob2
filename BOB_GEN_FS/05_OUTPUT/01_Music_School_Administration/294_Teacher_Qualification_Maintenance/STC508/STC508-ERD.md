# Teacher Qualification Maintenance -- ERD

**Program:** STC508  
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

    TEACHER_QUALIFICATION {
        decimal TeacherID FK
        string QualificationCode PK
        string QualificationDescription
        date QualificationDate
        date ExpiryDate
        string IssuingBody
    }

    QUALIFICATION_TYPE {
        string QualificationCode PK
        string QualificationDescription
    }

    TEACHER_MASTER ||--o{ TEACHER_QUALIFICATION : "holds"
    QUALIFICATION_TYPE ||--o{ TEACHER_QUALIFICATION : "defines"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. Each qualification must reference a valid teacher. |
| TEACHER_QUALIFICATION | Records of qualifications held by a teacher -- maintained by this function (STC508). |
| QUALIFICATION_TYPE | Reference table of valid qualification codes and descriptions. |

---

*Generated from source: BIBASSRC/SCSRC/STC508CL*
