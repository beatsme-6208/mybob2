# Entity Relationship Diagram -- School Refund Transaction Listing

**Program:** SPM859 / SPM859CL
**Module:** School Payment Management

---

## Overview

The School Refund Transaction Listing report reads refund transaction records filtered by date range and transaction type. A temporary work file (WRKDLC) is used for concurrent session isolation.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    REFUND_TRANSACTION {
        string transaction_ref PK
        int school_number FK
        string student_number FK
        date refund_date
        string transaction_type
        decimal refund_amount
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
    }
    WORK_FILE_MEMBER {
        string member_name PK
        string session_id
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
    }

    SCHOOL ||--o{ REFUND_TRANSACTION : "owns"
    STUDENT_ACCOUNT ||--o{ REFUND_TRANSACTION : "has"
    WORK_FILE_MEMBER ||--|| REFUND_TRANSACTION : "isolates session data for"
    SYSTEM_OPTION ||--|| REFUND_TRANSACTION : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity owning the refund transactions |
| REFUND_TRANSACTION | Record of a refund issued to a student |
| STUDENT_ACCOUNT | Master record for each enrolled student |
| WORK_FILE_MEMBER | Temporary WRKDLC member allocated per session via MBRGET/ADDMBR |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |

---

## Key Relationships

- Each refund transaction belongs to one school and one student account.
- Refund transactions are filtered by date range and transaction type for the report.
- A unique work file member is allocated per session to prevent data collision between concurrent users.
- The batch queue used to submit the report job is retrieved from the System Option table using option code 8228.
