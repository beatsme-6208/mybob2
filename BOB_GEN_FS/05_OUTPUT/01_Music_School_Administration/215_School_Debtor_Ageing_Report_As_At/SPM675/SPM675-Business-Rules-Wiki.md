# Business Rules Wiki -- School Debtor Ageing Report As At

**Program:** SPM675 (Controller: SPM675CL)
**Menu Entry:** S No 215, Menu 1 -- School Debtor Ageing Report As At
**Type:** Interactive + Batch Report (SGM580 authenticated)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | SGM580 auth required: group=SCH, minlvl=1, program='SPM675'. |
| BR-002 | CANCOD must be 'OK' to proceed. |

---

## 2. Process Flow Summary

1. SGM580 authenticates user, returns INNBR and STRNUM.
2. SPM675 displays parameter screen: INNBR, KEY1, PDMY (as-at date), SEL1-SEL4, XRUNDT/XRUNTM (schedule).
3. If KEY1='KA' (cancel), exits.
4. If SEL4='Y', calls SPM126 to collect 5 date range brackets (WK1F8-WK5T8).
5. Retrieves job queue via MENU16 option 8228.
6. Submits SPM676JQ or SPM676CL to batch with schedule date/time if set.
7. Calls MSGJOBQ to notify user.

---

## 3. Business Rules

| ID | Rule |
|---|---|
| BR-003 | PDMY = as-at date for the ageing report (DDMMYYYY format). |
| BR-004 | SEL1-SEL4 are selection filters for the report. |
| BR-005 | SEL4='Y' triggers additional date bracket input via SPM126. |
| BR-006 | 5 ageing brackets (WK1-WK5) each with from/to date range. |
| BR-007 | Job queue retrieved from MENU16 option 8228. |
| BR-008 | Batch job SPM676JQ submitted with or without scheduled date/time. |
| BR-009 | MSGJOBQ notifies user the job has been submitted. |

---

## 4. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM580 | School user auth | Available |
| SPM126 | Date bracket input screen | Available (BIBASSRC/SCSRC) |
| MENU16 | Job queue lookup option 8228 | Available (CTLSRC) |
| MSGJOBQ | Job submission notification | Available (CTLSRC) |
| SPM676JQ | Batch ageing report job | Available (BIBASSRC/SCSRC) |
| SPM676CL | Batch ageing report (alternate) | Available (BIBASSRC/SCSRC) |
