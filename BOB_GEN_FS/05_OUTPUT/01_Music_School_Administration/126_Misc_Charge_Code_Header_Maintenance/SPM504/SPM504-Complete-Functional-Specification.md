# SPM504 — Misc. Charge Code Header Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Misc. Charge Code Header Maintenance module (SPM504) allows authorised school administrators to create, update, and delete header records for miscellaneous charge codes. It is the parent program in a header/detail maintenance pair with SPM520 (detail maintenance).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S126 |
| Primary Program | SPM504CL |
| Interactive Program | SPM504 |
| Menu Title | Misc. Charge Code Header Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 (SCH, min level 1) |
| Companion | SPM520 (Misc. Charge Code Detail Maintenance) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM504CL | CL controller program | 01_SOURCE_FILE\ |
| SPM504 | Interactive charge code header maintenance RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the charge code maintenance menu.
2. Select "Misc. Charge Code Header Maintenance".
3. SGM580 validates authority; SPM504 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Misc Charge Code Header Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM504 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Change/Delete| H[Write Charge Code Header]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM504 | SPM504 (RPG) | Add, change, or delete miscellaneous charge code header records |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM504CL --> SGM580
    SPM504CL --> SPM504
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority (SCH, min level 1) | Business Rules Wiki BR-001 |
| BR-002 | SPM504 maintains charge code header records | Business Rules Wiki BR-002 |
| BR-003 | Headers are parent records; details in SPM520 | Business Rules Wiki BR-003 |
| BR-004 | Standard add/change/delete maintenance pattern | Business Rules Wiki BR-004 |
| BR-005 | Changes committed on confirmation | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Update a Miscellaneous Charge Code Header | High |
| US-002 | Delete an Existing Charge Code Header | Medium |
| US-003 | Cancel and Exit Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Charge Code | Unique for Add operations |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM504 | Charge code header maintenance | Available (SCSRC) |
| SPM520 | Companion detail maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Misc Charge Code Header | Created, updated, or deleted |

---

## 14. Known Gaps

- Charge code header data structure fields not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM504 | SCSRC | Available |
| SPM520 | SCSRC | Available |
