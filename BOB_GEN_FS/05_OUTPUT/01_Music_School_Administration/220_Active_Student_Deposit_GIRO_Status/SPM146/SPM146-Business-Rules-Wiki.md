# Business Rules Wiki -- Active Student Deposit/GIRO Status

**Program:** SPM146 (Controller: SPM146CL)
**Menu Entry:** S No 220, Menu 6 -- Active Student Deposit/GIRO Status
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM146'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | MTRNUM='N'=all schools, 'Y'=multi-school selection |
| BR-003 | Work file WRKDLC set up via MBRGET/ADDMBR/OVRDBF |
| BR-004 | KEY1='KA' cancels; DLTOVR and ZAPMBR clean up work file |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM147JQ submitted with MTRNUM and MBR1 |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | MSGJOBQ notifies user |

---

## 3. External Dependencies

SGM580, MBRGET, ADDMBR, ZAPMBR, MENU16 (CTLSRC), MSGJOBQ (CTLSRC), SPM147JQ (BIBASSRC/SCSRC).
