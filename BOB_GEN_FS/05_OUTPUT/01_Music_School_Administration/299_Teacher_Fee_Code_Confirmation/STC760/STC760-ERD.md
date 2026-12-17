# Teacher Fee Code Confirmation -- ERD

**Program:** STC760  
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
    }

    TEACHER_FEE_CODE_CONFIRMED {
        decimal RequestID FK
        decimal TeacherID FK
        string FeeCode
        string ConfirmedStatus
        date ConfirmationDate
    }

    TEACHER_MASTER ||--o{ TEACHER_FEE_CODE_REQUEST : "raises"
    TEACHER_FEE_CODE_REQUEST ||--o| TEACHER_FEE_CODE_CONFIRMED : "confirmed as"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| TEACHER_MASTER | Central teacher record -- maintained by STC500. |
| TEACHER_FEE_CODE_REQUEST | Fee code requests pending confirmation -- created by STC756. |
| TEACHER_FEE_CODE_CONFIRMED | Confirmed fee code records -- status updated by this function (STC760). Once confirmed, available for maintenance via STC535. |

---

*Generated from source: BIBASSRC/SCSRC/STC760CL*
