# SGM631 — Payment Statement Generation Date Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S138 |
| Program | SGM631CL / SGM631 |
| Menu Title | Payment Statement Generation Date Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Parameters | CMD (command mode) |

---

### How to Access

Navigate to the payment statement configuration menu and select "Payment Statement Generation Date Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Set or update the date on which payment statements are generated |
| US-002 | School Administrator | Cancel without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority |
| BR-002 | CMD parameter controls the operation mode |
| BR-003 | SGM631 maintains the generation date for payment statements |
| BR-004 | The generation date controls when the payment statement batch process runs |
| BR-005 | Standard maintenance pattern |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Statement Generation Date Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM631 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Generation Date Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Generation Date | Must be a valid date |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Statement Generation Date | Configuration record controlling payment statement batch run date |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM631 | Interactive date maintenance screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Generation date record structure not confirmed from staged source.
