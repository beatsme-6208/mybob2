# Complete Functional Specification -- Miscellaneous Charge Code Enquiry

**Program:** SPM696 (Controller: SPM696CL)
**Menu Entry:** S No 207, Menu 22 -- Miscellaneous Charge Code Enquiry
**Type:** Interactive Enquiry (SGM580 authenticated)

---

## 1. Overview

SPM696 allows authorised school users to view miscellaneous charge codes configured for their school. Requires SGM580 authentication at minimum level 1.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM696CL] --> B[RTVUSRPRF]
    B --> C[SGM580 auth: SCH minlvl=1 pgm=SPM696]
    C --> D{CANCOD = OK}
    D -->|No| E[Exit]
    D -->|Yes| F[Call SPM696 with INNBR]
    F --> G[Display misc charge codes]
    G --> H{User action}
    H -->|F3| I[Return to menu]
    H -->|Roll| G
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required: SCH group, minimum level 1 |
| BR-002 | CANCOD not 'OK' exits without displaying data |
| BR-003 | INNBR from SGM580 restricts data to user's school |
| BR-004 | Read-only enquiry -- no updates permitted |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM696CL | CLP | BIBASSRC/SCSRC |
| SPM696 | RPG OPM | BIBASSRC/SCSRC |
