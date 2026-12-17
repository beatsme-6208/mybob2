# ARR560 — Receipt Reference No. Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Receipt Reference No. Maintenance module (ARR560) is a direct-call RPG program (no CLP wrapper) that maintains A/R receipt reference numbers. Created 20/09/2010 and amended 27/09/2010 by Chua Ee Shan.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S137 |
| Primary Program | ARR560 (direct RPG - no CLP) |
| Menu Title | Receipt Reference No. Maintenance |
| Program Type | Interactive RPG (direct call, no CLP wrapper) |
| Created | 20/09/2010 by Chua Ee Shan |
| Amended | 27/09/2010 by Chua Ee Shan |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| ARR560 | A/R receipt reference number maintenance RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program. Invoked from an A/R receipt management context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR560 Receipt Ref Maintenance Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Add/Change/Delete| E[Update Receipt Reference Record]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| ARR560 | ARR560 (RPG, direct call) | A/R receipt reference number maintenance screen |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> ARR560
    ARR560 --> ReceiptReferenceFile[Receipt Reference File]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG - no CLP wrapper | Business Rules Wiki BR-001 |
| BR-002 | Created 20/09/2010, amended 27/09/2010 | Business Rules Wiki BR-002 |
| BR-003 | Maintains receipt reference number records | Business Rules Wiki BR-003 |
| BR-004 | Receipt references provide human-readable IDs for payment receipts | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Maintain A/R Receipt Reference Numbers | High |
| US-002 | View and Navigate Existing Receipt Reference Records | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Receipt Reference | Unique for Add operations |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| ARR560 | A/R receipt reference maintenance (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 20/09/2010 | Chua Ee Shan | Initial creation |
| 27/09/2010 | Chua Ee Shan | Amendment |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Receipt Reference | Created, updated, or deleted |

---

## 14. Known Gaps

- Receipt reference data structure not confirmed.
- 27/09/2010 amendment specifics not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| ARR560 | SCSRC | Available |
