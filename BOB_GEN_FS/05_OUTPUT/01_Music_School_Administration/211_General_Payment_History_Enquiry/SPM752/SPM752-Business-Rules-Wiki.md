# Business Rules Wiki -- General Payment History Enquiry

**Program:** SPM752 (Controller: SPM752CL)
**Menu Entry:** S No 211, Menu 27 -- General Payment History Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. CLP initialises parameters and calls SPM752 directly. |

---

## 2. CLP Parameters

| Variable | Type | Description |
|---|---|---|
| &YTNUMB | DEC(8) | Transaction number sentinel (default 99999999) |
| &YTTYPE | CHAR(1) | Payment type filter |
| &YPGTYP | CHAR(1) | Payment group type |
| &YPGYMN | DEC(6,0) | Payment year-month |
| &YPGCDT | DEC(8,0) | Payment creation date |
| &YPGCTI | DEC(6,0) | Payment creation time |

---

## 3. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-002 | SPM752 receives 6 parameters (broader scope than SPM758/SPM922). |
| BR-003 | Displays general payment history records for a school or student. |
| BR-004 | Read-only display -- no modifications permitted. |
| BR-005 | YTTYPE and YPGTYP allow filtering by payment type and group. |

---

## 4. External Dependencies

None. Single direct CALL.
