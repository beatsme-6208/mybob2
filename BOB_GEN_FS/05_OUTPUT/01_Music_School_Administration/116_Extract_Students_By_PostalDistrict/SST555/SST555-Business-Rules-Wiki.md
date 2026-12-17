# SST555 — Extract Students Records By Postal District
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S116 |
| Program | SST555CL |
| Menu Title | Extract Students Records By Postal District |
| Type | Batch extract/report |
| Auth Program | SGM580 |
| Amendment | 08/08/2012 - added date month parameter for SST555JQ |

---

### How to Access

Submitted via job queue. SGM580 validates authority. The batch job SST555JQ is submitted for the postal district extraction.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Manager | Extract student records grouped by postal district for mailing campaigns or analysis |
| US-002 | School Manager | Filter extraction by date month |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before processing |
| BR-002 | The CLP submits SST555JQ to the job queue for the actual extraction |
| BR-003 | An amendment on 08/08/2012 added a date month parameter to SST555JQ |
| BR-004 | The date month parameter allows filtering the student extract by a specific month |
| BR-005 | Output groups students by their postal district |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Submit SST555JQ to Job Queue]
    E --> F[SST555JQ Extracts Students by Postal District]
    F --> G[Generate Extract Report]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Date Month | Added 08/08/2012; filters extract by month |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Students extracted by postal district |
| Postal District | Grouping key for the extract |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST555JQ | Batch postal district extraction job | Available (SCSRC) |

---

### Known Gaps

- Full parameter list for SST555JQ not confirmed from staged source.
- Postal district field source not confirmed.
