# Entity Relationship Diagram -- GIRO Applications Waiting Listing

**Program:** SPM777 / SPM777CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    GIRO_WAITING_APPLICATION {
        string application_ref PK
        int school_number FK
        string student_number FK
        date application_date
        string status
    }
    STUDENT_ACCOUNT { string student_number PK }

    SCHOOL ||--o{ GIRO_WAITING_APPLICATION : "owns"
    STUDENT_ACCOUNT ||--o{ GIRO_WAITING_APPLICATION : "has"
```

The report lists GIRO waiting applications filtered by date range (FRDTE to TODTE) and status for the user's school.
