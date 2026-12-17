# Business Rules Wiki -- Miscellaneous Payment Listing

**Program:** SPM740 (Controller: SPM740CL)
**Menu Entry:** S No 223, Menu 9 -- Miscellaneous Payment Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM740'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | SNO = school number; FRDAT1/TODAT1 = from/to date; MISCNO = misc charge code number |
| BR-003 | KEY1='KA' cancels |
| BR-004 | Job queue from MENU16 option 8228 |
| BR-005 | Batch program SPM741 submitted with 4 params: SNOC, FRDATC, TODATC, MISCC |
| BR-006 | SBMJOB always immediate (no scheduled run logic in this CLP) |
| BR-007 | MSGJOBQ notifies user |
