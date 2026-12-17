# Entity Relationship Diagram -- Write-Off Bad Debt Listing

**Program:** SPM700 / SPM700CL
**Module:** School Payment Management

---

## Overview

The Write-Off Bad Debt Listing report reads bad debt write-off records filtered by date range. The key entities involved are the student account, the write-off transaction record, and the system option table used to determine the batch queue.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string school_code
    }
    BAD_DEBT_WRITEOFF {
        string writeoff_ref PK
        string student_number FK
        date writeoff_date
        decimal writeoff_amount
        string school_code
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
        string description
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    STUDENT_ACCOUNT ||--o{ BAD_DEBT_WRITEOFF : "written off as"
    USER_PROFILE ||--o{ BAD_DEBT_WRITEOFF : "authorised staff views"
    SYSTEM_OPTION ||--|| BAD_DEBT_WRITEOFF : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| BAD_DEBT_WRITEOFF | Records of student balances written off as uncollectable |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |
| USER_PROFILE | School user with access level controlling function availability |

---

## Key Relationships

- Each student account may have one or more bad debt write-off records over time.
- Write-off records are filtered by write-off date (From Date to To Date) for the report.
- The batch queue used to submit the report job is retrieved from the System Option table using option code 8228.
- Only users with a minimum access level of 1 (school module) may run this report.
