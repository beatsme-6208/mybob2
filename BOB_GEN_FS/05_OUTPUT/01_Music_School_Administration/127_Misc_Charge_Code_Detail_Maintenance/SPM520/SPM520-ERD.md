# SPM520 — Misc. Charge Code Detail Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    MISC-CHARGE-CODE-HEADER {
        string ChargeCode PK
        string ChargeDescription
        string Status
    }
    MISC-CHARGE-CODE-DETAIL {
        string DetailID PK
        string ChargeCode FK
        string DetailDescription
        decimal Amount
        string ApplicableType
    }

    MISC-CHARGE-CODE-HEADER ||--o{ MISC-CHARGE-CODE-DETAIL : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Misc Charge Code Header | Parent record (maintained in SPM504) |
| Misc Charge Code Detail | Detail record maintained by SPM520 |

---

### Relationships

- Each Detail record references a Header.
- A Header must exist before a Detail can be created.

---

### Critical Findings

- Companion to SPM504 (header maintenance).
- Detail records define the actual charge amounts and types.
