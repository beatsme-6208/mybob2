# ERD -- Terminated Student O/S Adj Listing

**Program:** SPM817 (Controller: SPM817CL)
**Menu Entry:** S No 232 -- Terminated Student O/S Adj Listing

---

```mermaid
erDiagram
    TERMINATED_STUDENT_ADJ {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal ADJUSTMENT_DATE
        decimal ADJUSTMENT_AMOUNT
        char RECORD_STATUS
    }
    STUDENT_MASTER {
        decimal STUDENT_NUMBER PK
        char STUDENT_NAME
        char TERMINATION_STATUS
    }
    TERMINATED_STUDENT_ADJ }o--|| STUDENT_MASTER : "for student"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Terminated Student Adj | O/S adjustment records for terminated students | Read (batch) |
| Student Master | Student details | Chain |
