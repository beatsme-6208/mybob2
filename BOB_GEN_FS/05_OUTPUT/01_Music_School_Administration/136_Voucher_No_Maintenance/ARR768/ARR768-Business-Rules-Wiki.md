# ARR768 — Voucher No. Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S136 |
| Program | ARR768 (direct RPG - NO CLP) |
| Menu Title | Voucher No. Maintenance |
| Type | Interactive maintenance (direct RPG call) |
| Created | 28/12/2009 by Chua Ee Shan |
| Files | ARR768FM (WORKSTN), ARRUSR, FARDETLLB, FARDETLLE (RARDETL renamed DETLE), VOCHDR |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from an A/R voucher management context.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Accounts Receivable Staff | Create or update an A/R voucher number record |
| US-002 | Accounts Receivable Staff | Delete an existing voucher number |
| US-003 | Accounts Receivable Staff | Browse and navigate voucher records |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper; created 28/12/2009 by Chua Ee Shan |
| BR-002 | ARR768FM is the WORKSTN (display file) used for the interactive screen |
| BR-003 | ARRUSR controls user-level access within the program |
| BR-004 | FARDETLLB and FARDETLLE are logical files over RARDETL (renamed DETLE) |
| BR-005 | VOCHDR is the voucher header file read and updated by the program |
| BR-006 | Maintains A/R voucher numbers linked to transaction detail records |

---

### Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR768 Voucher Maintenance Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Add/Change/Delete| E[Update VOCHDR Voucher Record]
    E --> F[Update FARDETLLE A/R Detail Record]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Voucher Number | Must be unique for Add operations |
| ARRUSR | User access control within program |

---

### Security

- ARRUSR controls user access within the program
- No CLP-level authority check

---

### Data Entities

| Entity | Purpose |
|---|---|
| Voucher Header (VOCHDR) | Voucher number header record |
| A/R Detail Record (RARDETL/DETLE) | A/R transaction detail linked to the voucher |
| User Record (ARRUSR) | User access control |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| ARR768 | A/R voucher number maintenance RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Full ARRUSR access control logic not confirmed.
- FARDETLLB vs FARDETLLE usage distinction not confirmed.
