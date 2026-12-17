# SPM157 — Active Student Other Member Expiry Date List
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
        string Status
    }
    OTHER-MEMBER-RECORD {
        string MemberRecordID PK
        string StudentNumber FK
        date ExpiryDate
        string MemberType
    }
    WORK-FILE {
        string MemberName PK
    }

    STUDENT-MASTER ||--o{ OTHER-MEMBER-RECORD : "holds"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Active students in the report |
| Other Member Record | Membership record with expiry date |
| Work File | MBR1 work file member used for report output |

---

### Relationships

- Each active Student may have an Other Member Record with an expiry date.
- The report lists students whose expiry date meets the selection criteria.

---

### Critical Findings

- Interactive front-end (SPM157) followed by batch submission pattern.
- MBR1 work file allocated before the interactive screen.
