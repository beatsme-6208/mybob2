# SPM949 — Student Outstanding Comments Entry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S132 |
| Program | SPM949CL / SPM949 |
| Menu Title | Student Outstanding Comments Entry |
| Type | Interactive maintenance |
| Created By | TeeCH |
| Parameters | STUDN (8,0) student number |

---

### How to Access

Navigate to the student outstanding management menu and select "Student Outstanding Comments Entry". The user enters or reviews comments for a specific student with outstanding balances.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Add or update comments against a student with an outstanding balance |
| US-002 | School Administrator | Review existing comments for a student |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | STUDN (8-digit student number) is passed as a parameter to identify the student |
| BR-002 | SPM949 displays the student's outstanding balance comments for entry or review |
| BR-003 | Comments are associated with students who have outstanding financial obligations |
| BR-004 | Multiple comment entries may exist for one student |
| BR-005 | Created by TeeCH |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Student Outstanding Comments Entry] --> B[Receive STUDN Parameter]
    B --> C[Display SPM949 Comments Screen]
    C --> D{User Action}
    D --> |Cancel| E[Exit No Changes]
    D --> |Save| F[Write Comment Record]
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

- Access governed by calling program context (TeeCH created)

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student with outstanding balance |
| Outstanding Comment | Comment record being entered or reviewed |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SPM949 | Interactive comments entry screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Authority check details not confirmed from module facts.
- Comment record data structure not confirmed.
