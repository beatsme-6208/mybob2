# ERD -- FOC/Discounted Payment Listing

**Program:** SPM852 (Controller: SPM852CL)
**Menu Entry:** S No 222 -- FOC/Discounted Payment Listing

---

```mermaid
erDiagram
    FOC_DISCOUNT_PAYMENT {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        char FOC_DISCOUNT_TYPE
        decimal DISCOUNT_CODE
        decimal YEAR_MONTH
        decimal AMOUNT
    }
    DISCOUNT_CODE_MASTER {
        decimal DISCOUNT_CODE PK
        char DISCOUNT_DESCRIPTION
    }
    FOC_DISCOUNT_PAYMENT }o--|| DISCOUNT_CODE_MASTER : "applied"
```

---

| Entity | Business Name | Access |
|---|---|---|
| FOC/Discount Payment | Concession payment records | Read (batch) |
| Discount Code Master | Discount code definitions | Chain |
