# SPM052 — Re-Print Registration Confirmation
## Complete Functional Specification

---

## 1. Executive Summary

The Re-Print Registration Confirmation module (SPM052) allows authorised school administrators to reprint the registration confirmation for an On Demand course. The user is authenticated, the reprint selection screen is displayed, and on confirmation a batch print job is submitted.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S104 |
| Primary Program | SPM052CL |
| Interactive Program | SPM052 |
| Menu Title | Re-Print Registration Confirmation |
| Program Type | Interactive CLP + RPG with batch print |
| Auth | SGM580 (min level 1, PRGNM='SPM052') |
| Note | CLP source header incorrectly labels program as SPM051CL - copy error in source |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM052CL | CL controller program (header mislabelled SPM051CL) | 01_SOURCE_FILE\ |
| SPM052 | Interactive reprint screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with minimum level 1 authority.
2. Navigate to the On Demand Course menu.
3. Select "Re-Print Registration Confirmation".
4. The system verifies authority via SGM580 and displays the SPM052 screen.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Re-Print Registration Confirmation] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM052 Reprint Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Submit Batch Reprint Job]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM052 | SPM052 (RPG) | Displays On Demand registration details for reprint confirmation |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM052CL --> SGM580
    SPM052CL --> SPM052
    SPM052CL --> SBMJOB
    SBMJOB --> BatchReprintJob[Batch Reprint Job]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (min level 1) | Business Rules Wiki BR-001 |
| BR-002 | SPM052 screen displays registration details for reprint | Business Rules Wiki BR-002 |
| BR-003 | On confirmation, batch print job submitted | Business Rules Wiki BR-003 |
| BR-004 | On cancellation, exits without printing | Business Rules Wiki BR-004 |
| BR-005 | CLP header source copy error; actual program is SPM052CL | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Re-Print the On Demand Course Registration Confirmation | High |
| US-002 | Cancel the Reprint Without Submitting | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates minimum level 1 |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM052 | Interactive reprint screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation (source header mislabelled as SPM051CL) |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Registration | Read for display and reprint |
| Reprint Job | Submitted to batch on confirmation |

---

## 14. Known Gaps

- CLP header labelled SPM051CL — source copy error; documented accordingly.
- Exact batch print program called on confirmation not confirmed from staged source.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM052 | SCSRC | Available |
