# Complete Functional Specification -- Student O/S Listing By Teacher/Day

**Program:** SPM133 (Controller: SPM133CL)
**Menu Entry:** S No 218, Menu 4 -- Student O/S Listing By Teacher/Day
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM133 generates a student outstanding payment listing grouped by teacher or day. It uses a unique work file member pattern (MBRGET/ADDMBR/ZAPMBR) to handle concurrent multi-user access to the WRKDPT work file.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM133CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[MBRGET -- get unique member name MBR1]
    E --> F[ADDMBR WRKDPT MBR1 + OVRDBF]
    F --> G[SPM133 -- enter YYMM STR# CHOICE and schedule]
    G --> H{KEY1 = KA}
    H -->|Yes| I[ZAPMBR WRKDPT -- cleanup]
    I --> J[DLTOVR]
    J --> D
    H -->|No| K[MENU16 get job queue 8228]
    K --> L[SBMJOB SPM134JQ with INNBRC YYMMC STR#C CHOICE MBR1]
    L --> M[MSGJOBQ]
    M --> J
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | MBRGET generates unique member name MBR1 for WRKDPT work file |
| BR-003 | WRKDPT is overlaid with MBR1 to allow concurrent user access |
| BR-004 | YYMM = year-month; STR# = school; CHOICE = grouping type |
| BR-005 | ZAPMBR cleans up WRKDPT member on cancel |
| BR-006 | DLTOVR FILE(*ALL) always executed |
| BR-007 | SPM134JQ receives 5 params including MBR1 for work file reference |
| BR-008 | 2023 amendment: CHOICE now includes course code selection option |

---

## Appendix A -- Source Files

| Member | Type | Library/File |
|---|---|---|
| SPM133CL | CLP | BIBASSRC/SCSRC |
| SPM133 | RPG OPM | BIBASSRC/SCSRC |
| SPM134JQ | Batch | BIBASSRC/SCSRC |
