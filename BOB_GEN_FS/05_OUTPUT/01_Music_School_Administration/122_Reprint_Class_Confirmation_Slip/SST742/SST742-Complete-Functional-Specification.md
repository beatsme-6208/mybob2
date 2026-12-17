# SST742 — Re-print Class Confirmation Slip
## Complete Functional Specification

---

## 1. Executive Summary

The Re-print Class Confirmation Slip module (SST742) allows school administrators to reprint a class confirmation slip for a student. The user confirms the reprint on the interactive SST742 screen and the slip is printed to PRT01. The structure is similar to SST734CL (Individual Student Card Label Printing).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S122 |
| Primary Program | SST742CL |
| Interactive Program | SST742 |
| Menu Title | Re-print Class Confirmation Slip |
| Program Type | Interactive CLP + RPG with print |
| Parameters | INNBR, KEY (2A), PRT01 (10A) |
| Pattern Note | Similar structure to SST734CL |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST742CL | CL controller program | 01_SOURCE_FILE\ |
| SST742 | Interactive reprint screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the student printing menu.
2. Select "Re-print Class Confirmation Slip".
3. The SST742 screen displays confirmation slip details for reprint.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Re-print Class Confirmation Slip] --> B[Display SST742 Reprint Screen]
    B --> C{KEY Action}
    C --> |Cancel| D[Exit No Print]
    C --> |Confirm| E[Print Confirmation Slip to PRT01]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST742 | SST742 (RPG) | Displays class confirmation slip content for reprint confirmation |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST742CL --> SST742
    SST742 --> PRT01[Printer PRT01]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | INNBR identifies the class for the confirmation slip | Business Rules Wiki BR-001 |
| BR-002 | KEY drives confirm vs cancel | Business Rules Wiki BR-002 |
| BR-003 | PRT01 is the target printer | Business Rules Wiki BR-003 |
| BR-004 | On confirmation, slip printed to PRT01 | Business Rules Wiki BR-004 |
| BR-005 | On cancellation, exits without printing | Business Rules Wiki BR-005 |
| BR-006 | Similar structure to SST734CL | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Re-Print a Class Confirmation Slip for a Student | High |
| US-002 | Cancel Without Printing | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| PRT01 | Valid printer device name |
| INNBR | Valid class identifier |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST742 | Interactive reprint screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Class Registration | Read for confirmation slip reprint |

---

## 14. Known Gaps

- Authority check details not confirmed from module facts.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SST742 | SCSRC | Available |
