# Entity Relationship Diagram -- GIRO Payment Rejection Monitoring Listing

**Program:** SPM945 / SPM945CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; int school_number FK }
    GIRO_REJECTION { string rejection_ref PK; decimal batch_number FK; string student_number FK }
    SCHOOL { int school_number PK }

    SCHOOL ||--o{ GIRO_BATCH : "owns"
    GIRO_BATCH ||--o{ GIRO_REJECTION : "contains"
```

Report monitors rejection activity for the specified batch for the user's school.
