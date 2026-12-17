# SGM631 — Payment Statement Generation Date Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Payment Statement Generation Date Maintenance module (SGM631) allows authorised school administrators to set or update the date on which payment statements are generated. CMD parameter controls the operation mode. SGM580 validates authority.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S138 |
| Primary Program | SGM631CL |
| Interactive Program | SGM631 |
| Menu Title | Payment Statement Generation Date Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Parameters | CMD |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SGM631CL | CL controller program | 01_SOURCE_FILE\ |
| SGM631 | Interactive date maintenance screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment statement configuration menu.
2. Select "Payment Statement Generation Date Maintenance".
3. SGM580 validates authority; SGM631 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Statement Generation Date Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM631 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Generation Date Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SGM631 | SGM631 (RPG) | Displays and maintains payment statement generation date |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SGM631CL --> SGM580
    SGM631CL --> SGM631
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | CMD parameter controls operation mode | Business Rules Wiki BR-002 |
| BR-003 | SGM631 maintains the payment statement generation date | Business Rules Wiki BR-003 |
| BR-004 | Generation date controls when the payment statement batch runs | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Set or Update the Payment Statement Generation Date | High |
| US-002 | Cancel Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Generation Date | Must be a valid date |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM631 | Payment statement date maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Statement Generation Config | Updated |

---

## 14. Known Gaps

- Generation date record structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SGM631 | SCSRC | Available |
