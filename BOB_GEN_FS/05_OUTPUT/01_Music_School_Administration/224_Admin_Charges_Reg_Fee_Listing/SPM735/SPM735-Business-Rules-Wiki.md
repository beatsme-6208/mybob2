# Business Rules Wiki -- Admin Charges / Reg Fee Listing

**Program:** SPM735 (Controller: SPM735CL)
**Menu Entry:** S No 224, Menu 10 -- Admin Charges / Reg Fee Listing
**Type:** Interactive + Batch Report (no SGM580 auth)
**Created:** 11 Dec 2003 by Janice Tay

---

## 1. Authentication

No SGM580 auth. Work file WRKDLC set up via MBRGET/ADDMBR/OVRDBF before calling SPM735.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | No SGM580 authentication |
| BR-002 | Work file WRKDLC set up with unique member via MBRGET/ADDMBR |
| BR-003 | SPM735 receives: MSTR (master flag), PGSTS (page status), XRUNDT/XRUNTM, CANCOD |
| BR-004 | CANCOD='CANCEL  ' exits with ZAPMBR cleanup |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM736JQ submitted with PGSTS and MBR1 |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | DLTOVR FILE(*ALL) always executed |
