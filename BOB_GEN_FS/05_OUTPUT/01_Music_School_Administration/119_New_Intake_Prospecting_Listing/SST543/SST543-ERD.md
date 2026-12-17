# SST543 — New Intake Prospecting Listing
## Entity Relationship Diagram

---

```mermaid
erDiagram
    NEW-INTAKE-PROSPECT {
        string ProspectID PK
        string StudentName
        string ContactDetails
        string CourseInterest
        date IntakeMonth
    }
    COURSE-RECORD {
        string CourseCode PK
        string CourseName
        string CourseFlag
    }
    WORK-FILE {
        string MemberName PK
    }

    COURSE-RECORD ||--o{ NEW-INTAKE-PROSPECT : "interested in"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| New Intake Prospect | Prospective students for a given intake month |
| Course Record | Course filtered by CRSFLG |
| Work File | MBR1 output work file member |

---

### Relationships

- Prospective students are linked to courses via CRSFLG.
- Intake month (YYMM) filters the prospecting records.

---

### Critical Findings

- Batch-only program; no explicit auth check confirmed in CLP.
- YYMM is 6-digit (YYYYMM format) intake month filter.
