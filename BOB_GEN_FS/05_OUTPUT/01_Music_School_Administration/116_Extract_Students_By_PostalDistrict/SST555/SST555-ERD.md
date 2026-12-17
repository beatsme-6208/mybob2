# SST555 — Extract Students Records By Postal District
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string PostalDistrict
        string SchoolCode
    }
    POSTAL-DISTRICT {
        string PostalCode PK
        string DistrictName
        string Region
    }
    EXTRACT-OUTPUT {
        string RecordID PK
        string StudentNumber FK
        string PostalCode FK
        date ExtractMonth
    }

    POSTAL-DISTRICT ||--o{ STUDENT-MASTER : "groups"
    STUDENT-MASTER ||--o{ EXTRACT-OUTPUT : "included in"
    POSTAL-DISTRICT ||--o{ EXTRACT-OUTPUT : "keyed by"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student records extracted by postal district |
| Postal District | Geographic grouping by postal code |
| Extract Output | Report rows grouped by postal district and filtered by month |

---

### Relationships

- Students are grouped by their Postal District.
- Extract Output rows are keyed by Postal District and date month.

---

### Critical Findings

- Batch-only program; no interactive screen.
- SST555JQ is the actual extraction program submitted as a batch job by SST555CL.
- Date month parameter added 08/08/2012 enables time-based filtering of the extract.
