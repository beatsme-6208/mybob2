# Entity Relationship Diagram -- Update GIRO Payment (IDEAL)

**Program:** SPM913 / SPM913CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    GIRO_BATCH {
        decimal batch_number PK
        date submission_date
        date value_date
        int school_number FK
    }
    GIRO_PAYMENT {
        string payment_ref PK
        decimal batch_number FK
        string student_number FK
        string ideal_status
        string processing_result
    }
    SCHOOL {
        int school_number PK
        string school_name
    }

    SCHOOL ||--o{ GIRO_BATCH : "owns"
    GIRO_BATCH ||--o{ GIRO_PAYMENT : "contains"
```

---

## Key Relationships

- The batch number, submission date, value date, and school number identify which records to update.
- SPM933CL processes the update from the IDEAL return data into the GIRO payment records.
