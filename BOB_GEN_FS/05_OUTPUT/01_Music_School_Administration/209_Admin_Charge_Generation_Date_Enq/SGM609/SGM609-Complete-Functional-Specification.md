# Complete Functional Specification -- Admin Charge Generation Date Enquiry

**Program:** SGM609 (Controller: SGM609CL)
**Menu Entry:** S No 209, Menu 24 -- Admin. Charge Generation Date Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Overview

SGM609 displays the administration charge generation dates -- the dates on which admin charges are automatically generated for schools. The CLP passes a year-month sentinel (999999) which puts the program in full-enquiry mode showing all dates.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SGM609CL] --> B[Initialise ITEMYM=999999]
    B --> C[Call SGM609 with ITEMYM]
    C --> D[Display admin charge generation dates]
    D --> E{User action}
    E -->|F3| F[Return to menu]
    E -->|Roll| D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 auth -- open access via menu security |
| BR-002 | ITEMYM=999999 = sentinel for enquiry-only mode (all periods) |
| BR-003 | Read-only; no updates allowed |
| BR-004 | Related maintenance program: SGM608CL (S128) |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SGM609CL | CLP | BIBASSRC/SCSRC |
| SGM609 | RPG OPM | BIBASSRC/SCSRC |
