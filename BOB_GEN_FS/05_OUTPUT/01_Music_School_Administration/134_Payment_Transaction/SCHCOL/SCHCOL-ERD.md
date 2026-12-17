# SCHCOL — Payment Transaction
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    STUDENT-ACCOUNT {
        string AccountID PK
        string StudentNumber FK
        decimal Balance
    }
    PAYMENT-TRANSACTION {
        string TransactionID PK
        string AccountID FK
        decimal Amount
        string TenderType
        date TransactionDate
        string SchoolCode
    }
    GST-AUDIT-RECORD {
        string AuditID PK
        string TransactionID FK
        decimal GSTAmount
        string IncomeType
    }

    STUDENT-MASTER ||--o| STUDENT-ACCOUNT : "has"
    STUDENT-ACCOUNT ||--o{ PAYMENT-TRANSACTION : "receives"
    PAYMENT-TRANSACTION ||--o| GST-AUDIT-RECORD : "generates"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student making the payment |
| Student Account | Account receiving the payment |
| Payment Transaction | The payment transaction recorded |
| GST Audit Record | Audit record created by SPM577CL for other income |

---

### Relationships

- A Student has an Account.
- Payment Transactions are recorded against the Account.
- For school other income, GST Audit Records are generated via SPM577CL.

---

### Critical Findings

- Key modification on 02/12/2008: SPM577CL replaced direct SPM577 call for GST audit.
- Main payment collection entry point for the school.
