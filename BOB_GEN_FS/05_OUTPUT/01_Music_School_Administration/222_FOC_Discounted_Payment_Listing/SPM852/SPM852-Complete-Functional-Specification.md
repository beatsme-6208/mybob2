# Complete Functional Specification -- FOC/Discounted Payment Listing

**Program:** SPM852 (Controller: SPM852CL)
**Menu Entry:** S No 222, Menu 8 -- FOC/Discounted Payment Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 5 Jan 2005 by Janice Tay

---

## 1. Overview

SPM852 lists FOC (Free of Charge) or discounted payment records for a date range. Unlike most batch reports in this family, it does NOT use SGM580 authentication and uses MENU16 option 9322 (not 8228) for job queue lookup.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SPM852CL] --> B[MBRGET + ADDMBR WRKDLC + ADDMBR WRKDPT + OVRDBF]
    B --> C[SPM852 -- enter FRYM TOYM FOCDS CDE and schedule]
    C --> D{CANCOD = CANCEL}
    D -->|Yes| E[ZAPMBR WRKDLC + ZAPMBR WRKDPT + DLTOVR]
    E --> F[Exit]
    D -->|No| G[MENU16 get job queue 9322]
    G --> H[SBMJOB SPM853JQ with FRYMC TOYMC FOCDSC CDEC MBR1]
    H --> I[MSGJOBQ]
    I --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 auth -- open to all users with menu access |
| BR-002 | FRYM/TOYM = from/to year-month date range |
| BR-003 | FOCDS = FOC or discount type; CDE = specific code |
| BR-004 | MENU16 option 9322 (not standard 8228) |
| BR-005 | SPM853JQ is the batch print program |
| BR-006 | Both WRKDLC and WRKDPT work files used |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SPM852CL | CLP | BIBASSRC/SCSRC |
| SPM852 | RPG OPM | BIBASSRC/SCSRC |
| SPM853JQ | Batch | BIBASSRC/SCSRC |
