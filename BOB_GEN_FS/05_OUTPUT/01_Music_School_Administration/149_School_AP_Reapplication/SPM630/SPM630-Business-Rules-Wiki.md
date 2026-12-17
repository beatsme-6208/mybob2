# SPM630 — School AP Re-application
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S149 |
| Program | SPM630CL / SPM630 |
| Menu Title | School AP Re-application |
| Type | Interactive maintenance (two-screen) |
| Auth Program | SGM580 |
| Source | 01_SOURCE_FILE\SPM630CL_School_AP_Reapplication_Request\ |
| Note | Previously documented in an earlier session; full 4 docs generated here |

---

### How to Access

Navigate to the school AP management menu and select "School AP Re-application". SGM580 validates authority before the two-screen maintenance is displayed.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Submit a school AP re-application request |
| US-002 | School Administrator | Complete the second screen with additional re-application details |
| US-003 | School Administrator | Cancel the re-application without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | SGM580 validates authority before the screens are displayed |
| BR-002 | The module uses a two-screen maintenance pattern |
| BR-003 | Screen 1 collects the primary re-application details |
| BR-004 | Screen 2 collects additional details to complete the request |
| BR-005 | On final confirmation, the re-application record is written |
| BR-006 | On cancellation from either screen, no changes are made |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects School AP Re-application] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display Screen 1 - Primary Details]
    E --> F{User Action on Screen 1}
    F --> |Cancel| G[Exit No Changes]
    F --> |Next| H[Display Screen 2 - Additional Details]
    H --> I{User Action on Screen 2}
    I --> |Cancel| G
    I --> |Confirm| J[Write Re-application Record]
    J --> K[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Re-application Fields | Required fields must be completed on both screens |

---

### Security

- Authentication: SGM580

---

### Data Entities

| Entity | Purpose |
|---|---|
| School AP Record | AP record being re-applied |
| Student Master | Student associated with the AP re-application |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM630 | Interactive AP re-application screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Specific field details for both screens not confirmed from staged source.
- Two-screen maintenance pattern details inferred from module facts.
