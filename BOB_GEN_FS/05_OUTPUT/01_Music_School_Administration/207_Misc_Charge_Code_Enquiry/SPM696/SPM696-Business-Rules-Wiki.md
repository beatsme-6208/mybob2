# Business Rules Wiki -- Miscellaneous Charge Code Enquiry

**Program:** SPM696 (Controller: SPM696CL)
**Menu Entry:** S No 207, Menu 22 -- Miscellaneous Charge Code Enquiry
**Type:** Interactive Enquiry (SGM580 authenticated)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | SGM580 auth required: group=SCH, minlvl=1, program='SPM696'. |
| BR-002 | CANCOD must be 'OK' to proceed; otherwise exits immediately. |
| BR-003 | INNBR (school number) returned by SGM580 is passed to SPM696. |

---

## 2. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-004 | Displays miscellaneous charge codes defined for the school. |
| BR-005 | Read-only display -- no modifications permitted. |
| BR-006 | INNBR restricts visible codes to the authenticated user's school. |

---

## 3. CLP Parameters

| Variable | Type | Description |
|---|---|---|
| &INNBR | DEC(5) | School internal number from SGM580 |
| &STRNUM | DEC(3) | School number |
| &CANCOD | CHAR(2) | Cancel code -- must be 'OK' |

---

## 4. External Dependencies

| Program | Description | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC/SCSRC) |
