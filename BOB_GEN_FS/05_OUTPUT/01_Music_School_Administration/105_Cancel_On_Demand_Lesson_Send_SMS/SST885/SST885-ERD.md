# SST885 — Cancel On Demand Lesson and Send SMS
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string MobileNumber
        string SchoolCode
    }
    ON-DEMAND-LESSON {
        string LessonID PK
        string CourseUnitCode FK
        date LessonDate
        string LessonTime
        string Status
    }
    WORK-SESSION-FILE {
        string MemberName PK
        string LessonID
        string WMTNUM
    }
    CANCELLATION-JOB {
        string JobID PK
        string LessonID FK
        datetime SubmittedAt
        string Queue
    }
    SMS-NOTIFICATION-JOB {
        string JobID PK
        string LessonID FK
        string MobileNumber FK
        datetime SubmittedAt
    }

    ON-DEMAND-LESSON ||--o| WORK-SESSION-FILE : "staged in"
    ON-DEMAND-LESSON ||--o| CANCELLATION-JOB : "triggers"
    ON-DEMAND-LESSON ||--o{ SMS-NOTIFICATION-JOB : "generates"
    STUDENT-MASTER ||--o{ SMS-NOTIFICATION-JOB : "receives"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student holding mobile number for SMS notification |
| On Demand Lesson | The lesson being cancelled |
| Work Session File | Temporary work file (WRKSSN) for the cancellation session |
| Cancellation Job | Batch job submitted to MENU16/9325 for cancellation processing |
| SMS Notification Job | Separate batch job for sending SMS to affected students |

---

### Relationships

- An On Demand Lesson is staged in a Work Session File during the cancellation session.
- Confirmed cancellation triggers one Cancellation Job for processing.
- One or more SMS Notification Jobs are generated to notify affected students.

---

### Critical Findings

- Authentication is SST887, not SGM580 - this is a distinctive pattern for On Demand lesson cancellations.
- Two separate SBMJOB calls are made: one for processing, one for SMS.
- WMTNUM returned by SST887 is used in the work session context.
