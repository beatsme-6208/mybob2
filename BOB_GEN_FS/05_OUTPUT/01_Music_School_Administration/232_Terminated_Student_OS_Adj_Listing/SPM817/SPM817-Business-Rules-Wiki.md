# Business Rules Wiki -- Terminated Student O/S Adj Listing

**Program:** SPM817 (Controller: SPM817CL)
**Menu Entry:** S No 232, Menu 18 -- Terminated Student O/S Adj Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 09 Sep 2004 by Janice Tay. Amended 22/11/04 TAYLH: allow course selection.

---

## 1. Authentication

No SGM580 auth. Work files WRKDLC and WRKDPT set up via MBRGET/ADDMBR.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 authentication |
| BR-002 | FRDT/TODT = from/to date range |
| BR-003 | Work files WRKDLC and WRKDPT set up concurrently via MBRGET/ADDMBR |
| BR-004 | CANCOD='KA' exits with ZAPMBR for both work files and DLTOVR |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM818JQ submitted with FRDTC, TODTC, MBR1 |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | Note: SPM817 receives only FRDT/TODT/XRUNDT/XRUNTM/CANCOD (no IYM unlike SPM819/SPM821) |
