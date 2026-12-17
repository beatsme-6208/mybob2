# Business Rules Wiki -- GIRO Payment Submission Enquiry

**Program:** SPM922 (Controller: SPM922CL)
**Menu Entry:** S No 206, Menu 20 -- GIRO Payment Submission Enquiry
**System:** Music School Administration -- GIRO Management
**Type:** Interactive Enquiry (no SGM580 auth)
**Created:** 23/03/2006 by TEECH

---

## 1. Purpose

SPM922 displays GIRO payment submissions, allowing staff to enquire on GIRO batches submitted to the bank. No SGM580 authentication is applied; access relies on IBM i menu security.

---

## 2. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. Access controlled by IBM i menu/job security only. |
| BR-002 | CLP initialises YTNUMB=99999999 and YTTYPE='1' before calling SPM922. |

---

## 3. CLP Parameters

| Variable | Type | Default | Description |
|---|---|---|---|
| &YTNUMB | DEC(8) | 99999999 | Transaction number sentinel |
| &YTTYPE | CHAR(1) | '1' | Submission type filter |
| &YWBNUM | DEC(8,0) | 0 | Bank number (unused at startup) |

Note: SPM922 receives only &YTNUMB (1 parameter), unlike SPM758/SPM227 which receive 3.

---

## 4. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-003 | Displays GIRO payment submission records. |
| BR-004 | YTNUMB=99999999 means start from the top of the file. |
| BR-005 | Display is read-only. No modifications permitted. |

---

## 5. External Dependencies

| Program | Description | Availability |
|---|---|---|
| None | No external calls from CLP | N/A |
