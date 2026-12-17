# SGM631 — Payment Statement Generation Date Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STATEMENT-GENERATION-CONFIG {
        string ConfigID PK
        string SchoolCode FK
        date GenerationDate
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o| STATEMENT-GENERATION-CONFIG : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Statement Generation Config | Configuration record holding the payment statement generation date |
| School Master | School owning the configuration |

---

### Relationships

- Each School has a Statement Generation Config record.
- The generation date in the config controls when the payment statement batch runs.

---

### Critical Findings

- Maintenance of a configuration record; interactive with SGM580 authority.
- CMD parameter drives operation mode.
