# SST856 — Print Student With Invalid Mobile List
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string MobileNumber
        string SchoolCode
        string StoreCode
    }
    STORE-MASTER {
        string StoreCode PK
        string StoreName
    }

    STORE-MASTER ||--o{ STUDENT-MASTER : "has students"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Students with mobile numbers checked for validity |
| Store Master | Store filtered by STR# parameter |

---

### Relationships

- Students are associated with a Store via the STR# parameter.
- The report lists only students where the mobile number fails the validity check.

---

### Critical Findings

- Batch-only program; no interactive screen.
- Mobile validity check logic is internal to SST856 RPG.
