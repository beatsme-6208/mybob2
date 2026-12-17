# Entity Relationship Diagram -- Re-Print GIRO Failure Letter and Create Deposit

**Program:** SPM851 / SPM851CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        int school_number FK
    }
    CLASS {
        string class_number PK
        string class_name
    }
    GIRO_FAILURE {
        string failure_ref PK
        string student_number FK
        string class_number FK
        date schedule_date
        string failure_reason
    }

    STUDENT_ACCOUNT ||--o{ GIRO_FAILURE : "has"
    CLASS ||--o{ GIRO_FAILURE : "linked to"
```

---

## Key Relationships

- Each GIRO failure record links a student, a class, and a schedule date.
- SST819CL prints the failure letter and creates a deposit record for the failed amount.
