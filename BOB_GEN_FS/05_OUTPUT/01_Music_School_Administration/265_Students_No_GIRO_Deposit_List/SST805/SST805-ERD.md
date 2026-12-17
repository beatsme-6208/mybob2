# Entity Relationship Diagram -- Students With No GIRO or Deposit Listing

**Program:** SST805 / SST805CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    SCHOOL { int school_number PK }
    STUDENT_ACCOUNT {
        string student_number PK
        int school_number FK
        string giro_status
        string deposit_status
    }

    SCHOOL ||--o{ STUDENT_ACCOUNT : "enrols"
```

Report identifies students at the specified school/institution where both GIRO status and deposit status are absent as of the reference date.
