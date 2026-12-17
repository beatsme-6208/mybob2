# ARR768 — Voucher No. Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The Voucher No. Maintenance module (ARR768) is a direct-call RPG program (no CLP wrapper) that maintains A/R voucher number records. It uses ARR768FM as the WORKSTN display file, ARRUSR for user access control, logical files FARDETLLB and FARDETLLE over RARDETL (renamed DETLE), and VOCHDR for voucher header records. Created 28/12/2009 by Chua Ee Shan.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S136 |
| Primary Program | ARR768 (direct RPG - no CLP) |
| Menu Title | Voucher No. Maintenance |
| Program Type | Interactive RPG (direct call, no CLP wrapper) |
| Created | 28/12/2009 by Chua Ee Shan |
| Files Used | ARR768FM (WORKSTN), ARRUSR, FARDETLLB, FARDETLLE, VOCHDR |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| ARR768 | A/R voucher number maintenance RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program. Invoked from an A/R voucher management context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR768 Voucher Maintenance Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Add/Change/Delete| E[Update VOCHDR Voucher Record]
    E --> F[Update FARDETLLE A/R Detail Record]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| ARR768FM | ARR768 (RPG, direct call) | A/R voucher number add/change/delete maintenance screen |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> ARR768
    ARR768 --> VOCHDR[Voucher Header VOCHDR]
    ARR768 --> FARDETLLE[A/R Detail FARDETLLE]
    ARR768 --> ARRUSR[User Access ARRUSR]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG - no CLP; created 28/12/2009 | Business Rules Wiki BR-001 |
| BR-002 | ARR768FM is the WORKSTN display file | Business Rules Wiki BR-002 |
| BR-003 | ARRUSR controls user access within program | Business Rules Wiki BR-003 |
| BR-004 | FARDETLLB and FARDETLLE are logical files over RARDETL | Business Rules Wiki BR-004 |
| BR-005 | VOCHDR is the voucher header file | Business Rules Wiki BR-005 |
| BR-006 | Maintains A/R voucher numbers linked to transaction detail records | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Update an A/R Voucher Number Record | High |
| US-002 | Delete an Existing Voucher Number | Medium |
| US-003 | Browse and Navigate Voucher Records | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Voucher Number | Unique for Add operations |
| ARRUSR | User access level validated |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| ARR768 | A/R voucher number maintenance (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 28/12/2009 | Chua Ee Shan | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Voucher Header (VOCHDR) | Created, updated, or deleted |
| A/R Detail (FARDETLLE) | Updated to link to voucher |

---

## 14. Known Gaps

- Full ARRUSR access control logic not confirmed.
- FARDETLLB vs FARDETLLE usage distinction not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| ARR768 | SCSRC | Available |
