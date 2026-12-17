# BNK624 (mode U) — Change Cash Deposit Bag Serial No.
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
        string OldSerialNumber
        date ChangedDate
        string Status
        string ChangedBy
    }

    BANK-MASTER ||--o{ DEPOSIT-BAG-SERIAL-NO : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Bank Master | Bank associated with the serial number |
| Deposit Bag Serial Number | Record being changed |

---

### Relationships

- A Bank has multiple Deposit Bag Serial Numbers.
- BNK624 (mode U) updates an existing serial number record.

---

### Critical Findings

- Same BNK624CL program as S145 (mode V); TYPE parameter controls mode.
- TYPE='U' activates change mode; TYPE='V' activates void mode.
- Created 24/11/2020 by Chua Ee Shan.
