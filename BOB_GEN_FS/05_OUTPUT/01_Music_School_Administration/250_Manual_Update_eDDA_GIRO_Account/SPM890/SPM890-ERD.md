# Entity Relationship Diagram -- Manual Update eDDA GIRO Account

**Program:** SPM890 / SPM890CL
**Module:** School Payment Management

---

## Overview

The Manual Update eDDA GIRO Account function allows authorised staff to directly update eDDA records for student GIRO accounts within their school when the automated upload is unavailable.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_GIRO_ACCOUNT {
        string student_number PK
        int school_number FK
        string bank_account_number
        string edda_status
        date edda_date
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    SCHOOL ||--o{ STUDENT_GIRO_ACCOUNT : "owns"
    STUDENT_ACCOUNT ||--|| STUDENT_GIRO_ACCOUNT : "has"
    USER_PROFILE ||--o{ STUDENT_GIRO_ACCOUNT : "authorised staff updates"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity whose eDDA GIRO records are maintained |
| STUDENT_GIRO_ACCOUNT | eDDA GIRO account record for a student; manually updated via this function |
| STUDENT_ACCOUNT | Master student record |
| USER_PROFILE | School user with access level 1 (minimum) required |

---

## Key Relationships

- Each student GIRO account belongs to one school and one student.
- The user's school number (from authorisation) scopes all updates to their school.
- Manual updates are used when the automated eDDA upload (SPM887) cannot process the records.
