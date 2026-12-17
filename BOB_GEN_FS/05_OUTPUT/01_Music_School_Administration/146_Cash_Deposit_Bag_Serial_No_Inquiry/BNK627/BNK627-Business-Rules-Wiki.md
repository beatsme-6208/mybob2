# BNK627 — Cash Deposit Bag Serial No. Enquiry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S146 |
| Program | BNK627 (direct RPG - NO CLP) |
| Menu Title | Cash Deposit Bag Serial No. Enquiry |
| Type | Interactive read-only enquiry (direct RPG call) |
| Created | 26/03/2021 by Chua Ee Shan |
| Files | BNK627FM (WORKSTN), subfile SCRN2 |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Provides read-only enquiry of cash deposit bag serial numbers.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Cashier/Banking Staff | Browse cash deposit bag serial number records in read-only mode |
| US-002 | Cashier/Banking Staff | View details of a specific serial number |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper; read-only enquiry |
| BR-002 | Created 26/03/2021 by Chua Ee Shan |
| BR-003 | BNK627FM is the WORKSTN display file |
| BR-004 | SCRN2 is a subfile screen for displaying multiple serial number records |
| BR-005 | The enquiry is read-only; no data modifications are permitted |

---

### Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display BNK627 Enquiry Screen]
    B --> C[Load Serial Number Records into SCRN2 Subfile]
    C --> D[User Browses Serial Number Records]
    D --> E[User Selects Record for Detail View]
    E --> F[Display Serial Number Details]
    F --> G[User Exits]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Serial Number | Must exist in the system |

---

### Security

- No CLP-level authority check; read-only enquiry

---

### Data Entities

| Entity | Purpose |
|---|---|
| Cash Deposit Bag Serial Number | Records displayed in the enquiry |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| BNK627 | Cash deposit bag serial number enquiry RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Full screen field details not confirmed from staged source.
- Subfile SCRN2 display fields not confirmed.
