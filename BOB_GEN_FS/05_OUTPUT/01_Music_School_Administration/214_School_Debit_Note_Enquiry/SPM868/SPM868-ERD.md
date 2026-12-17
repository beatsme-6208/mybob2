# ERD -- School Debit Note Enquiry

**Program:** SPM868 (Controller: SPM868CL)
**Menu Entry:** S No 214 -- School Debit Note Enquiry

---

```mermaid
erDiagram
    DEBIT_NOTE {
        decimal DEBIT_NOTE_NUMBER PK
        decimal SCHOOL_NUMBER FK
        decimal DEBIT_DATE
        decimal AMOUNT
        char FLAG
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    DEBIT_NOTE }o--|| SCHOOL_MASTER : "raised by"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Debit Note | School-level debit notes | Read-only |
| School Master | School details | Chain |

Note: Same SPM868 program used for maintenance (FLAG='M') and enquiry (FLAG='I').
