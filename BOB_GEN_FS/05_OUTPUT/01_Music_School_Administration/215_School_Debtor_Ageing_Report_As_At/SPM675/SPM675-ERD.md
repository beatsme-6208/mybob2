# ERD -- School Debtor Ageing Report As At

**Program:** SPM675 (Controller: SPM675CL)
**Menu Entry:** S No 215 -- School Debtor Ageing Report As At

---

```mermaid
erDiagram
    OUTSTANDING_BALANCE {
        decimal SCHOOL_NUMBER FK
        decimal STUDENT_NUMBER FK
        decimal OUTSTANDING_AMOUNT
        decimal TRANSACTION_DATE
        char RECORD_TYPE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    STUDENT_MASTER {
        decimal STUDENT_NUMBER PK
        char STUDENT_NAME
    }
    OUTSTANDING_BALANCE }o--|| SCHOOL_MASTER : "owed to"
    OUTSTANDING_BALANCE }o--|| STUDENT_MASTER : "owed by"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Outstanding Balance | Debtor records | Read (batch report) |
| School Master | School details | Chain |
| Student Master | Student details | Chain |

Note: SPM675 generates batch report SPM676JQ. Data entities inferred from program purpose.
