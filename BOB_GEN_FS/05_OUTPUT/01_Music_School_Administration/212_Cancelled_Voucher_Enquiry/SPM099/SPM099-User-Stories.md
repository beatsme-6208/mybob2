# User Stories -- Cancelled Voucher Enquiry

**Program:** SPM099 (Controller: SPM099CL)
**Menu Entry:** S No 212 -- Cancelled Voucher Enquiry

---

## US-001 -- View Cancelled Vouchers

**As a** school finance officer,
**I want to** view all cancelled vouchers,
**So that** I can investigate voids and reversals in the payment system.

**Acceptance Criteria:**
- Accessible from menu without authentication prompt
- Shows all cancelled vouchers (STNUM=0, STTYP=space = unrestricted)
- Read-only; F3 to exit
- For batch listings use SPM097CL (Cancel Voucher Listing -- S236)
