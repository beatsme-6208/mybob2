# BNK624 (mode V) — Void Cash Deposit Bag Serial No.
## Complete Functional Specification

---

## 1. Executive Summary

The Void Cash Deposit Bag Serial No. module (S145) uses BNK624CL called with TYPE='V' to activate void mode. It allows banking staff to void an existing cash deposit bag serial number. Created 24/11/2020 by Chua Ee Shan. The same program (BNK624CL) is called with TYPE='U' for change mode (see S144).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S145 |
| Primary Program | BNK624CL (called with TYPE='V') |
| Interactive Program | BNK624 |
| Menu Title | Void Cash Deposit Bag Serial No. |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created | 24/11/2020 by Chua Ee Shan |
| Auth | Dedicated banking auth (not SGM580) |
| Note | Same BNK624CL as S144; TYPE='V' = void mode |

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
2. Select "Void Cash Deposit Bag Serial No.".
3. BNK624CL is called with TYPE='V'; banking authority is validated.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Void Cash Deposit Bag Serial No] --> B[BNK624CL with TYPE=V]
    B --> C[Banking Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display BNK624 Void Screen]
    F --> G{User Action}
    G --> |Cancel| H[Exit No Changes]
    G --> |Confirm| I[Mark Serial Number as Void]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| BNK624 | BNK624 (RPG) | Displays existing serial number for void confirmation (void mode) |

---

## 7. Component Diagram

```mermaid
flowchart LR
    BNK624CL_V[BNK624CL TYPE=V] --> BankingAuth[Banking Authority Check]
    BNK624CL_V --> BNK624
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | TYPE='V' activates void mode in BNK624CL | Business Rules Wiki BR-001 |
| BR-002 | TYPE='U' activates change mode (see S144) | Business Rules Wiki BR-002 |
| BR-003 | Created 24/11/2020 by Chua Ee Shan | Business Rules Wiki BR-003 |
| BR-004 | Screen shows existing serial number for void confirmation | Business Rules Wiki BR-004 |
| BR-005 | Record marked as void on confirmation | Business Rules Wiki BR-005 |
| BR-006 | Cancel exits without changes | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Void an Existing Cash Deposit Bag Serial Number | High |
| US-002 | Cancel the Void Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| TYPE | Must be 'V' for void mode |
| Serial Number | Must exist and be in a voidable state |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| BNK624 | Deposit bag serial number void screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 24/11/2020 | Chua Ee Shan | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Deposit Bag Serial Number | Voided |

---

## 14. Known Gaps

- Banking auth program identity not confirmed.
- Void state marking logic not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| BNK624 | SCSRC | Available |
