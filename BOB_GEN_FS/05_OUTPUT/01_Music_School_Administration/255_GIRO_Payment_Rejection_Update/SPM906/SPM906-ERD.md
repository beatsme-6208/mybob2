# Entity Relationship Diagram -- GIRO Payment Rejection Update

**Program:** SPM906 / SPM906CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    GIRO_BATCH {
        decimal batch_number PK
        date submission_date
        date value_date
    }
    GIRO_PAYMENT {
        string payment_ref PK
        decimal batch_number FK
        string student_number FK
        string status
        string rejection_code
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }

    GIRO_BATCH ||--o{ GIRO_PAYMENT : "contains"
    STUDENT_ACCOUNT ||--o{ GIRO_PAYMENT : "has"
```

---

## Key Relationships

- Each GIRO batch contains multiple payment records.
- The rejection update sets the status and rejection code on payment records for the specified batch.
