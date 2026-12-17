# SST858 — Cancel On Demand Course Registered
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
        date RegistrationDate
        string Status
    }
    ON-DEMAND-COURSE-UNIT {
        string CourseUnitCode PK
        string CourseTitle
        string SchoolCode
    }
    WORK-SESSION-FILE {
        string MemberName PK
        string RegistrationID
        string SessionUser
    }
    CANCELLATION-JOB-LOG {
        string JobName PK
        string RegistrationID FK
        datetime SubmittedAt
        string Queue
    }

    STUDENT-MASTER ||--o{ ON-DEMAND-REGISTRATION : "has"
    ON-DEMAND-COURSE-UNIT ||--o{ ON-DEMAND-REGISTRATION : "linked to"
    ON-DEMAND-REGISTRATION ||--o| WORK-SESSION-FILE : "staged in"
    ON-DEMAND-REGISTRATION ||--o| CANCELLATION-JOB-LOG : "triggers"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Core student record holding identity and school assignment |
| On Demand Registration | A student's registration for a specific On Demand course unit |
| On Demand Course Unit | The course unit definition for On Demand offerings |
| Work Session File | Temporary work file (WRKSST) used during the cancellation session |
| Cancellation Job Log | Batch job submitted to MENU16 option 9325 for downstream processing |

---

### Relationships

- A Student may have one or more On Demand Registrations.
- Each On Demand Registration is linked to exactly one Course Unit.
- During the cancellation session, the Registration is staged in a Work Session File member.
- Confirmed cancellation triggers a Cancellation Job Log entry via SBMJOB.

---

### Critical Findings

- The work file (WRKSST) is a multi-member file; MBRGET ensures a unique member is allocated per session.
- Backend processing is delegated to SST859; the CLP does not directly update registration records.
- Batch submission to MENU16/9325 suggests downstream financial or reporting impact of cancellation.
