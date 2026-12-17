# Complete Functional Specification -- Active Student Deposit/GIRO Status

**Program:** SPM146 (Controller: SPM146CL)
**Menu Entry:** S No 220, Menu 6 -- Active Student Deposit/GIRO Status
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM146 reports on the deposit and GIRO payment method status for all active students. Uses MBRGET/ADDMBR work file pattern to handle concurrent access, with MTRNUM flag controlling single or multi-school scope.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM146CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[MBRGET + ADDMBR WRKDLC + OVRDBF]
    E --> F[SPM146 -- select MTRNUM and schedule]
    F --> G{KEY1 = KA}
    G -->|Yes| H[DLTOVR + ZAPMBR cleanup]
    H --> D
    G -->|No| I[MENU16 get job queue 8228]
    I --> J[SBMJOB SPM147JQ with MTRNUM MBR1]
    J --> K[MSGJOBQ]
    K --> D
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | MTRNUM='N' all schools, 'Y' multi-school |
| BR-003 | WRKDLC work file set up concurrently via MBRGET/ADDMBR |
| BR-004 | SPM147JQ is the batch report |
| BR-005 | ZAPMBR cleans up on cancel |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM146CL | CLP | BIBASSRC/SCSRC |
| SPM146 | RPG OPM | BIBASSRC/SCSRC |
| SPM147JQ | Batch | BIBASSRC/SCSRC |
