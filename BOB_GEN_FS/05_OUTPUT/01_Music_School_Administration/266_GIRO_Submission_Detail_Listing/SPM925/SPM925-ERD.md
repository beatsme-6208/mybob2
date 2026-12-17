# Entity Relationship Diagram -- GIRO Submission Detail Listing

**Program:** SPM925 / SPM925CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; date submission_date }
    GIRO_DETAIL { string detail_ref PK; decimal batch_number FK; string student_number FK }
    STUDENT_ACCOUNT { string student_number PK }

    GIRO_BATCH ||--o{ GIRO_DETAIL : "contains"
    STUDENT_ACCOUNT ||--o{ GIRO_DETAIL : "has"
```

Report shows all detail records for the specified batch number and submission date.
