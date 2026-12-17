# SST742 — Re-print Class Confirmation Slip
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
    }
    CLASS-REGISTRATION {
        string RegistrationID PK
        string StudentNumber FK
        string ClassCode FK
        date RegistrationDate
    }
    CLASS-RECORD {
        string ClassCode PK
        string ClassName
        string SchoolCode
    }

    STUDENT-MASTER ||--o{ CLASS-REGISTRATION : "has"
    CLASS-RECORD ||--o{ CLASS-REGISTRATION : "linked to"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose confirmation slip is reprinted |
| Class Registration | Registration record reprinted as confirmation slip |
| Class Record | Class associated with the registration |

---

### Relationships

- A Student has one or more Class Registrations.
- Each Registration is linked to a Class.
- The confirmation slip reprints the Registration details.

---

### Critical Findings

- Similar structure to SST734CL (card label printing).
- Interactive print driven by KEY parameter (confirm/cancel).
