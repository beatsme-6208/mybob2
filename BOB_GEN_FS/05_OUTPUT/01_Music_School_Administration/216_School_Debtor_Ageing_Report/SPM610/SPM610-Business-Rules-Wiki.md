# Business Rules Wiki -- School Debtor Ageing Report

**Program:** SPM610 (Controller: SPM610CL)
**Menu Entry:** S No 216, Menu 2 -- School Debtor Ageing Report
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

SGM580 auth required: group=SCH, minlvl=1, program='SPM610'. CANCOD must be 'OK'.

---

## 2. Business Rules

| ID | Rule |
|---|---|
| BR-001 | SGM580 auth: SCH group, minimum level 1 |
| BR-002 | INNBR from SGM580 restricts report to user's school |
| BR-003 | YYMM = year-month for the ageing period |
| BR-004 | KEY1='KA' cancels without submitting |
| BR-005 | Job queue from MENU16 option 8228 |
| BR-006 | Batch program SPM612JQ submitted (SPM612CL path is commented out in source) |
| BR-007 | Supports scheduled run via XRUNDT/XRUNTM |
| BR-008 | MSGJOBQ notifies user of submission |

---

## 3. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM580 | School user auth | Available |
| MENU16 | Job queue lookup option 8228 | Available (CTLSRC) |
| MSGJOBQ | Job notification | Available (CTLSRC) |
| SPM612JQ | Batch ageing report | Available (BIBASSRC/SCSRC) |
