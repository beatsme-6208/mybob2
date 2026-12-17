# SPM949 — Student Outstanding Comments Entry
## Complete Functional Specification

---

## 1. Executive Summary

The Student Outstanding Comments Entry module (SPM949) allows school administrators to add or update comments against a student with an outstanding balance. STUDN identifies the student. Created by TeeCH.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S132 |
| Primary Program | SPM949CL |
| Interactive Program | SPM949 |
| Menu Title | Student Outstanding Comments Entry |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created By | TeeCH |
| Parameters | STUDN (8,0) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM949CL | CL controller program | 01_SOURCE_FILE\ |
| SPM949 | Interactive comments entry screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the student outstanding management menu.
2. Select "Student Outstanding Comments Entry" with STUDN parameter.
3. The SPM949 screen displays the student's outstanding details and comments.

---

## 5. Process Flow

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

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM949 | SPM949 (RPG) | Display and entry of comments against student outstanding balance |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM949CL --> SPM949
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | STUDN (8-digit) identifies the student | Business Rules Wiki BR-001 |
| BR-002 | SPM949 displays outstanding balance comments | Business Rules Wiki BR-002 |
| BR-003 | Comments associated with students with outstanding obligations | Business Rules Wiki BR-003 |
| BR-004 | Multiple comments may exist per student | Business Rules Wiki BR-004 |
| BR-005 | Created by TeeCH | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Add or Update Comments Against a Student with Outstanding Balance | High |
| US-002 | Review Existing Comments for a Student | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| STUDN | Must be a valid 8-digit student number |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM949 | Interactive comments entry screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | TeeCH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Outstanding Comment | Created or updated |

---

## 14. Known Gaps

- Authority check details not confirmed.
- Comment record data structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM949 | SCSRC | Available |
