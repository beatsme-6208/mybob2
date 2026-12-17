# SPM621 — Update Bounced Cheque
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    CHEQUE-PAYMENT-RECORD {
        string PaymentID PK
        string StudentNumber FK
        decimal ChequeAmount
        date ChequeDate
        string ChequeReference
        string Status
    }
    STUDENT-OUTSTANDING-BALANCE {
        string BalanceID PK
        string StudentNumber FK
        decimal OutstandingAmount
    }
    BOUNCED-CHEQUE-JOB {
        string JobID PK
        string PaymentID FK
        datetime SubmittedAt
        string Queue
    }

    STUDENT-MASTER ||--o{ CHEQUE-PAYMENT-RECORD : "has"
    STUDENT-MASTER ||--o| STUDENT-OUTSTANDING-BALANCE : "carries"
    CHEQUE-PAYMENT-RECORD ||--o| BOUNCED-CHEQUE-JOB : "triggers"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose cheque payment bounced |
| Cheque Payment Record | The cheque payment record being marked as bounced |
| Student Outstanding Balance | Updated as a consequence of the bounce |
| Bounced Cheque Job | Batch job submitted for bounce processing |

---

### Relationships

- A Student has Cheque Payment Records.
- A bounced cheque triggers a Bounced Cheque Job for batch processing.
- Student Outstanding Balance is updated after bounce processing.

---

### Critical Findings

- Job queue variables RUNQ and CTLQS in CLP drive batch submission.
- Interactive screen followed by batch processing pattern.
