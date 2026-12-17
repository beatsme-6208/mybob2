# SPM157 — Active Student Other Member Expiry Date List
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S117 |
| Program | SPM157CL |
| Menu Title | Active Student Other Member Expiry Date List |
| Type | Batch report with interactive front-end |
| Auth Program | SGM580 |
| Work File | MBR1 allocated before batch submission |

---

### How to Access

Navigate to the student reports menu and select this option. SGM580 validates authority. SPM157 is called interactively, then a batch job is submitted.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | List active students whose Other Member membership is approaching or has passed expiry |
| US-002 | School Manager | Review and act on expiring memberships |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the interactive screen is shown |
| BR-002 | MBR1 work file member is allocated before SPM157 is called |
| BR-003 | SPM157 (RPG) is called interactively for user to confirm parameters |
| BR-004 | On confirmation, a batch job is submitted for the actual report generation |
| BR-005 | Report lists active students where the Other Member expiry date meets the selection criteria |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Active Student Other Member Expiry Date List] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Allocate MBR1 Work File]
    E --> F[Call SPM157 Interactive Screen]
    F --> G{User Confirms}
    G --> |Cancel| H[Cleanup and Exit]
    G --> |Confirm| I[Submit Batch Report Job]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| MBR1 | Work file must be successfully allocated |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Active students in the report |
| Other Member Expiry | Expiry date for Other Member benefit |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM157 | Interactive parameter screen (RPG) | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |

---

### Known Gaps

- Exact selection criteria for "approaching expiry" not confirmed.
