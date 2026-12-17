# Entity Relationship Diagram -- Batch Upload eDDA From IDEAL

**Program:** SPM887 / SPM887CL
**Module:** School Payment Management

---

## Overview

The Batch Upload eDDA From IDEAL function processes return data from the IDEAL bank system, updating the eDDA (electronic Direct Debit Authorisation) records for student GIRO accounts. The key entities are the student GIRO account and the eDDA record from the bank return file.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_GIRO_ACCOUNT {
        string student_number PK
        int school_number FK
        string bank_account_number
        string edda_status
    }
    EDDA_RETURN_RECORD {
        string record_ref PK
        string student_number FK
        date creation_date
        string edda_result
        string bank_code
    }
    SCHOOL {
        int school_number PK
        string school_name
    }

    STUDENT_GIRO_ACCOUNT ||--o{ EDDA_RETURN_RECORD : "updated by"
    SCHOOL ||--o{ STUDENT_GIRO_ACCOUNT : "owns"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_GIRO_ACCOUNT | Student GIRO account record updated by the eDDA return file |
| EDDA_RETURN_RECORD | A record from the IDEAL eDDA return file, identified by creation date |
| SCHOOL | School owning the student GIRO accounts |

---

## Key Relationships

- Each eDDA return record corresponds to a student GIRO account.
- The creation date (IDATE) identifies the batch of return records to process.
- Processing updates the eDDA status of the matching student GIRO account records.
