# SCHCOL — Payment Transaction
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S134 |
| Program | SCHCOLCL / SCHCOL |
| Menu Title | Payment Transaction |
| Type | Interactive payment collection |
| Modification 1 | 02/12/2008 by TeeCH: changed to call SPM577CL instead of SPM577 (school other income GST audit) |
| Modification 2 | 30/10/2009 |

---

### How to Access

Navigate to the payment collection menu and select "Payment Transaction". This is the main payment collection and transaction entry program.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Cashier | Record a payment transaction from a student |
| US-002 | School Cashier | Process GST audit for school other income via SPM577CL |
| US-003 | School Cashier | Cancel a payment transaction in progress |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Main payment collection and transaction entry program for the school |
| BR-002 | On 02/12/2008, modified to call SPM577CL (CL) instead of SPM577 (RPG direct) for GST audit creation |
| BR-003 | SPM577CL handles school other income GST audit creation |
| BR-004 | The 30/10/2009 modification further updated the program |
| BR-005 | SCHCOL processes payment transactions and records them against student accounts |
| BR-006 | Multiple tender types are supported |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Transaction] --> B[Display SCHCOL Payment Screen]
    B --> C[Enter Payment Details]
    C --> D{Confirm Payment}
    D --> |Cancel| E[Exit No Changes]
    D --> |Confirm| F[Record Payment Transaction]
    F --> G[Call SPM577CL for GST Audit]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Payment Amount | Must be a positive value |
| Tender Type | Must be a valid tender type code |
| Student Reference | Must be a valid student identifier |

---

### Security

- Access governed by payment collection menu authority

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Account | Account receiving the payment |
| Payment Transaction | The payment record created |
| GST Audit Record | Created by SPM577CL for other income |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Invalid tender type | SCHCOL displays error on screen |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SCHCOL | Interactive payment collection screen (RPG) | Available (SCSRC) |
| SPM577CL | GST audit creation for school other income | Available (SCSRC) |

---

### Known Gaps

- Full payment types and tender validation logic not confirmed from staged source.
- 30/10/2009 modification details not confirmed.
