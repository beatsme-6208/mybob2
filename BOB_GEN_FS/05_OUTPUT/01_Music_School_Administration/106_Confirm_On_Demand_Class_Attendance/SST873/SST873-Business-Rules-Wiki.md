# SST873 — Confirm On Demand Class Attendance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S106 |
| Program | SST873CL / SST873 |
| Menu Title | Confirm On Demand Class Attendance |
| Type | Interactive with batch backend |
| Created | 14/12/2009 by TAYLH |
| Auth Program | None - no authentication in CLP; calls SST873 directly |

---

### How to Access

Navigate to the On Demand Course menu and select "Confirm On Demand Class Attendance". There is no authority check in the CLP; the interactive SST873 screen is displayed after work file setup.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Record student attendance for an On Demand class |
| US-002 | School Administrator | Confirm attendance and submit backend job |
| US-003 | School Administrator | Cancel attendance entry without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | No explicit authority check in the CLP; access is controlled at the menu level |
| BR-002 | Work file is allocated via MBRGET and ADDMBR before the interactive screen is displayed |
| BR-003 | The SST873 screen allows the user to confirm or cancel attendance entry |
| BR-004 | If the user presses KA (cancel), the work file member is removed via ZAPMBR and the program exits |
| BR-005 | If the user presses KG (confirm), a batch job is submitted to job queue MENU16 option 9325 |
| BR-006 | The batch job processes attendance confirmation for the On Demand class |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Confirm On Demand Class Attendance] --> B[MBRGET + ADDMBR Work File]
    B --> C[Display SST873 Attendance Screen]
    C --> D{Key Pressed}
    D --> |KA - Cancel| E[ZAPMBR Work File]
    E --> F[Exit No Changes]
    D --> |KG - Confirm| G[SBMJOB MENU16 Option 9325]
    G --> H[Cleanup Work File]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Work File | MBRGET must succeed before screen display |
| Key Input | KA to cancel, KG to confirm |

---

### Security

- No SGM580 or SST887 authentication in this CLP
- Access is assumed to be governed by menu-level security
- Note: Absence of explicit auth check is a security observation

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Class Attendance | Attendance record being confirmed |
| Work File | Temporary session file |
| Batch Job | Downstream attendance processing |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Work file error | MBRGET fails, program exits |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST873 | Interactive attendance screen (RPG) | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add member to work file | Not confirmed in BIBASSRC |
| ZAPMBR | Delete member from work file | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Attendance batch job queue | Available (CTLSRC) |

---

### Known Gaps

- No explicit authority check in CLP; security relies on menu-level controls.
- Exact work file name not confirmed from module facts (inferred as generic work file).
- Downstream attendance processing details within batch job not analysed.
