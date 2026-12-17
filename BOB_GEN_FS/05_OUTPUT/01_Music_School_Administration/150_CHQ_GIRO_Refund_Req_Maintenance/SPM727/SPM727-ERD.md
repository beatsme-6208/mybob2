# SPM727 — CHQ/GIRO Refund Request Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    PAYMENT-TRANSACTION {
        string TransactionID PK
        string StudentNumber FK
        decimal Amount
        string TenderType
    }
    CHQ-GIRO-REFUND-REQUEST {
        string RequestID PK
        string TransactionID FK
        string StudentNumber FK
        string RefundType
        decimal RefundAmount
        string BatchNumber
        string RefundStatus
        date RequestDate
    }

    STUDENT-MASTER ||--o{ PAYMENT-TRANSACTION : "has"
    PAYMENT-TRANSACTION ||--o| CHQ-GIRO-REFUND-REQUEST : "refunded via"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student receiving the refund |
| Payment Transaction | Original payment transaction being refunded |
| CHQ/GIRO Refund Request | Refund request record maintained by SPM727 |

---

### Relationships

- A Student has Payment Transactions.
- A Payment Transaction may have a CHQ/GIRO Refund Request.
- BCH# (batch number) groups refund requests for processing.

---

### Critical Findings

- REFTXN, RSTS ('R'), and BCH# are the key parameters.
- SGM580 authority required.
- Supports both CHQ (cheque) and GIRO refund types.
