# Complete Functional Specification -- Cancelled Voucher Enquiry

**Program:** SPM099 (Controller: SPM099CL)
**Menu Entry:** S No 212, Menu 28 -- Cancelled Voucher Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Overview

SPM099 displays cancelled voucher records. The CLP initialises student number and type to default blank/zero values so SPM099 starts with an open view.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM099CL] --> B[Initialise STNUM=0 STTYP=space]
    B --> C[Call SPM099]
    C --> D[Display cancelled vouchers]
    D --> E{User action}
    E -->|F3| F[Return to menu]
    E -->|Roll| D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth -- open to all users with menu access |
| BR-002 | STNUM=0 and STTYP=space means show all cancelled vouchers |
| BR-003 | Read-only enquiry |
| BR-004 | Related batch listing: SPM097CL (Cancel Voucher Listing -- S236) |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM099CL | CLP | BIBASSRC/SCSRC |
| SPM099 | RPG OPM | BIBASSRC/SCSRC |
