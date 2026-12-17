# SST834 — Student Contact Purification List
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
    }
    STUDENT-CONTACT {
        string ContactID PK
        string StudentNumber FK
        string ContactType
        string ContactValue
        string QualityStatus
    }

    STUDENT-MASTER ||--o{ STUDENT-CONTACT : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Students whose contacts are evaluated for data quality |
| Student Contact | Contact record evaluated; QualityStatus identifies issues |

---

### Relationships

- A Student has multiple Contact records.
- The report lists Contacts flagged for purification.

---

### Critical Findings

- Batch-only program; no interactive screen.
- Purification criteria are internal to the SST834 RPG and not confirmed from staged source.
