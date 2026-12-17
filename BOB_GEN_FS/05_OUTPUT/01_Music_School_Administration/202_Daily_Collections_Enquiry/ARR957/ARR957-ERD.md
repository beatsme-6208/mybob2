# ERD -- Daily Collections Enquiry

**Program:** ARR957  
**Menu Entry:** S No 202 -- Daily Collections Enquiry

---

## Entity Relationship Diagram

```mermaid
erDiagram
    DAILY_COLLECTION_RECORD {
        decimal TRANSACTION_NUMBER PK
        decimal COLLECTION_DATE
        decimal SCHOOL_NUMBER FK
        char STUDENT_NUMBER
        decimal AMOUNT
        char PAYMENT_MODE
        decimal COLLECTION_TIME
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    DAILY_COLLECTION_RECORD }o--|| SCHOOL_MASTER : "collected at"
```

---

## Entities

| Entity | Business Name | Notes |
|---|---|---|
| Daily Collection Record | Payment transactions per day | Primary data source for enquiry |
| School Master | School details | Used to validate and display school name |

---

## Notes

- Exact physical file names for ARR957 are not confirmed from CLP source (no CLP exists).
- Entity names above use business terms inferred from program purpose.
- Access mode is read-only throughout.
