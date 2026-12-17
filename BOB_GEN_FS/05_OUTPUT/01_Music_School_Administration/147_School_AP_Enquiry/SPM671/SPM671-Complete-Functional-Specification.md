# SPM671 — School AP Enquiry
## Complete Functional Specification

---

## 1. Executive Summary

The School AP Enquiry module (SPM671) provides a read-only interactive enquiry of school Accounts Payable records. Created by TeeCH. On 19/02/2003, TAYLH added STUDN and TYPE parameters to allow programmatic invocation from other programs.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S147 |
| Primary Program | SPM671CL |
| Interactive Program | SPM671 |
| Menu Title | School AP Enquiry |
| Program Type | Interactive CLP + RPG (read-only enquiry) |
| Created By | TeeCH |
| Amendment | 19/02/2003 by TAYLH: added STUDN and TYPE parameters |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM671CL | CL controller program | 01_SOURCE_FILE\ |
| SPM671 | Interactive AP enquiry screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the school AP menu.
2. Select "School AP Enquiry".
3. The SPM671 screen is displayed. Can also be called with STUDN and TYPE by other programs.

---

## 5. Process Flow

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

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM671 | SPM671 (RPG) | Read-only display of school AP records; can be pre-filtered by STUDN and TYPE |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM671CL --> SPM671
    CallingProgram[Other Programs] --> SPM671CL
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Read-only enquiry of school AP records | Business Rules Wiki BR-001 |
| BR-002 | Created by TeeCH | Business Rules Wiki BR-002 |
| BR-003 | 19/02/2003: STUDN and TYPE added for programmatic invocation | Business Rules Wiki BR-003 |
| BR-004 | STUDN pre-selects the student | Business Rules Wiki BR-004 |
| BR-005 | TYPE specifies the AP enquiry type | Business Rules Wiki BR-005 |
| BR-006 | No data modifications permitted | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | View School Accounts Payable Records in Read-Only Mode | High |
| US-002 | Invoke the AP Enquiry With Student and Type Context | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| STUDN | Optional; pre-selects student if provided |
| TYPE | Optional; filters AP enquiry type |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM671 | Interactive AP enquiry screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | TeeCH | Initial creation |
| 19/02/2003 | TAYLH | Added STUDN and TYPE parameters |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| School AP Record | Read-only display |

---

## 14. Known Gaps

- Full AP enquiry screen fields not confirmed.
- TYPE parameter values not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM671 | SCSRC | Available |
