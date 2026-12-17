# SWS565 — OnDemand Music Lesson Schedule Entry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S112 |
| Program | SWS565CL / SWS565 |
| Menu Title | OnDemand Music Lesson Schedule Entry |
| Type | Interactive maintenance |
| Auth Program | SGM580 (SCH, min level 1, PRGNM='SWS565') |

---

### How to Access

Navigate to the On Demand Course menu and select "OnDemand Music Lesson Schedule Entry". The system validates user authority via SGM580 before displaying the schedule entry screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or maintain On Demand music lesson schedule entries |
| US-002 | School Administrator | Update an existing schedule entry |
| US-003 | School Administrator | Cancel and exit without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have school-level authority (SGM580, SCH, min level 1, PRGNM='SWS565') |
| BR-002 | The SWS565 screen allows creation and maintenance of On Demand music lesson schedule entries |
| BR-003 | Schedule entries define available lesson times for On Demand music courses |
| BR-004 | Changes are written directly on confirmation within the interactive RPG program |
| BR-005 | The user may exit without committing changes |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects OnDemand Lesson Schedule Entry] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SWS565 Schedule Entry Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Update| H[Write Schedule Entry]
    H --> I[Confirm to User]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Schedule Date/Time | Must be a valid date and time for the schedule entry |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1
- Program name passed to SGM580: 'SWS565'

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Lesson Schedule | Schedule record being created or maintained |
| School Master | School owning the schedule |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and exits |
| Invalid schedule data | SWS565 displays error on screen |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SWS565 | Interactive schedule entry screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Full screen field details of SWS565 not confirmed from staged source.
- Schedule entry data structure not fully confirmed.
