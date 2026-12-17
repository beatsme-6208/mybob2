# SPM101 — Void Old and Create New Outstanding Deposit
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    OUTSTANDING-DEPOSIT {
        string DepositID PK
        string StudentNumber FK
        decimal DepositAmount
        date DepositDate
        string Status
        string ReplacedBy
    }

    STUDENT-MASTER ||--o{ OUTSTANDING-DEPOSIT : "has"
    OUTSTANDING-DEPOSIT ||--o| OUTSTANDING-DEPOSIT : "replaced by"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student associated with the deposit |
| Outstanding Deposit | Deposit record being voided and replaced |

---

### Relationships

- A Student has Outstanding Deposit records.
- An old deposit is voided and a new deposit is created as its replacement.
- The void and create are performed as a single transaction.

---

### Critical Findings

- Void-and-replace is a two-step atomic transaction.
- CMD parameter drives operation mode.
- SGM580 authority required.
