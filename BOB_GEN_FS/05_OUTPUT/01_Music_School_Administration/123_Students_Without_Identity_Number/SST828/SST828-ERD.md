# SST828 — List of Students Without Identity Number
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string IdentityNumber
        string StoreCode
    }
    STORE-MASTER {
        string StoreCode PK
        string StoreName
    }

    STORE-MASTER ||--o{ STUDENT-MASTER : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Students checked for identity number; filtered by STR# |
| Store Master | Store filtered by STR# parameter |

---

### Relationships

- Students are associated with a Store.
- Report lists only students where IdentityNumber is blank or missing.

---

### Critical Findings

- Batch-only program; no interactive screen.
- STR# (3-digit) is the key filter parameter.
