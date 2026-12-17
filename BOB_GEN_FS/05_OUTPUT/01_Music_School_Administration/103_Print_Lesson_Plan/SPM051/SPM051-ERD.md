# SPM051 — Print Lesson Plan
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    CLASS-RECORD {
        string ClassNumber PK
        string CourseTitle
        string SchoolCode
    }
    LESSON-PLAN {
        string LessonPlanID PK
        string ClassNumber FK
        string StudentNumber FK
        date ScheduleDate
        string LessonDetails
    }
    PRINT-JOB {
        string JobID PK
        string LessonPlanID FK
        string Printer1
        string Printer2
        datetime SubmittedAt
    }

    STUDENT-MASTER ||--o{ LESSON-PLAN : "has"
    CLASS-RECORD ||--o{ LESSON-PLAN : "defines"
    LESSON-PLAN ||--o| PRINT-JOB : "sent to"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Core student record |
| Class Record | Class associated with the lesson plan |
| Lesson Plan | On Demand lesson plan for a student and class on a given date |
| Print Job | Batch print job submitted for the lesson plan |

---

### Relationships

- A Student may have multiple Lesson Plans.
- Each Lesson Plan belongs to a Class.
- A Lesson Plan may be sent to a Print Job for physical output.

---

### Critical Findings

- Two printer devices (PRT01 and PRT02) are accepted as parameters, allowing dual-printer output.
- Schedule date (SDATE) is a key selection parameter for the lesson plan.
