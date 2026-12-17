# SPM630 — School AP Re-application
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    SCHOOL-AP-RECORD {
        string APRecordID PK
        string StudentNumber FK
        decimal APAmount
        string Status
    }
    AP-REAPPLICATION {
        string ReapplicationID PK
        string APRecordID FK
        string StudentNumber FK
        date ReapplicationDate
        string RequestedBy
        string Status
    }

    STUDENT-MASTER ||--o{ SCHOOL-AP-RECORD : "has"
    SCHOOL-AP-RECORD ||--o| AP-REAPPLICATION : "re-applied via"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student associated with the AP re-application |
| School AP Record | AP record being re-applied |
| AP Re-application | Re-application request record created by SPM630 |

---

### Relationships

- A Student has AP Records.
- An AP Record may have an AP Re-application request.
- Re-application is a two-screen process creating the AP Re-application record.

---

### Critical Findings

- Two-screen maintenance pattern.
- SGM580 authority required.
- Previously documented in an earlier session; full 4 docs generated for S149.
