# Entity Relationship Diagram -- GIRO Successful Listing

**Program:** SPM915 / SPM915CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; date submission_date }
    GIRO_PAYMENT { string payment_ref PK; decimal batch_number FK; string student_number FK; string status }
    STUDENT_ACCOUNT { string student_number PK }

    GIRO_BATCH ||--o{ GIRO_PAYMENT : "contains"
    STUDENT_ACCOUNT ||--o{ GIRO_PAYMENT : "has"
```

Report shows only GIRO payment records with a successful status for the specified batch and submission date.
