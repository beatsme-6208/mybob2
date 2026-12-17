# SPM504 — Misc. Charge Code Header Maintenance
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S126 |
| Program | SPM504CL / SPM504 |
| Menu Title | Misc. Charge Code Header Maintenance |
| Type | Interactive maintenance |
| Auth Program | SGM580 (SCH, min level 1) |

---

### How to Access

Navigate to the charge code maintenance menu and select "Misc. Charge Code Header Maintenance". SGM580 validates authority before the maintenance screen is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Create or update a miscellaneous charge code header |
| US-002 | School Administrator | Delete an existing charge code header |
| US-003 | School Administrator | Cancel and exit without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates school-level authority (SCH, min level 1) |
| BR-002 | SPM504 maintains the header records for miscellaneous charge codes |
| BR-003 | Charge code headers are the parent records; details are maintained in SPM520 |
| BR-004 | Standard maintenance pattern: add, change, delete operations |
| BR-005 | Changes are committed on confirmation within the interactive RPG program |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Misc Charge Code Header Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM504 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Change/Delete| H[Write Charge Code Header]
    H --> I[Confirm to User]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Charge Code | Must be unique for Add operations |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1

---

### Data Entities

| Entity | Purpose |
|---|---|
| Misc Charge Code Header | The charge code header record being maintained |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM504 | Interactive charge code header maintenance (RPG) | Available (SCSRC) |
| SPM520 | Companion detail maintenance program | Available (SCSRC) |

---

### Known Gaps

- Charge code header data structure fields not confirmed from staged source.
