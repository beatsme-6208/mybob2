# Entity Relationship Diagram -- eDDA Confirmed By School Listing

**Program:** SPM892 / SPM892CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    EDDA_RECORD {
        string edda_ref PK
        int school_number FK
        string student_number FK
        int period_yyyymm
        string confirmation_status
    }
    STUDENT_ACCOUNT { string student_number PK }

    SCHOOL ||--o{ EDDA_RECORD : "confirms"
    STUDENT_ACCOUNT ||--o{ EDDA_RECORD : "has"
```

The report lists eDDA records confirmed by the school for the specified period (PDMY = YYYYMM).
