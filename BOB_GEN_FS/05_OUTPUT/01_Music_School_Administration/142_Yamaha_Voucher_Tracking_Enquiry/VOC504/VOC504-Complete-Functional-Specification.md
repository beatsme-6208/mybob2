# VOC504 — Yamaha Voucher Tracking Enquiry
## Complete Functional Specification

---

## 1. Executive Summary

The Yamaha Voucher Tracking Enquiry module (VOC504) is a direct-call RPG program (no CLP wrapper) that provides a read-only subfile enquiry of Yamaha voucher headers and details. Voucher headers are keyed by store and date via VOCHDRL2. Users can drill into detail records from VOCDTL.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S142 |
| Primary Program | VOC504 (direct RPG - no CLP) |
| Menu Title | Yamaha Voucher Tracking Enquiry |
| Program Type | Interactive RPG (direct call, read-only enquiry) |
| Files | VOC504FM, VOCHDR, VOCHDRL2 (RVOCHDR renamed HDRL2), TBLSTR, VOCDTL |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| VOC504 | Yamaha voucher tracking enquiry RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program from a voucher management context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display VOC504 Voucher Enquiry Screen]
    B --> C[Load Voucher Headers via VOCHDRL2 keyed by Store and Date]
    C --> D[User Browses Subfile of Voucher Headers]
    D --> E{User Selects Header}
    E --> F[Display Voucher Details from VOCDTL]
    F --> G[User Exits]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| VOC504FM | VOC504 (RPG, direct call) | Read-only subfile of voucher headers by store and date; drill to detail |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> VOC504
    VOC504 --> VOCHDRL2[Voucher Header Logical VOCHDRL2]
    VOC504 --> TBLSTR[Store Table TBLSTR]
    VOC504 --> VOCDTL[Voucher Detail VOCDTL]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG - no CLP; read-only enquiry | Business Rules Wiki BR-001 |
| BR-002 | VOC504FM is the WORKSTN display file | Business Rules Wiki BR-002 |
| BR-003 | VOCHDR is the voucher header file | Business Rules Wiki BR-003 |
| BR-004 | VOCHDRL2 is a logical file over VOCHDR keyed by store and date | Business Rules Wiki BR-004 |
| BR-005 | TBLSTR validates/displays store information | Business Rules Wiki BR-005 |
| BR-006 | VOCDTL provides voucher detail records | Business Rules Wiki BR-006 |
| BR-007 | Subfile-based enquiry; headers listed, user selects to view detail | Business Rules Wiki BR-007 |
| BR-008 | No data modifications permitted | Business Rules Wiki BR-008 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Browse Yamaha Voucher Header Records by Store and Date | High |
| US-002 | View Voucher Detail Records Linked to a Selected Header | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Store Code | Validated against TBLSTR |
| Date Range | Filters via VOCHDRL2 |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| VOC504 | Yamaha voucher tracking enquiry (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Voucher Header | Read-only display |
| Voucher Detail | Read-only display |

---

## 14. Known Gaps

- Full screen field details not confirmed.
- Voucher detail fields not fully confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| VOC504 | SCSRC | Available |
