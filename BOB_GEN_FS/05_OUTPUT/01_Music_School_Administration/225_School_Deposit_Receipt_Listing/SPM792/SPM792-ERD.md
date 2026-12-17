# ERD -- School Deposit Receipt Listing

**Program:** SPM792 (Controller: SPM792CL)
**Menu Entry:** S No 225 -- School Deposit Receipt Listing

---

```mermaid
erDiagram
    DEPOSIT_RECEIPT {
        decimal RECEIPT_NUMBER PK
        decimal SCHOOL_NUMBER FK
        decimal STUDENT_NUMBER FK
        decimal RECEIPT_DATE
        decimal DEPOSIT_AMOUNT
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    DEPOSIT_RECEIPT }o--|| SCHOOL_MASTER : "receipted at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Deposit Receipt | Deposit receipt records | Read (batch) |
| School Master | School details | Chain |
