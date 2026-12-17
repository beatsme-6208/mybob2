# SGM578 — On Demand Course Unit Enquiry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S110 |
| Program | SGM578CL / SGM578 |
| Menu Title | On Demand Course Unit Enquiry |
| Type | Interactive read-only enquiry |
| Auth Program | SGM580 (SCH, min level 1, PRGNM='SGM578') |
| Extra Parameters | GRP (10A group profile), CRSU (8A course unit) |

---

### How to Access

Navigate to the On Demand Course menu and select "On Demand Course Unit Enquiry". The system retrieves the user profile group via RTVUSRPRF, then validates authority via SGM580 before displaying the enquiry screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | View On Demand course unit details in read-only mode |
| US-002 | School Administrator | Search or navigate course unit records |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | RTVUSRPRF is called to retrieve the user's group profile (GRP) before the authority check |
| BR-002 | SGM580 validates school-level authority (SCH, min level 1, PRGNM='SGM578') |
| BR-003 | GRP (10A group profile) and CRSU (8A course unit) are additional parameters |
| BR-004 | The enquiry is read-only; no data is updated through this module |
| BR-005 | The SGM578 screen displays On Demand course unit details |
| BR-006 | CRSU parameter allows the caller to pre-select a specific course unit on entry |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects On Demand Course Unit Enquiry] --> B[RTVUSRPRF - Get Group Profile]
    B --> C[SGM580 Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display SGM578 Enquiry Screen]
    F --> G[User Browses Course Unit Data]
    G --> H[User Exits]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| GRP | Group profile retrieved from user profile via RTVUSRPRF |
| CRSU | 8-character course unit code; optional pre-selection |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1
- Group profile retrieved via RTVUSRPRF before authority check
- Program name passed to SGM580: 'SGM578'
- Read-only - no updates possible

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Course Unit | Course unit record displayed in enquiry |
| User Profile | Group profile retrieved via RTVUSRPRF |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and exits |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM578 | Interactive course unit enquiry screen (RPG) | Available (SCSRC) |
| RTVUSRPRF | Retrieve user profile group | IBM i system command |

---

### Known Gaps

- Full screen field details of SGM578 not confirmed from staged source.
- Role of GRP parameter in the enquiry display logic not fully traced.
