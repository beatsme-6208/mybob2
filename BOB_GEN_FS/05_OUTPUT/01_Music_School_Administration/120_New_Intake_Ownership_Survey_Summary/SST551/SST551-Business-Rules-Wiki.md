# SST551 — New Intake Ownership Survey Summary
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S120 |
| Program | SST551CL |
| Menu Title | New Intake Ownership Survey Summary |
| Type | Batch report |
| Parameters | MBR (8A), INNBRC (5A), OPT1 (1A), OPT2 (1A) |

---

### How to Access

Submitted via job queue. Parameters filter the survey summary by instrument class and options.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Manager | Generate new intake ownership survey summary filtered by class and options |
| US-002 | School Manager | Analyse instrument ownership patterns among new intakes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | MBR (8A) is the work file member for report output |
| BR-002 | INNBRC (5A) is the class/instrument number filter |
| BR-003 | OPT1 (1A) and OPT2 (1A) are option flags that control report content |
| BR-004 | Report summarises instrument ownership survey responses from new intake students |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Receive MBR INNBRC OPT1 OPT2 Parameters]
    B --> C[Read New Intake Survey Records filtered by INNBRC]
    C --> D[Apply OPT1 and OPT2 Filters]
    D --> E[Generate Ownership Survey Summary]
    E --> F[Write to MBR Work File]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| MBR | 8-character work file member name |
| INNBRC | 5-character instrument/class filter |
| OPT1/OPT2 | Single character option flags |

---

### Security

- No explicit auth check confirmed in CLP

---

### Data Entities

| Entity | Purpose |
|---|---|
| New Intake Student | Students in the survey |
| Instrument Ownership Survey | Survey responses from new students |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SST551 | Batch ownership survey summary report (RPG) | Available (SCSRC) |

---

### Known Gaps

- OPT1 and OPT2 option flag meanings not confirmed from staged source.
- Survey data source files not confirmed.
