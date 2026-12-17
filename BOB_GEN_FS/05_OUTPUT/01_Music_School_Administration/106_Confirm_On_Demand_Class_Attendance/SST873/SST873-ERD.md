# SST873 — Confirm On Demand Class Attendance
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    ON-DEMAND-CLASS {
        string ClassID PK
        string CourseUnitCode FK
        date ClassDate
        string SchoolCode
    }
    ATTENDANCE-RECORD {
        string AttendanceID PK
        string ClassID FK
        string StudentNumber FK
        string AttendanceStatus
    }
    WORK-FILE {
        string MemberName PK
        string ClassID
    }
    ATTENDANCE-JOB {
        string JobID PK
        string ClassID FK
        datetime SubmittedAt
    }

    ON-DEMAND-CLASS ||--o{ ATTENDANCE-RECORD : "has"
    STUDENT-MASTER ||--o{ ATTENDANCE-RECORD : "recorded for"
    ON-DEMAND-CLASS ||--o| WORK-FILE : "staged in"
    ON-DEMAND-CLASS ||--o| ATTENDANCE-JOB : "triggers"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose attendance is recorded |
| On Demand Class | The specific On Demand class session |
| Attendance Record | Individual student attendance for a class |
| Work File | Temporary session file used during attendance entry |
| Attendance Job | Batch job submitted to MENU16/9325 for downstream processing |

---

### Relationships

- An On Demand Class has multiple Attendance Records (one per student).
- Each Attendance Record belongs to one Student.
- The Class is staged in a Work File during the session.
- Confirmed attendance triggers an Attendance Job in batch.

---

### Critical Findings

- No explicit authority check in the CLP; this is a security observation requiring review.
- The work file name is not explicitly stated in module facts; inferred from pattern used in similar modules.
