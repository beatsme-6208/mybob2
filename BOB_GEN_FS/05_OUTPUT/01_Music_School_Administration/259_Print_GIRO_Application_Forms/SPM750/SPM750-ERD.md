# Entity Relationship Diagram -- Print GIRO Application Forms

**Program:** SPM750 / SPM750CL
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
        string bank_account
        string status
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

- Each GIRO application form belongs to one school and one student.
- Printing is initiated per selected application record from the subfile.
