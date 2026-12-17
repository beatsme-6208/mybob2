# SST858 — Cancel On Demand Course Registered
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S101 |
| Program | SST858CL / SST858 |
| Menu Title | Cancel On Demand Course Registered |
| Type | Interactive with batch backend |
| Created | 12/11/2009 by TAYLH |
| Auth Program | SGM580 (SCH, min level 1, PRGNM='SST858') |

---

### How to Access

Navigate to the On Demand Course menu and select "Cancel On Demand Course Registered". The system validates user authority via SGM580 before displaying the cancellation screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Cancel a registered On Demand course for a student |
| US-002 | School Administrator | Confirm cancellation and trigger backend processing |
| US-003 | School Administrator | Abort cancellation without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have school-level authority (SGM580, SCH, min level 1) to access the cancellation screen |
| BR-002 | Work file is allocated via MBRGET and a member added via ADDMBR WRKSST before the interactive screen is displayed |
| BR-003 | On the cancellation screen (SST858), the user may press KA to cancel the operation or KG to accept/confirm |
| BR-004 | If the user presses KA (cancel), DLTOVR is performed, the work file member is removed via ZAPMBR, and the program exits |
| BR-005 | If the user presses KG (accept), the backend program SST859 is called to perform the actual cancellation processing |
| BR-006 | After SST859 completes, a batch job is submitted via SBMJOB to job queue MENU16 option 9325 for downstream processing |
| BR-007 | The work file member is cleaned up after processing |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Cancel On Demand Course] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit - Insufficient Authority]
    C --> |Yes| E[MBRGET + ADDMBR WRKSST]
    E --> F[Display SST858 Cancellation Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[DLTOVR + ZAPMBR WRKSST]
    H --> I[Exit No Changes]
    G --> |KG - Accept| J[Call SST859 Backend]
    J --> K[SBMJOB MENU16 Option 9325]
    K --> L[Cleanup Work File]
    L --> M[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Work File | MBRGET must succeed before screen is displayed |
| Key Input | Only KA and KG are valid responses on the cancellation screen |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1
- Program name passed to SGM580: 'SST858'

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Course Registration | The registration record being cancelled |
| Work Session File (WRKSST) | Temporary work file holding cancellation context |
| Student Master | Student whose registration is being cancelled |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and program exits |
| Work file allocation failure | MBRGET returns error; CLP exits |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST858 | Interactive cancellation screen (RPG) | Available (SCSRC) |
| SST859 | Backend cancellation processor | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add member to work file | Not confirmed in BIBASSRC |
| ZAPMBR | Delete member from work file | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Job queue submission | Available (CTLSRC) |

---

### Known Gaps

- Source of SST859 (backend processor) not independently reviewed; behaviour inferred from CLP flow.
- Exact fields displayed on the SST858 screen are not confirmed from staged source.
