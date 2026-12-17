# Entity Relationship Diagram -- Bounced Cheque Listing

**Program:** SPM720 / SPM720CL
**Module:** School Payment Management

---

## Overview

The Bounced Cheque Listing report reads bounced cheque transaction records filtered by date range. The key entities are the student account, the bounced cheque transaction, and the system option table that determines the batch queue.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string school_code
    }
    BOUNCED_CHEQUE {
        string transaction_ref PK
        string student_number FK
        date bounce_date
        decimal cheque_amount
        string cheque_number
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
        string description
    }

    STUDENT_ACCOUNT ||--o{ BOUNCED_CHEQUE : "has"
    SYSTEM_OPTION ||--|| BOUNCED_CHEQUE : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| BOUNCED_CHEQUE | Records of cheque payments returned unpaid by the bank |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |

---

## Key Relationships

- Each student account may have one or more bounced cheque records over time.
- Bounced cheque records are filtered by bounce date (From Date to To Date) for the report.
- The batch queue used to submit the report job is retrieved from the System Option table using option code 8228.
