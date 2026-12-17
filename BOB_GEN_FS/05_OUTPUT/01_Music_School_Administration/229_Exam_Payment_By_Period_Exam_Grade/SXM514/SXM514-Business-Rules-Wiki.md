# Business Rules Wiki -- Exam Payment By Period/Exam Grade

**Program:** SXM514 (Controller: SXM514CL)
**Menu Entry:** S No 229, Menu 15 -- Exam Payment By Period/Exam Grade
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SXM514'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | SNO = school; FRDAT1/TODAT1 = date range; EXAMNO = exam number |
| BR-003 | KEY1='KA' cancels |
| BR-004 | Job queue from MENU16 option 8228 |
| BR-005 | Batch program SXM515 submitted with 4 params: SNOC, FRDATC, TODATC, EXAMNC |
| BR-006 | No scheduled run (SBMJOB always immediate in this CLP) |
| BR-007 | MSGJOBQ notifies user |
| BR-008 | Differs from SXM683CL: uses SGM580 auth and date range instead of year-month |
