# SST961 — On Demand Lesson Enquiry (Duplicate Menu Reference)
## Entity Relationship Diagram

---

### Note

This module (S109) is a duplicate menu reference to S86 SST961. The entity relationships are identical. Refer to S86 SST961 ERD documentation for the complete diagram and entity descriptions.

---

```mermaid
erDiagram
    ON-DEMAND-LESSON {
        string LessonID PK
        string CourseUnitCode FK
        date LessonDate
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
    }

    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-LESSON : "contains"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

Refer to S86 SST961 ERD documentation for full entity descriptions.

---

### Critical Findings

- S109 is a duplicate menu reference; no functional or structural difference from S86.
