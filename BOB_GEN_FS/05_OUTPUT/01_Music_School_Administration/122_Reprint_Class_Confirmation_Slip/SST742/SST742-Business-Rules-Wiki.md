# SST742 — Re-print Class Confirmation Slip
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S122 |
| Program | SST742CL / SST742 |
| Menu Title | Re-print Class Confirmation Slip |
| Type | Interactive with print |
| Parameters | INNBR, KEY (2A), PRT01 (10A printer device) |
| Note | Similar structure to SST734CL |

---

### How to Access

Navigate to the student printing menu and select "Re-print Class Confirmation Slip". The user confirms and the slip is printed to PRT01.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Re-print a class confirmation slip for a student |
| US-002 | School Administrator | Cancel without printing |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | INNBR identifies the class for which the confirmation slip is reprinted |
| BR-002 | KEY (2-char) is the action key (confirm or cancel) |
| BR-003 | PRT01 (10-char) is the target printer device |
| BR-004 | On confirmation, the slip is printed to PRT01 |
| BR-005 | On cancellation, the program exits without printing |
| BR-006 | Structure is similar to SST734CL (Individual Student Card Label Printing) |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Re-print Class Confirmation Slip] --> B[Display SST742 Reprint Screen]
    B --> C{KEY Action}
    C --> |Cancel| D[Exit No Print]
    C --> |Confirm| E[Print Confirmation Slip to PRT01]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| PRT01 | Must be a valid printer device name |
| INNBR | Must identify a valid class |

---

### Security

- Authentication: Implied from pattern (similar to SST734CL)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student whose confirmation slip is reprinted |
| Class Registration | Registration record for the confirmation slip |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST742 | Interactive reprint screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Authority check details not confirmed from module facts.
