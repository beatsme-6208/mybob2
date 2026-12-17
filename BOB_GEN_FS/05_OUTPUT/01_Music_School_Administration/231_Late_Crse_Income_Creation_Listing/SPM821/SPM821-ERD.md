# ERD -- Late Course Income Creation Listing

**Program:** SPM821 (Controller: SPM821CL)
**Menu Entry:** S No 231 -- Late Crse Income Creation Listing

---

```mermaid
erDiagram
    LATE_COURSE_INCOME {
        decimal SCHOOL_NUMBER FK
        decimal COURSE_CODE FK
        decimal INCOME_YEAR_MONTH
        decimal CREATION_DATE
        decimal INCOME_AMOUNT
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    LATE_COURSE_INCOME }o--|| SCHOOL_MASTER : "created at"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Late Course Income | Late-created income records | Read (batch) |
| School Master | School details | Chain |
