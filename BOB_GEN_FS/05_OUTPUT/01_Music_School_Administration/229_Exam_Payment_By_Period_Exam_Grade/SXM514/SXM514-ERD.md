# ERD -- Exam Payment By Period/Exam Grade

**Program:** SXM514 (Controller: SXM514CL)
**Menu Entry:** S No 229 -- Exam Payment By Period/Exam Grade

---

```mermaid
erDiagram
    EXAM_PAYMENT {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal EXAM_NUMBER FK
        decimal PAYMENT_DATE
        decimal EXAM_FEE
        char EXAM_GRADE
    }
    EXAM_MASTER {
        decimal EXAM_NUMBER PK
        char EXAM_DESCRIPTION
        char EXAM_GRADE
    }
    EXAM_PAYMENT }o--|| EXAM_MASTER : "for exam"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Exam Payment | Exam fee payment records | Read (batch) |
| Exam Master | Exam definitions | Chain |
