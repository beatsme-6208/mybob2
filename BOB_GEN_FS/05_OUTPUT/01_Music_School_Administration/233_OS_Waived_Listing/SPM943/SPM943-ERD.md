# ERD -- O/S Waived Listing

**Program:** SPM943 (Controller: SPM943CL)
**Menu Entry:** S No 233 -- O/S Waived Listing

---

```mermaid
erDiagram
    WAIVED_BALANCE {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal WAIVER_DATE
        decimal WAIVED_AMOUNT
        char ITEM_TYPE
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    WAIVED_BALANCE }o--|| SCHOOL_MASTER : "waived at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Waived Balance | Waived O/S balance records | Read (batch) |
| School Master | School details | Chain |
