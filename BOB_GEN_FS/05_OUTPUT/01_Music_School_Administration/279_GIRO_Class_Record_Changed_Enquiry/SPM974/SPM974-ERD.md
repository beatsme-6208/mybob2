# Entity Relationship Diagram -- GIRO Class Record Changed Enquiry

**Program:** SPM974 / SPM974CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_CLASS_RECORD {
        string record_ref PK
        string student_number FK
        string class_code FK
        date changed_date
        string changed_by
        string change_type
    }
    STUDENT_ACCOUNT { string student_number PK }
    CLASS { string class_code PK }

    STUDENT_ACCOUNT ||--o{ GIRO_CLASS_RECORD : "linked to"
    CLASS ||--o{ GIRO_CLASS_RECORD : "linked to"
```

The enquiry shows GIRO class records with a change history entry, allowing audit of modifications.
