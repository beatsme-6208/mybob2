# Entity Relationship Diagram -- Print G/L Balance Check List

**Program:** SPM029 / SPM029CL
**Module:** School Payment Management

---

## Overview

The G/L Balance Check List report reconciles school payment sub-ledger totals against General Ledger balances for a given date range. The key entities are the school payment transaction, the General Ledger account, and the system option table.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    PAYMENT_TRANSACTION {
        string transaction_ref PK
        int school_number FK
        string gl_account FK
        date transaction_date_yymmdd
        decimal amount
    }
    GL_ACCOUNT {
        string account_code PK
        string account_name
        decimal balance
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
    }

    SCHOOL ||--o{ PAYMENT_TRANSACTION : "generates"
    GL_ACCOUNT ||--o{ PAYMENT_TRANSACTION : "posted to"
    SYSTEM_OPTION ||--|| PAYMENT_TRANSACTION : "controls batch queue for report"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity generating payment transactions |
| PAYMENT_TRANSACTION | Individual payment record posted to a G/L account; dated in YYMMDD format |
| GL_ACCOUNT | General Ledger account; the report compares sub-ledger totals to G/L balance |
| SYSTEM_OPTION | MENU16 option 8228; provides batch queue name |

---

## Key Relationships

- Payment transactions are associated with a school and posted to a General Ledger account.
- The report aggregates sub-ledger amounts by account and date range, then compares to G/L balances.
- Dates in this program use 6-digit YYMMDD format, distinguishing it from other reports in the module.
