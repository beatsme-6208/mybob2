# Teacher Fee Code Request -- ERD

**Program:** STC756  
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

    TEACHER_FEE_CODE_REQUEST {
        decimal RequestID PK
        decimal TeacherID FK
        string FeeCode
        string RequestStatus
        date RequestDate
        decimal InstitutionNumber FK
    }

    FEE_CODE_TYPE {
        string FeeCode PK
        string FeeCodeDescription
        decimal RateValue
    }

    TEACHER_MASTER ||--o{ TEACHER_FEE_CODE_REQUEST : "raises"
    FEE_CODE_TYPE ||--o{ TEACHER_FEE_CODE_REQUEST : "referenced by"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. |
| TEACHER_FEE_CODE_REQUEST | Fee code requests raised for a teacher -- maintained by this function (STC756). Status is pending until confirmed via STC760. |
| FEE_CODE_TYPE | Reference table of valid fee codes and their associated rates. |

---

*Generated from source: BIBASSRC/SCSRC/STC756CL*
