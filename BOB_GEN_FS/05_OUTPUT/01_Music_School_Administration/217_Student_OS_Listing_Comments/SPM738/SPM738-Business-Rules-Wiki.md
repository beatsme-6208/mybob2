# Business Rules Wiki -- Student O/S Listing (Comments)

**Program:** SPM738 (Controller: SPM738CL)
**Menu Entry:** S No 217, Menu 3 -- Student O/S Listing (Comments)
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth: SCH, minlvl=1, pgm='SPM738'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth required |
| BR-002 | PDMY = period date (DDMMYYYY format) |
| BR-003 | PMTH = period month (2-digit) |
| BR-004 | STR# = school number filter |
| BR-005 | KEY1='KA' cancels |
| BR-006 | Job queue from MENU16 option 8228 |
| BR-007 | Batch program SPM747JQ or SPM747CL |
| BR-008 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-009 | MSGJOBQ notifies user |

---

## 3. External Dependencies

SGM580, MENU16 (CTLSRC), MSGJOBQ (CTLSRC), SPM747JQ/SPM747CL (BIBASSRC/SCSRC).
