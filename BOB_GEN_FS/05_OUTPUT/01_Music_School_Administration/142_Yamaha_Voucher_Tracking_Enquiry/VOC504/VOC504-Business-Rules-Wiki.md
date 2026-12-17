# VOC504 — Yamaha Voucher Tracking Enquiry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S142 |
| Program | VOC504 (direct RPG - NO CLP) |
| Menu Title | Yamaha Voucher Tracking Enquiry |
| Type | Interactive read-only enquiry (direct RPG call) |
| Files | VOC504FM, VOCHDR, VOCHDRL2 (RVOCHDR renamed HDRL2), TBLSTR, VOCDTL |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from a voucher management context. Provides subfile-based enquiry keyed by store and date.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Sales/Admin Staff | Browse Yamaha voucher header records by store and date |
| US-002 | Sales/Admin Staff | View voucher detail records linked to a selected header |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper; read-only enquiry |
| BR-002 | VOC504FM is the WORKSTN display file |
| BR-003 | VOCHDR is the voucher header file |
| BR-004 | VOCHDRL2 is a logical file over VOCHDR (RVOCHDR renamed HDRL2), keyed by store and date |
| BR-005 | TBLSTR is the store table used to validate/display store information |
| BR-006 | VOCDTL is the voucher detail file; details are displayed for a selected header |
| BR-007 | The enquiry is subfile-based; headers are listed and the user selects one to view details |
| BR-008 | No data modifications are permitted from this screen |

---

### Process Flow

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

### Validation Rules

| Field | Rule |
|---|---|
| Store Code | Validated against TBLSTR |
| Date Range | Filters voucher headers via VOCHDRL2 |

---

### Security

- No CLP-level authority check; read-only enquiry

---

### Data Entities

| Entity | Purpose |
|---|---|
| Voucher Header (VOCHDR) | Voucher headers displayed in the subfile |
| Voucher Detail (VOCDTL) | Detail records for a selected voucher header |
| Store Table (TBLSTR) | Store validation and display |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| VOC504 | Yamaha voucher tracking enquiry RPG (direct call) | Available (SCSRC) |

---

### Known Gaps

- Full screen field details not confirmed from staged source.
- Voucher detail fields not fully confirmed.
