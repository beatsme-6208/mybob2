# SGM608 — Administration Charge Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S128 |
| Program | SGM608CL / SGM608 |
| Menu Title | Administration Charge Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Parameters | CMD (command/mode parameter) |

---

### How to Access

Navigate to the administration charge menu and select "Administration Charge Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or update an administration charge record |
| US-002 | School Administrator | Delete an existing administration charge |
| US-003 | School Administrator | Cancel and exit without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the maintenance screen is displayed |
| BR-002 | CMD parameter controls the mode (add, change, delete) |
| BR-003 | SGM608 maintains administration charge records |
| BR-004 | Standard maintenance pattern with CMD-driven mode |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Administration Charge Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM608 Maintenance Screen with CMD Mode]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Administration Charge Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| CMD | Must be a valid command mode |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Administration Charge | Charge record being maintained |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM608 | Interactive administration charge maintenance (RPG) | Available (SCSRC) |

---

### Known Gaps

- CMD parameter values and their meanings not fully confirmed.
- Administration charge data structure not confirmed from staged source.
