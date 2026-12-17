# Complete Functional Specification -- Late Course Income Creation Listing

**Program:** SPM821 (Controller: SPM821CL)
**Menu Entry:** S No 231, Menu 17 -- Late Crse Income Creation Listing
**Type:** Interactive + Batch Report (no SGM580 auth)

---

## 1. Overview

SPM821 lists course income records that were created late (after the normal generation date). Same CLP structure as SPM819CL (S230), differs only in program and batch job.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM821CL] --> B[MBRGET + ADDMBR WRKDLC + ADDMBR WRKDPT + OVRDBF]
    B --> C[SPM821 -- enter FRDT TODT IYM and schedule]
    C --> D{CANCOD = KA}
    D -->|Yes| E[ZAPMBR WRKDLC + ZAPMBR WRKDPT + DLTOVR + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SPM822JQ]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth |
| BR-002 | FRDT/TODT = date range; IYM = income year-month |
| BR-003 | SPM822JQ is the batch report |
| BR-004 | Scheduled run supported |
| BR-005 | CLP structure identical to SPM819CL |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM821CL | CLP | BIBASSRC/SCSRC |
| SPM821 | RPG OPM | BIBASSRC/SCSRC |
| SPM822JQ | Batch | BIBASSRC/SCSRC |
