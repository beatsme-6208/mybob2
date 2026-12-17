# VOC502 — Yamaha Voucher Issue Entry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    POS-TRANSACTION-HEADER {
        string POSHeaderID PK
        string StoreCode FK
        decimal TransactionAmount
        date TransactionDate
    }
    VOUCHER-HEADER {
        string VoucherNumber PK
        string POSHeaderID FK
        decimal VoucherAmount
        date IssueDate
        string IssuedBy
    }
    AR-TRANSACTION-DETAIL {
        string DetailID PK
        string VoucherNumber FK
        decimal Amount
    }

    POS-TRANSACTION-HEADER ||--o| VOUCHER-HEADER : "generates"
    VOUCHER-HEADER ||--o| AR-TRANSACTION-DETAIL : "linked to"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| POS Transaction Header | POS transaction against which the voucher is issued |
| Voucher Header (VOCHDR) | Voucher record created on issue |
| A/R Transaction Detail (FARDETLLE) | A/R detail linked to the voucher |

---

### Relationships

- A POS Transaction Header generates one Voucher Header.
- The Voucher Header is linked to an A/R Transaction Detail.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- POSHDRL1 is the logical file used to browse POS headers.
- MENUCTL provides menu-level access control.
