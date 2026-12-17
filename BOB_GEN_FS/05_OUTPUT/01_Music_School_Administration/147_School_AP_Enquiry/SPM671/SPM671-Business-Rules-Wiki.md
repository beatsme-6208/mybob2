# SPM671 — School AP Enquiry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S147 |
| Program | SPM671CL / SPM671 |
| Menu Title | School AP Enquiry |
| Type | Interactive read-only enquiry |
| Created By | TeeCH |
| Amendment | 19/02/2003 by TAYLH: added STUDN and TYPE to allow call by other programs |

---

### How to Access

Navigate to the school AP menu and select "School AP Enquiry". The read-only enquiry is displayed. Can also be called programmatically with STUDN and TYPE parameters.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | View school Accounts Payable records in read-only mode |
| US-002 | Calling Program | Invoke the AP enquiry with student number and type for context-sensitive display |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Read-only enquiry of school Accounts Payable records |
| BR-002 | Created by TeeCH |
| BR-003 | On 19/02/2003, TAYLH added STUDN and TYPE parameters to allow call by other programs |
| BR-004 | STUDN (student number) allows the calling program to pre-select a student |
| BR-005 | TYPE parameter allows the calling program to specify the type of AP enquiry |
| BR-006 | No data modifications are permitted from this screen |

---

### Process Flow

```mermaid
flowchart TD
    A[User or Program Calls SPM671CL] --> B[Receive STUDN and TYPE Parameters]
    B --> C[Display SPM671 AP Enquiry Screen]
    C --> D[User Browses AP Records]
    D --> E[User Exits]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| STUDN | Optional; pre-selects student if provided |
| TYPE | Optional; filters AP enquiry type |

---

### Security

- Access governed by calling context
- Read-only enquiry

---

### Data Entities

| Entity | Purpose |
|---|---|
| School AP Record | Accounts Payable records displayed in the enquiry |
| Student Master | Student pre-selected via STUDN parameter |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM671 | Interactive AP enquiry screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Full AP enquiry screen fields not confirmed from staged source.
- TYPE parameter values not confirmed.
