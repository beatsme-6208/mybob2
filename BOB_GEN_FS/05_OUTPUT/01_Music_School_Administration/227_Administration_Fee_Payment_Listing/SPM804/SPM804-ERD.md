# ERD -- Administration Fee Payment Listing

**Program:** SPM804 (Controller: SPM804CL)
**Menu Entry:** S No 227 -- Administration Fee Payment Listing

---

```mermaid
erDiagram
    ADMIN_FEE_PAYMENT {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal YEAR_MONTH
        decimal ADMIN_FEE_AMOUNT
        decimal PAYMENT_DATE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    ADMIN_FEE_PAYMENT }o--|| SCHOOL_MASTER : "paid at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Admin Fee Payment | Administration fee payment records | Read (batch) |
| School Master | School details | Chain |
