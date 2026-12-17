# SPM749 — General Payment Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S129 |
| Program | SPM749 (direct RPG - NO CLP) |
| Menu Title | General Payment Maintenance |
| Type | Interactive maintenance (direct RPG call) |
| Created | 02/06/2003 by TAYLH |
| Note | No CLP wrapper - called directly as RPG program |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Access is typically initiated from a parent menu or program.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or maintain general payment records |
| US-002 | Supervisor | Void a general payment record (requires higher authority) |
| US-003 | School Administrator | View an active payment record |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | *IN53 indicator signals that a record is active |
| BR-002 | Records that are created or voided by a user of higher authority are protected from modification by lower-authority users |
| BR-003 | *IN53 on indicates the record was created or voided by someone with higher authority - view only for lower authority |
| BR-004 | Standard maintenance: add new payments, change existing, delete/void as authority permits |
| BR-005 | Created 02/06/2003 by TAYLH |
| BR-006 | No CLP wrapper; the program is called directly |

---

### Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display SPM749 Payment Maintenance Screen]
    B --> C{User Authority vs Record Authority}
    C --> |Higher Authority Record - IN53 on| D[View Only Mode]
    C --> |Normal Record| E[Allow Add/Change/Delete]
    E --> F[Write Payment Record]
    F --> G[End]
    D --> G
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Authority Level | *IN53 controls read-only vs editable state |
| Payment Record | Must be valid before commit |

---

### Security

- Authority-level control via *IN53 indicator
- Records created/voided by higher authority are protected from lower-authority modification
- No CLP-level SGM580 check (direct RPG call)

---

### Data Entities

| Entity | Purpose |
|---|---|
| General Payment Record | Payment record being maintained |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| *IN53 on (higher authority record) | Record is displayed in view-only mode |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM749 | Interactive general payment maintenance RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Payment record data structure not confirmed from staged source.
- Higher authority threshold level not confirmed.
