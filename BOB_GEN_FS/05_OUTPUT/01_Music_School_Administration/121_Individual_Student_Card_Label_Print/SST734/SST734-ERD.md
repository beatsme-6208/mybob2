# SST734 — Individual Student Card Label Printing
## Entity Relationship Diagram

---

```mermaid
erDiagram
    STUDENT-MASTER {
        string StudentNumber PK
        string StudentName
        string SchoolCode
    }
    MEMBERSHIP-CARD {
        string CardID PK
        string StudentNumber FK
        string CardType
        date IssueDate
    }
    CLASS-INSTRUMENT-RECORD {
        string InstrumentNumber PK
        string ClassName
    }

    STUDENT-MASTER ||--o{ MEMBERSHIP-CARD : "holds"
    CLASS-INSTRUMENT-RECORD ||--o{ STUDENT-MASTER : "has"
```

![ERD](diagrams/fig_erd.jpg)

---

### Entity Descriptions

| Entity | Description |
|---|---|
| Student Master | Student whose card label is being printed |
| Membership Card | Card record providing label content |
| Class Instrument Record | Class identified by INNBR parameter |

---

### Relationships

- A Student holds a Membership Card.
- The Class (INNBR) identifies which student set to print for.

---

### Critical Findings

- Interactive CLP + RPG with single printer device (PRT01).
- KEY parameter drives confirm vs cancel logic.
