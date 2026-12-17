# SST911 — Transfer On Demand Class To Other School
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S107 |
| Program | SST911CL / SST911 |
| Menu Title | Transfer On Demand Class To Other School |
| Type | Interactive with batch backend |
| Auth Program | SGM580 (SCH, min level 1, PRGNM='SST911') |
| Parameters | STU# (8,0), CLASS# (8,0), CARD (1A), STRDT (8,0) |

---

### How to Access

Navigate to the On Demand Course menu and select "Transfer On Demand Class To Other School". The system validates user authority via SGM580 before displaying the transfer screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Transfer an On Demand class registration to a different school |
| US-002 | School Administrator | Confirm the transfer and submit for batch processing |
| US-003 | School Administrator | Cancel the transfer without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have school-level authority (SGM580, SCH, min level 1, PRGNM='SST911') |
| BR-002 | The CLP receives STU# (student number), CLASS# (class number), CARD (1-char card indicator), and STRDT (start date 8-digit) |
| BR-003 | Multiple work files are allocated via MBRGET before the interactive screen is displayed |
| BR-004 | The SST911 screen displays the class details and allows entry of the target school |
| BR-005 | On confirmation (KG), a batch job is submitted via SBMJOB to MENU16 option 9325 |
| BR-006 | On cancellation (KA), work files are cleaned up and the program exits without changes |
| BR-007 | This module follows the same structural pattern as SST853CL (On Demand Course Registration) |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Transfer On Demand Class] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[MBRGET Multiple Work Files]
    E --> F[Display SST911 Transfer Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[Cleanup Work Files]
    H --> I[Exit No Changes]
    G --> |KG - Confirm| J[SBMJOB MENU16 Option 9325]
    J --> K[Cleanup Work Files]
    K --> L[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| STU# | Student number must be valid |
| CLASS# | Class number must be valid |
| STRDT | Start date in YYYYMMDD format |
| CARD | Single character card indicator |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1
- Program name passed to SGM580: 'SST911'

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student whose class is being transferred |
| On Demand Class | The class being transferred to another school |
| School Master | Source and destination school records |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and exits |
| Work file error | MBRGET fails, program exits |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST911 | Interactive transfer screen (RPG) | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add work file members | Not confirmed in BIBASSRC |
| ZAPMBR | Delete work file members | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Transfer batch job queue | Available (CTLSRC) |

---

### Known Gaps

- Exact work file names not fully confirmed.
- Downstream transfer processing within MENU16/9325 batch job not traced.
