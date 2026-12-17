# SST682 — Active Student Information Listing
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
        string Status
    }
    STUDENT-CONTACT {
        string ContactID PK
        string StudentNumber FK
        string ContactType
        string ContactValue
    }
    CLASS-INSTRUMENT-RECORD {
        string InstrumentNumber PK
        string ClassName
    }
    STUDENT-ENROLMENT {
        string EnrolmentID PK
        string StudentNumber FK
        string InstrumentNumber FK
        date EnrolmentDate
    }

    STUDENT-MASTER ||--o{ STUDENT-CONTACT : "has"
    STUDENT-MASTER ||--o{ STUDENT-ENROLMENT : "enrolled in"
    CLASS-INSTRUMENT-RECORD ||--o{ STUDENT-ENROLMENT : "linked to"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Active student records |
| Student Contact | Contact details for each student |
| Class Instrument Record | Class filtered by INNBRC |
| Student Enrolment | Enrolment linking student to class |

---

### Relationships

- A Student has multiple Contact records.
- Student Enrolments link Students to Classes.
- Report is filtered by Class via INNBRC.

---

### Critical Findings

- Batch-only program; no interactive screen.
- Extends STC572 (Active Student Listing) with additional contact and enrolment details.
