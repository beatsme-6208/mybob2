# Entity Relationship Diagram -- Print School GST Discrepancy Check List

**Program:** SPM836 / SPM836CL
**Module:** School Payment Management

---

## Overview

The GST Discrepancy Check List report reads payment transaction records and compares the recorded GST against the expected GST for a given rate code and date range. Discrepant records are listed for correction.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PAYMENT_TRANSACTION {
        string transaction_ref PK
        string student_number FK
        int school_number FK
        date transaction_date
        decimal gross_amount
        decimal gst_recorded
        int gst_code FK
    }
    GST_RATE {
        int gst_code PK
        decimal gst_rate
        string description
    }
    SCHOOL {
        int school_number PK
        string school_name
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
    }

    GST_RATE ||--o{ PAYMENT_TRANSACTION : "applied to"
    SCHOOL ||--o{ PAYMENT_TRANSACTION : "owns"
    SYSTEM_OPTION ||--|| PAYMENT_TRANSACTION : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| PAYMENT_TRANSACTION | School payment transaction with recorded GST amount |
| GST_RATE | GST rate code and percentage; the check compares recorded vs expected amounts |
| SCHOOL | School owning the payment transactions |
| SYSTEM_OPTION | MENU16 option 8228; provides batch queue name |

---

## Key Relationships

- Each payment transaction references a GST rate code.
- The report compares the recorded GST amount against what the rate code requires for each transaction in the date range.
- Transactions where these amounts differ are flagged as discrepancies.
