# ERD -- Admin Charge Generation Date Enquiry

**Program:** SGM609 (Controller: SGM609CL)
**Menu Entry:** S No 209 -- Admin. Charge Generation Date Enquiry

---

```mermaid
erDiagram
    ADMIN_CHARGE_GEN_DATE {
        decimal SCHOOL_NUMBER FK
        decimal YEAR_MONTH PK
        decimal GENERATION_DATE
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    ADMIN_CHARGE_GEN_DATE }o--|| SCHOOL_MASTER : "configured for"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Admin Charge Generation Date | Charge generation schedule | Read-only |
| School Master | School details | Chain |
