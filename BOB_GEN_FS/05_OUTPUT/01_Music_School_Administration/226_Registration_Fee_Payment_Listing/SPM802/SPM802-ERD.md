# ERD -- Registration Fee Payment Listing

**Program:** SPM802 (Controller: SPM802CL)
**Menu Entry:** S No 226 -- Registration Fee Payment Listing

---

```mermaid
erDiagram
    REG_FEE_PAYMENT {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal YEAR_MONTH
        decimal REG_FEE_AMOUNT
        decimal PAYMENT_DATE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    REG_FEE_PAYMENT }o--|| SCHOOL_MASTER : "paid at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Registration Fee Payment | Reg fee payment records | Read (batch) |
| School Master | School details | Chain |
