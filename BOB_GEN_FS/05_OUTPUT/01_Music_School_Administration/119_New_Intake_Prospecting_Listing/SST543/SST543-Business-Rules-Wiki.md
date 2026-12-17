# SST543 — New Intake Prospecting Listing
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S119 |
| Program | SST543CL |
| Menu Title | New Intake Prospecting Listing |
| Type | Batch report |
| Auth | No auth visible in first 8 lines; likely menu-level security |
| Parameters | YYMM (6,0) month, CRSFLG course flag, MBR1 (8A) work file member |

---

### How to Access

Submitted via job queue. YYMM and CRSFLG filter the report to a specific intake month and course type.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Manager | Generate new intake prospecting list for a given month and course type |
| US-002 | Sales/Admin Staff | Identify prospective students for follow-up |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | No explicit authority check in first 8 lines of CLP; access governed at menu level |
| BR-002 | YYMM (6-digit) is the intake month parameter (YYYYMM format) |
| BR-003 | CRSFLG is a course flag that filters the report by course type |
| BR-004 | MBR1 is the work file member name for report output |
| BR-005 | Report lists prospective new students for the specified month and course |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Receive YYMM CRSFLG MBR1 Parameters]
    B --> C[Read New Intake Prospecting Records]
    C --> D[Filter by YYMM and CRSFLG]
    D --> E[Generate Prospecting Listing]
    E --> F[Write to MBR1 Work File]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| YYMM | 6-digit intake month filter |
| CRSFLG | Course flag filter |
| MBR1 | Work file member for output |

---

### Security

- No explicit auth check confirmed in CLP; menu-level security assumed

---

### Data Entities

| Entity | Purpose |
|---|---|
| New Intake Prospect | Prospective students in the listing |
| Course Record | Filtered by CRSFLG |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST543 | Batch new intake prospecting listing (RPG) | Available (SCSRC) |

---

### Known Gaps

- No explicit authority check is a security observation.
- Prospecting data source files not confirmed.
