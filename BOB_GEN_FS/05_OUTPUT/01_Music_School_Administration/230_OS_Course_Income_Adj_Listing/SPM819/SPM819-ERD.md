# ERD -- O/S Course Income Adj Listing

**Program:** SPM819 (Controller: SPM819CL)
**Menu Entry:** S No 230 -- O/S Course Income Adj Listing

---

```mermaid
erDiagram
    COURSE_INCOME_ADJ {
        decimal SCHOOL_NUMBER FK
        decimal COURSE_CODE FK
        decimal INCOME_YEAR_MONTH
        decimal ADJUSTMENT_DATE
        decimal ADJUSTMENT_AMOUNT
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    COURSE_INCOME_ADJ }o--|| SCHOOL_MASTER : "adjusted at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Course Income Adjustment | O/S income adjustment records | Read (batch) |
| School Master | School details | Chain |
