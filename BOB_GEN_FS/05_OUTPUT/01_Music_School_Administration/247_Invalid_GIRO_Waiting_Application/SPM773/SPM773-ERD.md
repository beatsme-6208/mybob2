# Entity Relationship Diagram -- Invalid GIRO Waiting Application

**Program:** SPM773 / SPM773CL
**Module:** School Payment Management

---

## Overview

The Invalid GIRO Waiting Application function enquires on GIRO waiting account records that have been rejected or flagged as invalid during bank processing.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        int school_number FK
    }
    GIRO_WAITING_ACCOUNT {
        decimal transaction_number PK
        decimal waiting_bank_number FK
        string student_number FK
        string transaction_type
        string status
        string invalid_flag
    }
    BANK {
        decimal bank_number PK
        string bank_name
    }

    STUDENT_ACCOUNT ||--o{ GIRO_WAITING_ACCOUNT : "has"
    BANK ||--o{ GIRO_WAITING_ACCOUNT : "destination for"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| STUDENT_ACCOUNT | Master record for each enrolled student |
| GIRO_WAITING_ACCOUNT | A GIRO application record; this function focuses on those with invalid status |
| BANK | The bank to which the GIRO form was submitted |

---

## Key Relationships

- Each invalid GIRO waiting account record belongs to one student and targets one bank.
- Transaction type '1' (the CLP default) scopes the enquiry to a specific category of GIRO records.
- The default transaction number 99999999 causes the enquiry to show all invalid records rather than a single one.
