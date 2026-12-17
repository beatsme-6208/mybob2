# ERD -- GIRO eDDA Confirmed A/C Enquiry

**Program:** SPM227 (Controller: SPM227CL)  
**Menu Entry:** S No 205 -- GIRO eDDA Confirmed A/C Enquiry

---

## Entity Relationship Diagram

```mermaid
erDiagram
    EDDA_CONFIRMED_ACCOUNT {
        decimal TRANSACTION_NUMBER PK
        char ACCOUNT_TYPE
        decimal BANK_ACCOUNT_NUMBER
        char CONFIRMATION_STATUS
        decimal SCHOOL_NUMBER
        char STUDENT_NAME
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    EDDA_CONFIRMED_ACCOUNT }o--|| SCHOOL_MASTER : "belongs to"
```

---

## Entities

| Entity | Business Name | Access Mode |
|---|---|---|
| eDDA Confirmed Account | Bank-confirmed electronic direct debit accounts | Read-only |
| School Master | School details | Chain |

---

## Notes

- eDDA accounts confirmed through DBS IDEAL bank integration.
- Physical file name inferred from program purpose; linked to SPM890 (manual update) family.
- Read-only enquiry: no insert, update, or delete.
