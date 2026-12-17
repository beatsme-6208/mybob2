# Entity Relationship Diagram -- Mass Submission of GIRO Forms to Bank

**Program:** SPM755 / SPM755CL
**Module:** School Payment Management

---

## Overview

The Mass Submission of GIRO Forms to Bank function processes all pending GIRO waiting account records for a school, submitting them to the bank in bulk.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        int school_number FK
    }
    GIRO_WAITING_ACCOUNT {
        decimal transaction_number PK
        decimal waiting_bank_number FK
        string student_number FK
        int school_number FK
        string status
    }
    BANK {
        decimal bank_number PK
        string bank_name
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    SCHOOL ||--o{ GIRO_WAITING_ACCOUNT : "owns"
    STUDENT_ACCOUNT ||--o{ GIRO_WAITING_ACCOUNT : "has"
    BANK ||--o{ GIRO_WAITING_ACCOUNT : "receives"
    USER_PROFILE ||--o{ GIRO_WAITING_ACCOUNT : "authorised staff submits"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity whose pending GIRO applications are submitted |
| STUDENT_ACCOUNT | Student with a pending GIRO application |
| GIRO_WAITING_ACCOUNT | A GIRO application record pending bank submission |
| BANK | The bank receiving the submitted GIRO forms |
| USER_PROFILE | School user with access level 1 (minimum) required |

---

## Key Relationships

- The mass submission processes all GIRO waiting account records for the user's school.
- Each record identifies a student and a target bank.
- After submission, the status of each waiting account record is updated to reflect the submission.
