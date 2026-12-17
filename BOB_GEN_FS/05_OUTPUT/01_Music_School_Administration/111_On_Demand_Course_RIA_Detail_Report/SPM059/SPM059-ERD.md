# SPM059 — On Demand Course RIA Detail Report
## Entity Relationship Diagram

---

```mermaid
erDiagram
    ON-DEMAND-COURSE-CANCELLATION {
        string CancellationCode PK
        string CourseUnitCode FK
        date CancellationDate
        string MatterNumber
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
        decimal FeeAmount
    }
    REVENUE-IMPACT-RECORD {
        string RecordID PK
        string CancellationCode FK
        decimal ImpactAmount
        date AssessmentDate
    }
    REPORT-OUTPUT {
        string MemberName PK
        string CancellationCode FK
        datetime RunDateTime
        datetime ScheduledDateTime
    }

    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-COURSE-CANCELLATION : "cancelled in"
    ON-DEMAND-COURSE-CANCELLATION ||--o{ REVENUE-IMPACT-RECORD : "generates"
    REVENUE-IMPACT-RECORD ||--o| REPORT-OUTPUT : "written to"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| On Demand Course Cancellation | Cancellation record identified by CANCOD and MTRNUM |
| On Demand Course Unit | Course unit associated with the cancellation |
| Revenue Impact Record | Calculated revenue impact for each cancellation |
| Report Output | Work file member (MBR1) holding the generated report |

---

### Relationships

- Each Course Cancellation is associated with a Course Unit.
- Cancellations generate Revenue Impact Records.
- Impact records are written to the Report Output work file member.

---

### Critical Findings

- Batch-only program; no interactive screen.
- ASDT (assessment date) is used as a cut-off for revenue impact calculations.
- Run date/time (XRUNDT/XRUNTM) and scheduled date/time (XSCHDT/XSCHTM) appear in the report header.
