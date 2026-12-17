# ERD -- Admin Charges / Reg Fee Listing

**Program:** SPM735 (Controller: SPM735CL)
**Menu Entry:** S No 224 -- Admin Charges / Reg Fee Listing

---

```mermaid
erDiagram
    ADMIN_CHARGE_RECORD {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        char CHARGE_TYPE
        decimal CHARGE_DATE
        decimal AMOUNT
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    ADMIN_CHARGE_RECORD }o--|| SCHOOL_MASTER : "charged at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Admin Charge Record | Admin charge and reg fee records | Read (batch) |
| School Master | School details | Chain |
