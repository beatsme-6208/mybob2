# Entity Relationship Diagram -- GIRO Payment Rejection Listing

**Program:** SPM916 / SPM916CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; date schedule_date; date value_date; int strand_number }
    GIRO_REJECTION { string rejection_ref PK; decimal batch_number FK; string student_number FK; string rejection_code }
    STUDENT_ACCOUNT { string student_number PK }

    GIRO_BATCH ||--o{ GIRO_REJECTION : "contains"
    STUDENT_ACCOUNT ||--o{ GIRO_REJECTION : "has"
```

Report is filtered by SCHDTE, VALUED, STRNO, and BTCH# for the user's school.
