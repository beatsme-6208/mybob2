# SPM965 — Students AP Comments Entry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S148 |
| Program | SPM965CL / SPM965 |
| Menu Title | Students AP Comments Entry |
| Type | Interactive maintenance |
| Created By | TeeCH |
| Parameters | STUDN (8,0) student number |

---

### How to Access

Navigate to the student AP management menu and select "Students AP Comments Entry". The student number is passed as STUDN. The user maintains comments against the student's AP records.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Add or update comments against a student's AP records |
| US-002 | School Administrator | Review existing AP comments for a student |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | STUDN (8-digit student number) identifies the student |
| BR-002 | SPM965 screen displays and allows entry of comments against student AP records |
| BR-003 | Comments are associated with Accounts Payable obligations |
| BR-004 | Multiple comments may exist per student |
| BR-005 | Created by TeeCH |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Students AP Comments Entry] --> B[Receive STUDN Parameter]
    B --> C[Display SPM965 AP Comments Screen]
    C --> D{User Action}
    D --> |Cancel| E[Exit No Changes]
    D --> |Save| F[Write AP Comment Record]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| STUDN | Must be a valid 8-digit student number |

---

### Security

- Access governed by calling context (TeeCH created)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student with AP record |
| AP Comment | Comment record against the AP obligation |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM965 | Interactive AP comments entry screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Authority check details not confirmed.
- AP comment record data structure not confirmed.
