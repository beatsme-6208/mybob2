# Business Rules Wiki -- Cancelled Voucher Enquiry

**Program:** SPM099 (Controller: SPM099CL)
**Menu Entry:** S No 212, Menu 28 -- Cancelled Voucher Enquiry
**Type:** Interactive Enquiry (no SGM580 auth)

---

## 1. Authentication

| Rule | Description |
|---|---|
| BR-001 | No SGM580 authentication. CLP initialises &STNUM=0 and &STTYP=' ' before calling SPM099. |

---

## 2. CLP Parameters

| Variable | Type | Default | Description |
|---|---|---|---|
| &STNUM | DEC(8,0) | 0 | Student/transaction number |
| &STTYP | CHAR(1) | ' ' (space) | Record type filter |

---

## 3. Enquiry Behaviour

| Rule | Description |
|---|---|
| BR-002 | Displays cancelled voucher records. |
| BR-003 | STNUM=0 and STTYP=' ' at startup means show all cancelled vouchers. |
| BR-004 | Read-only display -- no modifications permitted. |
| BR-005 | Related to SPM097CL (Cancel Voucher Listing -- S236). |
