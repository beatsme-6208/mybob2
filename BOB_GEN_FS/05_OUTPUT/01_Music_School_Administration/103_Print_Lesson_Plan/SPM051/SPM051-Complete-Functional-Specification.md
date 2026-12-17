# SPM051 — Print Lesson Plan
## Complete Functional Specification

---

## 1. Executive Summary

The Print Lesson Plan module (SPM051) allows authorised school administrators to print an On Demand lesson plan for a specific student, class, and schedule date. An interactive options screen is displayed; on confirmation, a batch print job is submitted to the designated printer devices.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S103 |
| Primary Program | SPM051CL |
| Interactive Program | SPM051 |
| Menu Title | Print Lesson Plan |
| Program Type | Interactive CLP + RPG with batch print |
| Created | 23/11/2009 |
| Created By | TeeCH |
| Parameters | STD# (8,0), CLS# (8,0), KEY (2A), PRT01 (10A), PRT02 (10A), SDATE (8,0) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM051CL | CL controller program | 01_SOURCE_FILE\ |
| SPM051 | Interactive print options RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with minimum level 1 authority.
2. Navigate to the On Demand Course menu.
3. Select "Print Lesson Plan".
4. The system verifies authority via SGM580 and displays the SPM051 options screen.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Print Lesson Plan] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM051 Options Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Submit Batch Print Job]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM051 | SPM051 (RPG) | Displays lesson plan options for confirmation; user selects printer and date |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM051CL --> SGM580
    SPM051CL --> SPM051
    SPM051CL --> SBMJOB
    SBMJOB --> BatchPrintJob[Batch Print Job]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (min level 1) | Business Rules Wiki BR-001 |
| BR-002 | CLP accepts STD#, CLS#, KEY, PRT01, PRT02, SDATE as parameters | Business Rules Wiki BR-002 |
| BR-003 | SPM051 screen confirms print options before submission | Business Rules Wiki BR-003 |
| BR-004 | On confirmation, batch print job is submitted | Business Rules Wiki BR-004 |
| BR-005 | On cancellation, program exits without printing | Business Rules Wiki BR-005 |
| BR-006 | PRT01 and PRT02 define target printer devices | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Select Lesson Plan Print Options | Medium |
| US-002 | Submit the Lesson Plan Print Job to Batch | High |
| US-003 | Cancel the Print Without Submitting | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates minimum level 1 |
| STD# | Student number passed as parameter |
| CLS# | Class number passed as parameter |
| PRT01/PRT02 | Must be valid printer device names |
| SDATE | Schedule date in YYYYMMDD format |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM051 | Interactive print options screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 23/11/2009 | TeeCH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Lesson Plan | Read for display and print |
| Print Job | Submitted to batch on confirmation |

---

## 14. Known Gaps

- Exact batch program called by SBMJOB for print not confirmed from staged source.
- PRT02 secondary printer usage not fully detailed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM051 | SCSRC | Available |
