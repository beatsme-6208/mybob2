# Business Rules Wiki -- Student Account Payable Detail

**Program:** SPM583 (Controller: SPM583CL)
**Menu Entry:** S No 221, Menu 7 -- Student Account Payable Detail
**Type:** Interactive + Batch Report (SGM580 authenticated)
**Created:** 23 Apr 2009 by TEECH

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM583'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | SPM583 receives: WTRNUM (school number), RECSTS (record status), APDATE (AP date), XRUNDT/XRUNTM |
| BR-003 | CANCOD='KA' from SPM583 cancels without submitting |
| BR-004 | Job queue from MENU16 option 8228 |
| BR-005 | Batch job submitted as 'AP_RPT' job name, program SPM584 |
| BR-006 | MSGJOBQ called with 'Student AP' as job description |
| BR-007 | WTRNUM=school number; RECSTS=record status filter; APDATE=AP as-at date |
| BR-008 | Scheduled run supported via XRUNDT/XRUNTM |

---

## 3. External Dependencies

SGM580, MENU16 (CTLSRC), MSGJOBQ (CTLSRC), SPM584 (BIBASSRC/SCSRC).
