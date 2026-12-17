# SST734 — Individual Student Card Label Printing
## Complete Functional Specification

---

## 1. Executive Summary

The Individual Student Card Label Printing module (SST734) allows authorised school administrators to print a membership card label for an individual student. The user confirms the label content on the interactive SST734 screen and the label is sent to the designated printer (PRT01).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S121 |
| Primary Program | SST734CL |
| Interactive Program | SST734 |
| Menu Title | Individual Student Card Label Printing |
| Program Type | Interactive CLP + RPG with print |
| Auth | SGM580 (implied) |
| Parameters | INNBR, KEY (2A), PRT01 (10A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST734CL | CL controller program | 01_SOURCE_FILE\ |
| SST734 | Interactive label selection and print RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the student printing menu.
2. Select "Individual Student Card Label Printing".
3. The SST734 screen displays student label details for confirmation.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Individual Student Card Label Printing] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SST734 Label Selection Screen]
    E --> F{KEY Action}
    F --> |Cancel| G[Exit No Print]
    F --> |Confirm| H[Print Label to PRT01]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST734 | SST734 (RPG) | Displays student card label content for confirmation before printing |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST734CL --> SGM580
    SST734CL --> SST734
    SST734 --> PRT01[Printer PRT01]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority (implied) | Business Rules Wiki BR-001 |
| BR-002 | INNBR identifies the student class for label selection | Business Rules Wiki BR-002 |
| BR-003 | KEY drives confirm vs cancel | Business Rules Wiki BR-003 |
| BR-004 | PRT01 is the target printer device | Business Rules Wiki BR-004 |
| BR-005 | On confirmation, label is printed to PRT01 | Business Rules Wiki BR-005 |
| BR-006 | On cancellation, exits without printing | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Print a Membership Card Label for an Individual Student | High |
| US-002 | Cancel Without Printing | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority (implied) |
| PRT01 | Valid printer device name |
| INNBR | Valid class/instrument identifier |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST734 | Interactive label print screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Membership Card | Read for label content |

---

## 14. Known Gaps

- SGM580 auth implied from pattern; not confirmed as explicit in CLP.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST734 | SCSRC | Available |
