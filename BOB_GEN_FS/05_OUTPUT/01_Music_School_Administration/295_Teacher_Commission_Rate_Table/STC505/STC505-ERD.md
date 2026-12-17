# Teacher Commission Rate Table -- ERD

**Program:** STC505  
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

    TEACHER_COMMISSION_RATE {
        decimal TeacherID FK
        string RateCode PK
        decimal CommissionRate
        date EffectiveFrom
        date EffectiveTo
    }

    COMMISSION_RATE_TYPE {
        string RateCode PK
        string RateDescription
    }

    TEACHER_MASTER ||--o{ TEACHER_COMMISSION_RATE : "has"
    COMMISSION_RATE_TYPE ||--o{ TEACHER_COMMISSION_RATE : "defines"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. Each commission rate must reference a valid teacher. |
| TEACHER_COMMISSION_RATE | Commission rate entries for a teacher -- maintained by this function (STC505). |
| COMMISSION_RATE_TYPE | Reference table of valid rate codes and descriptions. |

---

*Generated from source: BIBASSRC/SCSRC/STC505CL*
