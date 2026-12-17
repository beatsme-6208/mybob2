# ERD -- Print O/S Payment Listing by School/Base

**Program:** SPM692 (Controller: SPM692CL)
**Menu Entry:** S No 219 -- Print O/S Payment Listing by Sch/Bse

---

```mermaid
erDiagram
    OUTSTANDING_PAYMENT {
        decimal SCHOOL_NUMBER FK
        decimal COURSE_BASE FK
        decimal STUDENT_NUMBER FK
        decimal YEAR_MONTH
        decimal AMOUNT_DUE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    COURSE_BASE {
        decimal COURSE_BASE_CODE PK
        char COURSE_BASE_NAME
    }
    OUTSTANDING_PAYMENT }o--|| SCHOOL_MASTER : "owed to"
    OUTSTANDING_PAYMENT }o--|| COURSE_BASE : "for course"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Outstanding Payment | Overdue payments by school/base | Read (batch) |
| School Master | School details | Chain |
| Course Base | Course base classification | Chain |
