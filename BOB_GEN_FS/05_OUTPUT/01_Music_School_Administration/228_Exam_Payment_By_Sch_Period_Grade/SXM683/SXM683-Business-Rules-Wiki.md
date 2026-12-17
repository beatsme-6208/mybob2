# Business Rules Wiki -- Exam Payment By School/Period/Grade

**Program:** SXM683 (Controller: SXM683CL)
**Menu Entry:** S No 228, Menu 14 -- Exam Payment By Sch/Period/Grade
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 18 Feb 2016 by Janice Tay. Amended 24/06/16 TAYLH: add multi exam code.

---

## 1. Authentication

No SGM580 auth. Work files WRKDLC and WRKDPT set up via MBRGET/ADDMBR before calling SXM683.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 authentication |
| BR-002 | Work files WRKDLC and WRKDPT set up concurrently via MBRGET/ADDMBR |
| BR-003 | SXM683 receives: REP1, REP2 (report type flags), REPFR/REPTO (date range), EXMYM (exam year-month), MTRNUM (multi-school), MEXMCD (multi-exam-code flag), XRUNDT/XRUNTM, CANCOD |
| BR-004 | MEXMCD flag for multi-exam-code selection added Jun 2016 |
| BR-005 | CANCOD='CANCEL  ' exits with ZAPMBR for both WRKDLC and WRKDPT |
| BR-006 | Job queue from MENU16 option 8228 |
| BR-007 | Batch program SXM684JQ submitted with 7 params |
| BR-008 | Supports scheduled run via XRUNDT/XRUNTM |

---

## 3. Notes

- SXM prefix = School Exam Management programs.
- &EXAM# variable is commented out in source (original single exam code replaced by MEXMCD multi-code).
