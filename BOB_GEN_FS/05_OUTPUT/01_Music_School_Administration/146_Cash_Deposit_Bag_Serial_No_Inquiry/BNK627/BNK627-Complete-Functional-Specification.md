# BNK627 — Cash Deposit Bag Serial No. Enquiry
## Complete Functional Specification

---

## 1. Executive Summary

The Cash Deposit Bag Serial No. Enquiry module (BNK627) is a direct-call RPG program (no CLP wrapper) that provides a read-only subfile enquiry of cash deposit bag serial numbers. Created 26/03/2021 by Chua Ee Shan. SCRN2 subfile displays multiple serial number records.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S146 |
| Primary Program | BNK627 (direct RPG - no CLP) |
| Menu Title | Cash Deposit Bag Serial No. Enquiry |
| Program Type | Interactive RPG (direct call, read-only enquiry) |
| Created | 26/03/2021 by Chua Ee Shan |
| Files | BNK627FM (WORKSTN), subfile SCRN2 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| BNK627 | Cash deposit bag serial number enquiry RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program from a banking deposit management context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display BNK627 Enquiry Screen]
    B --> C[Load Serial Number Records into SCRN2 Subfile]
    C --> D[User Browses Serial Number Records]
    D --> E[User Selects Record for Detail View]
    E --> F[Display Serial Number Details]
    F --> G[User Exits]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| BNK627FM / SCRN2 | BNK627 (RPG, direct call) | Read-only subfile of cash deposit bag serial numbers |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> BNK627
    BNK627 --> SerialNumberFile[Serial Number Records]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG - no CLP; read-only enquiry | Business Rules Wiki BR-001 |
| BR-002 | Created 26/03/2021 by Chua Ee Shan | Business Rules Wiki BR-002 |
| BR-003 | BNK627FM is the WORKSTN display file | Business Rules Wiki BR-003 |
| BR-004 | SCRN2 subfile displays multiple serial number records | Business Rules Wiki BR-004 |
| BR-005 | No data modifications permitted | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Browse Cash Deposit Bag Serial Number Records | High |
| US-002 | View Details of a Specific Serial Number | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Serial Number | Must exist in the system |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| BNK627 | Cash deposit bag serial number enquiry (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 26/03/2021 | Chua Ee Shan | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Deposit Bag Serial Number | Read-only display |

---

## 14. Known Gaps

- Full screen field details not confirmed.
- Subfile SCRN2 display fields not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| BNK627 | SCSRC | Available |
