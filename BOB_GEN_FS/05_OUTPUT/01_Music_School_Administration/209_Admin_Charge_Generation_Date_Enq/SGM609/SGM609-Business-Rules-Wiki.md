# Business Rules Wiki -- Admin Charge Generation Date Enquiry

**Program:** SGM609 (Controller: SGM609CL)
**Menu Entry:** S No 209, Menu 24 -- Admin. Charge Generation Date Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. CLP initialises &ITEMYM=999999 and calls SGM609 directly. |

---

## 2. CLP Parameters

| Variable | Type | Default | Description |
|---|---|---|---|
| &ITEMYM | DEC(6) | 999999 | Item year-month sentinel (enquiry mode -- show all) |

---

## 3. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-002 | ITEMYM=999999 is a sentinel meaning enquiry-only (not tied to a specific month). |
| BR-003 | Displays administration charge generation dates configured in the system. |
| BR-004 | Read-only display -- no modifications permitted. |
| BR-005 | Related to SGM608CL (Administration Charge Maintenance -- S128). |

---

## 4. External Dependencies

None. Single direct CALL with no auth.
