# BNK627 — Cash Deposit Bag Serial No. Enquiry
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
    }

    BANK-MASTER ||--o{ DEPOSIT-BAG-SERIAL-NO : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Bank Master | Bank associated with the serial numbers |
| Deposit Bag Serial Number | Records displayed in the BNK627 subfile enquiry |

---

### Relationships

- A Bank has multiple Deposit Bag Serial Numbers.
- BNK627 provides a read-only subfile view of these records.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- Read-only enquiry; created 26/03/2021 by Chua Ee Shan.
- SCRN2 subfile displays multiple serial number records.
