# SST911 — Transfer On Demand Class To Other School
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
    }
    ON-DEMAND-CLASS {
        string ClassNumber PK
        string CourseUnitCode FK
        date StartDate
        string SchoolCode
        string CardIndicator
    }
    SCHOOL-MASTER {
        string SchoolCode PK
        string SchoolName
    }
    WORK-FILE {
        string MemberName PK
        string StudentNumber
        string ClassNumber
    }
    TRANSFER-JOB {
        string JobID PK
        string ClassNumber FK
        string TargetSchoolCode FK
        datetime SubmittedAt
    }

    STUDENT-MASTER ||--o{ ON-DEMAND-CLASS : "enrolled in"
    SCHOOL-MASTER ||--o{ ON-DEMAND-CLASS : "hosts"
    ON-DEMAND-CLASS ||--o| WORK-FILE : "staged in"
    ON-DEMAND-CLASS ||--o| TRANSFER-JOB : "triggers"
    SCHOOL-MASTER ||--o{ TRANSFER-JOB : "destination of"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose class is being transferred |
| On Demand Class | The class record being transferred to another school |
| School Master | Source and destination school records |
| Work File | Temporary files used during the transfer session |
| Transfer Job | Batch job submitted to MENU16/9325 for transfer processing |

---

### Relationships

- A Student is enrolled in one or more On Demand Classes.
- Each Class is hosted by a School.
- The Class is staged in Work Files during the transfer session.
- A confirmed transfer triggers a Transfer Job specifying the destination school.

---

### Critical Findings

- Multiple work files are allocated (MBRGET called multiple times), suggesting multiple data contexts are managed during the transfer.
- CARD parameter (1A) indicates a card indicator that may affect transfer logic.
- Pattern is similar to SST853CL (On Demand Course Registration).
