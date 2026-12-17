# Entity Relationship Diagram -- GIRO Waiting With No Active Class Listing

**Program:** SST728 / SST728CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    STUDENT_ACCOUNT { string student_number PK }
    GIRO_WAITING_APPLICATION {
        string application_ref PK
        string student_number FK
        int school_number FK
        int strand_number
    }
    CLASS_ENROLMENT {
        string enrolment_ref PK
        string student_number FK
        string status
    }

    SCHOOL ||--o{ GIRO_WAITING_APPLICATION : "owns"
    STUDENT_ACCOUNT ||--o{ GIRO_WAITING_APPLICATION : "has"
    STUDENT_ACCOUNT ||--o{ CLASS_ENROLMENT : "enrolled in"
```

Report shows GIRO waiting applications where the student has no active class enrolment.
