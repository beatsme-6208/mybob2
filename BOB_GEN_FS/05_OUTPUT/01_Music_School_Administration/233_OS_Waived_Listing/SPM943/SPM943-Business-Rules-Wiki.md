# Business Rules Wiki -- O/S Waived Listing

**Program:** SPM943 (Controller: SPM943CL)
**Menu Entry:** S No 233, Menu 19 -- O/S Waived Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)
**Created:** 03 Feb 2007 by Janice Tay. Amended Jan/Feb 2009 TAYLH.

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM943'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | FRDT/TODT = from/to date; MSCH = multi-school flag; MTYPE = item type |
| BR-003 | Work files WRKMPY and WRKDLC set up via MBRGET/ADDMBR |
| BR-004 | WRKMPY (work file for payment) added Jan 2009 (TAYLH) |
| BR-005 | WRKDLC (work file for school selection) added Feb 2009 (TAYLH) |
| BR-006 | KEY1='KA' exits via END1 with DLTOVR and ZAPMBR for both work files |
| BR-007 | Job queue from MENU16 option 8228 |
| BR-008 | Batch program SPM942JQ submitted with FRDTC, TODTC, MSCH, MTYPE, MBR1 |
| BR-009 | Supports scheduled run via XRUNDT/XRUNTM |
