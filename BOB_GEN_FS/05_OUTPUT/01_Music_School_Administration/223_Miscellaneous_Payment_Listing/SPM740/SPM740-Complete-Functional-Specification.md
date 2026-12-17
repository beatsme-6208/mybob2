# Complete Functional Specification -- Miscellaneous Payment Listing

**Program:** SPM740 (Controller: SPM740CL)
**Menu Entry:** S No 223, Menu 9 -- Miscellaneous Payment Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM740 lists miscellaneous charge payments for a school within a date range. Unlike most batch programs in this family, it does not support scheduled runs (SBMJOB is always immediate).

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM740CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM740 -- enter SNO FRDAT1 TODAT1 MISCNO]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM741 immediate]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | SNO = school; FRDAT1/TODAT1 = date range; MISCNO = misc charge code |
| BR-003 | SPM741 is the batch report (no JQ suffix -- called directly by SBMJOB) |
| BR-004 | No scheduled run support (immediate only) |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM740CL | CLP | BIBASSRC/SCSRC |
| SPM740 | RPG OPM | BIBASSRC/SCSRC |
| SPM741 | RPG OPM | BIBASSRC/SCSRC |
