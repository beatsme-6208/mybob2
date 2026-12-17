# SST885 — Cancel On Demand Lesson and Send SMS
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S105 |
| Program | SST885CL / SST885 |
| Menu Title | Cancel On Demand Lesson and Send SMS |
| Type | Interactive with batch backend and SMS |
| Created | 20/01/2010 by TAYLH |
| Auth Program | SST887 (NOT SGM580 - dedicated auth; returns WMTNUM, checks CANCOD) |

---

### How to Access

Navigate to the On Demand Course menu and select "Cancel On Demand Lesson and Send SMS". The system validates user authority via SST887 before displaying the cancellation screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Cancel an On Demand lesson and trigger SMS notification |
| US-002 | School Administrator | Confirm the cancellation and submit batch jobs |
| US-003 | School Administrator | Abort the cancellation without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Authentication is performed by SST887 (not SGM580); SST887 returns WMTNUM and checks CANCOD |
| BR-002 | If authentication fails (CANCOD check), the program exits without displaying the cancellation screen |
| BR-003 | Work file WRKSSN is allocated via MBRGET and ADDMBR before the interactive screen is displayed |
| BR-004 | The SST885 screen allows the user to confirm or abort the lesson cancellation |
| BR-005 | If the user presses KA (cancel), DLTOVR and ZAPMBR WRKSSN are called and the program exits without changes |
| BR-006 | If the user presses KG (accept), a batch job is submitted to job queue MENU16 option 9325 for cancellation processing |
| BR-007 | An additional SBMJOB is submitted for SMS notification to affected students |
| BR-008 | WMTNUM returned by SST887 is used in the work session context |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Cancel On Demand Lesson] --> B[SST887 Auth Check]
    B --> C{CANCOD Valid}
    C --> |No| D[Exit - Not Authorised]
    C --> |Yes| E[MBRGET + ADDMBR WRKSSN]
    E --> F[Display SST885 Cancellation Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[DLTOVR + ZAPMBR WRKSSN]
    H --> I[Exit No Changes]
    G --> |KG - Accept| J[SBMJOB MENU16 Option 9325]
    J --> K[SBMJOB SMS Notification]
    K --> L[Cleanup Work File]
    L --> M[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Authority | SST887 validates WMTNUM and CANCOD |
| Work File | MBRGET must succeed before screen display |
| Key Input | KA to abort, KG to confirm |

---

### Security

- Authentication: SST887 (dedicated On Demand cancel authority program)
- WMTNUM and CANCOD are returned/validated by SST887
- This module does NOT use SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Lesson | The lesson being cancelled |
| Work Session File (WRKSSN) | Temporary work file for cancellation session |
| Student Master | Students notified via SMS |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| CANCOD invalid | SST887 rejects and program exits |
| Work file error | MBRGET fails, program exits |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST887 | Dedicated auth program (returns WMTNUM, checks CANCOD) | Available (SCSRC) |
| SST885 | Interactive cancellation screen (RPG) | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add member to work file | Not confirmed in BIBASSRC |
| ZAPMBR | Delete member from work file | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Cancellation batch job queue | Available (CTLSRC) |
| SBMJOB (SMS) | SMS notification batch job | Available (CTLSRC) |

---

### Known Gaps

- Full CANCOD validation logic within SST887 not independently reviewed.
- SMS batch program identity not confirmed from staged source.
