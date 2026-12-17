# ARR893 — Change Tender Type
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S135 |
| Program | ARR893 (direct RPG - NO CLP) |
| Menu Title | Change Tender Type |
| Type | Interactive maintenance (direct RPG call) |
| Modified | 02/06/1998 by Chua Ee Shan |
| Note | Reorganised program structure 1998 |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from a payment management context.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Cashier | Change the tender type of an existing payment transaction |
| US-002 | School Cashier | Process associated BNKDPH and BNKDPD updates when drawer is closed |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper |
| BR-002 | If the drawer is 'C' (Closed): updates the original tender type record AND creates a new record in BNKDPH (bank deposit header) file |
| BR-003 | If the drawer is 'C': also creates a new record in BNKDPD (bank deposit detail) file |
| BR-004 | The original tender type record is updated to reflect the new tender type |
| BR-005 | Modified 02/06/1998 by Chua Ee Shan; program structure was reorganised in 1998 |

---

### Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR893 Tender Type Change Screen]
    B --> C{Drawer Status}
    C --> |Open| D[Update Tender Type Record Only]
    C --> |C - Closed| E[Update Original Tender Type Record]
    E --> F[Create New BNKDPH Record]
    F --> G[Create New BNKDPD Record]
    G --> H[End]
    D --> H
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Drawer Status | 'C' triggers additional bank deposit file updates |
| New Tender Type | Must be a valid tender type code |

---

### Security

- No CLP-level authority check; access governed by calling context

---

### Data Entities

| Entity | Purpose |
|---|---|
| Payment Transaction | The transaction whose tender type is being changed |
| Bank Deposit Header (BNKDPH) | New record created when drawer is closed |
| Bank Deposit Detail (BNKDPD) | New record created when drawer is closed |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| ARR893 | Change tender type RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Drawer status logic (what constitutes 'C') not fully confirmed.
- Tender type validation list not confirmed.
