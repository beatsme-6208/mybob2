# Business Rules Wiki -- School Deposit Receipt Listing

**Program:** SPM792 (Controller: SPM792CL)
**Menu Entry:** S No 225, Menu 11 -- School Deposit Receipt Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 07 Jul 2004 by Janice Tay. Amended 07/04/06 TAYLH: add MTRNUM flag.

---

## 1. Authentication

No SGM580 auth. Work file WRKDLC set up via MBRGET/ADDMBR.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 authentication |
| BR-002 | ASDT = as-at date (DDMMYYYY); REP1/REP2 = report format flags; MTRNUM = multi-school flag |
| BR-003 | MTRNUM='N'=all schools, 'Y'=multi-school selection (added Apr 2006) |
| BR-004 | WRKDLC work file set up concurrently via MBRGET/ADDMBR |
| BR-005 | CANCOD='CANCEL  ' exits with ZAPMBR WRKDLC cleanup |
| BR-006 | Job queue from MENU16 option 8228 |
| BR-007 | Batch program SPM793JQ submitted with ASDTC, REP1, REP2, MTRNUM, MBR1 |
| BR-008 | Supports scheduled run via XRUNDT/XRUNTM |
