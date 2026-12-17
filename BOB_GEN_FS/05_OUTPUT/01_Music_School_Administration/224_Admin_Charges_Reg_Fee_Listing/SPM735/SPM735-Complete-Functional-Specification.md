# Complete Functional Specification -- Admin Charges / Reg Fee Listing

**Program:** SPM735 (Controller: SPM735CL)
**Menu Entry:** S No 224, Menu 10 -- Admin Charges / Reg Fee Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 11 Dec 2003 by Janice Tay

---

## 1. Overview

SPM735 lists administration charges and registration fee payments. No SGM580 auth. Uses WRKDLC work file for multi-user safety.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM735CL] --> B[MBRGET + ADDMBR WRKDLC + OVRDBF]
    B --> C[SPM735 -- enter MSTR PGSTS and schedule]
    C --> D{CANCOD = CANCEL}
    D -->|Yes| E[ZAPMBR + DLTOVR + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SPM736JQ with PGSTS MBR1]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 auth |
| BR-002 | MSTR = master selection flag; PGSTS = page/status filter |
| BR-003 | SPM736JQ is the batch report |
| BR-004 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM735CL | CLP | BIBASSRC/SCSRC |
| SPM735 | RPG OPM | BIBASSRC/SCSRC |
| SPM736JQ | Batch | BIBASSRC/SCSRC |
