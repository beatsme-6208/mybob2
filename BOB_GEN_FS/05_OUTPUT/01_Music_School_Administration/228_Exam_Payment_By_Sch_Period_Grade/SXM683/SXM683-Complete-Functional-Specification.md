# Complete Functional Specification -- Exam Payment By School/Period/Grade

**Program:** SXM683 (Controller: SXM683CL)
**Menu Entry:** S No 228, Menu 14 -- Exam Payment By Sch/Period/Grade
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 18 Feb 2016. Amended Jun 2016 TAYLH.

---

## 1. Overview

SXM683 generates exam payment reports broken down by school, exam period, and exam grade. Supports multi-school and multi-exam-code selection. No SGM580 auth.

---

## 2. Process Flow

```mermaid
flowchart TD
    A[Menu calls SXM683CL] --> B[MBRGET + ADDMBR WRKDLC + ADDMBR WRKDPT + OVRDBF]
    B --> C[SXM683 -- enter report params]
    C --> D{CANCOD = CANCEL}
    D -->|Yes| E[DLTOVR + ZAPMBR WRKDLC + ZAPMBR WRKDPT + Exit]
    D -->|No| F[MENU16 get job queue 8228]
    F --> G[SBMJOB SXM684JQ with 7 params]
    G --> H[MSGJOBQ]
    H --> E
```

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No auth |
| BR-002 | REP1/REP2 = report type flags; REPFR/REPTO = date range |
| BR-003 | EXMYM = exam year-month; MTRNUM = multi-school flag |
| BR-004 | MEXMCD = multi-exam-code flag (added Jun 2016) |
| BR-005 | Both WRKDLC and WRKDPT work files managed |
| BR-006 | SXM684JQ is the batch report |
| BR-007 | EXAM# variable commented out -- replaced by MEXMCD |

---

## Appendix A

| Member | Type | Library/File |
|---|---|---|
| SXM683CL | CLP | BIBASSRC/SCSRC |
| SXM683 | RPG OPM | BIBASSRC/SCSRC |
| SXM684JQ | Batch | BIBASSRC/SCSRC |
