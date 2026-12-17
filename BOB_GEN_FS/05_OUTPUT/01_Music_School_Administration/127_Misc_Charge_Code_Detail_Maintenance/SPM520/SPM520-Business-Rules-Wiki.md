# SPM520 — Misc. Charge Code Detail Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S127 |
| Program | SPM520CL / SPM520 |
| Menu Title | Misc. Charge Code Detail Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 |
| Companion | SPM504 (header maintenance) |

---

### How to Access

Navigate to the charge code maintenance menu and select "Misc. Charge Code Detail Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or update a miscellaneous charge code detail record |
| US-002 | School Administrator | Delete an existing charge code detail |
| US-003 | School Administrator | Cancel and exit without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority |
| BR-002 | SPM520 maintains the detail records for miscellaneous charge codes |
| BR-003 | Charge code details are child records linked to headers maintained in SPM504 |
| BR-004 | Standard maintenance pattern: add, change, delete |
| BR-005 | A detail record must be linked to a valid header |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Misc Charge Code Detail Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM520 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Change/Delete| H[Write Charge Code Detail]
    H --> I[Confirm to User]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Header Reference | Detail must reference a valid charge code header |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| Misc Charge Code Header | Parent header record (maintained in SPM504) |
| Misc Charge Code Detail | The detail record being maintained |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM520 | Interactive charge code detail maintenance (RPG) | Available (SCSRC) |
| SPM504 | Companion header maintenance | Available (SCSRC) |

---

### Known Gaps

- Charge code detail data structure fields not confirmed from staged source.
