# Entity Relationship Diagram -- Print Payment Statement

**Program:** SPM779 / SPM779CL
**Module:** School Payment Management

---

## Overview

The Print Payment Statement function retrieves a payment statement by transaction number and prints it. The key entities are the student account, the payment statement transaction, and the system option table for batch queue configuration.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string school_code
    }
    PAYMENT_STATEMENT {
        decimal transaction_number PK
        string student_number FK
        int name_reference
        date statement_date
        decimal total_amount
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
        string description
    }

    STUDENT_ACCOUNT ||--o{ PAYMENT_STATEMENT : "has"
    SYSTEM_OPTION ||--|| PAYMENT_STATEMENT : "controls batch queue for print"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| PAYMENT_STATEMENT | A statement of payment activity for a student, identified by transaction number |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |

---

## Key Relationships

- Each payment statement belongs to one student account and is identified by a unique transaction number.
- The page range (From Page / To Page) narrows the printed output but does not affect the statement record itself.
- The batch queue used to submit the print job is retrieved from the System Option table using option code 8228.
