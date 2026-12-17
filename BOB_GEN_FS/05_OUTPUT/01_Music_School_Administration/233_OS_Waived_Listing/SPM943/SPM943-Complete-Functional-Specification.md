# Complete Functional Specification -- O/S Waived Listing

**Program:** SPM943 (Controller: SPM943CL)
**Menu Entry:** S No 233, Menu 19 -- O/S Waived Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Overview

SPM943 lists waived outstanding balances. Uses SGM580 auth and two work files (WRKMPY + WRKDLC). Amendments added multi-school and item type selection.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM943CL] --> B[SGM580 auth SCH minlvl=1]
    B --> C{CANCOD = OK}
    C -->|No| D[Exit]
    C -->|Yes| E[MBRGET + ADDMBR WRKMPY + ADDMBR WRKDLC + OVRDBF]
    E --> F[SPM943 -- enter FRDT TODT MSCH MTYPE schedule]
    F --> G{KEY1 = KA}
    G -->|Yes| H[DLTOVR + ZAPMBR WRKMPY + ZAPMBR WRKDLC + Exit]
    G -->|No| I[MENU16 get job queue 8228]
    I --> J[SBMJOB SPM942JQ]
    J --> K[MSGJOBQ]
    K --> H
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | FRDT/TODT = date range; MSCH = multi-school; MTYPE = item type |
| BR-003 | WRKMPY work file for payment data; WRKDLC for school selection |
| BR-004 | SPM942JQ is the batch report |
| BR-005 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM943CL | CLP | BIBASSRC/SCSRC |
| SPM943 | RPG OPM | BIBASSRC/SCSRC |
| SPM942JQ | Batch | BIBASSRC/SCSRC |
