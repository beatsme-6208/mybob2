# SST834 — Student Contact Purification List
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S124 |
| Program | SST834CL |
| Menu Title | Student Contact Purification List |
| Type | Batch report (data quality) |
| Auth Program | SGM580 |

---

### How to Access

Submitted via job queue. SGM580 validates authority before the data quality batch report runs.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate a contact data quality report to identify and purify student contact records |
| US-002 | School Manager | Review contact purification findings |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before batch report runs |
| BR-002 | Report identifies student contact records that require purification (duplicates, invalid formats, missing data) |
| BR-003 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Student Contact Records]
    E --> F[Apply Contact Purification Checks]
    F --> G[List Records Requiring Purification]
    G --> H[Spool to Printer]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Students whose contacts are checked |
| Student Contact | Contact records evaluated for data quality |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST834 | Batch contact purification report (RPG) | Available (SCSRC) |

---

### Known Gaps

- Contact purification criteria (what constitutes a "dirty" record) not confirmed from staged source.
