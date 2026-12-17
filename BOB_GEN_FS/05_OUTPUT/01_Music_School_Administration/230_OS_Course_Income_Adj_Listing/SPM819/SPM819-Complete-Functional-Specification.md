# Complete Functional Specification -- O/S Course Income Adj Listing

**Program:** SPM819 (Controller: SPM819CL)
**Menu Entry:** S No 230, Menu 16 -- O/S Course Income Adj Listing
**Type:** Interactive + Batch Report (no SGM580 auth)

---

## 1. Overview

SPM819 lists outstanding course income adjustments within a date range and income year-month. No auth. Uses dual work file pattern (WRKDLC + WRKDPT).

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM819CL] --> B[MBRGET + ADDMBR WRKDLC + ADDMBR WRKDPT + OVRDBF]
    B --> C[SPM819 -- enter FRDT TODT IYM and schedule]
    C --> D{CANCOD = KA}
    D -->|Yes| E[ZAPMBR WRKDLC + ZAPMBR WRKDPT + DLTOVR + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SPM820JQ with FRDTC TODTC IYMC MBR1]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth |
| BR-002 | FRDT/TODT = date range; IYM = income year-month |
| BR-003 | SPM820JQ is the batch report |
| BR-004 | Scheduled run supported |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM819CL | CLP | BIBASSRC/SCSRC |
| SPM819 | RPG OPM | BIBASSRC/SCSRC |
| SPM820JQ | Batch | BIBASSRC/SCSRC |
