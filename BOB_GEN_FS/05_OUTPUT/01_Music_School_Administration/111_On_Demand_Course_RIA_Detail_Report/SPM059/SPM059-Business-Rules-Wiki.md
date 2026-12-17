# SPM059 — On Demand Course RIA Detail Report
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S111 |
| Program | SPM059CL |
| Menu Title | On Demand Course RIA Detail Report |
| Type | Batch report (batch reporting program - no interactive screen) |
| Parameters | CANCOD (8A), MTRNUM (1A), MBR1 (8A), XRUNDT, XRUNTM, XSCHDT, XSCHTM, ASDT |

---

### How to Access

This is a batch-only reporting program. It is submitted via job queue by a calling program or menu option. Users do not interact with the report directly.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Manager | Generate an RIA (Revenue Impact Analysis) detail report for On Demand courses |
| US-002 | School Manager | Review cancellation impact on course revenue |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | CANCOD (8-char) is the cancellation code used to filter the report |
| BR-002 | MTRNUM (1-char) is the matter number used to identify the specific RIA context |
| BR-003 | MBR1 (8-char) is the work file member name used for report output |
| BR-004 | XRUNDT and XRUNTM are the actual run date and time |
| BR-005 | XSCHDT and XSCHTM are the scheduled run date and time |
| BR-006 | ASDT is the assessment date parameter |
| BR-007 | The report details the revenue impact of On Demand course cancellations |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Started by Calling Program] --> B[Receive Parameters CANCOD MTRNUM MBR1 Dates]
    B --> C[Read On Demand Course Cancellation Records]
    C --> D[Calculate Revenue Impact per Cancellation]
    D --> E[Write RIA Detail Report]
    E --> F[End Batch Job]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| CANCOD | 8-character cancellation code required |
| MTRNUM | 1-character matter number required |
| XRUNDT/XRUNTM | Run timestamp for report header |

---

### Security

- No explicit authority check documented in CLP parameters
- Access governed by job queue submission from calling program

---

### Data Entities

| Entity | Purpose |
|---|---|
| On Demand Course Cancellation | Cancellation records driving the RIA report |
| Revenue Impact Record | Calculated revenue impact for each cancellation |
| Report Output | Written to work file member MBR1 |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Invalid CANCOD | Report returns no rows or error |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM059 | Batch RIA report generator (RPG) | Available (SCSRC) |

---

### Known Gaps

- Full parameter descriptions for XRUNDT, XRUNTM, XSCHDT, XSCHTM field widths not confirmed.
- Exact report layout and RIA calculation logic within SPM059 RPG not traced from staged source.
