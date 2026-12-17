# Complete Functional Specification -- School Deposit Receipt Listing

**Program:** SPM792 (Controller: SPM792CL)
**Menu Entry:** S No 225, Menu 11 -- School Deposit Receipt Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 07 Jul 2004 by Janice Tay. Amended Apr 2006 TAYLH.

---

## 1. Overview

SPM792 generates a listing of deposit receipts for a school as at a given date. Supports multi-school selection (MTRNUM flag added 2006). No SGM580 auth.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM792CL] --> B[MBRGET + ADDMBR WRKDLC + OVRDBF]
    B --> C[SPM792 -- enter ASDT REP1 REP2 MTRNUM schedule]
    C --> D{CANCOD = CANCEL}
    D -->|Yes| E[ZAPMBR WRKDLC + DLTOVR + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SPM793JQ with ASDTC REP1 REP2 MTRNUM MBR1]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth |
| BR-002 | ASDT = as-at date; REP1/REP2 = report format flags |
| BR-003 | MTRNUM = 'N' all schools, 'Y' multi-school (2006 amendment) |
| BR-004 | SPM793JQ is the batch print program |
| BR-005 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM792CL | CLP | BIBASSRC/SCSRC |
| SPM792 | RPG OPM | BIBASSRC/SCSRC |
| SPM793JQ | Batch | BIBASSRC/SCSRC |
