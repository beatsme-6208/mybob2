# Entity Relationship Diagram -- GIRO Applications Submission Check List

**Program:** SPM771 / SPM771CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    GIRO_SUBMISSION {
        string submission_ref PK
        int school_number FK
        int period_yyyymm
        string status
    }
    GIRO_APPLICATION {
        string application_ref PK
        string submission_ref FK
    }

    SCHOOL ||--o{ GIRO_SUBMISSION : "owns"
    GIRO_SUBMISSION ||--o{ GIRO_APPLICATION : "contains"
```

The report lists GIRO applications for the specified submission period (PDMY = YYYYMM) for the user's school.
