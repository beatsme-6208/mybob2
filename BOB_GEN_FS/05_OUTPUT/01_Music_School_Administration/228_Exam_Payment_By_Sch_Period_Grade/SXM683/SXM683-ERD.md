# ERD -- Exam Payment By School/Period/Grade

**Program:** SXM683 (Controller: SXM683CL)
**Menu Entry:** S No 228 -- Exam Payment By Sch/Period/Grade

---

```mermaid
erDiagram
    EXAM_PAYMENT {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal EXAM_YEAR_MONTH
        char EXAM_CODE
        char EXAM_GRADE
        decimal EXAM_FEE
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    EXAM_MASTER {
        char EXAM_CODE PK
        char EXAM_DESCRIPTION
    }
    EXAM_PAYMENT }o--|| SCHOOL_MASTER : "paid at"
    EXAM_PAYMENT }o--|| EXAM_MASTER : "for exam"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Exam Payment | Exam fee payment records | Read (batch) |
| School Master | School details | Chain |
| Exam Master | Exam definitions | Chain |
