# Complete Functional Specification -- School Debtor Ageing Report

**Program:** SPM610 (Controller: SPM610CL)
**Menu Entry:** S No 216, Menu 2 -- School Debtor Ageing Report
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM610 generates a school debtor ageing report for a specified year-month period. After authentication and parameter entry, it submits SPM612JQ to the job queue.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM610CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM610 -- enter YYMM and schedule]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G[MENU16 get job queue 8228]
    G --> H[SBMJOB SPM612JQ]
    H --> I[MSGJOBQ]
    I --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | YYMM = year-month for ageing period (YYYYMM format) |
| BR-003 | SPM612CL alternate path is commented out in source -- SPM612JQ always used |
| BR-004 | Scheduled run supported via XRUNDT/XRUNTM |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM610CL | CLP | BIBASSRC/SCSRC |
| SPM610 | RPG OPM | BIBASSRC/SCSRC |
| SPM612JQ | Batch | BIBASSRC/SCSRC |
