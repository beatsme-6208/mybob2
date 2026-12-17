# SPM051 — Print Lesson Plan
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S103 |
| Program | SPM051CL / SPM051 |
| Menu Title | Print Lesson Plan |
| Type | Interactive screen then batch print |
| Created | 23/11/2009 by TeeCH |
| Auth Program | SGM580 (min level 1, PRGNM='SPM051') |
| Parameters | STD# (8,0), CLS# (8,0), KEY (2A), PRT01, PRT02 printer devices, SDATE (8,0) |

---

### How to Access

Navigate to the On Demand Course menu and select "Print Lesson Plan". The system validates user authority via SGM580 before displaying the lesson plan print selection screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Select lesson plan options on the interactive screen |
| US-002 | School Administrator | Submit the lesson plan print job to batch |
| US-003 | School Administrator | Cancel the print without submitting |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have minimum level 1 authority (SGM580) to access the print screen |
| BR-002 | The CLP accepts STD# (student number), CLS# (class number), KEY (2-char action key), PRT01 and PRT02 (printer device names), and SDATE (schedule date) as parameters |
| BR-003 | SPM051 (RPG) displays an interactive screen where the user confirms or adjusts lesson plan print options |
| BR-004 | On confirmation, the CLP submits a batch print job for the lesson plan |
| BR-005 | On cancellation, the program exits without submitting a print job |
| BR-006 | PRT01 and PRT02 define the target printer devices for output |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Print Lesson Plan] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM051 Options Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Submit Batch Print Job]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates minimum level 1 |
| STD# | Student number passed as parameter |
| CLS# | Class number passed as parameter |
| PRT01/PRT02 | Must be valid printer device names |
| SDATE | Schedule date in YYYYMMDD format |

---

### Security

- Authentication: SGM580 with minimum level 1
- Program name passed to SGM580: 'SPM051'

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student whose lesson plan is being printed |
| Lesson Plan | On Demand lesson plan details |
| Class Record | Class associated with the lesson plan |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and exits |
| Invalid printer | SPM051 or batch job reports error |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM051 | Interactive print options screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Exact batch program called by SBMJOB for print not confirmed from staged source.
- PRT02 usage (secondary printer) not fully detailed.
