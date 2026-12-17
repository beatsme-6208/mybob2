# Entity Relationship Diagram -- GIRO Account Confirmation

**Program:** SPM745 / SPM745CL
**Module:** School Payment Management

---

## ERD

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_GIRO_APPLICATION {
        string application_ref PK
        string student_number FK
        int school_number FK
        string status
        date application_date
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }

    SCHOOL ||--o{ STUDENT_GIRO_APPLICATION : "owns"
    STUDENT_ACCOUNT ||--o{ STUDENT_GIRO_APPLICATION : "submits"
```

---

## Key Relationships

- Each GIRO application belongs to one school and one student.
- Confirmation changes the application status to allow bank submission.
