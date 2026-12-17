# SPM052 — Re-Print Registration Confirmation
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S104 |
| Program | SPM052CL / SPM052 |
| Menu Title | Re-Print Registration Confirmation |
| Type | Interactive screen then batch print |
| Auth Program | SGM580 (min level 1, PRGNM='SPM052') |
| Note | CLP header incorrectly labels source as SPM051CL - copy error in source |

---

### How to Access

Navigate to the On Demand Course menu and select "Re-Print Registration Confirmation". The system validates user authority via SGM580 before displaying the reprint selection screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Re-print the On Demand course registration confirmation for a student |
| US-002 | School Administrator | Cancel the reprint without submitting |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have minimum level 1 authority (SGM580) to access the reprint screen |
| BR-002 | SPM052 (RPG) displays the registration confirmation details for reprint confirmation |
| BR-003 | On confirmation, the CLP submits a batch print job to reprint the registration confirmation |
| BR-004 | On cancellation, the program exits without printing |
| BR-005 | The CLP header erroneously states SPM051CL; this is a known copy error in source - the program is SPM052CL |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Re-Print Registration Confirmation] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM052 Reprint Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Submit Batch Reprint Job]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates minimum level 1 |

---

### Security

- Authentication: SGM580 with minimum level 1
- Program name passed to SGM580: 'SPM052'

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Registration | Registration record whose confirmation is being reprinted |
| Student Master | Student associated with the registration |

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
| SPM052 | Interactive reprint screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- CLP header labelled SPM051CL — this is a source copy error; the actual program is SPM052CL.
- Exact batch print program called on confirmation not confirmed from staged source.
