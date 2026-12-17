# SGM641 — Payment Statement Message Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S139 |
| Program | SGM641CL / SGM641 |
| Menu Title | Payment Statement Message Maintenance |
| Type | Interactive maintenance |
| Created | 27/04/2005 by TAYLH |
| Parameters | PRTCT flag ('N' default) |

---

### How to Access

Navigate to the payment statement configuration menu and select "Payment Statement Message Maintenance". The user maintains message text that appears on printed payment statements.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or update the message text printed on payment statements |
| US-002 | School Administrator | Cancel without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM641 maintains message text that appears on payment statements |
| BR-002 | PRTCT flag defaults to 'N'; controls whether the message is protected (read-only) |
| BR-003 | Created 27/04/2005 by TAYLH |
| BR-004 | Standard maintenance pattern |
| BR-005 | Message text is printed on payment statement output documents |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Statement Message Maintenance] --> B[Display SGM641 Message Maintenance Screen]
    B --> C{PRTCT Flag}
    C --> |Y - Protected| D[View Only Mode]
    C --> |N - Editable| E[Allow Edit of Message Text]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Message Text Record]
    H --> I[End]
    D --> G
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| PRTCT | 'N' allows edit; 'Y' sets view-only |
| Message Text | Must be non-blank for active messages |

---

### Security

- PRTCT flag provides screen-level protection
- Created by TAYLH (27/04/2005)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Payment Statement Message | Message text record printed on statements |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM641 | Interactive message maintenance screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Authority check details not confirmed from module facts.
- Message record structure and maximum length not confirmed.
