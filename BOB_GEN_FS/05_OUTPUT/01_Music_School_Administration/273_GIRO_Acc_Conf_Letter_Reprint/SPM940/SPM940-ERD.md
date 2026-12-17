# Entity Relationship Diagram -- GIRO Account Confirmation Letter Re-Print

**Program:** SPM940 / SPM940CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    STUDENT_GIRO_CONFIRMATION { string confirmation_ref PK; string student_number FK; int school_number FK; date confirmation_date }
    STUDENT_ACCOUNT { string student_number PK }

    SCHOOL ||--o{ STUDENT_GIRO_CONFIRMATION : "owns"
    STUDENT_ACCOUNT ||--o{ STUDENT_GIRO_CONFIRMATION : "has"
```

Each selected GIRO confirmation record triggers SPM941CL to re-print the confirmation letter.
