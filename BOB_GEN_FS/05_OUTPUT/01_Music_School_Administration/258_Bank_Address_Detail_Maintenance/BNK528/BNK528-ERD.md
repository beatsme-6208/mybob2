# Entity Relationship Diagram -- Bank Address Detail Maintenance

**Program:** BNK528 / BNK528CL
**Module:** Finance / Banking

---

## ERD

```mermaid
erDiagram
    BANK {
        string bank_code PK
        string bank_name
    }
    BANK_ADDRESS {
        string bank_code FK
        string address_line1
        string address_line2
        string postal_code
        string country
    }
    BANK_USER {
        string user_id PK
        string bank_code FK
        string access_level
    }

    BANK ||--|| BANK_ADDRESS : "has"
    BANK_USER ||--o{ BANK_ADDRESS : "authorised staff maintains"
```

---

## Key Relationships

- Each bank has one address record maintained through this function.
- Access requires the user to be a registered bank user (BNK500 CMD='7').
