# Entity Relationship Diagram -- Print Payment Statement Full Address

**Program:** SPM249 / SPM249CL
**Module:** School Payment Management

---

## Overview

The Print Payment Statement Full Address function retrieves a payment statement by transaction number and prints it with the student's full address. The key entities are the student account (with address), the payment statement transaction, and the system option table.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string address_line1
        string address_line2
        string postal_code
    }
    PAYMENT_STATEMENT {
        decimal transaction_number PK
        string student_number FK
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
| STUDENT_ACCOUNT | Master record including full mailing address for each enrolled student |
| PAYMENT_STATEMENT | A statement of payment activity for a student, identified by transaction number |
| SYSTEM_OPTION | System configuration table (MENU16); option 8228 provides batch queue name |

---

## Key Relationships

- Each payment statement belongs to one student account and is identified by a unique transaction number.
- The student's full address is included in the printed output, distinguishing this from the standard re-print function.
- The batch queue used to submit the print job is retrieved from the System Option table using option code 8228.
