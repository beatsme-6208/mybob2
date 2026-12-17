# Teacher Fee Code Maintenance -- ERD

**Program:** STC535  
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

    TEACHER_FEE_CODE_CONFIRMED {
        decimal RequestID PK
        decimal TeacherID FK
        string FeeCode
        string ConfirmedStatus
        date ConfirmationDate
    }

    TEACHER_FEE_CODE_APPLIED {
        decimal RequestID FK
        decimal TeacherID FK
        string FeeCode
        decimal AppliedRate
        date EffectiveFrom
        date EffectiveTo
        string MaintenanceStatus
    }

    FEE_CODE_TYPE {
        string FeeCode PK
        string FeeCodeDescription
        decimal RateValue
    }

    TEACHER_MASTER ||--o{ TEACHER_FEE_CODE_CONFIRMED : "has confirmed"
    TEACHER_FEE_CODE_CONFIRMED ||--o| TEACHER_FEE_CODE_APPLIED : "maintained as"
    FEE_CODE_TYPE ||--o{ TEACHER_FEE_CODE_APPLIED : "governs"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. |
| TEACHER_FEE_CODE_CONFIRMED | Fee code records confirmed via STC760. These are the starting point for maintenance. |
| TEACHER_FEE_CODE_APPLIED | Applied and maintained fee code records -- maintained by this function (STC535). These records directly govern teacher remuneration. |
| FEE_CODE_TYPE | Reference table of valid fee codes and their standard rates. |

---

*Generated from source: BIBASSRC/SCSRC/STC535CL*
