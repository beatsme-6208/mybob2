# SGM693 — Payment Due Date SMS Send Date Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Payment Due Date SMS Send Date Maintenance module (SGM693) allows authorised school administrators to set or update the date when SMS reminders are sent for payment due dates. CMD parameter controls the operation mode. SGM580 validates authority.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S140 |
| Primary Program | SGM693CL |
| Interactive Program | SGM693 |
| Menu Title | Payment Due Date SMS Send Date Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Parameters | CMD |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SGM693CL | CL controller program | 01_SOURCE_FILE\ |
| SGM693 | Interactive SMS send date maintenance RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment SMS configuration menu.
2. Select "Payment Due Date SMS Send Date Maintenance".
3. SGM580 validates authority; SGM693 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Due Date SMS Send Date Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SGM693 Maintenance Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write SMS Send Date Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SGM693 | SGM693 (RPG) | Displays and maintains the SMS send date for payment due reminders |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SGM693CL --> SGM580
    SGM693CL --> SGM693
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | CMD parameter controls operation mode | Business Rules Wiki BR-002 |
| BR-003 | SGM693 maintains SMS send date configuration | Business Rules Wiki BR-003 |
| BR-004 | Send date controls the SMS reminder batch job trigger | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Set or Update the SMS Send Date for Payment Due Reminders | High |
| US-002 | Cancel Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| SMS Send Date | Must be a valid date |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM693 | SMS send date maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| SMS Send Date Config | Updated |

---

## 14. Known Gaps

- SMS send date configuration data structure not confirmed.
- Relationship to the SMS batch job not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SGM693 | SCSRC | Available |
