# ARR768 — Voucher No. Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    VOUCHER-HEADER {
        string VoucherNumber PK
        string VoucherType
        date VoucherDate
        string Status
    }
    AR-TRANSACTION-DETAIL {
        string DetailID PK
        string VoucherNumber FK
        decimal Amount
        string TransactionType
    }
    USER-RECORD {
        string UserID PK
        string AccessLevel
    }

    VOUCHER-HEADER ||--o{ AR-TRANSACTION-DETAIL : "linked to"
    USER-RECORD ||--o| VOUCHER-HEADER : "controls access"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Voucher Header (VOCHDR) | A/R voucher number header record |
| A/R Transaction Detail (FARDETLLE) | Detail record linked to the voucher |
| User Record (ARRUSR) | User access control record |

---

### Relationships

- A Voucher Header is linked to one or more A/R Transaction Detail records.
- User access is controlled via the ARRUSR file.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- FARDETLLB and FARDETLLE are logical files over RARDETL (renamed DETLE).
- ARRUSR provides user-level access control within the program.
