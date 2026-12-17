# ARR560 — Receipt Reference No. Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S137 |
| Program | ARR560 (direct RPG - NO CLP) |
| Menu Title | Receipt Reference No. Maintenance |
| Type | Interactive maintenance (direct RPG call) |
| Created | 20/09/2010, amended 27/09/2010 by Chua Ee Shan |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from an A/R receipt management context.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Accounts Receivable Staff | Maintain A/R receipt reference numbers |
| US-002 | Accounts Receivable Staff | View and navigate existing receipt reference records |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper |
| BR-002 | Created 20/09/2010 and amended 27/09/2010 by Chua Ee Shan |
| BR-003 | Maintains receipt reference number records for A/R transactions |
| BR-004 | Receipt reference numbers provide a human-readable reference for payment receipts |

---

### Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR560 Receipt Ref Maintenance Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Add/Change/Delete| E[Update Receipt Reference Record]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Receipt Reference | Must be unique for Add operations |

---

### Security

- No CLP-level authority check; access governed by calling context

---

### Data Entities

| Entity | Purpose |
|---|---|
| Receipt Reference Record | A/R receipt reference number being maintained |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| ARR560 | A/R receipt reference number maintenance RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Receipt reference data structure not confirmed from staged source.
- 27/09/2010 amendment details not confirmed.
