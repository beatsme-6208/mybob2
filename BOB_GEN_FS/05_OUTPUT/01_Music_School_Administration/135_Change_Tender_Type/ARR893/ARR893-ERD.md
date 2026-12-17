# ARR893 — Change Tender Type
## Entity Relationship Diagram

---

```mermaid
erDiagram
    PAYMENT-TRANSACTION {
        string TransactionID PK
        string TenderType
        decimal Amount
        date TransactionDate
    }
    BANK-DEPOSIT-HEADER {
        string DepositHeaderID PK
        string TransactionID FK
        date DepositDate
        string DrawerStatus
    }
    BANK-DEPOSIT-DETAIL {
        string DepositDetailID PK
        string DepositHeaderID FK
        string TenderType
        decimal Amount
    }

    PAYMENT-TRANSACTION ||--o| BANK-DEPOSIT-HEADER : "generates when closed"
    BANK-DEPOSIT-HEADER ||--o{ BANK-DEPOSIT-DETAIL : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Payment Transaction | Transaction whose tender type is changed |
| Bank Deposit Header (BNKDPH) | New bank deposit header created when drawer is closed |
| Bank Deposit Detail (BNKDPD) | New bank deposit detail created when drawer is closed |

---

### Relationships

- When drawer is 'C' (Closed), changing tender type creates a Bank Deposit Header.
- The Bank Deposit Header has associated Detail records.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- Drawer 'C' status is the key conditional driving bank deposit file updates.
- Modified 02/06/1998 by Chua Ee Shan; program structure reorganised.
