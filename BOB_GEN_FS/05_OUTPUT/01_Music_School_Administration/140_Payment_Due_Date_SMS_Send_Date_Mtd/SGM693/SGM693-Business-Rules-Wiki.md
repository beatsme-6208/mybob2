# SGM693 — Payment Due Date SMS Send Date Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S140 |
| Program | SGM693CL / SGM693 |
| Menu Title | Payment Due Date SMS Send Date Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Parameters | CMD (command mode) |

---

### How to Access

Navigate to the payment SMS configuration menu and select "Payment Due Date SMS Send Date Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Set or update the date when SMS reminders are sent for payment due dates |
| US-002 | School Administrator | Cancel without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority |
| BR-002 | CMD parameter controls the operation mode |
| BR-003 | SGM693 maintains the date when SMS reminders are sent before payment due dates |
| BR-004 | The send date controls the trigger for the SMS batch job |
| BR-005 | Standard maintenance pattern |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Due Date SMS Send Date Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM693 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write SMS Send Date Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| SMS Send Date | Must be a valid date |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| SMS Send Date Configuration | Configuration record controlling when SMS reminders are sent |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM693 | Interactive SMS send date maintenance (RPG) | Available (SCSRC) |

---

### Known Gaps

- SMS send date configuration data structure not confirmed.
- Relationship to the SMS batch job not traced.
