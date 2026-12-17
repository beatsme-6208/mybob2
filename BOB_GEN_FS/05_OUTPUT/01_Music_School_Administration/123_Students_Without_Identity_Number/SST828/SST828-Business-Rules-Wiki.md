# SST828 — List of Students Without Identity Number
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S123 |
| Program | SST828CL |
| Menu Title | List of Students Without Identity Number |
| Type | Batch report |
| Auth Program | SGM580 |
| Parameters | STR# (store number) |

---

### How to Access

Submitted via job queue. SGM580 validates authority. STR# filters the report to a specific store.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate a list of students who have no identity number recorded |
| US-002 | School Administrator | Identify and correct missing identity number records |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before batch report runs |
| BR-002 | STR# filters the report to a specific store |
| BR-003 | Report lists all students where the identity number field is blank or missing |
| BR-004 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Student Records filtered by STR#]
    E --> F[Check Identity Number Field]
    F --> G[List Students without Identity Number]
    G --> H[Spool to Printer]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| STR# | Store number filter |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Students checked for identity number |
| Store Master | Store filter (STR#) |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST828 | Batch missing identity number report (RPG) | Available (SCSRC) |

---

### Known Gaps

- Identity number field name in student master not confirmed from staged source.
