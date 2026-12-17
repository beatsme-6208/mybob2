# Entity Relationship Diagram -- Cancel Voucher Listing

**Program:** SPM097 / SPM097CL
**Module:** School Payment Management

---

## Overview

The Cancel Voucher Listing report reads cancelled voucher records filtered by cancellation date range. The key entities are the student account, the cancelled voucher record, and the system option table that determines the batch queue.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string school_code
    }
    CANCELLED_VOUCHER {
        string voucher_ref PK
        string student_number FK
        date cancellation_date
        decimal voucher_amount
        string payment_type
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
        string description
    }

    STUDENT_ACCOUNT ||--o{ CANCELLED_VOUCHER : "has"
    SYSTEM_OPTION ||--|| CANCELLED_VOUCHER : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| CANCELLED_VOUCHER | Records of payment vouchers that have been cancelled |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |

---

## Key Relationships

- Each student account may have one or more cancelled voucher records.
- Cancelled voucher records are filtered by cancellation date (From Date to To Date) for the report.
- The batch queue used to submit the report job is retrieved from the System Option table using option code 8228.
