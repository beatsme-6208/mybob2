# STC572 — Active Student Listing
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S114 |
| Program | STC572CL |
| Menu Title | Active Student Listing |
| Type | Batch report (batch reporting program - no interactive screen) |
| Auth Program | SGM580 (SCH, min level 1) |

---

### How to Access

Submitted via job queue. SGM580 validates authority before the batch listing runs.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate a listing of all active students at the school |
| US-002 | School Manager | Review the printed active student list |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates school-level authority (SCH, min level 1) before processing |
| BR-002 | The report lists all students with active status at the school |
| BR-003 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Active Student Records]
    E --> F[Generate Active Student Listing]
    F --> G[Spool to Printer]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Active students listed in the report |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| STC572 | Batch active student listing report (RPG) | Available (SCSRC) |

---

### Known Gaps

- Report selection criteria for "active" status not confirmed from staged source.
