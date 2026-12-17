# BNK624 (mode V) — Void Cash Deposit Bag Serial No.
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S145 |
| Program | BNK624CL (called with TYPE='V') |
| Menu Title | Void Cash Deposit Bag Serial No. |
| Type | Interactive maintenance |
| Created | 24/11/2020 by Chua Ee Shan |
| Note | Same BNK624CL as S144 but invoked with TYPE='V' for void operation |

---

### How to Access

Navigate to the banking deposit management menu and select "Void Cash Deposit Bag Serial No.". BNK624CL is called with TYPE='V'. Dedicated banking authority is validated.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Cashier/Banking Staff | Void an existing cash deposit bag serial number |
| US-002 | Cashier/Banking Staff | Cancel the void without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Same BNK624CL program as S144 but TYPE='V' activates void mode |
| BR-002 | TYPE='U' activates change mode (see S144 BNK624) |
| BR-003 | Created 24/11/2020 by Chua Ee Shan |
| BR-004 | The screen displays the existing serial number for void confirmation |
| BR-005 | On confirmation, the serial number record is marked as void |
| BR-006 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Void Cash Deposit Bag Serial No] --> B[BNK624CL with TYPE=V]
    B --> C[Banking Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display BNK624 Void Screen]
    F --> G{User Action}
    G --> |Cancel| H[Exit No Changes]
    G --> |Confirm| I[Mark Serial Number as Void]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| TYPE | Must be 'V' for void mode |
| Serial Number | Must exist and be in a voidable state |

---

### Security

- Authentication: Dedicated banking auth (not SGM580)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Cash Deposit Bag Serial Number | Record being voided |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| BNK624 | Interactive deposit bag serial number screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Banking auth program identity not confirmed.
- Void state marking logic not confirmed from staged source.
