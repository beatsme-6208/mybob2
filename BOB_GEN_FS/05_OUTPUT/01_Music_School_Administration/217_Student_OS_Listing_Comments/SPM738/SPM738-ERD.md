# ERD -- Student O/S Listing (Comments)

**Program:** SPM738 (Controller: SPM738CL)
**Menu Entry:** S No 217 -- Student O/S Listing (Comments)

---

```mermaid
erDiagram
    STUDENT_OUTSTANDING {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal PERIOD_DATE
        decimal AMOUNT_DUE
        char COMMENTS
    }
    STUDENT_MASTER {
        decimal STUDENT_NUMBER PK
        char STUDENT_NAME
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    STUDENT_OUTSTANDING }o--|| STUDENT_MASTER : "owed by"
    STUDENT_OUTSTANDING }o--|| SCHOOL_MASTER : "owed to"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Student Outstanding | O/S payment records with comments | Read (batch) |
| Student Master | Student details | Chain |
| School Master | School details | Chain |
