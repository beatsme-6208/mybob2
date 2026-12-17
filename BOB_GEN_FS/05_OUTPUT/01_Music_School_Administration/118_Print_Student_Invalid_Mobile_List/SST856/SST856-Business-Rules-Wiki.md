# SST856 — Print Student With Invalid Mobile List
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S118 |
| Program | SST856CL |
| Menu Title | Print Student With Invalid Mobile List |
| Type | Batch report |
| Auth Program | SGM580 |
| Parameters | STR# (3,0) store number |

---

### How to Access

Submitted via job queue. SGM580 validates authority. STR# filters the report to a specific store.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate a list of students with invalid mobile numbers at a specified store |
| US-002 | School Administrator | Identify students requiring mobile number data correction |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before batch report runs |
| BR-002 | STR# (3-digit store number) filters the report to a specific store |
| BR-003 | Report lists students whose mobile number fails the validity check |
| BR-004 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Student Records filtered by STR#]
    E --> F[Check Mobile Number Validity]
    F --> G[List Students with Invalid Mobile]
    G --> H[Spool to Printer]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| STR# | 3-digit store number to filter the report |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Students checked for mobile validity |
| Store Master | Store filter (STR#) |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST856 | Batch invalid mobile list report (RPG) | Available (SCSRC) |

---

### Known Gaps

- Mobile number validity criteria (format/length check) not confirmed from staged source.
