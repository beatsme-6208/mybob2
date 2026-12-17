# Complete Functional Specification -- School Debtor Ageing Report As At

**Program:** SPM675 (Controller: SPM675CL)
**Menu Entry:** S No 215, Menu 1 -- School Debtor Ageing Report As At
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM675 is the most complex program in this batch. It allows school finance staff to generate a debtor ageing report as at a specific date. After entering parameters interactively (including optional custom date brackets), the report is submitted to a job queue.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM675CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[SPM675: enter as-at date and selections]
    E --> F{KEY1 = KA}
    F -->|Yes| D
    F -->|No| G{SEL4 = Y}
    G -->|Yes| H[SPM126: enter 5 date brackets]
    H --> I[MENU16: get job queue option 8228]
    G -->|No| I
    I --> J{Schedule date set}
    J -->|Yes| K[SBMJOB SPM676JQ with schedule]
    J -->|No| L[SBMJOB SPM676JQ immediately]
    K --> M[MSGJOBQ]
    L --> M
    M --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | PDMY = as-at date for the ageing calculation (DDMMYYYY) |
| BR-003 | SEL1-SEL4 filter the report output |
| BR-004 | SEL4='Y' adds custom ageing brackets via SPM126 |
| BR-005 | 5 date range brackets: WK1-WK5, each with from/to date |
| BR-006 | Job queue from MENU16 option 8228 |
| BR-007 | SPM676JQ is the batch report program |
| BR-008 | MSGJOBQ confirms job submission to user |
| BR-009 | Scheduled job uses SCDDATE and SCDTIME from &XRUNDT/&XRUNTM |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM675CL | CLP | BIBASSRC/SCSRC |
| SPM675 | RPG OPM | BIBASSRC/SCSRC |
| SPM126 | RPG OPM | BIBASSRC/SCSRC |
| SPM676JQ | CLP/RPG | BIBASSRC/SCSRC |
