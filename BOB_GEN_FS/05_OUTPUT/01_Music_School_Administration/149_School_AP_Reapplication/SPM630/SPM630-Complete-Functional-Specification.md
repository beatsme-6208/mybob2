# SPM630 — School AP Re-application
## Complete Functional Specification

---

## 1. Executive Summary

The School AP Re-application module (SPM630) allows authorised school administrators to submit an Accounts Payable re-application request for a student. The module uses a two-screen maintenance pattern. SGM580 validates authority. Source files are staged in 01_SOURCE_FILE\SPM630CL_School_AP_Reapplication_Request\.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S149 |
| Primary Program | SPM630CL |
| Interactive Program | SPM630 |
| Menu Title | School AP Re-application |
| Program Type | Interactive CLP + RPG (two-screen maintenance) |
| Auth | SGM580 |
| Note | Previously documented in earlier session; full 4 docs generated for S149 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM630CL | CL controller program | 01_SOURCE_FILE\SPM630CL_School_AP_Reapplication_Request\ |
| SPM630 | Interactive AP re-application screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the school AP management menu.
2. Select "School AP Re-application".
3. SGM580 validates authority; two-screen maintenance begins.

---

## 5. Process Flow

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

## 6. Screen Descriptions

| Screen | Description |
|---|---|
| Screen 1 | Primary re-application details entry |
| Screen 2 | Additional re-application details to complete the request |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM630CL --> SGM580
    SPM630CL --> SPM630
    SPM630 --> Screen1[Screen 1 - Primary Details]
    SPM630 --> Screen2[Screen 2 - Additional Details]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | Two-screen maintenance pattern | Business Rules Wiki BR-002 |
| BR-003 | Screen 1 collects primary re-application details | Business Rules Wiki BR-003 |
| BR-004 | Screen 2 collects additional details | Business Rules Wiki BR-004 |
| BR-005 | Re-application record written on final confirmation | Business Rules Wiki BR-005 |
| BR-006 | Cancel from either screen exits without changes | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Submit a School AP Re-application Request | High |
| US-002 | Complete the Second Screen with Additional Re-application Details | High |
| US-003 | Cancel the Re-application Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Re-application Fields | Required fields on both screens |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM630 | Interactive AP re-application screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| AP Re-application | Created |

---

## 14. Known Gaps

- Specific field details for both screens not confirmed.
- Two-screen pattern details inferred from module facts.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM630 | SCSRC | Available |
