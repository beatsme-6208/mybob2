# Entity Relationship Diagram -- GIRO Termination Form Printing

**Program:** SPM760 / SPM760CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    STUDENT_GIRO_TERMINATION {
        string termination_ref PK
        string student_number FK
        int school_number FK
        date termination_date
        string status
    }
    STUDENT_ACCOUNT { string student_number PK }

    SCHOOL ||--o{ STUDENT_GIRO_TERMINATION : "owns"
    STUDENT_ACCOUNT ||--o{ STUDENT_GIRO_TERMINATION : "has"
```

Each selected GIRO termination record generates a printed termination form via SPM761CL.
