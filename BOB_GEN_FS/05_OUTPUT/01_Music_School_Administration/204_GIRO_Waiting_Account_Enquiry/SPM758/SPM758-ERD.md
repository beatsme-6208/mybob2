# ERD -- GIRO Waiting Account Enquiry

**Program:** SPM758 (Controller: SPM758CL)  
**Menu Entry:** S No 204 -- GIRO Waiting Account Enquiry

---

## Entity Relationship Diagram

```mermaid
erDiagram
    GIRO_WAITING_ACCOUNT {
        decimal TRANSACTION_NUMBER PK
        char ACCOUNT_TYPE
        decimal BANK_ACCOUNT_NUMBER
        char STATUS
        decimal SCHOOL_NUMBER
        char STUDENT_NAME
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    GIRO_WAITING_ACCOUNT }o--|| SCHOOL_MASTER : "belongs to"
```

---

## Entities

| Entity | Business Name | Access Mode |
|---|---|---|
| GIRO Waiting Account | Accounts pending bank confirmation | Read-only |
| School Master | School details | Chain |

---

## Notes

- YTNUMB=99999999 is a sentinel value used to start reading from the top of the file.
- YTTYPE='1' is the default account type filter passed from SPM758CL.
- Physical file name for GIRO waiting accounts is inferred; confirmed by SPM756 (maintenance) family context.
- Read-only enquiry: no insert, update, or delete.
