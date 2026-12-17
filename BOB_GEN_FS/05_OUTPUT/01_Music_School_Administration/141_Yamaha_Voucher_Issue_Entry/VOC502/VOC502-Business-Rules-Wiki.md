# VOC502 — Yamaha Voucher Issue Entry
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S141 |
| Program | VOC502 (direct RPG - NO CLP) |
| Menu Title | Yamaha Voucher Issue Entry |
| Type | Interactive maintenance (direct RPG call) |
| Files | VOC502FM (WORKSTN), MENUCTL, POSHDRL1 (POS header), FARDETLLB, FARDETLLE, VOCHDR |

---

### How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from a voucher management or POS context.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | Sales/Admin Staff | Issue a Yamaha voucher against a POS transaction |
| US-002 | Sales/Admin Staff | Browse and navigate POS header records to select a transaction |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | Direct RPG program - no CLP wrapper |
| BR-002 | VOC502FM is the WORKSTN (display file) for the interactive screen |
| BR-003 | MENUCTL controls menu-level access |
| BR-004 | POSHDRL1 is a logical file over the POS header file, keyed to access POS transaction headers |
| BR-005 | FARDETLLB and FARDETLLE are logical files over the A/R detail file |
| BR-006 | VOCHDR is the voucher header file where the issued voucher is recorded |
| BR-007 | A voucher is issued against a POS transaction; the VOCHDR record is created on confirmation |

---

### Process Flow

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

### Validation Rules

| Field | Rule |
|---|---|
| POS Transaction | Must be a valid POS transaction from POSHDRL1 |
| Voucher Amount | Must correspond to the POS transaction value |

---

### Security

- MENUCTL provides menu-level access control
- No CLP-level authority check

---

### Data Entities

| Entity | Purpose |
|---|---|
| POS Transaction Header | POS transaction against which voucher is issued |
| Voucher Header (VOCHDR) | Voucher record created on issue |
| A/R Detail (FARDETLLE) | A/R transaction linked to the voucher |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| VOC502 | Yamaha voucher issue entry RPG (direct call) | Available (SCSRC) |
| MENUCTL | Menu-level access control | Available (CTLSRC) |

---

### Known Gaps

- POS transaction selection criteria not fully confirmed.
- Voucher amount calculation logic not traced from staged source.
