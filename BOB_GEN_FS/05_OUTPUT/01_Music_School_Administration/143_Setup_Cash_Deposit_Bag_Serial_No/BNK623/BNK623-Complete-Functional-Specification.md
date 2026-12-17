# BNK623 — Setup Cash Deposit Bag Serial No.
## Complete Functional Specification

---

## 1. Executive Summary

The Setup Cash Deposit Bag Serial No. module (BNK623) allows authorised banking staff to set up the initial cash deposit bag serial numbers for a bank. Created 26/11/2020 by Chua Ee Shan. Dedicated banking authority is used (not SGM580).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S143 |
| Primary Program | BNK623CL |
| Interactive Program | BNK623 |
| Menu Title | Setup Cash Deposit Bag Serial No. |
| Program Type | Interactive CLP + RPG (maintenance) |
| Created | 26/11/2020 by Chua Ee Shan |
| Auth | Dedicated banking auth (not SGM580) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| BNK623CL | CL controller program | 01_SOURCE_FILE\ |
| BNK623 | Interactive deposit bag serial number setup RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the banking deposit management menu.
2. Select "Setup Cash Deposit Bag Serial No.".
3. Banking authority is validated; BNK623 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Setup Cash Deposit Bag Serial No] --> B[Banking Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display BNK623 Setup Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Serial Number Records]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| BNK623 | BNK623 (RPG) | Initial setup of cash deposit bag serial numbers for a bank |

---

## 7. Component Diagram

```mermaid
flowchart LR
    BNK623CL --> BankingAuth[Banking Authority Check]
    BNK623CL --> BNK623
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Dedicated banking auth used (not SGM580) | Business Rules Wiki BR-001 |
| BR-002 | Created 26/11/2020 by Chua Ee Shan | Business Rules Wiki BR-002 |
| BR-003 | BNK623 screen allows initial serial number setup for a bank | Business Rules Wiki BR-003 |
| BR-004 | Each bank requires its own serial number set | Business Rules Wiki BR-004 |
| BR-005 | Serial number records written on confirmation | Business Rules Wiki BR-005 |
| BR-006 | Cancel exits without changes | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Set Up Initial Cash Deposit Bag Serial Numbers for a Bank | High |
| US-002 | Cancel the Setup Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Bank Code | Must be a valid bank |
| Serial Number Range | Valid numeric range |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| BNK623 | Deposit bag serial number setup | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 26/11/2020 | Chua Ee Shan | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Deposit Bag Serial Number | Created |

---

## 14. Known Gaps

- Banking auth program identity not confirmed.
- Serial number format/range not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| BNK623 | SCSRC | Available |
