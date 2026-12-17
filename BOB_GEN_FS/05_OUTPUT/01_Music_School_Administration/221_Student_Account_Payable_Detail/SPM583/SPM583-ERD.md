# ERD -- Student Account Payable Detail

**Program:** SPM583 (Controller: SPM583CL)
**Menu Entry:** S No 221 -- Student Account Payable Detail

---

```mermaid
erDiagram
    STUDENT_AP {
        decimal STUDENT_NUMBER FK
        decimal SCHOOL_NUMBER FK
        decimal AP_DATE
        decimal AP_AMOUNT
        char RECORD_STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    STUDENT_AP }o--|| SCHOOL_MASTER : "payable to"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Student AP | Accounts payable detail records | Read (batch) |
| School Master | School details | Chain |
