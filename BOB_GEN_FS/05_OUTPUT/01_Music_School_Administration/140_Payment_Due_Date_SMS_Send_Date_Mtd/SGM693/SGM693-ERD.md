# SGM693 — Payment Due Date SMS Send Date Maintenance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    SMS-SEND-DATE-CONFIG {
        string ConfigID PK
        string SchoolCode FK
        date SMSSendDate
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    SCHOOL-MASTER ||--o| SMS-SEND-DATE-CONFIG : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| SMS Send Date Config | Configuration record holding the SMS send date |
| School Master | School owning the configuration |

---

### Relationships

- Each School has an SMS Send Date Config record.
- The send date controls when the SMS reminder batch job is triggered.

---

### Critical Findings

- Maintenance of a configuration record; interactive with SGM580 authority.
- CMD parameter drives operation mode.
- Companion to the SMS batch job for payment due date reminders.
