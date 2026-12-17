# SCHCOL — Payment Transaction
## Complete Functional Specification

---

## 1. Executive Summary

The Payment Transaction module (SCHCOL) is the main payment collection and transaction entry program for the school. School cashiers enter payment transactions against student accounts. A key modification on 02/12/2008 changed the GST audit creation to call SPM577CL instead of the direct RPG SPM577. A further modification was made on 30/10/2009.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S134 |
| Primary Program | SCHCOLCL |
| Interactive Program | SCHCOL |
| Menu Title | Payment Transaction |
| Program Type | Interactive CLP + RPG (payment collection) |
| Modification 1 | 02/12/2008 by TeeCH: SPM577CL replaces SPM577 for GST audit |
| Modification 2 | 30/10/2009 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SCHCOLCL | CL controller program | 01_SOURCE_FILE\ |
| SCHCOL | Interactive payment collection RPG | BIBASSRC/SCSRC |
| SPM577CL | GST audit creation for school other income | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment collection menu.
2. Select "Payment Transaction".
3. The SCHCOL payment screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Payment Transaction] --> B[Display SCHCOL Payment Screen]
    B --> C[Enter Payment Details Tender Type Student Ref]
    C --> D{Confirm Payment}
    D --> |Cancel| E[Exit No Changes]
    D --> |Confirm| F[Record Payment Transaction]
    F --> G[Call SPM577CL for GST Audit]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SCHCOL | SCHCOL (RPG) | Main payment transaction entry screen; supports multiple tender types |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SCHCOLCL --> SCHCOL
    SCHCOL --> SPM577CL
    SPM577CL --> GSTAuditRecord[GST Audit Record]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Main payment collection entry program for the school | Business Rules Wiki BR-001 |
| BR-002 | SPM577CL called instead of SPM577 for GST audit (from 02/12/2008) | Business Rules Wiki BR-002 |
| BR-003 | SPM577CL handles school other income GST audit creation | Business Rules Wiki BR-003 |
| BR-004 | 30/10/2009 modification further updated the program | Business Rules Wiki BR-004 |
| BR-005 | SCHCOL processes payment transactions against student accounts | Business Rules Wiki BR-005 |
| BR-006 | Multiple tender types are supported | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Record a Payment Transaction from a Student | High |
| US-002 | Process GST Audit for School Other Income | High |
| US-003 | Cancel a Payment Transaction in Progress | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Payment Amount | Must be a positive value |
| Tender Type | Must be a valid tender type code |
| Student Reference | Must be a valid student identifier |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SCHCOL | Interactive payment collection screen | Available (SCSRC) |
| SPM577CL | GST audit creation for school other income | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 02/12/2008 | TeeCH | Changed to call SPM577CL instead of SPM577 for GST audit |
| 30/10/2009 | Not recorded | Further update |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Account | Updated with payment |
| Payment Transaction | Created |
| GST Audit Record | Created by SPM577CL |

---

## 14. Known Gaps

- Full payment types and tender validation logic not confirmed.
- 30/10/2009 modification details not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SCHCOL | SCSRC | Available |
| SPM577CL | SCSRC | Available |
