# SPM038 — Book-a-Lesson (Courses On Demand)
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
    }
    ON-DEMAND-REGISTRATION {
        string RegistrationID PK
        string StudentNumber FK
        string CourseUnitCode FK
        string LessonSlotID FK
    }
    ON-DEMAND-LESSON-SLOT {
        string LessonSlotID PK
        string CourseUnitCode FK
        date SlotDate
        string SlotTime
        string Status
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
    }

    STUDENT-MASTER ||--o{ ON-DEMAND-REGISTRATION : "has"
    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-LESSON-SLOT : "offers"
    ON-DEMAND-LESSON-SLOT ||--o| ON-DEMAND-REGISTRATION : "booked into"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Core student record |
| On Demand Registration | The registration linking a student to a course unit and lesson slot |
| On Demand Lesson Slot | A specific available time slot for an On Demand course unit |
| On Demand Course Unit | The On Demand course unit definition |

---

### Relationships

- A Student may hold multiple On Demand Registrations.
- Each Registration links to one Lesson Slot.
- Each Course Unit offers multiple Lesson Slots.
- A Lesson Slot can only be booked once (status changes from available to booked).

---

### Critical Findings

- The booking is performed entirely within the SPM038 RPG program; the CLP is a thin controller.
- Slot availability logic is internal to SPM038 and not traced from staged source.
