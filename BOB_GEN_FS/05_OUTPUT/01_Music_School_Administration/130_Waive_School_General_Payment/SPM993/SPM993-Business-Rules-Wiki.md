# SPM993 — Waive School General Payment
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S130 |
| Program | SPM993CL / SPM993 |
| Menu Title | Waive School General Payment |
| Type | Interactive maintenance |
| Auth Program | SGM580 |

---

### How to Access

Navigate to the payment maintenance menu and select "Waive School General Payment". SGM580 validates authority before the waiver screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Waive an existing school general payment |
| US-002 | School Administrator | Cancel the waiver without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the waiver screen is displayed |
| BR-002 | SPM993 screen displays the payment to be waived |
| BR-003 | On confirmation, the payment is marked as waived |
| BR-004 | On cancellation, no changes are made |
| BR-005 | Only authorised staff can waive general payments |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Waive School General Payment] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM993 Waiver Screen]
    E --> F{User Confirms}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Mark Payment as Waived]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Payment Record | Must exist and be in a waivable state |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| General Payment Record | Payment record being waived |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM993 | Interactive waiver screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Waivable state conditions not confirmed from staged source.
- Effect of waiver on downstream financial records not traced.
