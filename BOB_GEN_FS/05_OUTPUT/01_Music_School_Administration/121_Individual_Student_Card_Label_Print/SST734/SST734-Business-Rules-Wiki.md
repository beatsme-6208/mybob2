# SST734 — Individual Student Card Label Printing
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S121 |
| Program | SST734CL / SST734 |
| Menu Title | Individual Student Card Label Printing |
| Type | Interactive with batch print |
| Auth Program | SGM580 (implied from pattern) |
| Parameters | INNBR (instrument/class number), KEY (2A), PRT01 (10A printer device) |

---

### How to Access

Navigate to the student printing menu and select "Individual Student Card Label Printing". The user selects a student, confirms, and labels are printed to PRT01.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Print a membership card label for an individual student |
| US-002 | School Administrator | Cancel without printing |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the interactive screen is displayed |
| BR-002 | INNBR identifies the class or instrument for which the label is being printed |
| BR-003 | KEY (2-char) is the action key (confirm or cancel) |
| BR-004 | PRT01 (10-char) is the target printer device |
| BR-005 | On confirmation, the label is printed to PRT01 |
| BR-006 | On cancellation, the program exits without printing |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Individual Student Card Label Printing] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SST734 Label Selection Screen]
    E --> F{KEY Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Print Label to PRT01]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| PRT01 | Must be a valid printer device name |
| INNBR | Must identify a valid class/student |

---

### Security

- Authentication: SGM580 (implied)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student whose label is being printed |
| Membership Card | Label content for printing |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST734 | Interactive label selection and print (RPG) | Available (SCSRC) |

---

### Known Gaps

- SGM580 authority check implied from pattern; not confirmed as explicit in CLP.
