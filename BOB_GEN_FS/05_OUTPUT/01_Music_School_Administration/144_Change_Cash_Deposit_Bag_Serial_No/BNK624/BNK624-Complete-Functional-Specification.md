# BNK624 (mode U) — Change Cash Deposit Bag Serial No.
## Complete Functional Specification

---

## 1. Executive Summary

The Change Cash Deposit Bag Serial No. module (S144) uses BNK624CL called with TYPE='U' to activate change mode. It allows banking staff to change an existing cash deposit bag serial number. Created 24/11/2020 by Chua Ee Shan. The same program (BNK624CL) is called with TYPE='V' for void mode (see S145).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S144 |
| Primary Program | BNK624CL (called with TYPE='U') |
| Interactive Program | BNK624 |
| Menu Title | Change Cash Deposit Bag Serial No. |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created | 24/11/2020 by Chua Ee Shan |
| Auth | Dedicated banking auth (not SGM580) |
| Note | Same BNK624CL as S145; TYPE='U' = change mode |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| BNK624CL | CL controller program (dual-mode: U=change, V=void) | 01_SOURCE_FILE\ |
| BNK624 | Interactive deposit bag serial number screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the banking deposit management menu.
2. Select "Change Cash Deposit Bag Serial No.".
3. BNK624CL is called with TYPE='U'; banking authority is validated.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Change Cash Deposit Bag Serial No] --> B[BNK624CL with TYPE=U]
    B --> C[Banking Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display BNK624 Change Screen]
    F --> G{User Action}
    G --> |Cancel| H[Exit No Changes]
    G --> |Confirm| I[Update Serial Number Record]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| BNK624 | BNK624 (RPG) | Displays existing serial number and allows entry of new number (change mode) |

---

## 7. Component Diagram

```mermaid
flowchart LR
    BNK624CL_U[BNK624CL TYPE=U] --> BankingAuth[Banking Authority Check]
    BNK624CL_U --> BNK624
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | TYPE='U' activates change mode in BNK624CL | Business Rules Wiki BR-001 |
| BR-002 | TYPE='V' activates void mode (see S145) | Business Rules Wiki BR-002 |
| BR-003 | Created 24/11/2020 by Chua Ee Shan | Business Rules Wiki BR-003 |
| BR-004 | Screen shows existing and allows entry of new serial number | Business Rules Wiki BR-004 |
| BR-005 | Record updated on confirmation | Business Rules Wiki BR-005 |
| BR-006 | Cancel exits without changes | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Change an Existing Cash Deposit Bag Serial Number | High |
| US-002 | Cancel the Change Without Modifications | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| TYPE | Must be 'U' for change mode |
| New Serial Number | Must be valid and unique |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| BNK624 | Deposit bag serial number change screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 24/11/2020 | Chua Ee Shan | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Deposit Bag Serial Number | Updated |

---

## 14. Known Gaps

- Banking auth program identity not confirmed.
- Serial number uniqueness validation not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| BNK624 | SCSRC | Available |
