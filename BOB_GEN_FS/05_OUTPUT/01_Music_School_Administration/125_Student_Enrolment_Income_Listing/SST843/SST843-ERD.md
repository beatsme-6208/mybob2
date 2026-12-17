# SST843 — Student Enrolment and Income Listing
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-ENROLMENT {
        string EnrolmentID PK
        string StudentNumber FK
        string SchoolCode
        date EnrolmentDate
        string Period
    }
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    INCOME-RECORD {
        string IncomeID PK
        string SchoolCode FK
        string Period
        decimal IncomeAmount
    }

    STUDENT-MASTER ||--o{ STUDENT-ENROLMENT : "enrolled"
    STUDENT-ENROLMENT ||--o| INCOME-RECORD : "generates"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Students counted in the enrolment summary |
| Student Enrolment | Enrolment records counted per period |
| Income Record | Income figures by enrolment period |

---

### Relationships

- Each Student has Enrolment records.
- Enrolments generate Income Records by period.
- Report combines enrolment count and income per period.

---

### Critical Findings

- Batch-only program; no interactive screen.
- Created 02/12/2008 by TAYLH.
- Income calculation logic internal to SST843 RPG.
