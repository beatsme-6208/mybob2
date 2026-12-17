# SPM101 — Void Old and Create New Outstanding Deposit
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S133 |
| Program | SPM101CL / SPM101 |
| Menu Title | Void Old and Create New Outstanding Deposit |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Parameters | CMD (1A) |

---

### How to Access

Navigate to the deposit management menu and select "Void Old and Create New Outstanding Deposit". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Void an existing outstanding deposit and create a replacement |
| US-002 | School Administrator | Cancel without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the screen is displayed |
| BR-002 | CMD (1-char) controls the operation mode |
| BR-003 | The process voids the existing outstanding deposit record |
| BR-004 | A new outstanding deposit record is created as the replacement |
| BR-005 | Both operations (void and create) are performed as a single transaction |
| BR-006 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Void Old and Create New Outstanding Deposit] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM101 Screen with CMD Mode]
    E --> F{User Confirms}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Void Existing Deposit]
    H --> I[Create New Replacement Deposit]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| CMD | Must be a valid operation mode |
| Existing Deposit | Must exist and be in a voidable state |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Outstanding Deposit Record | The deposit being voided and replaced |
| Student Master | Student associated with the deposit |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM101 | Interactive deposit void/replace screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- CMD parameter values not fully confirmed.
- Deposit voidable state conditions not confirmed.
