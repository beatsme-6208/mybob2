# SPM052 — Re-Print Registration Confirmation
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    ON-DEMAND-REGISTRATION {
        string RegistrationID PK
        string StudentNumber FK
        string CourseUnitCode FK
        date RegistrationDate
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
    }
    REPRINT-JOB {
        string JobID PK
        string RegistrationID FK
        datetime SubmittedAt
    }

    STUDENT-MASTER ||--o{ ON-DEMAND-REGISTRATION : "holds"
    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-REGISTRATION : "linked to"
    ON-DEMAND-REGISTRATION ||--o| REPRINT-JOB : "triggers"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Core student record |
| On Demand Registration | The registration record whose confirmation is reprinted |
| On Demand Course Unit | The course unit of the registration |
| Reprint Job | Batch print job submitted for the confirmation reprint |

---

### Relationships

- A Student holds one or more On Demand Registrations.
- A Registration is linked to a Course Unit.
- Reprint confirmation triggers a Reprint Job in batch.

---

### Critical Findings

- The CLP source header incorrectly names this as SPM051CL; the actual program is SPM052CL. This is a known source copy error.
- The reprint functionality mirrors the original confirmation print but is a separate program.
