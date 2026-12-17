# Business Rules Wiki -- Administration Fee Payment Listing

**Program:** SPM804 (Controller: SPM804CL)
**Menu Entry:** S No 227, Menu 13 -- Administration Fee Payment Listing
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM804'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | INNBR = school number; YYMM = year-month for the report |
| BR-003 | KEY1='KA' cancels |
| BR-004 | Job queue from MENU16 option 8228 |
| BR-005 | Batch program SPM805JQ submitted with INNBRC and YYMMC |
| BR-006 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-007 | MSGJOBQ notifies user |
| BR-008 | Structurally identical to SPM802CL (S226) -- differs only in program name and batch job |
