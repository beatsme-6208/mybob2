# SPM101 — Void Old and Create New Outstanding Deposit
## Complete Functional Specification

---

## 1. Executive Summary

The Void Old and Create New Outstanding Deposit module (SPM101) allows authorised school administrators to void an existing outstanding deposit and create a replacement deposit in a single transaction. CMD parameter controls the operation mode. SGM580 validates authority.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S133 |
| Primary Program | SPM101CL |
| Interactive Program | SPM101 |
| Menu Title | Void Old and Create New Outstanding Deposit |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Parameters | CMD (1A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM101CL | CL controller program | 01_SOURCE_FILE\ |
| SPM101 | Interactive deposit void/replace screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the deposit management menu.
2. Select "Void Old and Create New Outstanding Deposit".
3. SGM580 validates authority; SPM101 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Void Old and Create New Outstanding Deposit] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM101 Screen with CMD Mode]
    E --> F{User Confirms}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Void Existing Deposit]
    H --> I[Create New Replacement Deposit]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM101 | SPM101 (RPG) | Displays existing deposit for void and new deposit for creation |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM101CL --> SGM580
    SPM101CL --> SPM101
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | CMD controls operation mode | Business Rules Wiki BR-002 |
| BR-003 | Existing deposit is voided | Business Rules Wiki BR-003 |
| BR-004 | New replacement deposit is created | Business Rules Wiki BR-004 |
| BR-005 | Void and create performed as single transaction | Business Rules Wiki BR-005 |
| BR-006 | Cancel exits without changes | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Void an Existing Outstanding Deposit and Create a Replacement | High |
| US-002 | Cancel Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| CMD | Valid operation mode |
| Existing Deposit | Must be in a voidable state |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM101 | Interactive deposit void/replace screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Outstanding Deposit | Voided and replaced |

---

## 14. Known Gaps

- CMD parameter values not fully confirmed.
- Deposit voidable state conditions not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM101 | SCSRC | Available |
