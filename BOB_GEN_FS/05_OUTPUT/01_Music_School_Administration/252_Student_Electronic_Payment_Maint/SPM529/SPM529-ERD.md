# Entity Relationship Diagram -- Student Electronic Payment Maintenance

**Program:** SPM529 / SPM529CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_ELECTRONIC_PAYMENT {
        string student_number PK
        int school_number FK
        string payment_method
        string bank_account
        string status
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }

    SCHOOL ||--o{ STUDENT_ELECTRONIC_PAYMENT : "owns"
    STUDENT_ACCOUNT ||--|| STUDENT_ELECTRONIC_PAYMENT : "has"
```

---

## Key Relationships

- Each student electronic payment record belongs to one school.
- Maintenance is scoped to the user's authorised school only.
