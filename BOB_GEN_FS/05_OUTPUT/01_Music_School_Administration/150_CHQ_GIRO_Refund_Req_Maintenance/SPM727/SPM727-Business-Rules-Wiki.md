# SPM727 — CHQ/GIRO Refund Request Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S150 |
| Program | SPM727CL / SPM727 |
| Menu Title | CHQ/GIRO Refund Request Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Parameters | REFTXN (1A), RSTS ('R'), BCH# (8,0) |

---

### How to Access

Navigate to the refund management menu and select "CHQ/GIRO Refund Request Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or maintain a CHQ/GIRO refund request |
| US-002 | School Administrator | Cancel the refund request entry without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority |
| BR-002 | REFTXN (1A) is the reference transaction type indicator |
| BR-003 | RSTS value 'R' indicates refund status |
| BR-004 | BCH# (8-digit) is the batch number for the refund |
| BR-005 | SPM727 maintains CHQ (cheque) and GIRO refund request records |
| BR-006 | On confirmation, the refund request record is written |
| BR-007 | On cancellation, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects CHQ/GIRO Refund Request Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM727 Refund Request Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Refund Request Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| REFTXN | 1-character reference transaction type |
| RSTS | Must be 'R' for refund status |
| BCH# | 8-digit batch number |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| CHQ/GIRO Refund Request | Refund request record being maintained |
| Payment Transaction | Original payment transaction being refunded |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM727 | Interactive refund request maintenance (RPG) | Available (SCSRC) |

---

### Known Gaps

- REFTXN transaction type values not confirmed.
- Full refund request data structure not confirmed from staged source.
