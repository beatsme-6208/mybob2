# Business Rules Wiki -- O/S Course Income Adj Listing

**Program:** SPM819 (Controller: SPM819CL)
**Menu Entry:** S No 230, Menu 16 -- O/S Course Income Adj Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 15 Sep 2004 by Janice Tay. Amended 22/11/04 TAYLH: allow course selection.

---

## 1. Authentication

No SGM580 auth. Work files WRKDLC and WRKDPT set up via MBRGET/ADDMBR.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 authentication |
| BR-002 | FRDT/TODT = from/to date; IYM = income year-month |
| BR-003 | Work files WRKDLC and WRKDPT set up concurrently |
| BR-004 | CANCOD='KA' exits with ZAPMBR for both work files |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM820JQ submitted with FRDTC, TODTC, IYMC, MBR1 |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | 2004 amendment: added course code selection |
