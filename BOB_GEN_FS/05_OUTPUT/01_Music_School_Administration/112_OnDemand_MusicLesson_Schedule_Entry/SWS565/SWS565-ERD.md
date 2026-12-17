# SWS565 — OnDemand Music Lesson Schedule Entry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }
    ON-DEMAND-LESSON-SCHEDULE {
        string ScheduleID PK
        string SchoolCode FK
        string CourseUnitCode FK
        date ScheduleDate
        string ScheduleTime
        string Status
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
    }

    SCHOOL-MASTER ||--o{ ON-DEMAND-LESSON-SCHEDULE : "owns"
    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-LESSON-SCHEDULE : "scheduled for"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| School Master | School owning the lesson schedule |
| On Demand Lesson Schedule | Schedule entry defining an available lesson time |
| On Demand Course Unit | Course unit for which the schedule is maintained |

---

### Relationships

- A School owns multiple On Demand Lesson Schedules.
- Each Schedule is linked to a Course Unit.
- Lesson bookings (via SPM038) reference available schedule entries.

---

### Critical Findings

- Schedule entries created here are the basis for lesson bookings in SPM038.
- SWS565 is a maintenance program; modifications directly affect lesson availability for students.
