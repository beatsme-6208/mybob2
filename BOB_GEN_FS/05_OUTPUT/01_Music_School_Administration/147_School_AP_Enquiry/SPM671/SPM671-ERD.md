# SPM671 — School AP Enquiry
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
        string APType
        decimal APAmount
        date APDate
        string Status
    }

    STUDENT-MASTER ||--o{ SCHOOL-AP-RECORD : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose AP records are being enquired |
| School AP Record | Accounts Payable records displayed in the enquiry |

---

### Relationships

- A Student has multiple School AP Records.
- SPM671 provides read-only display of AP records, optionally pre-filtered by STUDN and TYPE.

---

### Critical Findings

- Amendment 19/02/2003 added STUDN and TYPE parameters to allow programmatic invocation.
- Read-only enquiry; created by TeeCH.
