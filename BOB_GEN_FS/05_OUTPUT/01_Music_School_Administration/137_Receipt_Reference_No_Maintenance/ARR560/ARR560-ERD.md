# ARR560 — Receipt Reference No. Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    RECEIPT-REFERENCE {
        string ReferenceNumber PK
        string ReceiptType
        date IssueDate
        string SchoolCode
        string Status
    }
    PAYMENT-RECEIPT {
        string ReceiptID PK
        string ReferenceNumber FK
        decimal Amount
        date ReceiptDate
    }

    RECEIPT-REFERENCE ||--o{ PAYMENT-RECEIPT : "identifies"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Receipt Reference | A/R receipt reference number record maintained by ARR560 |
| Payment Receipt | Payment receipt linked to the reference number |

---

### Relationships

- Each Receipt Reference may identify multiple Payment Receipts.
- Reference numbers provide human-readable identifiers for receipts.

---

### Critical Findings

- NO CLP wrapper - direct RPG call.
- Created 20/09/2010, amended 27/09/2010 by Chua Ee Shan.
