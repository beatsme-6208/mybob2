# SPM993 — Waive School General Payment
## Complete Functional Specification

---

## 1. Executive Summary

The Waive School General Payment module (SPM993) allows authorised school administrators to waive an existing school general payment. Authority is validated via SGM580. The user reviews the payment on the interactive SPM993 screen and confirms the waiver.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S130 |
| Primary Program | SPM993CL |
| Interactive Program | SPM993 |
| Menu Title | Waive School General Payment |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM993CL | CL controller program | 01_SOURCE_FILE\ |
| SPM993 | Interactive waiver screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment maintenance menu.
2. Select "Waive School General Payment".
3. SGM580 validates authority; SPM993 screen displays the payment.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Waive School General Payment] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM993 Waiver Screen]
    E --> F{User Confirms}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Mark Payment as Waived]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM993 | SPM993 (RPG) | Displays general payment details for waiver confirmation |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM993CL --> SGM580
    SPM993CL --> SPM993
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | SPM993 screen displays payment to be waived | Business Rules Wiki BR-002 |
| BR-003 | On confirmation, payment marked as waived | Business Rules Wiki BR-003 |
| BR-004 | On cancellation, no changes made | Business Rules Wiki BR-004 |
| BR-005 | Only authorised staff can waive general payments | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Waive an Existing School General Payment | High |
| US-002 | Cancel the Waiver Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Payment Record | Must exist and be in a waivable state |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM993 | Interactive waiver screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| General Payment Record | Marked as waived |

---

## 14. Known Gaps

- Waivable state conditions not confirmed.
- Downstream financial impact of waiver not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM993 | SCSRC | Available |
