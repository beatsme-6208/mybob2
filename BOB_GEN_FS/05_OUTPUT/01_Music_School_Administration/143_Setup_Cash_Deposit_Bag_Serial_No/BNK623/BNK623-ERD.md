# BNK623 — Setup Cash Deposit Bag Serial No.
## Entity Relationship Diagram

---

```mermaid
erDiagram
    BANK-MASTER {
        string BankCode PK
        string BankName
    }
    DEPOSIT-BAG-SERIAL-NO {
        string SerialNumber PK
        string BankCode FK
        date SetupDate
        string Status
        string SetupBy
    }

    BANK-MASTER ||--o{ DEPOSIT-BAG-SERIAL-NO : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Bank Master | Bank for which serial numbers are being set up |
| Deposit Bag Serial Number | Initial serial number records created by BNK623 |

---

### Relationships

- A Bank has multiple Deposit Bag Serial Numbers.
- BNK623 creates the initial set of serial numbers for a bank.

---

### Critical Findings

- Created 26/11/2020 by Chua Ee Shan.
- Dedicated banking auth (not SGM580).
- Setup is the initial creation step; changes via BNK624 (S144), voids via BNK624v (S145).
