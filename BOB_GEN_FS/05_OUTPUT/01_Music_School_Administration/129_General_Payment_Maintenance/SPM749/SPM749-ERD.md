# SPM749 — General Payment Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    GENERAL-PAYMENT-RECORD {
        string PaymentID PK
        string StudentNumber FK
        string SchoolCode
        decimal PaymentAmount
        date PaymentDate
        string Status
        string AuthorityLevel
        string VoidedBy
    }
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }

    STUDENT-MASTER ||--o{ GENERAL-PAYMENT-RECORD : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| General Payment Record | Payment record maintained by SPM749 |
| Student Master | Student associated with the payment |

---

### Relationships

- A Student has one or more General Payment Records.
- Records created/voided by higher authority are protected (*IN53 on).

---

### Critical Findings

- NO CLP wrapper - SPM749 is called directly as an RPG program.
- *IN53 indicator is the key security control for authority-level protection.
- Higher authority records are view-only for lower authority users.
