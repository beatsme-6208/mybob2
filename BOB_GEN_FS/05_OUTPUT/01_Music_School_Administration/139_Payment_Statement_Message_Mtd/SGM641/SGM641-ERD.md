# SGM641 — Payment Statement Message Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    PAYMENT-STATEMENT-MESSAGE {
        string MessageID PK
        string SchoolCode FK
        string MessageText
        date EffectiveDate
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o{ PAYMENT-STATEMENT-MESSAGE : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Payment Statement Message | Message text record printed on payment statements |
| School Master | School owning the message |

---

### Relationships

- A School may have one or more Payment Statement Messages.
- Messages are printed on payment statement output for the school.

---

### Critical Findings

- PRTCT flag ('N' default) controls editability.
- Created 27/04/2005 by TAYLH.
