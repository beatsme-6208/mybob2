# BNK624 (mode V) — Void Cash Deposit Bag Serial No.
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
        date VoidedDate
        string Status
        string VoidedBy
    }

    BANK-MASTER ||--o{ DEPOSIT-BAG-SERIAL-NO : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Bank Master | Bank associated with the serial number |
| Deposit Bag Serial Number | Record being voided |

---

### Relationships

- A Bank has multiple Deposit Bag Serial Numbers.
- BNK624 (mode V) marks a serial number record as void.

---

### Critical Findings

- Same BNK624CL program as S144 (mode U); TYPE parameter controls mode.
- TYPE='V' activates void mode; TYPE='U' activates change mode.
- Void operation is typically irreversible.
