# Complete Functional Specification -- Payment Statement Generation Date Enquiry

**Program:** SGM632 (Controller: SGM632CL)
**Menu Entry:** S No 210, Menu 25 -- Payment Statement Generation Date Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 16 Jun 2004 by Janice Tay. Amended 02/05/17 TAYLH.

---

## 1. Overview

SGM632 displays the dates on which payment statements are generated for schools. The 2017 amendment changed the year-month sentinel to 999999 to make this a pure enquiry (previously it may have derived the current date dynamically).

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SGM632CL] --> B[Set PBPGM=SPM649 PBIYM=999999]
    B --> C[Note: date-calc calls GETDAT/DATCHG/DAT505/DAT507 are commented out]
    C --> D[Call SGM632 with PBPGM PBIYM PBDAY]
    D --> E[Display payment statement generation dates]
    E --> F{User action}
    F -->|F3| G[Return to menu]
    F -->|Roll| E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth -- open to all users with menu access |
| BR-002 | PBIYM=999999 sentinel = show all periods (enquiry-only mode) |
| BR-003 | PBPGM='SPM649' identifies the batch print program |
| BR-004 | Date-derivation calls commented out (GETDAT, DATCHG, DAT505, DAT507) |
| BR-005 | Read-only enquiry |
| BR-006 | Maintenance counterpart: SGM631CL (S138) |

---

## Appendix A -- Source Files

| Member | Type | Library/File | Notes |
|---|---|---|---|
| SGM632CL | CLP | BIBASSRC/SCSRC | Controller |
| SGM632 | RPG OPM | BIBASSRC/SCSRC | Main enquiry |
