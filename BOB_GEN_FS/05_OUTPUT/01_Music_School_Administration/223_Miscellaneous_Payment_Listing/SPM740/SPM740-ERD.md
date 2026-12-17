# ERD -- Miscellaneous Payment Listing

**Program:** SPM740 (Controller: SPM740CL)
**Menu Entry:** S No 223 -- Miscellaneous Payment Listing

---

```mermaid
erDiagram
    MISC_PAYMENT {
        decimal SCHOOL_NUMBER FK
        decimal MISC_CHARGE_CODE FK
        decimal PAYMENT_DATE
        decimal AMOUNT
        decimal STUDENT_NUMBER FK
    }
    MISC_CHARGE_CODE {
        decimal CHARGE_CODE PK
        char CHARGE_DESCRIPTION
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    MISC_PAYMENT }o--|| MISC_CHARGE_CODE : "for charge"
    MISC_PAYMENT }o--|| SCHOOL_MASTER : "paid at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Misc Payment | Miscellaneous charge payment records | Read (batch) |
| Misc Charge Code | Charge code definitions | Chain |
| School Master | School details | Chain |
