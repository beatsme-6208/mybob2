# VOC502 — Yamaha Voucher Issue Entry
## Complete Functional Specification

---

## 1. Executive Summary

The Yamaha Voucher Issue Entry module (VOC502) is a direct-call RPG program (no CLP wrapper) that allows staff to issue Yamaha vouchers against POS transactions. MENUCTL provides menu-level access control. The user selects a POS transaction header via POSHDRL1, confirms, and a VOCHDR record is created.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S141 |
| Primary Program | VOC502 (direct RPG - no CLP) |
| Menu Title | Yamaha Voucher Issue Entry |
| Program Type | Interactive RPG (direct call, no CLP wrapper) |
| Files | VOC502FM (WORKSTN), MENUCTL, POSHDRL1, FARDETLLB, FARDETLLE, VOCHDR |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| VOC502 | Yamaha voucher issue entry RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program from a voucher management or POS context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display VOC502 Voucher Issue Screen]
    B --> C[User Selects POS Transaction via POSHDRL1]
    C --> D{Confirm Voucher Issue}
    D --> |Cancel| E[Exit No Changes]
    D --> |Confirm| F[Create VOCHDR Voucher Record]
    F --> G[Update FARDETLLE A/R Detail]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| VOC502FM | VOC502 (RPG, direct call) | Voucher issue screen with POS transaction selection |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> VOC502
    VOC502 --> MENUCTL
    VOC502 --> POSHDRL1[POS Header POSHDRL1]
    VOC502 --> VOCHDR[Voucher Header VOCHDR]
    VOC502 --> FARDETLLE[A/R Detail FARDETLLE]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG - no CLP wrapper | Business Rules Wiki BR-001 |
| BR-002 | VOC502FM is the WORKSTN display file | Business Rules Wiki BR-002 |
| BR-003 | MENUCTL controls menu-level access | Business Rules Wiki BR-003 |
| BR-004 | POSHDRL1 provides navigable POS transaction headers | Business Rules Wiki BR-004 |
| BR-005 | FARDETLLB and FARDETLLE are logical files over A/R detail | Business Rules Wiki BR-005 |
| BR-006 | VOCHDR is the voucher header file | Business Rules Wiki BR-006 |
| BR-007 | Voucher issuance creates a VOCHDR record on confirmation | Business Rules Wiki BR-007 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Issue a Yamaha Voucher Against a POS Transaction | High |
| US-002 | Browse and Navigate POS Header Records to Select a Transaction | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| POS Transaction | Must be a valid transaction from POSHDRL1 |
| Voucher Amount | Must correspond to POS transaction value |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| VOC502 | Yamaha voucher issue entry (direct call) | Available (SCSRC) |
| MENUCTL | Menu-level access control | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Voucher Header (VOCHDR) | Created on voucher issue |
| A/R Transaction Detail (FARDETLLE) | Updated to link to voucher |

---

## 14. Known Gaps

- POS transaction selection criteria not fully confirmed.
- Voucher amount calculation logic not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| VOC502 | SCSRC | Available |
| MENUCTL | CTLSRC | Available (CTLSRC) |
