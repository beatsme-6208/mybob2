# BNK623 — Setup Cash Deposit Bag Serial No.
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S143 |
| Program | BNK623CL / BNK623 |
| Menu Title | Setup Cash Deposit Bag Serial No. |
| Type | Interactive maintenance |
| Created | 26/11/2020 by Chua Ee Shan |
| Auth | Dedicated banking auth (not SGM580) |

---

### How to Access

Navigate to the banking deposit management menu and select "Setup Cash Deposit Bag Serial No.". Dedicated banking authority is validated before the setup screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Cashier/Banking Staff | Set up initial cash deposit bag serial numbers for a bank |
| US-002 | Cashier/Banking Staff | Cancel the setup without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | No SGM580 - uses dedicated banking authority validation |
| BR-002 | Created 26/11/2020 by Chua Ee Shan |
| BR-003 | BNK623 screen allows initial setup of cash deposit bag serial numbers for a bank |
| BR-004 | Each bank requires its own set of serial numbers for deposit bags |
| BR-005 | On confirmation, the serial number records are written |
| BR-006 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Setup Cash Deposit Bag Serial No] --> B[Banking Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display BNK623 Setup Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Serial Number Records]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Bank Code | Must be a valid bank |
| Serial Number Range | Must be valid numeric range |

---

### Security

- Authentication: Dedicated banking auth (not SGM580)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Cash Deposit Bag Serial Number | Initial serial number records for the bank |
| Bank Master | Bank associated with the deposit bags |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| BNK623 | Interactive deposit bag serial number setup (RPG) | Available (SCSRC) |

---

### Known Gaps

- Banking auth program identity not confirmed.
- Serial number format/range not confirmed from staged source.
