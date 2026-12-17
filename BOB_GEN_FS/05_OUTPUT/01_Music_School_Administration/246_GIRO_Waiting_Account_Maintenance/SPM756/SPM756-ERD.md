# Entity Relationship Diagram -- GIRO Waiting Account Maintenance

**Program:** SPM756 / SPM756CL
**Module:** School Payment Management

---

## Overview

The GIRO Waiting Account Maintenance function manages GIRO waiting account records for student GIRO applications pending bank submission. Each record identifies a student transaction awaiting bank processing.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        int school_number FK
    }
    GIRO_WAITING_ACCOUNT {
        decimal transaction_number PK
        decimal waiting_bank_number FK
        string student_number FK
        int source_code
        string flag
        string status
    }
    BANK {
        decimal bank_number PK
        string bank_name
    }

    STUDENT_ACCOUNT ||--o{ GIRO_WAITING_ACCOUNT : "has pending"
    BANK ||--o{ GIRO_WAITING_ACCOUNT : "destination for"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| GIRO_WAITING_ACCOUNT | A GIRO application record pending submission to the bank |
| BANK | The bank to which the GIRO form will be submitted |

---

## Key Relationships

- Each GIRO waiting account record belongs to one student and targets one bank.
- The status and flag fields track the processing state of the application.
- The source code identifies how the application was submitted.
