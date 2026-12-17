# SPM749 — General Payment Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The General Payment Maintenance module (SPM749) is a direct-call RPG program (no CLP wrapper) that allows maintenance of general payment records. Authority-level control is implemented through the *IN53 indicator: records created or voided by higher authority are protected and shown in view-only mode to lower authority users. Created 02/06/2003 by TAYLH.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S129 |
| Primary Program | SPM749 (direct RPG - no CLP) |
| Menu Title | General Payment Maintenance |
| Program Type | Interactive RPG (direct call, no CLP wrapper) |
| Created | 02/06/2003 by TAYLH |
| Authority Control | *IN53 indicator |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM749 | Interactive general payment maintenance RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program without a CLP wrapper. Typically invoked from a parent menu or program passing the required context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display SPM749 Payment Maintenance Screen]
    B --> C{User Authority vs Record Authority}
    C --> |Higher Authority Record - IN53 on| D[View Only Mode]
    C --> |Normal Record| E[Allow Add/Change/Delete]
    E --> F[Write Payment Record]
    F --> G[End]
    D --> G
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM749 | SPM749 (RPG, direct call) | Maintenance of general payment records with authority-level control |

**Authority Control:**
- *IN53 off: Normal record - full add/change/delete access
- *IN53 on: Higher authority record - view-only mode for lower authority users

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program/Menu] --> SPM749
    SPM749 --> GeneralPaymentFile[General Payment Records]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | *IN53 on indicates higher authority record | Business Rules Wiki BR-001 |
| BR-002 | Higher authority records protected from lower authority modification | Business Rules Wiki BR-002 |
| BR-003 | *IN53 on - view only for lower authority users | Business Rules Wiki BR-003 |
| BR-004 | Standard add/change/delete for normal records | Business Rules Wiki BR-004 |
| BR-005 | Created 02/06/2003 by TAYLH | Business Rules Wiki BR-005 |
| BR-006 | No CLP wrapper - called directly | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Maintain a General Payment Record | High |
| US-002 | Void a General Payment Record (Higher Authority) | Medium |
| US-003 | View an Active Payment Record | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Authority Level | *IN53 controls read-only vs editable state |
| Payment Record | Must be valid before commit |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM749 | Interactive general payment maintenance (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 02/06/2003 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| General Payment Record | Created, updated, or voided |

---

## 14. Known Gaps

- Payment record data structure not confirmed.
- Higher authority threshold level not confirmed.
- No CLP-level authority check.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM749 | SCSRC | Available |
