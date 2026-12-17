# SPM520 — Misc. Charge Code Detail Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Misc. Charge Code Detail Maintenance module (SPM520) allows authorised school administrators to create, update, and delete detail records for miscellaneous charge codes. It is the companion program to SPM504 (header maintenance), maintaining the child detail records.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S127 |
| Primary Program | SPM520CL |
| Interactive Program | SPM520 |
| Menu Title | Misc. Charge Code Detail Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Companion | SPM504 (Misc. Charge Code Header Maintenance) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM520CL | CL controller program | 01_SOURCE_FILE\ |
| SPM520 | Interactive charge code detail maintenance RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the charge code maintenance menu.
2. Select "Misc. Charge Code Detail Maintenance".
3. SGM580 validates authority; SPM520 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Misc Charge Code Detail Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM520 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Change/Delete| H[Write Charge Code Detail]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM520 | SPM520 (RPG) | Add, change, or delete miscellaneous charge code detail records |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM520CL --> SGM580
    SPM520CL --> SPM520
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | SPM520 maintains charge code detail records | Business Rules Wiki BR-002 |
| BR-003 | Details are child records linked to headers in SPM504 | Business Rules Wiki BR-003 |
| BR-004 | Standard add/change/delete pattern | Business Rules Wiki BR-004 |
| BR-005 | Detail must reference a valid header | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Update a Miscellaneous Charge Code Detail Record | High |
| US-002 | Delete an Existing Charge Code Detail | Medium |
| US-003 | Cancel and Exit Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Header Reference | Detail must link to a valid charge code header |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM520 | Charge code detail maintenance | Available (SCSRC) |
| SPM504 | Companion header maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Misc Charge Code Detail | Created, updated, or deleted |

---

## 14. Known Gaps

- Charge code detail data structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM520 | SCSRC | Available |
| SPM504 | SCSRC | Available |
