# SGM578 — On Demand Course Unit Enquiry
## Entity Relationship Diagram

---

```mermaid
erDiagram
    USER-PROFILE {
        string UserID PK
        string GroupProfile
        string SchoolCode
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
        string SchoolCode
        string Status
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }

    USER-PROFILE ||--o{ ON-DEMAND-COURSE-UNIT : "enquires on"
    SCHOOL-MASTER ||--o{ ON-DEMAND-COURSE-UNIT : "owns"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| User Profile | The signed-on user's profile; group retrieved via RTVUSRPRF |
| On Demand Course Unit | The course unit record being viewed |
| School Master | School owning the course unit |

---

### Relationships

- A User Profile is associated with a School via their group profile.
- The enquiry shows On Demand Course Units filtered by school code.
- Each Course Unit belongs to a School.

---

### Critical Findings

- This is a read-only enquiry module; no data modifications occur.
- GRP (group profile) retrieved via RTVUSRPRF is used to scope the enquiry to the user's school.
- CRSU parameter pre-selects a specific course unit on entry.
