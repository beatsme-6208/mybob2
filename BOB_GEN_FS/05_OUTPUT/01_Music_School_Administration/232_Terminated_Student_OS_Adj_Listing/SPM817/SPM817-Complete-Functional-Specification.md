# Complete Functional Specification -- Terminated Student O/S Adj Listing

**Program:** SPM817 (Controller: SPM817CL)
**Menu Entry:** S No 232, Menu 18 -- Terminated Student O/S Adj Listing
**Type:** Interactive + Batch Report (no SGM580 auth)

---

## 1. Overview

SPM817 lists outstanding adjustment records for terminated students. No auth. Similar pattern to SPM819/821 but without IYM parameter -- only date range.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM817CL] --> B[MBRGET + ADDMBR WRKDLC + ADDMBR WRKDPT + OVRDBF]
    B --> C[SPM817 -- enter FRDT TODT and schedule]
    C --> D{CANCOD = KA}
    D -->|Yes| E[ZAPMBR WRKDLC + ZAPMBR WRKDPT + DLTOVR + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SPM818JQ with FRDTC TODTC MBR1]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth |
| BR-002 | FRDT/TODT = date range (no income year-month parameter) |
| BR-003 | SPM818JQ is the batch report |
| BR-004 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM817CL | CLP | BIBASSRC/SCSRC |
| SPM817 | RPG OPM | BIBASSRC/SCSRC |
| SPM818JQ | Batch | BIBASSRC/SCSRC |
