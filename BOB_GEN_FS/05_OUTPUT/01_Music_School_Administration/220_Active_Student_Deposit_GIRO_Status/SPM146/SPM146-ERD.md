# ERD -- Active Student Deposit/GIRO Status

**Program:** SPM146 (Controller: SPM146CL)
**Menu Entry:** S No 220 -- Active Student Deposit/GIRO Status

---

```mermaid
erDiagram
    STUDENT_PAYMENT_STATUS {
        decimal STUDENT_NUMBER PK
        decimal SCHOOL_NUMBER FK
        char GIRO_STATUS
        decimal DEPOSIT_AMOUNT
        char PAYMENT_METHOD
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    WRKDLC_WORK_FILE {
        char MEMBER_NAME PK
        decimal SCHOOL_NUMBER
    }
    STUDENT_PAYMENT_STATUS }o--|| SCHOOL_MASTER : "enrolled at"
    SCHOOL_MASTER ||--o{ WRKDLC_WORK_FILE : "staged in"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Student Payment Status | GIRO/deposit status per student | Read (batch) |
| School Master | School details | Chain |
| WRKDLC Work File | Concurrent-safe school selection | Read/Write (batch prep) |
