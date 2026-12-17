# Entity Relationship Diagram -- Re-Print CHQ/GIRO Refund Form

**Program:** SPM564 / SPM564CL
**Module:** School Payment Management

---

## Overview

The Re-Print CHQ/GIRO Refund Form function accesses the refund transaction record for a given student and re-prints the associated refund form. The key entities are the student account, the refund transaction, and the printer configuration.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string school_code
    }
    REFUND_TRANSACTION {
        decimal refund_ref PK
        string student_number FK
        int school_number FK
        string refund_type
        decimal refund_amount
        string status
    }
    SCHOOL {
        int school_number PK
        string school_name
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    STUDENT_ACCOUNT ||--o{ REFUND_TRANSACTION : "has"
    SCHOOL ||--o{ REFUND_TRANSACTION : "owns"
    USER_PROFILE ||--o{ REFUND_TRANSACTION : "authorised staff re-prints"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| REFUND_TRANSACTION | Record of a cheque or GIRO refund issued to a student; type Q, status R |
| SCHOOL | School entity owning the refund transaction |
| USER_PROFILE | School user with access level controlling function availability |

---

## Key Relationships

- Each refund transaction belongs to one student account and one school.
- The refund transaction record is located by reference number during the re-print search.
- Two copies of the refund form are printed for each transaction.
- Only users with a minimum access level of 1 (school module) may use this function.
