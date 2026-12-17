# SPM621 — Update Bounced Cheque
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S131 |
| Program | SPM621CL |
| Menu Title | Update Bounced Cheque |
| Type | Interactive with batch backend |
| Job Queue Variables | RUNQ, CTLQS and others defined in CLP |

---

### How to Access

Navigate to the payment processing menu and select "Update Bounced Cheque". The interactive screen is shown; on confirmation a batch job is submitted.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Record a cheque payment as bounced |
| US-002 | School Administrator | Confirm and submit bounced cheque processing |
| US-003 | School Administrator | Cancel without making changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | The CLP defines job queue variables (RUNQ, CTLQS) for batch job submission |
| BR-002 | SPM621 interactive screen allows entry of bounced cheque details |
| BR-003 | On confirmation, a batch job is submitted to process the bounced cheque consequences |
| BR-004 | Processing consequences may include reversing the payment, updating student outstanding balance, and generating notifications |
| BR-005 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Update Bounced Cheque] --> B[Display SPM621 Bounced Cheque Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Confirm| E[Submit Batch Job - RUNQ/CTLQS]
    E --> F[Batch Processes Bounced Cheque Consequences]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| Cheque Reference | Must match an existing cheque payment record |
| Bounced Date | Must be a valid date |

---

### Security

- Access governed by calling context; job queue defined with RUNQ and CTLQS variables

---

### Data Entities

| Entity | Purpose |
|---|---|
| Cheque Payment Record | The payment record being marked as bounced |
| Student Outstanding Balance | Updated as a consequence of the bounce |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM621 | Interactive bounced cheque screen (RPG) | Available (SCSRC) |
| SBMJOB | Batch job submission | Available (CTLSRC) |

---

### Known Gaps

- Full list of CTLQS and RUNQ job queue variable values not confirmed.
- Downstream bounce processing consequences within batch job not fully traced.
