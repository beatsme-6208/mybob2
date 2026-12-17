# SPM965 — Students AP Comments Entry
## Complete Functional Specification

---

## 1. Executive Summary

The Students AP Comments Entry module (SPM965) allows school administrators to add or update comments against a student's Accounts Payable record. STUDN identifies the student. Created by TeeCH. Companion to SPM671 (School AP Enquiry).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S148 |
| Primary Program | SPM965CL |
| Interactive Program | SPM965 |
| Menu Title | Students AP Comments Entry |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created By | TeeCH |
| Parameters | STUDN (8,0) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM965CL | CL controller program | 01_SOURCE_FILE\ |
| SPM965 | Interactive AP comments entry screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the student AP management menu.
2. Select "Students AP Comments Entry" with STUDN parameter.
3. The SPM965 screen displays the student's AP details and existing comments.

---

## 5. Process Flow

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

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM965 | SPM965 (RPG) | AP comments entry for the specified student |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM965CL --> SPM965
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | STUDN identifies the student | Business Rules Wiki BR-001 |
| BR-002 | SPM965 screen shows AP details and comments | Business Rules Wiki BR-002 |
| BR-003 | Comments associated with AP obligations | Business Rules Wiki BR-003 |
| BR-004 | Multiple comments per student allowed | Business Rules Wiki BR-004 |
| BR-005 | Created by TeeCH | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Add or Update Comments Against a Student's AP Records | High |
| US-002 | Review Existing AP Comments for a Student | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| STUDN | Must be a valid 8-digit student number |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM965 | Interactive AP comments entry | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | TeeCH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| AP Comment | Created or updated |

---

## 14. Known Gaps

- Authority check details not confirmed.
- AP comment record data structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM965 | SCSRC | Available |
