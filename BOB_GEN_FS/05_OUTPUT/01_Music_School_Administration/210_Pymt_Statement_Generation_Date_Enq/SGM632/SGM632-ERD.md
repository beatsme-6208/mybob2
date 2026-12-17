# ERD -- Payment Statement Generation Date Enquiry

**Program:** SGM632 (Controller: SGM632CL)
**Menu Entry:** S No 210 -- Payment Statement Generation Date Enquiry

---

```mermaid
erDiagram
    PYMT_STMT_GEN_DATE {
        decimal SCHOOL_NUMBER FK
        decimal YEAR_MONTH PK
        decimal GENERATION_DAY
        char BATCH_PRINT_PROGRAM
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    PYMT_STMT_GEN_DATE }o--|| SCHOOL_MASTER : "configured for"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Payment Statement Generation Date | Statement schedule | Read-only |
| School Master | School details | Chain |
