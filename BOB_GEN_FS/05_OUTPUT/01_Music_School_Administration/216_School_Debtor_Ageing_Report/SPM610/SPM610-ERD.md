# ERD -- School Debtor Ageing Report

**Program:** SPM610 (Controller: SPM610CL)
**Menu Entry:** S No 216 -- School Debtor Ageing Report

---

```mermaid
erDiagram
    OUTSTANDING_RECORD {
        decimal SCHOOL_NUMBER FK
        decimal STUDENT_NUMBER FK
        decimal YEAR_MONTH
        decimal OUTSTANDING_AMOUNT
        char RECORD_TYPE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    OUTSTANDING_RECORD }o--|| SCHOOL_MASTER : "owed to"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Outstanding Record | Debtor balances by period | Read (batch) |
| School Master | School details | Chain |
