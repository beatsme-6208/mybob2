# SGM608 — Administration Charge Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Administration Charge Maintenance module (SGM608) allows authorised school administrators to create, update, and delete administration charge records. The CMD parameter controls the operation mode. Authority is validated via SGM580.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S128 |
| Primary Program | SGM608CL |
| Interactive Program | SGM608 |
| Menu Title | Administration Charge Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Parameters | CMD (command/mode parameter) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SGM608CL | CL controller program | 01_SOURCE_FILE\ |
| SGM608 | Interactive administration charge maintenance RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the administration charge menu.
2. Select "Administration Charge Maintenance".
3. SGM580 validates authority; SGM608 screen is displayed with CMD mode.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Administration Charge Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM608 Maintenance Screen with CMD Mode]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Administration Charge Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SGM608 | SGM608 (RPG) | Add, change, or delete administration charge records; mode controlled by CMD |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SGM608CL --> SGM580
    SGM608CL --> SGM608
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | CMD parameter controls the mode (add/change/delete) | Business Rules Wiki BR-002 |
| BR-003 | SGM608 maintains administration charge records | Business Rules Wiki BR-003 |
| BR-004 | Standard maintenance pattern with CMD-driven mode | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Update an Administration Charge Record | High |
| US-002 | Delete an Existing Administration Charge | Medium |
| US-003 | Cancel and Exit Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| CMD | Must be a valid command mode |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM608 | Administration charge maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Administration Charge | Created, updated, or deleted |

---

## 14. Known Gaps

- CMD parameter values not fully confirmed.
- Administration charge data structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SGM608 | SCSRC | Available |
