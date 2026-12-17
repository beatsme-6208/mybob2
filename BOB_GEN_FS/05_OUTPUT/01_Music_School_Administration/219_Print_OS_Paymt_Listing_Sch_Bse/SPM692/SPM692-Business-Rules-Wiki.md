# Business Rules Wiki -- Print O/S Payment Listing by School/Base

**Program:** SPM692 (Controller: SPM692CL)
**Menu Entry:** S No 219, Menu 5 -- Print O/S Payment Listing by Sch/Bse
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM692'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | INNBR = school number from SGM580 |
| BR-003 | YYMM = year-month for the report |
| BR-004 | KEY1='KA' cancels |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM693JQ submitted |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |

---

## 3. External Dependencies

SGM580, MENU16 (CTLSRC), MSGJOBQ (CTLSRC), SPM693JQ (BIBASSRC/SCSRC).
