# SGM641 — Payment Statement Message Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Payment Statement Message Maintenance module (SGM641) allows school administrators to maintain the message text that appears on printed payment statements. PRTCT flag controls editability (default 'N' = editable). Created 27/04/2005 by TAYLH.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S139 |
| Primary Program | SGM641CL |
| Interactive Program | SGM641 |
| Menu Title | Payment Statement Message Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created | 27/04/2005 by TAYLH |
| Parameters | PRTCT flag ('N' default) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SGM641CL | CL controller program | 01_SOURCE_FILE\ |
| SGM641 | Interactive message maintenance screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment statement configuration menu.
2. Select "Payment Statement Message Maintenance".
3. The SGM641 screen is displayed with PRTCT-controlled editability.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Statement Message Maintenance] --> B[Display SGM641 Message Maintenance Screen]
    B --> C{PRTCT Flag}
    C --> |Y - Protected| D[View Only Mode]
    C --> |N - Editable| E[Allow Edit of Message Text]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Message Text Record]
    H --> I[End]
    D --> G
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SGM641 | SGM641 (RPG) | Maintenance of message text printed on payment statements |

**PRTCT Flag:**
- 'N' (default): Message text is editable
- 'Y': Screen is view-only

---

## 7. Component Diagram

```mermaid
flowchart LR
    SGM641CL --> SGM641
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM641 maintains message text on payment statements | Business Rules Wiki BR-001 |
| BR-002 | PRTCT 'N' allows edit; 'Y' sets view-only | Business Rules Wiki BR-002 |
| BR-003 | Created 27/04/2005 by TAYLH | Business Rules Wiki BR-003 |
| BR-004 | Standard maintenance pattern | Business Rules Wiki BR-004 |
| BR-005 | Message text printed on payment statement output | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Update the Payment Statement Message | High |
| US-002 | Cancel Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| PRTCT | 'N' allows edit; 'Y' sets view-only |
| Message Text | Non-blank for active messages |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM641 | Payment statement message maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 27/04/2005 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Payment Statement Message | Created or updated |

---

## 14. Known Gaps

- Authority check details not confirmed.
- Message record maximum length not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM641 | SCSRC | Available |
