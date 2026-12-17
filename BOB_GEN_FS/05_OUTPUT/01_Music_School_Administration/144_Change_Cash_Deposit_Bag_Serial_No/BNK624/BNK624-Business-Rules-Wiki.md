# BNK624 (mode U) — Change Cash Deposit Bag Serial No.
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S144 |
| Program | BNK624CL (called with TYPE='U') |
| Menu Title | Change Cash Deposit Bag Serial No. |
| Type | Interactive maintenance |
| Created | 24/11/2020 by Chua Ee Shan |
| Note | BNK624CL receives TYPE parameter; TYPE='U' = change mode; TYPE='V' = void mode (see S145) |

---

### How to Access

Navigate to the banking deposit management menu and select "Change Cash Deposit Bag Serial No.". BNK624CL is called with TYPE='U'. Dedicated banking authority is validated.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Cashier/Banking Staff | Change an existing cash deposit bag serial number |
| US-002 | Cashier/Banking Staff | Cancel the change without modifications |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | BNK624CL is a dual-mode program; TYPE='U' activates change mode |
| BR-002 | TYPE='V' activates void mode (see S145 BNK624v) |
| BR-003 | Created 24/11/2020 by Chua Ee Shan |
| BR-004 | The screen displays the existing serial number and allows entry of the new number |
| BR-005 | On confirmation, the serial number record is updated |
| BR-006 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Change Cash Deposit Bag Serial No] --> B[BNK624CL with TYPE=U]
    B --> C[Banking Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display BNK624 Change Screen]
    F --> G{User Action}
    G --> |Cancel| H[Exit No Changes]
    G --> |Confirm| I[Update Serial Number Record]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| TYPE | Must be 'U' for change mode |
| New Serial Number | Must be valid and unique |

---

### Security

- Authentication: Dedicated banking auth (not SGM580)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Cash Deposit Bag Serial Number | Record being changed |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| BNK624 | Interactive deposit bag serial number screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Banking auth program identity not confirmed.
- Serial number uniqueness validation logic not confirmed.
