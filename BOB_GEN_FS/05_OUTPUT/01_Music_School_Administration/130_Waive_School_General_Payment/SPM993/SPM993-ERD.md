# SPM993 — Waive School General Payment
## Entity Relationship Diagram

---

```mermaid
erDiagram
    GENERAL-PAYMENT-RECORD {
        string PaymentID PK
        string SchoolCode FK
        decimal PaymentAmount
        date PaymentDate
        string Status
        string WaivedBy
        date WaivedDate
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o{ GENERAL-PAYMENT-RECORD : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| General Payment Record | Payment record being waived |
| School Master | School associated with the payment |

---

### Relationships

- A School has multiple General Payment Records.
- Waiver updates the Status and WaivedBy fields of the record.

---

### Critical Findings

- Interactive maintenance program with SGM580 authority.
- Waiver is an irreversible action (payment marked as waived).
- Companion to SPM749 (General Payment Maintenance).
