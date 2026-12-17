# SPM504 — Misc. Charge Code Header Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    MISC-CHARGE-CODE-HEADER {
        string ChargeCode PK
        string ChargeDescription
        string SchoolCode
        string Status
    }
    MISC-CHARGE-CODE-DETAIL {
        string DetailID PK
        string ChargeCode FK
        string DetailDescription
        decimal Amount
    }

    MISC-CHARGE-CODE-HEADER ||--o{ MISC-CHARGE-CODE-DETAIL : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Misc Charge Code Header | Parent record maintained by SPM504 |
| Misc Charge Code Detail | Child records maintained by SPM520 |

---

### Relationships

- A Charge Code Header has one or more Detail records.
- Headers must exist before Details can be created (maintained in SPM520).

---

### Critical Findings

- SPM504 and SPM520 form a parent-child maintenance pair.
- Interactive maintenance program with SGM580 authority check.
