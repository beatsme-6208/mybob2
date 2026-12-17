# SST682 — Active Student Information Listing
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S115 |
| Program | SST682CL |
| Menu Title | Active Student Information Listing |
| Type | Batch report (batch reporting program - no interactive screen) |
| Auth Program | SGM580 (SCH, min level 1) |
| Parameters | INNBRC (5A char version of INNBR) |

---

### How to Access

Submitted via job queue. SGM580 validates authority. INNBRC filters the report by class/instrument.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Generate detailed active student information report filtered by class |
| US-002 | School Manager | Review student contact and enrolment details |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates school-level authority (SCH, min level 1) |
| BR-002 | INNBRC (5A) is the character class/instrument number filter |
| BR-003 | Report includes detailed student information (contact details, enrolment data) for active students |
| BR-004 | Output is a printed spool file |

---

### Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Active Student Records filtered by INNBRC]
    E --> F[Generate Student Information Listing]
    F --> G[Spool to Printer]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| INNBRC | 5-character class/instrument number filter |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Active students in the report |
| Student Contact | Contact details included in the listing |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST682 | Batch active student information listing (RPG) | Available (SCSRC) |

---

### Known Gaps

- Exact information fields included in the report not confirmed from staged source.
