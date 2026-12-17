# Entity Relationship Diagram -- Confirm Student GIRO Class Payment

**Program:** SPM536 / SPM536CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_GIRO_CLASS_PAYMENT {
        string payment_ref PK
        string student_number FK
        int school_number FK
        string class_code FK
        string confirmation_status
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }
    CLASS {
        string class_code PK
        string class_name
    }

    SCHOOL ||--o{ STUDENT_GIRO_CLASS_PAYMENT : "owns"
    STUDENT_ACCOUNT ||--o{ STUDENT_GIRO_CLASS_PAYMENT : "has"
    CLASS ||--o{ STUDENT_GIRO_CLASS_PAYMENT : "associated with"
```

---

## Key Relationships

- Each GIRO class payment record links a student to a class fee deduction.
- Confirmation changes the status to allow GIRO deduction to proceed.
