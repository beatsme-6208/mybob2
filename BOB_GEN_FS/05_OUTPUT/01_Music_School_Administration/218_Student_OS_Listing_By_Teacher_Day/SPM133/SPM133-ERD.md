# ERD -- Student O/S Listing By Teacher/Day

**Program:** SPM133 (Controller: SPM133CL)
**Menu Entry:** S No 218 -- Student O/S Listing By Teacher/Day

---

```mermaid
erDiagram
    STUDENT_OUTSTANDING {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal TEACHER_CODE FK
        decimal YEAR_MONTH
        decimal AMOUNT_DUE
    }
    TEACHER_MASTER {
        decimal TEACHER_CODE PK
        char TEACHER_NAME
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    WRKDPT_WORK_FILE {
        char MEMBER_NAME PK
        decimal SCHOOL_NUMBER
        char RECORD_DATA
    }
    STUDENT_OUTSTANDING }o--|| TEACHER_MASTER : "taught by"
    STUDENT_OUTSTANDING }o--|| SCHOOL_MASTER : "enrolled at"
    STUDENT_OUTSTANDING ||--o{ WRKDPT_WORK_FILE : "staged in"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Student Outstanding | O/S payment records | Read (batch) |
| Teacher Master | Teacher details | Chain |
| School Master | School details | Chain |
| WRKDPT Work File | Temporary work file (concurrent-safe) | Read/Write (batch prep) |
