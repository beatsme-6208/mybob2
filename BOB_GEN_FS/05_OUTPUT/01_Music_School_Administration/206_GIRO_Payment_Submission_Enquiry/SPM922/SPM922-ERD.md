# ERD -- GIRO Payment Submission Enquiry

**Program:** SPM922 (Controller: SPM922CL)
**Menu Entry:** S No 206 -- GIRO Payment Submission Enquiry

---

```mermaid
erDiagram
    GIRO_SUBMISSION {
        decimal TRANSACTION_NUMBER PK
        char SUBMISSION_TYPE
        decimal SCHOOL_NUMBER
        decimal SUBMISSION_DATE
        decimal AMOUNT
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    GIRO_SUBMISSION }o--|| SCHOOL_MASTER : "submitted by"
```

---

| Entity | Business Name | Access |
|---|---|---|
| GIRO Submission | Payment submission batches | Read-only |
| School Master | School details | Chain |
