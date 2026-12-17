# ERD -- General Payment History Enquiry

**Program:** SPM752 (Controller: SPM752CL)
**Menu Entry:** S No 211 -- General Payment History Enquiry

---

```mermaid
erDiagram
    PAYMENT_HISTORY {
        decimal TRANSACTION_NUMBER PK
        char PAYMENT_TYPE
        char PAYMENT_GROUP_TYPE
        decimal YEAR_MONTH
        decimal CREATION_DATE
        decimal CREATION_TIME
        decimal SCHOOL_NUMBER FK
        decimal AMOUNT
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    PAYMENT_HISTORY }o--|| SCHOOL_MASTER : "recorded at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Payment History | General payment transaction records | Read-only |
| School Master | School details | Chain |
