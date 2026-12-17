# SST843 — Student Enrolment and Income Listing
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S125 |
| Program | SST843CL |
| Menu Title | Student Enrolment and Income Listing |
| Type | Batch report |
| Created | 02/12/2008 by TAYLH |
| Auth Program | SGM580 (implied from pattern) |

---

### How to Access

Submitted via job queue. Reports student enrolment counts and income summary.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Manager | Generate a combined enrolment and income summary report |
| US-002 | School Manager | Review income by enrolment period |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Report summarises student enrolment counts alongside income figures |
| BR-002 | Created 02/12/2008 by TAYLH |
| BR-003 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Read Student Enrolment Records]
    B --> C[Calculate Income by Period]
    C --> D[Generate Enrolment and Income Listing]
    D --> E[Spool to Printer]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority (implied) |

---

### Security

- Authentication: SGM580 (implied from pattern)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Enrolment | Enrolment records counted in the report |
| Income Record | Income figures by enrolment period |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST843 | Batch enrolment and income listing (RPG) | Available (SCSRC) |

---

### Known Gaps

- Report date range selection not confirmed from staged source.
- Income calculation logic within SST843 not traced.
