# SGM608 — Administration Charge Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    ADMINISTRATION-CHARGE {
        string ChargeID PK
        string SchoolCode FK
        string ChargeType
        decimal ChargeAmount
        date EffectiveDate
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o{ ADMINISTRATION-CHARGE : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Administration Charge | Charge record maintained by SGM608 |
| School Master | School owning the administration charge |

---

### Relationships

- A School has multiple Administration Charges.
- CMD parameter drives add/change/delete operations.

---

### Critical Findings

- Interactive maintenance; CMD parameter controls operation mode.
- SGM580 authority required.
